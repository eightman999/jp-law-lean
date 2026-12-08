"""代表法令で legacy / structural 抽出を並行実行し、参照単位 diff を出す。"""
from __future__ import annotations

import argparse
from collections import Counter
import json
from pathlib import Path
import sys
from typing import Dict, Iterable, Tuple

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))

from jp_law_lean.extract import analyze_structure
from jp_law_lean.parse import ExternalLaw, parse_law
from jp_law_lean.textsearch import AhoCorasick
from golden_diff import diff_counters, reference_counter


REPRESENTATIVE_LAWS = [
    ("322CO0000000016", "地方自治法施行令"),
    ("508M60000010025", "企業価値担保登記規則"),
    ("340CO0000000321", "金融商品取引法施行令"),
    ("407M50000400077", "電気事業法施行規則"),
    ("414M60000012005", "社債、株式等の振替に関する命令"),
]


def _load_corpus_index() -> Tuple[dict, dict, AhoCorasick]:
    index = json.loads((ROOT / "data" / "corpus" / "structure-index.json").read_text(encoding="utf-8"))
    by_title: dict = {}
    for law_id, entry in index.items():
        by_title.setdefault(entry["title"], entry)
    titles = sorted((title for title in by_title if title), key=len, reverse=True)
    return index, by_title, AhoCorasick(titles)


def _external_law(entry: dict) -> ExternalLaw:
    articles = {}
    for article in entry["articles"]:
        paras = {int(num): info["items"] for num, info in article["paras"].items()}
        items = [paras.get(num, 0) for num in range(1, max(paras, default=0) + 1)]
        articles[(article["num"], article["branch"])] = items
    return ExternalLaw(
        name=entry["title"],
        law_id=entry["law_id"],
        law_num="",
        articles=articles,
    )


def relabel_context_only_changes(diff: dict) -> dict:
    """unit 境界で ctx だけが変わった組を実質分類変更と区別する。"""
    for change in diff.get("changes", []):
        before = change.get("before")
        after = change.get("after")
        if (
            change.get("label") == "same-kind-changed"
            and before is not None
            and after is not None
            and before[:-1] == after[:-1]
        ):
            change["label"] = "context-boundary-adjusted"
    labels = Counter(change["label"] for change in diff.get("changes", []))
    diff["labels"] = dict(sorted(labels.items()))
    return diff


def _fault_metrics(report: dict) -> dict:
    external_bad = sum(1 for ref in report["externals"] if ref.get("exists") is False)
    return {
        "internal_dangling": report["dangling"]["count"],
        "relative_dangling": report["relative_dangling"]["count"],
        "external_bad": external_bad,
        "external_unchecked": sum(1 for ref in report["externals"] if ref.get("exists") is None),
        "total": report["dangling"]["count"] + report["relative_dangling"]["count"] + external_bad,
    }


def _unit_stats(report: dict) -> dict:
    units = report.get("extraction_units", [])
    return {
        "total": len(units),
        "by_type": dict(sorted(Counter(unit["unit_type"] for unit in units).items())),
        "reading_table_roles": dict(sorted(Counter(unit["table_role"] for unit in units if unit.get("table_role")).items())),
    }


def _reading_table_evidence(report: dict) -> list:
    evidence = []
    for unit in report.get("extraction_units", []):
        if not unit.get("table_role"):
            continue
        if len(evidence) < 80:
            evidence.append({
                "text": unit["text"],
                "unit_type": unit["unit_type"],
                "structural_path": unit["structural_path"],
                "table_row": unit["table_row"],
                "table_column": unit["table_column"],
                "table_role": unit["table_role"],
            })
    return evidence


def run_cases(law_ids: Iterable[str] | None = None) -> dict:
    _index, by_title, searcher = _load_corpus_index()
    ext_cache: Dict[str, ExternalLaw] = {}
    selected = set(law_ids or [])
    results = {}
    for law_id, expected_title in REPRESENTATIVE_LAWS:
        if selected and law_id not in selected:
            continue
        law_path = ROOT / "data" / "corpus" / f"{law_id}.json"
        data = json.loads(law_path.read_text(encoding="utf-8"))
        structure = parse_law(data)
        full_text = "".join(
            paragraph.text
            for article in structure.main_articles
            for paragraph in article.paragraphs
        )
        mentioned = searcher.find_any(full_text)
        mentioned.discard(structure.title)
        external_laws = {}
        for title in mentioned:
            if title not in ext_cache:
                ext_cache[title] = _external_law(by_title[title])
            external_laws[title] = ext_cache[title]

        legacy = analyze_structure(structure, external_laws, extraction_mode="legacy")
        structural = analyze_structure(structure, external_laws, extraction_mode="structural")
        diff = relabel_context_only_changes(diff_counters(reference_counter(legacy), reference_counter(structural)))
        legacy_faults = _fault_metrics(legacy)
        structural_faults = _fault_metrics(structural)
        units = structural.get("extraction_units", [])
        forbidden = sum(1 for unit in units if "第九十五条の三地方自治法" in unit.get("text", ""))
        results[law_id] = {
            "title": structure.title,
            "expected_title": expected_title,
            "legacy": {
                "counts": legacy["counts"],
                "faults": legacy_faults,
            },
            "structural": {
                "counts": structural["counts"],
                "faults": structural_faults,
                "unit_stats": _unit_stats(structural),
            },
            "fault_delta": structural_faults["total"] - legacy_faults["total"],
            "reference_diff": diff,
            "forbidden_concatenation_units": forbidden,
            "reading_table_evidence": _reading_table_evidence(structural),
        }
    return results


def _markdown(results: dict) -> str:
    lines = ["# Phase 2 structural extraction parallel diff", ""]
    total_before = sum(result["legacy"]["faults"]["total"] for result in results.values())
    total_after = sum(result["structural"]["faults"]["total"] for result in results.values())
    lines.append(f"representative faults: {total_before} -> {total_after} ({total_after - total_before:+})")
    lines.append("")
    for law_id, result in results.items():
        legacy = result["legacy"]
        structural = result["structural"]
        diff = result["reference_diff"]
        lines.append(f"## {result['title']} ({law_id})")
        lines.append("")
        lines.append("| metric | legacy | structural | delta |")
        lines.append("|---|---:|---:|---:|")
        for key in ("internal_refs", "external_refs", "relative_refs"):
            before = legacy["counts"].get(key, 0)
            after = structural["counts"].get(key, 0)
            lines.append(f"| {key} | {before} | {after} | {after - before:+} |")
        for key in ("internal_dangling", "relative_dangling", "external_bad", "external_unchecked", "total"):
            before = legacy["faults"].get(key, 0)
            after = structural["faults"].get(key, 0)
            lines.append(f"| faults {key} | {before} | {after} | {after - before:+} |")
        lines.append(f"| extraction units | - | {structural['unit_stats']['total']} | |")
        lines.append("")
        lines.append("reference diff labels: " + (", ".join(f"{k}={v}" for k, v in diff["labels"].items()) or "none"))
        lines.append("")
        lines.append("unit types: " + ", ".join(f"{k}={v}" for k, v in structural["unit_stats"]["by_type"].items()))
        lines.append("")
        if result["title"] == "地方自治法施行令":
            lines.append(f"forbidden `第九十五条の三地方自治法` units: {result['forbidden_concatenation_units']}")
            lines.append("")
    return "\n".join(lines) + "\n"


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--law-id", action="append", default=[])
    parser.add_argument("--json-out", default=None)
    parser.add_argument("--markdown-out", default=None)
    args = parser.parse_args()

    results = run_cases(args.law_id or None)
    if args.json_out:
        path = Path(args.json_out)
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(json.dumps(results, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    markdown = _markdown(results)
    if args.markdown_out:
        path = Path(args.markdown_out)
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(markdown, encoding="utf-8")
    print(markdown)
    return 0


if __name__ == "__main__":
    sys.exit(main())
