"""コーパス全法令を、法令相互の参照グラフ全体に対して一括チェックする。

2 パス構成:
  pass 1: data/corpus/*.json から全法令の構造インデックスを作る
          (data/corpus/structure-index.json)。
  pass 2: 法令ごとに参照を抽出し、本文に名前が出る法令だけを外部候補にして
          照合する。結果は results/per-law/{law_id}.json と
          results/faults.csv / results/summary.json に出す。

使い方:
  python3 scripts/check_corpus.py [--limit N] [--skip-index]
"""
from __future__ import annotations

import argparse
import csv
import json
import re
import sys
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "src"))

from jp_law_lean.extract import analyze_structure
from jp_law_lean.parse import ExternalLaw, ExternalSupplement, article_key, normalize_article_key, parse_law
from jp_law_lean.textsearch import AhoCorasick

ROOT = Path(__file__).resolve().parents[1]
CORPUS = ROOT / "data" / "corpus"
RESULTS = ROOT / "results"


def structure_of(law_data: dict) -> dict:
    structure = parse_law(law_data)

    def article_entries(articles) -> list:
        entries = []
        for art in articles:
            if art.deleted:
                continue
            paras = {str(p.num): {"items": p.item_count} for p in art.paragraphs}
            entries.append({
                "num": art.num,
                "branch": art.branch,
                "path": list(art.key),
                "key": article_key(art.key),
                "paras": paras,
            })
        return entries

    return {
        "title": structure.title,
        "law_id": structure.law_id,
        "law_num": structure.law_num,
        "articles": article_entries(structure.main_articles),
        "supplements": [
            {
                "index": block.index,
                "label": block.label,
                "law_num": block.law_num,
                "extract": block.extract,
                "articles": article_entries(block.articles),
            }
            for block in structure.supplements
        ],
        "deleted_articles": sum(1 for art in structure.main_articles if art.deleted),
        "deleted_range_placeholders": sum(
            1 for art in structure.main_articles if art.deleted and ":" in art.raw_num
        ),
    }


def build_index() -> dict:
    index = {}
    files = sorted(CORPUS.glob("*.json"))
    files = [f for f in files if f.name not in ("structure-index.json", "fallback-revisions.json")]
    for i, path in enumerate(files, 1):
        try:
            data = json.loads(path.read_text(encoding="utf-8"))
            entry = structure_of(data)
        except Exception as e:
            print(f"index skip {path.name}: {e}", flush=True)
            continue
        if entry["law_id"]:
            index[entry["law_id"]] = entry
        if i % 500 == 0:
            print(f"index progress: {i}/{len(files)}", flush=True)
    (CORPUS / "structure-index.json").write_text(
        json.dumps(index, ensure_ascii=False), encoding="utf-8"
    )
    return index


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--limit", type=int, default=0)
    ap.add_argument("--skip-index", action="store_true")
    ap.add_argument("--refresh", action="store_true", help="per-law キャッシュを無視して再生成する")
    ap.add_argument("--law-id", action="append", default=[], help="指定 law_id だけをチェックする")
    ap.add_argument("--law-id-file", default=None, help="チェック対象 law_id を1行1件で列挙したファイル")
    ap.add_argument("--no-write", action="store_true", help="summary/faults CSV を書かない")
    ap.add_argument("--extraction-mode", choices=("legacy", "structural"), default="structural")
    args = ap.parse_args()

    if args.skip_index:
        index = json.loads((CORPUS / "structure-index.json").read_text(encoding="utf-8"))
    else:
        index = build_index()
    print(f"index: {len(index)} laws", flush=True)

    # 法令名 -> ExternalLaw (遅延構築) と、本文走査用の名前 alternation
    by_title = {}
    for law_id, entry in index.items():
        by_title.setdefault(entry["title"], entry)
    titles = sorted((t for t in by_title if t), key=len, reverse=True)
    title_searcher = AhoCorasick(titles)

    ext_cache: dict = {}

    def external_law_for(title: str) -> ExternalLaw:
        if title not in ext_cache:
            entry = by_title[title]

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
                    index=int(block.get("index", index)),
                    articles=articles_from(block.get("articles", [])),
                    label=str(block.get("label", "")),
                    law_num=str(block.get("law_num", "")),
                    extract=bool(block.get("extract", False)),
                )
                for index, block in enumerate(entry.get("supplements", []), 1)
            ]
            ext_cache[title] = ExternalLaw(
                name=entry["title"], law_id=entry["law_id"],
                law_num=str(entry.get("law_num", "")),
                articles=articles_from(entry["articles"]),
                supplements=supplements,
            )
        return ext_cache[title]

    per_law_dir = RESULTS / "per-law"
    per_law_dir.mkdir(parents=True, exist_ok=True)
    faults = []
    summary = {"laws": 0, "articles": 0, "internal": 0, "relative": 0,
               "external": 0, "external_checked": 0, "external_bad": 0,
               "dangling_internal": 0, "dangling_relative": 0,
               "supplement_refs": 0, "unchecked_structural": 0, "versioned_outdated": 0}

    law_files = sorted(
        f for f in CORPUS.glob("*.json")
        if f.name not in ("structure-index.json", "fallback-revisions.json")
    )
    wanted = set(args.law_id)
    if args.law_id_file:
        wanted.update(Path(args.law_id_file).read_text(encoding="utf-8").split())
    if wanted:
        law_files = [f for f in law_files if f.stem in wanted]
    if args.limit:
        law_files = law_files[: args.limit]

    started = time.time()
    for i, path in enumerate(law_files, 1):
        out_path = per_law_dir / f"{path.stem}.json"
        if out_path.exists() and not args.refresh:
            report = json.loads(out_path.read_text(encoding="utf-8"))
        else:
            try:
                data = json.loads(path.read_text(encoding="utf-8"))
                structure = parse_law(data)
            except Exception as e:
                print(f"check skip {path.name}: {e}", flush=True)
                continue
            full_text = "".join(
                p.text for a in structure.main_articles for p in a.paragraphs
            )
            mentioned = title_searcher.find_any(full_text)
            mentioned.discard(structure.title)
            external_laws = {t: external_law_for(t) for t in mentioned}
            report_full = analyze_structure(structure, external_laws, extraction_mode=args.extraction_mode)
            supplement_refs = [
                ref
                for ref in (
                    report_full["refs"] + report_full["externals"] + report_full["relative_refs"]
                )
                if str(ref.get("dst_namespace") or "main") == "suppl"
            ]
            report = {
                "law_id": structure.law_id,
                "title": structure.title,
                "articles": len(structure.main_articles),
                "counts": report_full["counts"],
                "dangling": report_full["dangling"],
                "relative_dangling": report_full["relative_dangling"],
                "external_bad": [
                    e for e in report_full["externals"] if e.get("exists") is False
                ],
                "external_unchecked": sum(
                    1 for e in report_full["externals"] if e.get("exists") is None
                ),
                "supplement_refs": supplement_refs,
                "unchecked_structural_refs": report_full["unchecked_structural_refs"],
                "versioned_refs": report_full["versioned_refs"],
            }
            out_path.write_text(json.dumps(report, ensure_ascii=False), encoding="utf-8")

        summary["laws"] += 1
        summary["articles"] += report["articles"]
        c = report["counts"]
        summary["internal"] += c["internal_refs"]
        summary["relative"] += c["relative_refs"]
        summary["external"] += c["external_refs"]
        summary["external_checked"] += c["external_refs"] - report["external_unchecked"]
        summary["external_bad"] += len(report["external_bad"])
        summary["dangling_internal"] += report["dangling"]["count"]
        summary["dangling_relative"] += report["relative_dangling"]["count"]
        summary["supplement_refs"] += report["counts"].get("supplement_refs", 0)
        summary["unchecked_structural"] += report["counts"].get("unchecked_structural_refs", 0)
        summary["versioned_outdated"] += report["counts"].get("versioned_outdated_refs", 0)
        for d in (report["dangling"]["article"] + report["dangling"]["paragraph"]
                  + report["dangling"]["item"]):
            faults.append({"law": report["title"], "law_id": report["law_id"],
                           "kind": "internal-dangling", "ref": json.dumps(d, ensure_ascii=False)})
        for d in (report["relative_dangling"]["article"]
                  + report["relative_dangling"]["paragraph"]
                  + report["relative_dangling"]["item"]):
            faults.append({"law": report["title"], "law_id": report["law_id"],
                           "kind": "relative-dangling", "ref": json.dumps(d, ensure_ascii=False)})
        for e in report["external_bad"]:
            faults.append({"law": report["title"], "law_id": report["law_id"],
                           "kind": "external-bad", "ref": json.dumps(e, ensure_ascii=False)})
        if i % 100 == 0:
            elapsed = time.time() - started
            print(f"check progress: {i}/{len(law_files)} elapsed={elapsed:.0f}s", flush=True)

    if not args.no_write:
        (RESULTS / "summary.json").write_text(
            json.dumps(summary, ensure_ascii=False, indent=1), encoding="utf-8"
        )
        with (RESULTS / "faults.csv").open("w", encoding="utf-8", newline="") as f:
            writer = csv.DictWriter(f, fieldnames=["law", "law_id", "kind", "ref"])
            writer.writeheader()
            writer.writerows(faults)
    print(json.dumps(summary, ensure_ascii=False), flush=True)
    print(f"faults: {len(faults)}", flush=True)
    return 0


if __name__ == "__main__":
    sys.exit(main())
