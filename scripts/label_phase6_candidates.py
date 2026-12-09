"""Assign mechanical triage labels to every remaining Phase 6 fault row."""
from __future__ import annotations

import csv
import json
import re
import sys
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RESULTS = ROOT / "results"
CONSULT = ROOT / "consult"

VERSIONED_RE = re.compile(
    r"旧法|旧[^、。；：\s（）()「」]{1,32}(?:法律|政令|省令|規則|法|令)"
    r"|改正前|従前の例|施行前|廃止前"
)
OLD_ORTHOGRAPHY_RE = re.compile(
    r"乃至|又ハ|若ハ|並ニ|及ヒ|及ビ|第[〇零一二三四五六七八九十百千0-9]+条ノ[〇零一二三四五六七八九十百千0-9]+"
)
SUFFIX_LONGTAIL_RE = re.compile(
    r"[一-龥ァ-ヶーぁ-ん]{2,40}(?:基準|規程|細則|要領|指針|規約|内規|訓令|命令|条例)第"
)
SUBORDINATE_LAW_RE = re.compile(r"(?:施行令|施行規則|政令|省令|府令|内閣府令|規則|命令)$")
ARTICLE_TOKEN_RE = re.compile(r"第[〇零一二三四五六七八九十百千万0-9]+条")


def load_max_article_numbers() -> dict[str, int]:
    index = json.loads((ROOT / "data/corpus/structure-index.json").read_text(encoding="utf-8"))
    result = {}
    for law_id, entry in index.items():
        nums = []
        for article in entry.get("articles", []):
            try:
                nums.append(int(str(article.get("key") or "0").split("_", 1)[0]))
            except ValueError:
                continue
        result[law_id] = max(nums or [0])
    return result


def label_row(row: dict, ref: dict, max_article: int) -> tuple[str, str]:
    ctx = str(ref.get("ctx") or "")
    unit_type = str(ref.get("unit_type") or "")
    structural_path = str(ref.get("structural_path") or "")
    dst_path = ref.get("dst_path") or [0]
    dst_first = int(dst_path[0] or 0) if dst_path else 0

    if ref.get("versioned_outdated") or VERSIONED_RE.search(ctx):
        return "versioned", "historical-version-marker"
    if unit_type in {"TableColumn", "Column", "List"} or "/表" in structural_path:
        return "structural", "table-or-list-layout"
    if row["kind"] == "internal-dangling" and ref.get("law_name_prefix"):
        return "extractor-remaining", "law-name-prefix-not-resolved"
    if row["kind"] == "internal-dangling" and dst_first > max_article + 5:
        return "extractor-remaining", "internal-target-beyond-own-article-space"
    if OLD_ORTHOGRAPHY_RE.search(ctx):
        return "extractor-remaining", "old-orthography-longtail"
    if row["kind"] == "internal-dangling" and SUFFIX_LONGTAIL_RE.search(ctx):
        return "extractor-remaining", "suffix-scope-longtail"
    if (
        row["kind"] == "internal-dangling"
        and SUBORDINATE_LAW_RE.search(row["law"])
        and len(ARTICLE_TOKEN_RE.findall(ctx)) >= 2
    ):
        return "ambiguous", "complex-enumeration-in-subordinate-law"
    if ref.get("kind") == "relative" or row["kind"] == "relative-dangling":
        return "ambiguous", "relative-resolution-requires-reading"
    if any(token in ctx for token in ("「", "」", "準用", "読替", "読み替")):
        return "ambiguous", "quoted-or-reading-replacement-context"
    return "candidate-real", "plain-explicit-reference"


def main() -> int:
    input_path = RESULTS / "faults.csv"
    output_path = RESULTS / "faults-mechanical-labels.csv"
    max_articles = load_max_article_numbers()
    counts = Counter()
    reasons = Counter()
    by_kind = Counter()
    rows = 0
    with input_path.open(encoding="utf-8") as source, output_path.open("w", encoding="utf-8", newline="") as dest:
        reader = csv.DictReader(source)
        fieldnames = ["row_number", "law", "law_id", "kind", "ref", "mechanical_label", "label_reason"]
        writer = csv.DictWriter(dest, fieldnames=fieldnames)
        writer.writeheader()
        for row_number, row in enumerate(reader, 1):
            ref = json.loads(row["ref"])
            label, reason = label_row(row, ref, max_articles.get(row["law_id"], 0))
            counts[label] += 1
            reasons[(label, reason)] += 1
            by_kind[(row["kind"], label)] += 1
            rows += 1
            writer.writerow({
                "row_number": row_number,
                "law": row["law"],
                "law_id": row["law_id"],
                "kind": row["kind"],
                "ref": row["ref"],
                "mechanical_label": label,
                "label_reason": reason,
            })
    payload = {
        "description": "Mechanical triage labels for all rows in results/faults.csv. Labels are heuristics for reading-confirmation triage, not confirmed fault determinations.",
        "output": str(output_path),
        "rows": rows,
        "label_counts": dict(counts),
        "label_reason_counts": [
            {"label": label, "reason": reason, "count": count}
            for (label, reason), count in sorted(reasons.items(), key=lambda item: (-item[1], item[0]))
        ],
        "by_kind": [
            {"kind": kind, "label": label, "count": count}
            for (kind, label), count in sorted(by_kind.items(), key=lambda item: (item[0][0], item[0][1]))
        ],
        "rules": [
            "versioned: explicit historical-version marker in ctx/ref",
            "structural: table, column, or list extraction unit",
            "extractor-remaining: unresolved law-name prefix, impossible internal article space, old orthography, or suffix-scope longtail",
            "ambiguous: complex enumeration in a subordinate law, relative reference, or quoted/reading-replacement context that requires source reading",
            "candidate-real: plain explicit reference without the above mechanical/structural signals",
        ],
    }
    (CONSULT / "phase6-mechanical-labels.json").write_text(
        json.dumps(payload, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )
    print(json.dumps({"rows": rows, "label_counts": dict(counts), "output": str(output_path)}, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
