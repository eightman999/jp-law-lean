"""全法令分の Lean ファイルを lean/full/<law_id>.lean に生成する。

check_corpus.py と同じ抽出 (structural モード) を回し、lean_gen.generate_lean
でファイル化する。外部法令の構造表は「その法令から実際に参照されている条」
だけに切り詰める (全条を埋め込むとファイルが爆発するため)。対象は本則
namespace の内部・相対・外部参照で、附則 namespace 宛・未照合・版依存の
参照は manifest に件数だけ記録して証明対象外とする (既存の六法ファイルと
同じ線引き)。

再開可能: 既に .lean が存在する law_id は飛ばす。

使い方:
  python3 scripts/build_lean_full.py [--workers 3] [--ids FILE] [--limit N]
"""
from __future__ import annotations

import argparse
import json
import os
import sys
import time
from multiprocessing import Pool
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "src"))

from jp_law_lean.extract import analyze_structure
from jp_law_lean.lean_gen import _ref_article_key, generate_lean
from jp_law_lean.parse import ExternalLaw, ExternalSupplement, normalize_article_key, parse_law
from jp_law_lean.textsearch import AhoCorasick

ROOT = Path(__file__).resolve().parents[1]
CORPUS = ROOT / "data" / "corpus"
OUT = ROOT / "lean" / "full"

INDEX = None
BY_TITLE = None
SEARCHER = None
EXT_CACHE = None


def init_worker():
    global INDEX, BY_TITLE, SEARCHER, EXT_CACHE
    INDEX = json.loads((CORPUS / "structure-index.json").read_text(encoding="utf-8"))
    BY_TITLE = {}
    for law_id, entry in INDEX.items():
        BY_TITLE.setdefault(entry["title"], entry)
    titles = sorted((t for t in BY_TITLE if t), key=len, reverse=True)
    SEARCHER = AhoCorasick(titles)
    EXT_CACHE = {}


def external_law_for(title: str) -> ExternalLaw:
    if title not in EXT_CACHE:
        entry = BY_TITLE[title]

        def articles_from(entries) -> dict:
            articles = {}
            for art in entries:
                paras = {int(n): info["items"] for n, info in art["paras"].items()}
                items = [paras.get(n, 0) for n in range(1, max(paras, default=0) + 1)]
                if "path" in art:
                    key = normalize_article_key(art["path"])
                else:
                    key = normalize_article_key((art["num"], art.get("branch", 0)))
                articles[key] = items
            return articles

        supplements = [
            ExternalSupplement(
                index=int(block.get("index", i)),
                articles=articles_from(block.get("articles", [])),
                label=str(block.get("label", "")),
                law_num=str(block.get("law_num", "")),
                extract=bool(block.get("extract", False)),
            )
            for i, block in enumerate(entry.get("supplements", []), 1)
        ]
        EXT_CACHE[title] = ExternalLaw(
            name=entry["title"], law_id=entry["law_id"],
            law_num=str(entry.get("law_num", "")),
            articles=articles_from(entry["articles"]),
            supplements=supplements,
        )
    return EXT_CACHE[title]


def build_one(law_id: str) -> dict:
    out_path = OUT / f"{law_id}.lean"
    if out_path.exists() and out_path.stat().st_size > 0:
        return {"law_id": law_id, "skipped": True}
    data = json.loads((CORPUS / f"{law_id}.json").read_text(encoding="utf-8"))
    structure = parse_law(data)
    full_text = "".join(p.text for a in structure.main_articles for p in a.paragraphs)
    mentioned = SEARCHER.find_any(full_text)
    mentioned.discard(structure.title)
    external_full = {t: external_law_for(t) for t in mentioned}
    report = analyze_structure(structure, external_full, extraction_mode="structural")

    # 外部法令は参照されている条だけに切り詰める
    wanted: dict = {}
    for ref in report["externals"]:
        if str(ref.get("dst_namespace") or "main") != "main":
            continue
        name = str(ref.get("ext") or "")
        if name in external_full:
            wanted.setdefault(name, set()).add(_ref_article_key(ref, "dst"))
    external_trimmed = {}
    for name, full in external_full.items():
        keys = wanted.get(name, set())
        articles = {k: v for k, v in full.articles.items() if k in keys}
        external_trimmed[name] = ExternalLaw(
            name=full.name, law_id=full.law_id, law_num=full.law_num,
            articles=articles, source_name=full.source_name, supplements=[],
        )

    text = generate_lean(structure, report, external_trimmed)
    # 巨大なリストリテラル (号表など) が既定の再帰上限を超える法令があるため、
    # 全法令版では上限を引き上げる (六法版ファイルは従来どおり 10000)
    text = text.replace(
        "set_option maxRecDepth 10000",
        "set_option maxRecDepth 1000000\nset_option maxHeartbeats 0",
        1,
    )
    out_path.write_text(text, encoding="utf-8")

    def count(refs, val):
        return sum(1 for r in refs if r.get("exists") is val)

    suppl = sum(
        1
        for r in report["refs"] + report["externals"] + report["relative_refs"]
        if str(r.get("dst_namespace") or "main") == "suppl"
    )
    return {
        "law_id": law_id,
        "title": structure.title,
        "articles": len(structure.article_keys),
        "internal_ok": count(report["refs"], True),
        "internal_dangling": count(report["refs"], False),
        "relative_ok": count(report["relative_refs"], True),
        "relative_dangling": count(report["relative_refs"], False),
        "external_ok": count(report["externals"], True),
        "external_dangling": count(report["externals"], False),
        "external_unchecked": count(report["externals"], None),
        "suppl_refs_excluded": suppl,
        "unchecked_structural": len(report["unchecked_structural_refs"]),
        "versioned": len(report["versioned_refs"]),
        "bytes": out_path.stat().st_size,
    }


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--workers", type=int, default=3)
    ap.add_argument("--ids", default=None)
    ap.add_argument("--limit", type=int, default=0)
    args = ap.parse_args()

    OUT.mkdir(parents=True, exist_ok=True)
    if args.ids:
        law_ids = Path(args.ids).read_text(encoding="utf-8").split()
    else:
        law_ids = sorted(
            f.stem for f in CORPUS.glob("*.json")
            if f.name not in ("structure-index.json", "fallback-revisions.json")
        )
    if args.limit:
        law_ids = law_ids[: args.limit]

    manifest_path = OUT / "manifest.jsonl"
    done = 0
    errors = 0
    started = time.time()
    with open(manifest_path, "a", encoding="utf-8") as manifest:
        with Pool(args.workers, initializer=init_worker) as pool:
            for result in pool.imap_unordered(build_one_safe, law_ids, chunksize=4):
                if "error" in result:
                    errors += 1
                    manifest.write(json.dumps(result, ensure_ascii=False) + "\n")
                    manifest.flush()
                    print(f"gen error {result['law_id']}: {result['error']}", flush=True)
                elif not result.get("skipped"):
                    manifest.write(json.dumps(result, ensure_ascii=False) + "\n")
                    manifest.flush()
                done += 1
                if done % 200 == 0:
                    print(f"gen progress: {done}/{len(law_ids)} elapsed={time.time()-started:.0f}s", flush=True)
    print(f"gen done: {done} laws, errors={errors}, elapsed={time.time()-started:.0f}s", flush=True)
    return 0


def build_one_safe(law_id: str) -> dict:
    try:
        return build_one(law_id)
    except Exception as e:
        return {"law_id": law_id, "error": f"{type(e).__name__}: {e}"}


if __name__ == "__main__":
    sys.exit(main())
