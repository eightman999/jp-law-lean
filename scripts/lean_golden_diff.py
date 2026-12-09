"""generated Lean の意味的内容を Phase 2 golden と比較する。

比較は Lean 構文ではなく、Article/Ref table を parse した canonical path の
内容で行う。golden は旧 `(num, branch)` 形式を `[num]` / `[num, branch]`
へ正規化した consult/lean-golden-phase2-articleid.json。
"""
from __future__ import annotations

import argparse
from collections import Counter
import json
from pathlib import Path
import re
import sys
from typing import Dict, Iterable, List

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT))
sys.path.insert(0, str(ROOT / "src"))

from jp_law_lean.cli import load_external_laws
from jp_law_lean.extract import analyze_structure
from jp_law_lean.lean_gen import generate_lean
from jp_law_lean.parse import parse_law
from scripts.golden_diff import CASES  # noqa: E402


def _read_json(path: Path) -> dict:
    return json.loads(path.read_text(encoding="utf-8"))


def _parse_path(text: str) -> List[int]:
    inner = text.strip()[1:-1].strip()
    if not inner:
        return []
    return [int(part.strip()) for part in inner.split(",")]


def parse_new_lean(text: str) -> dict:
    """path list 形式の generated Lean から semantic tables を読む。"""
    out = {"article_tables": {}, "para_tables": {}, "item_tables": {}, "ref_lists": {}}
    for match in re.finditer(r"^def (\w*[Aa]rticles) : List ArticleId := \[(.*?)\]$", text, re.M):
        out["article_tables"][match.group(1)] = [
            _parse_path(path) for path in re.findall(r"aid (\[[0-9, ]*\])", match.group(2))
        ]
    for match in re.finditer(r"^def (\w*[Pp]araCounts) : List ParaCount := \[(.*?)\]$", text, re.M):
        entries = []
        for path, count in re.findall(r"pc (\[[0-9, ]*\]) (\d+)", match.group(2)):
            entries.append({"article": _parse_path(path), "count": int(count)})
        out["para_tables"][match.group(1)] = entries
    for match in re.finditer(r"^def (\w*[Ii]temCounts) : List ItemCount := \[(.*?)\]$", text, re.M):
        entries = []
        for path, para, count in re.findall(r"ic (\[[0-9, ]*\]) (\d+) (\d+)", match.group(2)):
            entries.append({"article": _parse_path(path), "para": int(para), "count": int(count)})
        out["item_tables"][match.group(1)] = entries
    for match in re.finditer(r"^def (\w+) : List Ref := \[\n(.*?)^\]$", text, re.M | re.S):
        entries = []
        pattern = r"mkRef (\[[0-9, ]*\]) (\d+) (\[[0-9, ]*\]) (\d+) (\d+)"
        for src, src_para, dst, dst_para, dst_item in re.findall(pattern, match.group(2)):
            entries.append({
                "src": _parse_path(src),
                "srcPara": int(src_para),
                "dst": _parse_path(dst),
                "dstPara": int(dst_para),
                "dstItem": int(dst_item),
            })
        out["ref_lists"][match.group(1)] = entries
    return out


def _legacy_reference_article_key(base_text: str, suffix_text):
    """表現移行検証用: 旧 regex の1段枝番 capture を再現する。"""
    import jp_law_lean.extract as extract_module

    suffix_nums = re.findall(extract_module.NUM, suffix_text or "")
    base = extract_module.kanji_num(base_text)
    if not suffix_nums:
        return (base,)
    return (base, extract_module.kanji_num(suffix_nums[0]))


def _legacy_ordered_range_keys(order, start_key, end_key):
    """表現移行検証用: 旧い整数連番 range を Lean 参照 tuple レベルで再現する。"""
    if len(start_key) == 1 and len(end_key) == 1 and 0 < start_key[0] <= end_key[0]:
        return [(num,) for num in range(start_key[0], end_key[0] + 1)]
    endpoints = []
    for key in (start_key, end_key):
        if key not in endpoints:
            endpoints.append(key)
    return endpoints


def generate_current(case: dict, legacy_numbering: bool = False) -> str:
    structure = parse_law(_read_json(ROOT / case["law"]))
    external_paths = sorted(ROOT.glob(case["externals_glob"]))
    external_laws = load_external_laws(external_paths)
    if not legacy_numbering:
        report = analyze_structure(structure, external_laws)
    else:
        import jp_law_lean.extract as extract_module

        original_reference_key = extract_module._reference_article_key
        original_range_keys = extract_module._ordered_range_keys
        extract_module._reference_article_key = _legacy_reference_article_key
        extract_module._ordered_range_keys = _legacy_ordered_range_keys
        try:
            report = analyze_structure(structure, external_laws)
        finally:
            extract_module._reference_article_key = original_reference_key
            extract_module._ordered_range_keys = original_range_keys
    return generate_lean(structure, report, external_laws)


def _hashable(value):
    if isinstance(value, dict):
        return tuple((key, _hashable(val)) for key, val in sorted(value.items()))
    if isinstance(value, list):
        return tuple(_hashable(item) for item in value)
    return value


def _counter(entries: Iterable[dict]) -> Counter:
    return Counter(_hashable(entry) for entry in entries)


def _depth_limited(entries: Iterable[dict], max_depth: int = 2) -> List[dict]:
    result = []
    for entry in entries:
        paths = []
        if "article" in entry:
            paths.append(entry["article"])
        if "src" in entry:
            paths.extend([entry["src"], entry["dst"]])
        if all(len(path) <= max_depth for path in paths):
            result.append(entry)
    return result


def compare_tables(before: dict, after: dict) -> dict:
    result = {"main_exact": True, "table_diffs": {}, "ref_diffs": {}}
    for group in ("article_tables", "para_tables", "item_tables"):
        for name in sorted(set(before.get(group, {})) | set(after.get(group, {}))):
            b = before.get(group, {}).get(name, [])
            a = after.get(group, {}).get(name, [])
            exact = b == a
            shallow_b = _depth_limited(b) if isinstance(b, list) and b and isinstance(b[0], dict) else [x for x in b if len(x) <= 2]
            shallow_a = _depth_limited(a) if isinstance(a, list) and a and isinstance(a[0], dict) else [x for x in a if len(x) <= 2]
            shallow_exact = shallow_b == shallow_a
            result["table_diffs"][name] = {
                "exact": exact,
                "shallow_exact": shallow_exact,
                "before_entries": len(b),
                "after_entries": len(a),
                "before_deep": sum(1 for x in b if len(x if not isinstance(x, dict) else x.get("article", [])) > 2),
                "after_deep": sum(1 for x in a if len(x if not isinstance(x, dict) else x.get("article", [])) > 2),
            }
            if name in {"articles", "paraCounts", "itemCounts"} and not exact:
                result["main_exact"] = False
    for name in sorted(set(before.get("ref_lists", {})) | set(after.get("ref_lists", {}))):
        b = before.get("ref_lists", {}).get(name, [])
        a = after.get("ref_lists", {}).get(name, [])
        exact_counter = _counter(b) == _counter(a)
        shallow_counter = _counter(_depth_limited(b)) == _counter(_depth_limited(a))
        missing = list((_counter(_depth_limited(b)) - _counter(_depth_limited(a))).elements())
        added = list((_counter(_depth_limited(a)) - _counter(_depth_limited(b))).elements())
        result["ref_diffs"][name] = {
            "exact": exact_counter,
            "shallow_exact": shallow_counter,
            "before_entries": len(b),
            "after_entries": len(a),
            "shallow_missing": len(missing),
            "shallow_added": len(added),
            "missing_sample": [list(x) if not isinstance(x, tuple) else x for x in missing[:5]],
            "added_sample": [list(x) if not isinstance(x, tuple) else x for x in added[:5]],
        }
        if name in {"refs", "danglingRefs", "relativeRefs", "relativeDanglingRefs"} and not exact_counter:
            result["main_exact"] = False
    return result


def run(legacy_numbering: bool = False) -> dict:
    golden = _read_json(ROOT / "consult" / "lean-golden-phase2-articleid.json")["files"]
    results = {}
    file_names = {
        "denshi": "DenshiShomei.lean",
        "kenpo": "lean/Kenpo.lean",
        "minpo": "lean/Minpo.lean",
        "shoho": "lean/Shoho.lean",
        "keiho": "lean/Keiho.lean",
        "minso": "lean/Minso.lean",
        "keiso": "lean/Keiso.lean",
        "kaishaho-seirei": "lean/KaishahoSeirei.lean",
        "kaishaho-kisoku": "lean/KaishahoKisoku.lean",
    }
    for case in CASES:
        file_name = file_names[case["name"]]
        current_text = generate_current(case, legacy_numbering=legacy_numbering)
        current = parse_new_lean(current_text)
        before = golden[file_name]
        results[case["name"]] = {
            "file": file_name,
            "generated_chars": len(current_text),
            "comparison": compare_tables(before, current),
            "current": current,
        }
    return results


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--json-out", default="consult/lean-golden-diff-phase3.json")
    parser.add_argument("--strict-main", action="store_true")
    parser.add_argument("--legacy-numbering", action="store_true", help="多段枝番/ordered range 機能を抑止し、ArticleId 表現移行だけを検証する")
    args = parser.parse_args()
    results = run(legacy_numbering=args.legacy_numbering)
    compact = {}
    for name, result in results.items():
        comparison = result.pop("current")
        result["summary"] = {
            "main_exact": result["comparison"]["main_exact"],
            "ref_lists_exact": sum(x["exact"] for x in result["comparison"]["ref_diffs"].values()),
            "ref_lists": len(result["comparison"]["ref_diffs"]),
            "table_count": len(result["comparison"]["table_diffs"]),
        }
        compact[name] = result
    out = Path(args.json_out)
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(compact, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(json.dumps({name: result["summary"] for name, result in compact.items()}, ensure_ascii=False, indent=2))
    bad = [name for name, result in compact.items() if not result["summary"]["main_exact"]]
    print(f"main semantic exact: {len(compact) - len(bad)}/{len(compact)}; output: {out}")
    return 1 if args.strict_main and bad else 0


if __name__ == "__main__":
    sys.exit(main())
