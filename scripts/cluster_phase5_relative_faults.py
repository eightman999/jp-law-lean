"""Cluster Phase 5 starting relative-dangling and external relative-bad rows."""

from __future__ import annotations

import argparse
import csv
import json
import re
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def level(ref: dict) -> str:
    if not ref.get("article_exists"):
        return "article"
    if not ref.get("paragraph_exists"):
        return "paragraph"
    if not ref.get("item_exists"):
        return "item"
    return "unknown"


def tableish(ref: dict) -> bool:
    return ref.get("unit_type") in {"TableColumn", "Column"} or "/表" in str(ref.get("structural_path") or "")


def itemish(ref: dict) -> bool:
    return ref.get("unit_type") in {"Item", "Subitem1", "Subitem2", "Subitem3", "List"} or bool(ref.get("item_num"))


def quoteish(ref: dict) -> bool:
    ctx = str(ref.get("ctx") or "")
    return "「" in ctx or "」" in ctx or "準用" in ctx or "読替" in ctx or "読み替" in ctx


def category(row: dict, ref: dict) -> str:
    unres = bool(ref.get("unresolvable"))
    if unres and tableish(ref):
        return "unresolvable-table-or-column"
    if unres and quoteish(ref):
        return "unresolvable-quoted-reading"
    if unres and ref.get("type") in {"前項", "前条"} and int(ref.get("para_src", 0) or 0) <= 2:
        return "unresolvable-no-prior-in-source"
    if unres and ref.get("type") == "次条":
        return "unresolvable-next-boundary"
    if unres:
        return "unresolvable-other"
    if tableish(ref):
        return "resolved-table-or-column-target-missing"
    if itemish(ref):
        return "resolved-item-context-target-missing"
    if quoteish(ref):
        return "resolved-quoted-reading-target-missing"
    if row["kind"] == "external-bad":
        return "resolved-external-plain-target-missing"
    return "resolved-internal-plain-target-missing"


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--faults", default="results/faults.csv")
    parser.add_argument("--json-out", default="consult/phase5-recluster-before.json")
    parser.add_argument("--markdown-out", default="consult/phase5-recluster-before.md")
    args = parser.parse_args()

    selected = []
    with open(args.faults, encoding="utf-8") as f:
        for row in csv.DictReader(f):
            ref = json.loads(row["ref"])
            if row["kind"] == "relative-dangling" or (row["kind"] == "external-bad" and ref.get("kind") == "relative"):
                selected.append((row, ref))

    clusters = defaultdict(list)
    for row, ref in selected:
        clusters[category(row, ref)].append((row, ref))

    cluster_rows = []
    for cat, rows in sorted(clusters.items(), key=lambda kv: (-len(kv[1]), kv[0])):
        types = Counter(str(ref.get("type") or "") for _row, ref in rows)
        levels = Counter(level(ref) for _row, ref in rows)
        kinds = Counter(row["kind"] for row, _ref in rows)
        units = Counter(str(ref.get("unit_type") or "") for _row, ref in rows)
        laws = Counter(row["law"] for row, _ref in rows)
        exts = Counter(str(ref.get("ext") or "") for _row, ref in rows if ref.get("ext"))
        samples = []
        for row, ref in rows[:12]:
            samples.append({
                "law": row["law"],
                "law_id": row["law_id"],
                "kind": row["kind"],
                "type": ref.get("type"),
                "src_key": ref.get("src_key"),
                "para_src": ref.get("para_src"),
                "dst_key": ref.get("dst_key"),
                "para": ref.get("para"),
                "item": ref.get("item"),
                "ext": ref.get("ext"),
                "unit_type": ref.get("unit_type"),
                "structural_path": ref.get("structural_path"),
                "unresolvable": bool(ref.get("unresolvable")),
                "ctx": ref.get("ctx"),
            })
        cluster_rows.append({
            "category": cat,
            "count": len(rows),
            "by_kind": dict(kinds),
            "by_type": dict(types),
            "by_level": dict(levels),
            "by_unit_type": dict(units),
            "top_laws": laws.most_common(10),
            "top_external_targets": exts.most_common(10),
            "samples": samples,
        })

    matrix = Counter(
        (
            category(row, ref),
            str(ref.get("type") or ""),
            level(ref),
        )
        for row, ref in selected
    )
    payload = {
        "source": args.faults,
        "selected_total": len(selected),
        "selection": "relative-dangling plus external-bad rows whose ref kind is relative",
        "kind_counts": dict(Counter(row["kind"] for row, _ref in selected)),
        "type_counts": dict(Counter(str(ref.get("type") or "") for _row, ref in selected)),
        "clusters": cluster_rows,
        "category_type_level": [
            {"category": cat, "type": typ, "level": lev, "count": count}
            for (cat, typ, lev), count in sorted(matrix.items(), key=lambda kv: (-kv[1], kv[0]))
        ],
    }
    json_path = Path(args.json_out)
    json_path.parent.mkdir(parents=True, exist_ok=True)
    json_path.write_text(json.dumps(payload, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

    lines = [
        "# Phase 5 relative fault reclustering (before implementation)",
        "",
        f"selected: {len(selected)} rows",
        "",
        "| cluster | count | types | levels | top laws |",
        "|---|---:|---|---|---|",
    ]
    for row in cluster_rows:
        types = ", ".join(f"{k}:{v}" for k, v in row["by_type"].items())
        levels_s = ", ".join(f"{k}:{v}" for k, v in row["by_level"].items())
        laws_s = "; ".join(f"{name} ({count})" for name, count in row["top_laws"][:3])
        lines.append(f"| {row['category']} | {row['count']} | {types} | {levels_s} | {laws_s} |")
    lines += ["", "## category/type/failure-level detail", "", "| cluster | type | level | count |", "|---|---|---:|---:|"]
    for row in payload["category_type_level"]:
        lines.append(f"| {row['category']} | {row['type']} | {row['level']} | {row['count']} |")
    Path(args.markdown_out).write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(json.dumps({"selected_total": len(selected), "clusters": {r["category"]: r["count"] for r in cluster_rows}}, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
