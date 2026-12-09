"""Validate Phase 5 corpus gates from results/per-law and results/faults.csv."""

import csv
import json
import re
from collections import Counter
from pathlib import Path
import sys

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "src"))
from jp_law_lean.extract import REF_RE, _reference_article_key, _supplement_marker_before, _versioned_marker_before

ROOT = Path(__file__).resolve().parent.parent
RESULTS = ROOT / "results"

CASES = {
    "日本国憲法": "321CONSTITUTION",
    "民法": "129AC0000000089",
    "商法": "132AC0000000048",
    "刑法": "140AC0000000045",
    "民事訴訟法": "408AC0000000109",
    "刑事訴訟法": "323AC0000000131",
    "電子署名及び認証業務に関する法律": "412AC0000000102",
    "会社法施行令": "417CO0000000364",
    "会社法施行規則": "418M60000010012",
}

EXPECTED = {
    "日本国憲法": (0, 0, 0),
    "民法": (0, 0, 0),
    "商法": (0, 0, 0),
    "刑法": (0, 0, 0),
    "民事訴訟法": (0, 0, 0),
    "刑事訴訟法": (2, 0, 0),
    "電子署名及び認証業務に関する法律": (0, 0, 0),
    "会社法施行令": (0, 0, 0),
    "会社法施行規則": (0, 0, 0),
}

SUPPLEMENT_RE = re.compile(r"附則第")
DONO_SUPPLEMENT_RE = re.compile(r"同法附則")
VERSIONED_RE = re.compile(r"旧法|改正前|従前の例")

ARTICLE_TOKEN_RE = re.compile(r"第[〇零一二三四五六七八九十百千万0-9]+条(?:の[〇零一二三四五六七八九十百千万0-9]+)*")


def direct_markers_in_ctx(ctx: str, ref: dict | None = None) -> tuple[bool, bool]:
    """対象参照 token に直接付いた附則/版依存 markerを検出する。"""
    matches = list(REF_RE.finditer(ctx))
    if ref is not None and ref.get("dst_path"):
        target = tuple(ref.get("dst_path") or ())
        keyed = [m for m in matches if _reference_article_key(m.group(1), m.group(2)) == target]
        if keyed:
            matches = keyed[-1:]
    elif matches:
        matches = matches[-1:]
    suppl = False
    versioned = False
    for match in matches:
        if _supplement_marker_before(ctx, match.start()):
            suppl = True
        if _versioned_marker_before(ctx, match.start()):
            versioned = True
    return suppl, versioned


def main() -> int:
    reports = {}
    for title, law_id in CASES.items():
        reports[title] = json.loads((RESULTS / "per-law" / f"{law_id}.json").read_text(encoding="utf-8"))
    case_rows = {}
    pass_cases = True
    for title, report in reports.items():
        actual = (
            report["dangling"]["count"],
            report["relative_dangling"]["count"],
            len(report["external_bad"]),
        )
        expected = EXPECTED[title]
        case_rows[title] = {
            "law_id": report["law_id"],
            "internal_dangling": actual[0],
            "relative_dangling": actual[1],
            "external_bad": actual[2],
            "expected": expected,
            "pass": actual == expected,
            "counts": report.get("counts", {}),
        }
        pass_cases = pass_cases and actual == expected

    fault_stats = Counter()
    supplement_main_violations = []
    dono_violations = []
    versioned_faults = []
    versioned_fault_count = 0
    with (RESULTS / "faults.csv").open(encoding="utf-8") as f:
        for row in csv.DictReader(f):
            ref = json.loads(row["ref"])
            ctx = str(ref.get("ctx") or "")
            fault_stats[row["kind"]] += 1
            direct_supplement, direct_versioned = direct_markers_in_ctx(ctx, ref)
            if direct_supplement and str(ref.get("dst_namespace") or "main") != "suppl":
                if len(supplement_main_violations) < 20:
                    supplement_main_violations.append({"law": row["law"], "kind": row["kind"], "ctx": ctx})
            if direct_supplement and "同法附則" in ctx and str(ref.get("dst_namespace") or "main") != "suppl":
                if len(dono_violations) < 20:
                    dono_violations.append({"law": row["law"], "kind": row["kind"], "ctx": ctx})
            if direct_versioned:
                versioned_fault_count += 1
                if len(versioned_faults) < 30:
                    versioned_faults.append({"law": row["law"], "kind": row["kind"], "ctx": ctx})

    unresolved_faults = 0
    unresolved_external_relative = 0
    ambiguous_counts = Counter()
    for report_path in (RESULTS / "per-law").glob("*.json"):
        report = json.loads(report_path.read_text(encoding="utf-8"))
        for ref in report.get("unchecked_structural_refs", []):
            if ref.get("unchecked_reason") == "ambiguous-structural":
                ambiguous_counts[str(ref.get("type") or "explicit")] += 1

    with (RESULTS / "faults.csv").open(encoding="utf-8") as f:
        for row in csv.DictReader(f):
            ref = json.loads(row["ref"])
            if ref.get("unresolvable"):
                if row["kind"] == "relative-dangling":
                    unresolved_faults += 1
                elif row["kind"] == "external-bad" and ref.get("kind") == "relative":
                    unresolved_external_relative += 1

    out = {
        "cases": case_rows,
        "unresolvable_faults": {
            "relative_dangling": unresolved_faults,
            "external_relative_bad": unresolved_external_relative,
        },
        "ambiguous_structural_by_type": dict(ambiguous_counts),
        "cases_pass": pass_cases,
        "fault_rows": dict(fault_stats),
        "supplement_main_fault_violations": supplement_main_violations,
        "dono_supplement_fault_violations": dono_violations,
        "versioned_fault_rows_sample": versioned_faults,
        "versioned_fault_rows_count": versioned_fault_count,
    }
    (ROOT / "consult" / "phase5-gate-validation.json").write_text(
        json.dumps(out, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )
    print(json.dumps({
        "cases_pass": pass_cases,
        "supplement_main_fault_violations": len(supplement_main_violations),
        "dono_supplement_fault_violations": len(dono_violations),
        "versioned_fault_rows_count": versioned_fault_count,
    }, ensure_ascii=False, indent=2))
    # Phase 5 のゲートは代表 fixture の正しさ指標。supplement/versioned の
    # 診断値は Phase 4 の長尾監査用で、P5 の合否には使わない。
    return 0 if pass_cases else 1


if __name__ == "__main__":
    raise SystemExit(main())
