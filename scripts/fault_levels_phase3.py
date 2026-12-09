"""Phase 3 baseline と現行 faults.csv の kind×failure level を集計する。"""
from __future__ import annotations

import csv
import json
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT = ROOT / "consult" / "fault-levels-phase3.json"
KINDS = ("internal-dangling", "relative-dangling", "external-bad")
LEVELS = ("article", "paragraph", "item")


def level_of(ref: dict) -> str:
    if not ref.get("article_exists"):
        return "article"
    if not ref.get("paragraph_exists"):
        return "paragraph"
    return "item"


def main() -> int:
    baseline = json.loads((ROOT / "consult" / "baseline-phase3-law-metrics.json").read_text(encoding="utf-8"))
    before = {kind: Counter(baseline["fault_levels_by_kind"].get(kind, {})) for kind in KINDS}
    after = {kind: Counter() for kind in KINDS}
    with (ROOT / "results" / "faults.csv").open(encoding="utf-8") as file:
        for row in csv.DictReader(file):
            after[row["kind"]][level_of(json.loads(row["ref"]))] += 1
    rows = []
    for kind in KINDS:
        for level in LEVELS:
            rows.append({
                "kind": kind,
                "level": level,
                "before": before[kind][level],
                "after": after[kind][level],
                "delta": after[kind][level] - before[kind][level],
            })
    payload = {"rows": rows}
    OUT.write_text(json.dumps(payload, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    print(json.dumps(rows, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
