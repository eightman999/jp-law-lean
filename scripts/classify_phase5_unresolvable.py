"""Classify what happened to Phase 4 unresolvable relative references."""
import csv
import json
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
POS_FIELDS = ("structural_path", "src_key", "para_src", "unit_type", "type", "para_spec", "item_spec", "item_num", "ctx")


def pos_key(ref):
    return tuple(str(ref.get(field) or "") for field in POS_FIELDS)


def tableish(ref):
    return ref.get("unit_type") in {"TableColumn", "Column"} or "/表" in str(ref.get("structural_path") or "")


def consume(counter, key):
    if counter[key] <= 0:
        return False
    counter[key] -= 1
    return True


def main():
    rows = []
    with open("/home/hatch/workspace/faults-phase4.csv", encoding="utf-8") as f:
        for row in csv.DictReader(f):
            ref = json.loads(row["ref"])
            if ref.get("unresolvable") and (row["kind"] == "relative-dangling" or ref.get("kind") == "relative"):
                row["refobj"] = ref
                rows.append(row)

    counts = Counter()
    samples = defaultdict(list)
    for row in rows:
        report = json.loads((ROOT / "results" / "per-law" / f"{row['law_id']}.json").read_text(encoding="utf-8"))
        key = pos_key(row["refobj"])
        unchecked = Counter(pos_key(r) for r in report.get("unchecked_structural_refs", []))
        versioned = Counter(pos_key(r) for r in report.get("versioned_refs", []))
        fault = Counter()
        fault_refs = {}
        groups = [report.get("dangling", {}), report.get("relative_dangling", {})]
        for group in groups:
            for level in ("article", "paragraph", "item"):
                for ref in group.get(level, []):
                    fault[pos_key(ref)] += 1
                    fault_refs.setdefault(pos_key(ref), ref)
        for ref in report.get("external_bad", []):
            fault[pos_key(ref)] += 1
            fault_refs.setdefault(pos_key(ref), ref)

        if consume(fault, key):
            after = fault_refs.get(key, {})
            if tableish(after):
                outcome = "table-caused"
            elif after.get("unresolvable") and ("「" in str(after.get("ctx") or "") or "」" in str(after.get("ctx") or "")):
                outcome = "quote-frame-structural"
            elif after.get("unresolvable"):
                outcome = "remaining-plain-unresolvable"
            else:
                outcome = "resolved-target-missing"
        elif consume(unchecked, key):
            matches = [r for r in report.get("unchecked_structural_refs", []) if pos_key(r) == key]
            reason = matches[0].get("unchecked_reason") if matches else ""
            outcome = "ambiguous-structural" if reason == "ambiguous-structural" else "unchecked-structural-other"
        elif consume(versioned, key):
            outcome = "versioned-outdated"
        else:
            outcome = "resolved-not-fault"
        counts[outcome] += 1
        if len(samples[outcome]) < 10:
            samples[outcome].append({
                "law": row["law"], "kind": row["kind"], "type": row["refobj"].get("type"),
                "structural_path": row["refobj"].get("structural_path"), "ctx": row["refobj"].get("ctx"),
            })
    out = {"before_unresolvable_relative": len(rows), "outcomes": dict(counts), "samples": dict(samples)}
    (ROOT / "consult" / "phase5-unresolvable-outcomes.json").write_text(json.dumps(out, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(out["outcomes"], ensure_ascii=False, indent=2))


if __name__ == "__main__":
    main()
