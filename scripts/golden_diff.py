"""代表法令の抽出レポートを再生成し、golden と参照単位で比較する。"""
from __future__ import annotations

import argparse
from collections import Counter, defaultdict
import json
from pathlib import Path
import sys
from typing import Dict, Iterable, List, Tuple

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))

from jp_law_lean.cli import load_external_laws
from jp_law_lean.extract import analyze_structure
from jp_law_lean.parse import normalize_article_key, parse_law


def _read_json(path: Path) -> dict:
    return json.loads(path.read_text(encoding="utf-8"))


CASES = [
    {
        "name": "denshi",
        "law": "data/law.json",
        "golden": "data/report-denshi.json",
        "externals_glob": "data/external-*.json",
    },
    *[
        {
            "name": name,
            "law": f"data/rokupo/{name}.json",
            "golden": f"data/rokupo/report-{name}.json",
            "externals_glob": "data/rokupo/external-*.json",
        }
        for name in ("kenpo", "minpo", "shoho", "keiho", "minso", "keiso")
    ],
    {
        "name": "kaishaho-seirei",
        "law": "data/orders/kaishaho-seirei.json",
        "golden": "data/orders/report-kaishaho-seirei.json",
        "externals_glob": "data/orders/external-*.json",
    },
    {
        "name": "kaishaho-kisoku",
        "law": "data/orders/kaishaho-kisoku.json",
        "golden": "data/orders/report-kaishaho-kisoku.json",
        "externals_glob": "data/orders/external-*.json",
    },
]


def regenerate(case: dict) -> dict:
    law_path = ROOT / case["law"]
    structure = parse_law(_read_json(law_path))
    external_paths = sorted(ROOT.glob(case["externals_glob"]))
    external_laws = load_external_laws(external_paths)
    return analyze_structure(structure, external_laws)


def _ref_key(ref: dict, prefix: str) -> Tuple[int, ...]:
    path = ref.get(f"{prefix}_path")
    if path:
        return normalize_article_key(path)
    return normalize_article_key((int(ref.get(prefix, 0)), int(ref.get(f"{prefix}_branch", 0))))


def _ref_identity(kind: str, ref: dict) -> Tuple:
    return (
        kind,
        _ref_key(ref, "src"),
        int(ref.get("para_src", 0)),
        str(ref.get("ext") or ""),
        _ref_key(ref, "dst"),
        int(ref.get("para", 0)),
        int(ref.get("item", 0)),
        str(ref.get("type") or ""),
        int(ref.get("para_spec", 0)),
        int(ref.get("item_spec", 0)),
        str(ref.get("ctx") or ""),
    )


def reference_counter(report: dict) -> Counter:
    counter = Counter()
    for ref in report.get("refs", []):
        counter[_ref_identity("internal", ref)] += 1
    for ref in report.get("externals", []):
        counter[_ref_identity("external", ref)] += 1
    for ref in report.get("relative_refs", []):
        counter[_ref_identity("relative", ref)] += 1
    return counter


def expand_counter(counter: Counter) -> List[Tuple]:
    rows = []
    for key, count in counter.items():
        rows.extend([key] * count)
    return rows


def _position_key(key: Tuple) -> Tuple:
    # kind/ext/ctx を除いた、引用元と宛先の位置情報。分類変更を対応付ける。
    return key[1:3] + key[4:10]


def _ctx_key(key: Tuple) -> Tuple:
    return key[1:3] + key[4:10] + (key[10],)


def diff_counters(before: Counter, after: Counter) -> dict:
    removed_counter = before - after
    added_counter = after - before
    removed = expand_counter(removed_counter)
    added = expand_counter(added_counter)

    added_by_pos = defaultdict(list)
    for index, key in enumerate(added):
        added_by_pos[_position_key(key)].append((index, key))

    pairs = []
    used_added = set()
    for rem in removed:
        candidates = added_by_pos.get(_position_key(rem), [])
        chosen_index = None
        chosen_key = None
        for index, key in candidates:
            if index not in used_added:
                chosen_index = index
                chosen_key = key
                break
        if chosen_index is None:
            continue
        used_added.add(chosen_index)
        add = chosen_key
        if rem[0] == "internal" and add[0] == "external":
            label = "internal-to-external"
        elif rem[0] == "external" and add[0] == "external" and rem[4] != add[4]:
            label = "external-target-changed"
        elif rem[0] == "relative" and add[0] == "external":
            label = "relative-to-external"
        elif rem[0] == "external" and add[0] == "internal":
            label = "external-to-internal"
        elif rem[0] != add[0]:
            label = f"{rem[0]}-to-{add[0]}"
        elif rem[:-1] == add[:-1]:
            label = "context-boundary-adjusted"
        else:
            label = "same-kind-changed"
        pairs.append({"label": label, "before": rem, "after": add})

    remaining_added = [key for index, key in enumerate(added) if index not in used_added]
    paired_rem_counts = Counter(pair["before"] for pair in pairs)
    remaining_removed_counter = removed_counter.copy()
    for key in paired_rem_counts:
        remaining_removed_counter[key] -= paired_rem_counts[key]
    remaining_removed = expand_counter(+remaining_removed_counter)

    unpaired = []
    for key in remaining_removed:
        kind = key[0]
        label = {
            "internal": "internal-no-longer-extracted",
            "external": "external-no-longer-recognized",
            "relative": "relative-no-longer-extracted",
        }.get(kind, f"{kind}-removed")
        unpaired.append({"label": label, "before": key, "after": None})
    for key in remaining_added:
        kind = key[0]
        label = {
            "internal": "internal-newly-extracted",
            "external": "external-newly-recognized",
            "relative": "relative-newly-extracted",
        }.get(kind, f"{kind}-added")
        unpaired.append({"label": label, "before": None, "after": key})

    changes = pairs + unpaired
    labels = Counter(change["label"] for change in changes)
    return {
        "removed": sum(removed_counter.values()),
        "added": sum(added_counter.values()),
        "labels": dict(sorted(labels.items())),
        "changes": changes,
    }


def case_metrics(report: dict) -> dict:
    externals = report.get("externals", [])
    return {
        "title": report.get("law", {}).get("title"),
        "counts": report.get("counts", {}),
        "dangling": report.get("dangling", {}).get("count"),
        "dangling_articles": len(report.get("dangling", {}).get("article", [])),
        "dangling_paragraphs": len(report.get("dangling", {}).get("paragraph", [])),
        "dangling_items": len(report.get("dangling", {}).get("item", [])),
        "relative_dangling": report.get("relative_dangling", {}).get("count"),
        "external_refs": len(externals),
        "external_bad": sum(1 for ref in externals if ref.get("exists") is False),
        "external_unchecked": sum(1 for ref in externals if ref.get("exists") is None),
        "external_ext_names": sorted({str(ref.get("ext") or "") for ref in externals}),
    }


def run_cases(case_names: Iterable[str] | None = None) -> dict:
    selected = set(case_names or [])
    results = {}
    for case in CASES:
        if selected and case["name"] not in selected:
            continue
        golden = _read_json(ROOT / case["golden"])
        current = regenerate(case)
        diff = diff_counters(reference_counter(golden), reference_counter(current))
        results[case["name"]] = {
            "law": case["law"],
            "golden": case["golden"],
            "golden_metrics": case_metrics(golden),
            "current_metrics": case_metrics(current),
            "diff": diff,
        }
    return results


def _markdown(results: dict) -> str:
    lines = ["# golden diff", ""]
    for name, result in results.items():
        gm = result["golden_metrics"]
        cm = result["current_metrics"]
        diff = result["diff"]
        lines.append(f"## {name}: {cm['title']}")
        lines.append("")
        lines.append("| metric | golden | current |")
        lines.append("|---|---:|---:|")
        for key in ("counts",):
            for subkey in ("internal_refs", "external_refs", "relative_refs"):
                lines.append(f"| {subkey} | {gm[key].get(subkey)} | {cm[key].get(subkey)} |")
        for key in ("dangling", "relative_dangling", "external_bad", "external_unchecked"):
            lines.append(f"| {key} | {gm[key]} | {cm[key]} |")
        lines.append(f"| reference diff removed | 0 | {diff['removed']} |")
        lines.append(f"| reference diff added | 0 | {diff['added']} |")
        lines.append("")
        if diff["labels"]:
            lines.append("diff labels: " + ", ".join(f"{k}={v}" for k, v in diff["labels"].items()))
            lines.append("")
    return "\n".join(lines)


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--case", action="append", default=[])
    parser.add_argument("--json-out", default=None)
    parser.add_argument("--markdown-out", default=None)
    parser.add_argument("--strict", action="store_true", help="参照単位 diff が空でなければ非零終了")
    args = parser.parse_args()

    results = run_cases(args.case or None)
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
    changed = sum(result["diff"]["added"] + result["diff"]["removed"] for result in results.values())
    print(f"reference diff entries: {changed}")
    return 1 if args.strict and changed else 0


if __name__ == "__main__":
    sys.exit(main())
