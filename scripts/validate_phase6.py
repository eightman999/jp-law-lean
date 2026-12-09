"""Validate Phase 6 corpus gates and long-tail diagnostics."""
from __future__ import annotations

import csv
import json
import re
import sys
from collections import Counter
from pathlib import Path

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
OLD_RE = re.compile(r"乃至|又ハ|若ハ|並ニ|及ヒ|及ビ|第[〇零一二三四五六七八九十百千0-9]+条ノ[〇零一二三四五六七八九十百千0-9]+")
SUFFIX_RE = re.compile(r"[一-龥ァ-ヶーぁ-ん]{2,40}(?:基準|規程|細則|要領|指針|規約|内規|訓令|命令|条例)第")
VERSIONED_RE = re.compile(r"旧法|改正前|従前の例")


def failure_level(ref: dict) -> str:
    if ref.get("article_exists") is False:
        return "article"
    if ref.get("paragraph_exists") is False:
        return "paragraph"
    if ref.get("item_exists") is False:
        return "item"
    return "unknown"


def main() -> int:
    case_rows = {}
    pass_cases = True
    for title, law_id in CASES.items():
        report = json.loads((RESULTS / "per-law" / f"{law_id}.json").read_text(encoding="utf-8"))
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
    levels = Counter()
    diagnostics = Counter()
    omitted_faults = 0
    with (RESULTS / "faults.csv").open(encoding="utf-8") as f:
        for row in csv.DictReader(f):
            ref = json.loads(row["ref"])
            ctx = str(ref.get("ctx") or "")
            fault_stats[row["kind"]] += 1
            levels[(row["kind"], failure_level(ref))] += 1
            if OLD_RE.search(ctx):
                diagnostics["old-orthography-context"] += 1
            if SUFFIX_RE.search(ctx):
                diagnostics["suffix-longtail-context"] += 1
            if VERSIONED_RE.search(ctx):
                diagnostics["versioned-context"] += 1
            if row["kind"] == "internal-dangling" and ref.get("law_name_prefix"):
                diagnostics["internal-law-name-prefix"] += 1
            if str(ref.get("unit_type") or "") in {"TableColumn", "Column", "List"}:
                diagnostics["table-or-list-unit"] += 1
            if ref.get("omitted_item_expansion"):
                omitted_faults += 1

    unchecked = Counter()
    versioned_refs = 0
    for path in (RESULTS / "per-law").glob("*.json"):
        report = json.loads(path.read_text(encoding="utf-8"))
        unchecked.update(str(ref.get("unchecked_reason") or "") for ref in report.get("unchecked_structural_refs", []))
        versioned_refs += len(report.get("versioned_refs", []))

    out = {
        "cases": case_rows,
        "cases_pass": pass_cases,
        "fault_rows": dict(fault_stats),
        "fault_levels": {f"{kind}:{level}": count for (kind, level), count in sorted(levels.items())},
        "diagnostics": dict(diagnostics),
        "omitted_item_expansion_faults": omitted_faults,
        "unchecked_reasons": dict(unchecked),
        "versioned_refs": versioned_refs,
    }
    (ROOT / "consult" / "phase6-gate-validation.json").write_text(
        json.dumps(out, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )
    print(json.dumps({"cases_pass": pass_cases, "fault_rows": dict(fault_stats), "diagnostics": dict(diagnostics), "omitted_item_expansion_faults": omitted_faults}, ensure_ascii=False, indent=2))
    return 0 if pass_cases else 1


if __name__ == "__main__":
    sys.exit(main())
