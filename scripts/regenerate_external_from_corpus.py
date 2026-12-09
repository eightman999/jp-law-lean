"""data/*/external-*.json をローカル corpus の現行 XML から再生成する。

e-Gov API は使わない。削除 placeholder 条は存在表に載せず、枝番は raw Num
(`2_25_2` 形式) を保持する。aliases など既存 metadata は温存する。
"""
from __future__ import annotations

import json
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))

from jp_law_lean.parse import parse_law


def external_files() -> list[Path]:
    files = list((ROOT / "data").glob("external-*.json"))
    files.extend((ROOT / "data").glob("*/external-*.json"))
    return sorted(files)


def regenerate(path: Path) -> tuple[bool, int, int, int]:
    payload = json.loads(path.read_text(encoding="utf-8"))
    law_id = str(payload.get("law_id", ""))
    corpus_path = ROOT / "data" / "corpus" / f"{law_id}.json"
    if not corpus_path.exists():
        raise FileNotFoundError(f"corpus JSON not found for {path}: {law_id}")
    structure = parse_law(json.loads(corpus_path.read_text(encoding="utf-8")))
    articles = [
        {"num": article.raw_num, "paras": [paragraph.item_count for paragraph in article.paragraphs]}
        for article in structure.main_articles
        if not article.deleted
    ]
    before = len(payload.get("articles", []) or [])
    deleted = sum(1 for article in structure.main_articles if article.deleted)
    changed = payload.get("articles") != articles
    if changed:
        payload["articles"] = articles
        path.write_text(json.dumps(payload, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    return changed, before, len(articles), deleted


def main() -> int:
    changed = 0
    for path in external_files():
        did_change, before, after, deleted = regenerate(path)
        changed += did_change
        print(f"{path}: articles {before}->{after}, deleted={deleted}, changed={did_change}")
    print(f"changed files: {changed}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
