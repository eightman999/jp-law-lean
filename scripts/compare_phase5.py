"""Compare Phase 4 fault rows with Phase 5 per-law reports."""

from __future__ import annotations

import argparse
import csv
import json
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RESULTS = ROOT / "results"

POS_FIELDS = (
    "structural_path", "src_key", "para_src", "unit_type", "type",
    "para_spec", "item_spec", "item_num", "ctx",
)


def pos_key(ref: dict) -> tuple:
    return tuple(str(ref.get(field) or "") for field in POS_FIELDS)


def fault_refs(report: dict) -> list[dict]:
    out = []
    dangling = report.get("dangling", {})
    for level in ("article", "paragraph", "item"):
        out.extend(dangling.get(level, []))
    out.extend(report.get("relative_dangling", {}).get(level, []) for level in ())
    for level in ("article", "paragraph", "item"):
        out.extend(report.get("relative_dangling", {}).get(level, []))
    out.extend(report.get("external_bad", []))
    return out


def tableish(ref: dict) -> bool:
    return ref.get("unit_type") in {"TableColumn", "Column"} or "/表" in str(ref.get("structural_path") or "")


def quoteish(ref: dict) -> bool:
    ctx = str(ref.get("ctx") or "")
    return "「" in ctx or "」" in ctx or "準用" in ctx or "読替" in ctx or "読み替" in ctx


def nonfault_label(row: dict) -> str:
    ref = row["refobj"]
    if ref.get("kind") == "relative" or row["kind"] == "relative-dangling":
        if ref.get("unresolvable"):
            return "unresolvable-now-nonfault"
        if tableish(ref):
            return "table-relative-now-nonfault"
        if quoteish(ref):
            return "quoted-relative-now-nonfault"
        return "relative-now-nonfault"
    return "explicit-now-nonfault"


def consume(counter: Counter, key: tuple) -> bool:
    if counter[key] <= 0:
        return False
    counter[key] -= 1
    return True


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--before-faults", default="/home/hatch/workspace/faults-phase4.csv")
    parser.add_argument("--json-out", default="consult/corpus-diff-phase5.json")
    parser.add_argument("--markdown-out", default="consult/corpus-diff-phase5.md")
    args = parser.parse_args()

    before_by_law: dict[str, list[dict]] = defaultdict(list)
    with open(args.before_faults, encoding="utf-8") as f:
        for row in csv.DictReader(f):
            row["refobj"] = json.loads(row["ref"])
            before_by_law[row["law_id"]].append(row)

    transitions = Counter()
    by_kind = defaultdict(Counter)
    law_rows = {}
    samples = defaultdict(list)

    for law_id, rows in sorted(before_by_law.items()):
        path = RESULTS / "per-law" / f"{law_id}.json"
        if not path.exists():
            for row in rows:
                transitions["missing-after-report"] += 1
            continue
        report = json.loads(path.read_text(encoding="utf-8"))
        counters = {
            "still-fault": Counter(pos_key(r) for r in fault_refs(report)),
            "ambiguous-structural": Counter(
                pos_key(r) for r in report.get("unchecked_structural_refs", [])
                if r.get("unchecked_reason") == "ambiguous-structural"
            ),
            "unchecked-structural": Counter(
                pos_key(r) for r in report.get("unchecked_structural_refs", [])
                if r.get("unchecked_reason") != "ambiguous-structural"
            ),
            "versioned-outdated": Counter(pos_key(r) for r in report.get("versioned_refs", [])),
        }
        law_counter = Counter()
        for row in rows:
            key = pos_key(row["refobj"])
            outcome = None
            for candidate in ("still-fault", "ambiguous-structural", "unchecked-structural", "versioned-outdated"):
                if consume(counters[candidate], key):
                    outcome = candidate
                    break
            if outcome is None:
                outcome = nonfault_label(row)
            transitions[outcome] += 1
            by_kind[row["kind"]][outcome] += 1
            law_counter[outcome] += 1
            if len(samples[outcome]) < 8:
                samples[outcome].append({
                    "law": row["law"], "kind": row["kind"], "type": row["refobj"].get("type"),
                    "structural_path": row["refobj"].get("structural_path"), "ctx": row["refobj"].get("ctx"),
                })

        before_total = len(rows)
        after_total = len(fault_refs(report))
        labels = []
        for key, label in (
            ("ambiguous-structural", "relative-ambiguous-structural"),
            ("unresolvable-now-nonfault", "unresolvable-reclassified"),
            ("table-relative-now-nonfault", "table-relative-nonfault"),
            ("quoted-relative-now-nonfault", "quoted-relative-nonfault"),
            ("relative-now-nonfault", "relative-nonfault"),
            ("unchecked-structural", "structural-unchecked"),
            ("versioned-outdated", "versioned-outdated-separated"),
        ):
            if law_counter[key]:
                labels.append(label)
        if after_total < before_total:
            labels.append("faults-reduced")
        elif after_total > before_total:
            labels.append("faults-increased")
        else:
            labels.append("fault-total-unchanged")
        counts = report.get("counts", {})
        law_rows[law_id] = {
            "title": report.get("title"), "before_faults": before_total, "after_faults": after_total,
            "delta": after_total - before_total, "transitions": dict(law_counter), "labels": labels,
            "counts_after": counts,
        }

    # Phase 4 で fault 0 だった法令に新たに可視化された fault も、
    # 法令ごとの差分対象として残す。transition 集計は before fault rows の
    # 追跡なので、こちらは law-level diff にだけ載せる。
    for path in sorted((RESULTS / "per-law").glob("*.json")):
        law_id = path.stem
        if law_id in law_rows:
            continue
        report = json.loads(path.read_text(encoding="utf-8"))
        after_total = len(fault_refs(report))
        if after_total == 0:
            continue
        law_rows[law_id] = {
            "title": report.get("title"), "before_faults": 0, "after_faults": after_total,
            "delta": after_total, "transitions": {},
            "labels": ["newly-visible-faults", "faults-increased"],
            "counts_after": report.get("counts", {}),
        }

    payload = {
        "before_faults": sum(len(v) for v in before_by_law.values()),
        "transitions": dict(transitions),
        "transitions_by_before_kind": {k: dict(v) for k, v in sorted(by_kind.items())},
        "laws": law_rows,
        "samples": {k: v for k, v in samples.items()},
    }
    Path(args.json_out).write_text(json.dumps(payload, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

    top_reduced = sorted(law_rows.values(), key=lambda x: x["delta"])[:25]
    top_increased = sorted(law_rows.values(), key=lambda x: x["delta"], reverse=True)[:20]
    lines = ["# Phase 5 corpus diff", "", f"before faults: {payload['before_faults']}", "", "## transitions", ""]
    for key, value in transitions.most_common():
        lines.append(f"- {key}: {value}")
    lines += ["", "## largest reductions", "", "| law | before | after | delta | labels |", "|---|---:|---:|---:|---|"]
    for row in top_reduced:
        lines.append(f"| {row['title']} | {row['before_faults']} | {row['after_faults']} | {row['delta']} | {', '.join(row['labels'])} |")
    lines += ["", "## largest increases", "", "| law | before | after | delta | labels |", "|---|---:|---:|---:|---|"]
    for row in top_increased:
        lines.append(f"| {row['title']} | {row['before_faults']} | {row['after_faults']} | {row['delta']} | {', '.join(row['labels'])} |")
    Path(args.markdown_out).write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(json.dumps({"transitions": dict(transitions)}, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
