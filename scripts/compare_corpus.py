"""Phase 0 baseline と現行 results/faults.csv を集計比較する。"""
from __future__ import annotations

import argparse
import csv
import json
from collections import Counter
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]
LEVELS = ("article", "paragraph", "item", "other")
KINDS = ("internal-dangling", "relative-dangling", "external-bad")


def level_of(ref: dict) -> str:
    if not ref.get("article_exists"):
        return "article"
    if not ref.get("paragraph_exists"):
        return "paragraph"
    if not ref.get("item_exists"):
        return "item"
    return "other"


def read_faults(paths) -> dict:
    by_kind = Counter()
    levels = Counter()
    laws = Counter()
    law_kind = Counter()
    ext_names = Counter()
    ext_ending_rei = 0
    unresolvable = 0
    signatures = Counter()
    rows = 0
    for path in paths:
        with open(path, encoding="utf-8") as file:
            for row in csv.DictReader(file):
                rows += 1
                kind = row["kind"]
                ref = json.loads(row["ref"])
                ctx = str(ref.get("ctx") or "")
                ext = str(ref.get("ext") or "")
                by_kind[kind] += 1
                levels[(kind, level_of(ref))] += 1
                laws[row["law"]] += 1
                law_kind[(row["law"], kind)] += 1
                if ext:
                    ext_names[ext] += 1
                if ext.endswith("令"):
                    ext_ending_rei += 1
                if ref.get("unresolvable"):
                    unresolvable += 1
                if "附則第" in ctx:
                    signatures["附則第"] += 1
                if "同令第" in ctx:
                    signatures["同令第"] += 1
                if re.search(r"第[〇零一二三四五六七八九十百千0-9]+条の[〇零一二三四五六七八九十百千0-9]+の[〇零一二三四五六七八九十百千0-9]+", ctx):
                    signatures["孫枝番"] += 1
                if re.search(r"から第[〇零一二三四五六七八九十百千0-9]+条", ctx):
                    signatures["range"] += 1
                if re.search(r"[項号]第[〇零一二三四五六七八九十百千0-9]+条", ctx):
                    signatures["項号直後の無接続詞条参照"] += 1
                if re.search(r"旧法|改正前|従前の例", ctx):
                    signatures["旧法・改正前・従前"] += 1
    return {
        "total": rows,
        "by_kind": dict(by_kind),
        "by_kind_and_failure_level": {
            kind: {level: levels[(kind, level)] for level in LEVELS}
            for kind in KINDS
        },
        "laws": laws,
        "law_kind": law_kind,
        "ext_names": ext_names,
        "ext_ending_rei": ext_ending_rei,
        "unresolvable": unresolvable,
        "signatures": dict(signatures),
    }


def public_view(data: dict) -> dict:
    return {
        "total": data["total"],
        "by_kind": data["by_kind"],
        "by_kind_and_failure_level": data["by_kind_and_failure_level"],
        "ext_ending_rei": data["ext_ending_rei"],
        "unresolvable": data["unresolvable"],
        "signatures": data["signatures"],
        "top_laws": [{"law": law, "faults": count} for law, count in data["laws"].most_common(30)],
    }


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--out", default="consult/corpus-diff-phase0-1.json")
    args = parser.parse_args()

    baseline_paths = sorted((ROOT / "results" / "faults").glob("faults-*.csv"))
    before = read_faults(baseline_paths)
    after = read_faults([ROOT / "results" / "faults.csv"])
    baseline_file = json.loads((ROOT / "tests" / "golden" / "baseline-phase0.json").read_text(encoding="utf-8"))
    before_summary = baseline_file["summary"]
    after_summary = json.loads((ROOT / "results" / "summary.json").read_text(encoding="utf-8"))

    all_laws = set(before["laws"]) | set(after["laws"])
    law_deltas = []
    for law in all_laws:
        law_deltas.append({
            "law": law,
            "before": before["laws"][law],
            "after": after["laws"][law],
            "delta": after["laws"][law] - before["laws"][law],
        })
    reductions = sorted(law_deltas, key=lambda row: row["delta"])[:30]
    increases = sorted(law_deltas, key=lambda row: row["delta"], reverse=True)[:30]

    result = {
        "summary": {
            "before": before_summary,
            "after": after_summary,
            "delta": {
                key: after_summary.get(key, 0) - before_summary.get(key, 0)
                for key in sorted(set(before_summary) | set(after_summary))
            },
        },
        "faults": {
            "before": public_view(before),
            "after": public_view(after),
            "delta": {
                "total": after["total"] - before["total"],
                "by_kind": {
                    kind: after["by_kind"].get(kind, 0) - before["by_kind"].get(kind, 0)
                    for kind in KINDS
                },
                "by_kind_and_failure_level": {
                    kind: {
                        level: after["by_kind_and_failure_level"][kind][level]
                        - before["by_kind_and_failure_level"][kind][level]
                        for level in LEVELS
                    }
                    for kind in KINDS
                },
                "ext_ending_rei": after["ext_ending_rei"] - before["ext_ending_rei"],
                "unresolvable": after["unresolvable"] - before["unresolvable"],
                "signatures": {
                    key: after["signatures"].get(key, 0) - before["signatures"].get(key, 0)
                    for key in sorted(set(before["signatures"]) | set(after["signatures"]))
                },
            },
            "largest_reductions": reductions,
            "largest_increases": increases,
        },
    }
    out = Path(args.out)
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(result, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(result["summary"], ensure_ascii=False))
    print(json.dumps(result["faults"]["delta"], ensure_ascii=False))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
