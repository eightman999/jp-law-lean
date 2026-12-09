"""Compare Phase 3 fault rows with Phase 4 per-law reports.

The comparison uses stable structural reference identity (source article/path,
destination key, unit type, and external target), with multiset semantics for
repeated references. It does not use context text because context boundaries are
known to shift across extraction versions.
"""

import argparse
import csv
import json
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RESULTS = ROOT / "results"

KEY_FIELDS = ("structural_path", "src_key", "dst_key", "unit_type", "ext")


def ref_key(ref: dict) -> tuple:
    return tuple(str(ref.get(field) or "") for field in KEY_FIELDS)


def loose_ref_key(ref: dict) -> tuple:
    key = list(ref_key(ref))
    key[-1] = ""
    return tuple(key)


def load_json_ref(row: dict) -> dict:
    ref = json.loads(row["ref"])
    ref["__kind"] = row["kind"]
    ref["__law_id"] = row["law_id"]
    ref["__law"] = row["law"]
    return ref


def fault_refs(report: dict) -> list[dict]:
    out = []
    dangling = report.get("dangling", {})
    for level in ("article", "paragraph", "item"):
        out.extend(dangling.get(level, []))
    out.extend(report.get("external_bad", []))
    return out


def checked_valid_supplement_refs(report: dict) -> list[dict]:
    return [r for r in report.get("supplement_refs", []) if r.get("exists") is True]


def counters_for(report: dict) -> dict[str, Counter]:
    exact = {
        "still-fault": Counter(ref_key(r) for r in fault_refs(report)),
        "newly-verifiable": Counter(ref_key(r) for r in checked_valid_supplement_refs(report)),
        "unchecked-structural": Counter(ref_key(r) for r in report.get("unchecked_structural_refs", [])),
        "versioned-outdated": Counter(ref_key(r) for r in report.get("versioned_refs", [])),
    }
    loose = {
        "still-fault": Counter(loose_ref_key(r) for r in fault_refs(report)),
        "newly-verifiable": Counter(loose_ref_key(r) for r in checked_valid_supplement_refs(report)),
        "unchecked-structural": Counter(loose_ref_key(r) for r in report.get("unchecked_structural_refs", [])),
        "versioned-outdated": Counter(loose_ref_key(r) for r in report.get("versioned_refs", [])),
    }
    return {"exact": exact, "loose": loose}


def consume(counter: Counter, key: tuple) -> bool:
    if counter[key] <= 0:
        return False
    counter[key] -= 1
    return True


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--before-faults", default="/tmp/faults-phase3.csv")
    parser.add_argument("--json-out", default="consult/corpus-diff-phase4.json")
    parser.add_argument("--markdown-out", default="consult/corpus-diff-phase4.md")
    args = parser.parse_args()

    before_by_law: dict[str, list[dict]] = defaultdict(list)
    with open(args.before_faults, encoding="utf-8") as f:
        for row in csv.DictReader(f):
            before_by_law[row["law_id"]].append(load_json_ref(row))

    transitions = Counter()
    transitions_by_kind = defaultdict(Counter)
    transitions_by_level = defaultdict(Counter)
    law_rows = {}
    unmatched_samples = []

    for law_id, rows in sorted(before_by_law.items()):
        report_path = RESULTS / "per-law" / f"{law_id}.json"
        if not report_path.exists():
            for row in rows:
                transitions["missing-after-report"] += 1
                transitions_by_kind[row["__kind"]]["missing-after-report"] += 1
            continue
        report = json.loads(report_path.read_text(encoding="utf-8"))
        counters = counters_for(report)
        law_counter = Counter()
        for row in rows:
            key = ref_key(row)
            outcome = "not-reextracted"
            loose_key = loose_ref_key(row)
            for candidate in ("still-fault", "newly-verifiable", "unchecked-structural", "versioned-outdated"):
                if consume(counters["exact"][candidate], key):
                    outcome = candidate
                    break
                if consume(counters["loose"][candidate], loose_key):
                    outcome = candidate
                    break
            transitions[outcome] += 1
            transitions_by_kind[row["__kind"]][outcome] += 1
            level = "article" if not row.get("para") else "item" if row.get("item") else "paragraph"
            transitions_by_level[level][outcome] += 1
            law_counter[outcome] += 1
            if outcome == "not-reextracted" and len(unmatched_samples) < 30:
                unmatched_samples.append({
                    "law_id": law_id,
                    "law": row["__law"],
                    "kind": row["__kind"],
                    "ctx": row.get("ctx"),
                    "key": key,
                })

        counts = report.get("counts", {})
        before_total = len(rows)
        after_total = sum(1 for _ in fault_refs(report))
        labels = []
        if law_counter["newly-verifiable"]:
            labels.append("supplement-now-verifiable")
        if law_counter["unchecked-structural"]:
            labels.append("supplement-unchecked-structural")
        if law_counter["versioned-outdated"]:
            labels.append("versioned-outdated-separated")
        if law_counter["not-reextracted"]:
            labels.append("reference-not-reextracted")
        if after_total < before_total:
            labels.append("faults-reduced")
        elif after_total > before_total:
            labels.append("faults-increased")
        else:
            labels.append("fault-total-unchanged")
        law_rows[law_id] = {
            "title": report.get("title"),
            "before_faults": before_total,
            "after_faults": after_total,
            "delta": after_total - before_total,
            "transitions": dict(law_counter),
            "counts_after": {
                "internal_refs": counts.get("internal_refs", 0),
                "external_refs": counts.get("external_refs", 0),
                "relative_refs": counts.get("relative_refs", 0),
                "supplement_refs": counts.get("supplement_refs", 0),
                "unchecked_structural_refs": counts.get("unchecked_structural_refs", 0),
                "versioned_outdated_refs": counts.get("versioned_outdated_refs", 0),
            },
            "labels": labels,
        }

    payload = {
        "before_faults": sum(len(v) for v in before_by_law.values()),
        "transitions": dict(transitions),
        "transitions_by_before_kind": {k: dict(v) for k, v in sorted(transitions_by_kind.items())},
        "transitions_by_level": {k: dict(v) for k, v in sorted(transitions_by_level.items())},
        "laws": law_rows,
        "unmatched_samples": unmatched_samples,
    }
    out = Path(args.json_out)
    out.write_text(json.dumps(payload, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

    top_reduced = sorted(law_rows.values(), key=lambda x: x["delta"])[:20]
    top_increased = sorted(law_rows.values(), key=lambda x: x["delta"], reverse=True)[:20]
    lines = [
        "# Phase 4 corpus diff",
        "",
        f"before faults: {payload['before_faults']}",
        "",
        "## transitions",
        "",
    ]
    for key, value in transitions.most_common():
        lines.append(f"- {key}: {value}")
    lines += ["", "## largest reductions", "", "| law | before | after | delta | labels |", "|---|---:|---:|---:|---|"]
    for row in top_reduced:
        lines.append(f"| {row['title']} | {row['before_faults']} | {row['after_faults']} | {row['delta']} | {', '.join(row['labels'])} |")
    lines += ["", "## largest increases", "", "| law | before | after | delta | labels |", "|---|---:|---:|---:|---|"]
    for row in top_increased:
        lines.append(f"| {row['title']} | {row['before_faults']} | {row['after_faults']} | {row['delta']} | {', '.join(row['labels'])} |")
    Path(args.markdown_out).write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(json.dumps({"transitions": dict(transitions), "out": str(out)}, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
