"""Phase 2 baseline と現行 per-law/summary を集計比較する。"""
from __future__ import annotations

import json
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT_JSON = ROOT / "consult" / "corpus-diff-phase2.json"
OUT_MD = ROOT / "consult" / "corpus-diff-phase2.md"


def main() -> int:
    baseline = json.loads((ROOT / "consult" / "baseline-phase2-law-metrics.json").read_text(encoding="utf-8"))["per_law"]
    after: dict[str, dict] = {}
    for path in sorted((ROOT / "results" / "per-law").glob("*.json")):
        report = json.loads(path.read_text(encoding="utf-8"))
        after[report["law_id"]] = report
    rows = []
    kind_totals_before = Counter()
    kind_totals_after = Counter()
    ref_totals_before = Counter()
    ref_totals_after = Counter()
    for law_id in sorted(set(baseline) | set(after)):
        b = baseline.get(law_id)
        a = after.get(law_id)
        if not b or not a:
            continue
        bb = {
            "internal-dangling": b["dangling_count"],
            "relative-dangling": b["relative_dangling_count"],
            "external-bad": b["external_bad_count"],
        }
        aa = {
            "internal-dangling": a["dangling"]["count"],
            "relative-dangling": a["relative_dangling"]["count"],
            "external-bad": len(a["external_bad"]),
        }
        bt, at = sum(bb.values()), sum(aa.values())
        for kind in bb:
            kind_totals_before[kind] += bb[kind]
            kind_totals_after[kind] += aa[kind]
        for key in ("internal_refs", "relative_refs", "external_refs"):
            ref_totals_before[key] += b["counts"][key]
            ref_totals_after[key] += a["counts"][key]
        if at != bt:
            rows.append({
                "law_id": law_id,
                "law": a["title"],
                "before": bt,
                "after": at,
                "delta": at - bt,
                "before_by_kind": bb,
                "after_by_kind": aa,
            })
    reductions = sorted((r for r in rows if r["delta"] < 0), key=lambda r: (r["delta"], r["law"]))
    increases = sorted((r for r in rows if r["delta"] > 0), key=lambda r: (-r["delta"], r["law"]))
    payload = {
        "laws_compared": len(set(baseline) & set(after)),
        "changed_laws": len(rows),
        "reduced_laws": len(reductions),
        "increased_laws": len(increases),
        "kind_totals": {
            kind: {
                "before": kind_totals_before[kind],
                "after": kind_totals_after[kind],
                "delta": kind_totals_after[kind] - kind_totals_before[kind],
            }
            for kind in ("internal-dangling", "relative-dangling", "external-bad")
        },
        "reference_totals": {
            key: {
                "before": ref_totals_before[key],
                "after": ref_totals_after[key],
                "delta": ref_totals_after[key] - ref_totals_before[key],
            }
            for key in ("internal_refs", "relative_refs", "external_refs")
        },
        "fault_totals": {
            "before": sum(kind_totals_before.values()),
            "after": sum(kind_totals_after.values()),
            "delta": sum(kind_totals_after.values()) - sum(kind_totals_before.values()),
        },
        "top_reductions": reductions[:40],
        "top_increases": increases[:40],
    }
    OUT_JSON.write_text(json.dumps(payload, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    with OUT_MD.open("w", encoding="utf-8") as file:
        file.write("# Phase 2 corpus diff\n\n")
        ft = payload["fault_totals"]
        file.write(f"faults: {ft['before']} -> {ft['after']} ({ft['delta']:+}); changed laws {payload['changed_laws']} (reduced {payload['reduced_laws']}, increased {payload['increased_laws']})\n\n")
        file.write("## kind totals\n\n| kind | before | after | delta |\n|---|---:|---:|---:|\n")
        for kind, values in payload["kind_totals"].items():
            file.write(f"| {kind} | {values['before']} | {values['after']} | {values['delta']:+} |\n")
        file.write("\n## reference totals\n\n| kind | before | after | delta |\n|---|---:|---:|---:|\n")
        for key, values in payload["reference_totals"].items():
            file.write(f"| {key} | {values['before']} | {values['after']} | {values['delta']:+} |\n")
        for title, key in (("top reductions", "top_reductions"), ("top increases", "top_increases")):
            file.write(f"\n## {title}\n\n| law | before | after | delta | before by kind | after by kind |\n|---|---:|---:|---:|---|---|\n")
            for row in payload[key][:25]:
                law = row["law"].replace("|", "\\|")
                file.write(f"| {law} | {row['before']} | {row['after']} | {row['delta']:+} | `{row['before_by_kind']}` | `{row['after_by_kind']}` |\n")
    print(json.dumps({"faults": payload["fault_totals"], "changed_laws": payload["changed_laws"]}, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
