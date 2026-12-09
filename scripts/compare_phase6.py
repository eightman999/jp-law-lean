"""Compare Phase 5 baseline fault rows with Phase 6 per-law reports."""
from __future__ import annotations

import argparse
import csv
import gzip
import json
import re
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
RESULTS = ROOT / "results"

POS_FIELDS = (
    "structural_path", "src_key", "para_src", "unit_type", "type",
    "para_spec", "item_spec", "item_num", "ctx",
)

OLD_RE = re.compile(r"乃至|又ハ|若ハ|並ニ|及ヒ|及ビ|第[〇零一二三四五六七八九十百千0-9]+条ノ[〇零一二三四五六七八九十百千0-9]+")
SUFFIX_RE = re.compile(r"[一-龥ァ-ヶーぁ-ん]{2,40}(?:基準|規程|細則|要領|指針|規約|内規|訓令|命令|条例)第")


def pos_key(ref: dict) -> tuple:
    return tuple(str(ref.get(field) or "") for field in POS_FIELDS)


def fault_refs(report: dict) -> list[dict]:
    out = []
    for level in ("article", "paragraph", "item"):
        out.extend(report.get("dangling", {}).get(level, []))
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
    ctx = str(ref.get("ctx") or "")
    if OLD_RE.search(ctx):
        return "old-orthography-now-nonfault"
    if SUFFIX_RE.search(ctx):
        return "suffix-longtail-now-nonfault"
    if ref.get("law_name_prefix"):
        return "law-prefix-scope-now-nonfault"
    if ref.get("kind") == "relative" or row["kind"] == "relative-dangling":
        if tableish(ref):
            return "table-relative-now-nonfault"
        if quoteish(ref):
            return "quoted-relative-now-nonfault"
        return "relative-now-nonfault"
    if tableish(ref):
        return "table-explicit-now-nonfault"
    if quoteish(ref):
        return "quoted-explicit-now-nonfault"
    return "explicit-now-nonfault"


def consume(counter: Counter, key: tuple) -> bool:
    if counter[key] <= 0:
        return False
    counter[key] -= 1
    return True


def open_faults(path: str):
    if path.endswith(".gz"):
        return gzip.open(path, "rt", encoding="utf-8", newline="")
    return open(path, encoding="utf-8", newline="")


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--before-faults", default="consult/baseline-phase6-faults.csv.gz")
    parser.add_argument("--baseline-metrics", default="consult/baseline-phase6-law-metrics.json")
    parser.add_argument("--json-out", default="consult/corpus-diff-phase6.json")
    parser.add_argument("--markdown-out", default="consult/corpus-diff-phase6.md")
    args = parser.parse_args()

    baseline = json.loads((ROOT / args.baseline_metrics).read_text(encoding="utf-8"))
    baseline_per_law = baseline["per_law"]

    before_by_law: dict[str, list[dict]] = defaultdict(list)
    with open_faults(str(ROOT / args.before_faults)) as f:
        for row in csv.DictReader(f):
            row["refobj"] = json.loads(row["ref"])
            before_by_law[row["law_id"]].append(row)

    transitions = Counter()
    by_kind = defaultdict(Counter)
    law_rows = {}
    samples = defaultdict(list)

    all_before_law_ids = set(before_by_law) | set(baseline_per_law)
    for law_id in sorted(all_before_law_ids):
        rows = before_by_law.get(law_id, [])
        path = RESULTS / "per-law" / f"{law_id}.json"
        if not path.exists():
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
        before_counts = baseline_per_law.get(law_id, {}).get("counts", {})
        after_counts = report.get("counts", {})
        labels = []
        for key, label in (
            ("old-orthography-now-nonfault", "old-orthography-scope-fixed"),
            ("suffix-longtail-now-nonfault", "suffix-longtail-externalized"),
            ("law-prefix-scope-now-nonfault", "law-name-scope-fixed"),
            ("table-explicit-now-nonfault", "table-explicit-nonfault"),
            ("table-relative-now-nonfault", "table-relative-nonfault"),
            ("quoted-explicit-now-nonfault", "quoted-explicit-nonfault"),
            ("quoted-relative-now-nonfault", "quoted-relative-nonfault"),
            ("ambiguous-structural", "relative-ambiguous-structural"),
            ("unchecked-structural", "structural-unchecked"),
            ("versioned-outdated", "versioned-outdated-separated"),
        ):
            if law_counter[key]:
                labels.append(label)
        if after_counts.get("internal_refs", 0) < before_counts.get("internal_refs", 0) and after_counts.get("external_refs", 0) > before_counts.get("external_refs", 0):
            labels.append("internal-externalized")
        if after_counts.get("internal_refs", 0) > before_counts.get("internal_refs", 0) or after_counts.get("external_refs", 0) > before_counts.get("external_refs", 0):
            labels.append("reference-recall-increased")
        if after_total < before_total:
            labels.append("faults-reduced")
        elif after_total > before_total:
            labels.append("faults-increased")
        else:
            labels.append("fault-total-unchanged")
        law_rows[law_id] = {
            "title": report.get("title"), "before_faults": before_total, "after_faults": after_total,
            "delta": after_total - before_total, "transitions": dict(law_counter), "labels": labels,
            "counts_before": before_counts, "counts_after": after_counts,
        }

    payload = {
        "before_faults": sum(len(v) for v in before_by_law.values()),
        "transitions": dict(transitions),
        "transitions_by_before_kind": {k: dict(v) for k, v in sorted(by_kind.items())},
        "laws": law_rows,
        "samples": {k: v for k, v in samples.items()},
    }
    (ROOT / args.json_out).write_text(json.dumps(payload, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")

    changed = [row for row in law_rows.values() if row["delta"] or row["counts_before"] != row["counts_after"]]
    top_reduced = sorted(changed, key=lambda x: x["delta"])[:30]
    top_increased = sorted(changed, key=lambda x: x["delta"], reverse=True)[:25]
    lines = ["# Phase 6 corpus diff", "", f"before faults: {payload['before_faults']}", "", "## transitions", ""]
    for key, value in transitions.most_common():
        lines.append(f"- {key}: {value}")
    lines += ["", "## largest reductions", "", "| law | before | after | delta | labels |", "|---|---:|---:|---:|---|"]
    for row in top_reduced:
        lines.append(f"| {row['title']} | {row['before_faults']} | {row['after_faults']} | {row['delta']} | {', '.join(row['labels'])} |")
    lines += ["", "## largest increases", "", "| law | before | after | delta | labels |", "|---|---:|---:|---:|---|"]
    for row in top_increased:
        lines.append(f"| {row['title']} | {row['before_faults']} | {row['after_faults']} | {row['delta']} | {', '.join(row['labels'])} |")
    (ROOT / args.markdown_out).write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(json.dumps({"transitions": dict(transitions), "changed_laws": len(changed)}, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
