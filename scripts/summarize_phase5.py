"""Aggregate Phase 5 relative/structural classification counters."""
import json
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def main():
    agg = Counter()
    unchecked = Counter()
    ambiguity = Counter()
    rel_types = Counter()
    rel_fault_types = Counter()
    ext_rel_types = Counter()
    unit_types = Counter()
    by_law = {}
    for path in sorted((ROOT / "results" / "per-law").glob("*.json")):
        report = json.loads(path.read_text(encoding="utf-8"))
        counts = report.get("counts", {})
        for key, value in counts.items():
            if isinstance(value, int):
                agg[key] += value
        for ref in report.get("unchecked_structural_refs", []):
            reason = str(ref.get("unchecked_reason") or "")
            unchecked[reason] += 1
            if reason == "ambiguous-structural":
                ambiguity[str(ref.get("ambiguity_reason") or "ambiguous-structural")] += 1
                rel_types[str(ref.get("type") or "explicit")] += 1
                unit_types[str(ref.get("unit_type") or "")] += 1
        for level in ("article", "paragraph", "item"):
            for ref in report.get("relative_dangling", {}).get(level, []):
                rel_fault_types[str(ref.get("type") or "")] += 1
        for ref in report.get("external_bad", []):
            if ref.get("kind") == "relative":
                ext_rel_types[str(ref.get("type") or "")] += 1
        faults = report["dangling"]["count"] + report["relative_dangling"]["count"] + len(report["external_bad"])
        by_law[report["law_id"]] = {"title": report["title"], "counts": counts, "faults": faults}
    out = {
        "totals": dict(agg),
        "unchecked_reasons": dict(unchecked),
        "ambiguous_structural": {
            "by_ambiguity_reason": dict(ambiguity),
            "by_relative_type": dict(rel_types),
            "by_unit_type": dict(unit_types),
        },
        "relative_fault_types": dict(rel_fault_types),
        "external_relative_bad_types": dict(ext_rel_types),
        "by_law": by_law,
    }
    (ROOT / "consult" / "phase5-aggregate.json").write_text(
        json.dumps(out, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )
    print(json.dumps({k: out[k] for k in ("totals", "unchecked_reasons", "ambiguous_structural", "relative_fault_types", "external_relative_bad_types")}, ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
