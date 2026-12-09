"""Freeze/compare relative-reference resolutions for the six-law fixture set."""

from __future__ import annotations

import argparse
import json
from collections import Counter, defaultdict
from pathlib import Path
import sys

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "scripts"))
sys.path.insert(0, str(ROOT / "src"))

from golden_diff import CASES, regenerate

ROKUPO_CASES = ("kenpo", "minpo", "shoho", "keiho", "minso", "keiso")


def _tuple_text(value) -> str:
    if value is None:
        return ""
    if isinstance(value, (list, tuple)):
        return "_".join(str(part) for part in value)
    return str(value)


def _collect_case(case: dict) -> list[dict]:
    report = regenerate(case)
    rows = []
    for ref in report.get("relative_refs", []):
        row = dict(ref)
        row["series"] = "internal-relative"
        rows.append(row)
    for ref in report.get("externals", []):
        if ref.get("kind") == "relative":
            row = dict(ref)
            row["series"] = "external-relative"
            rows.append(row)
    return rows


def freeze() -> dict:
    output = {}
    for case in CASES:
        if case["name"] not in ROKUPO_CASES:
            continue
        rows = _collect_case(case)
        report = regenerate(case)
        ordinals = Counter()
        entries = []
        for row in rows:
            position = {
                "type": str(row.get("type") or ""),
                "src_key": str(row.get("src_key") or row.get("src") or ""),
                "para_src": int(row.get("para_src", 0) or 0),
                "structural_path": str(row.get("structural_path") or ""),
                "unit_type": str(row.get("unit_type") or ""),
                "table_index": int(row.get("table_index", 0) or 0),
                "table_row": int(row.get("table_row", 0) or 0),
                "table_column": int(row.get("table_column", 0) or 0),
                "item_num": int(row.get("item_num", 0) or 0),
                "subitem_nums": list(row.get("subitem_nums") or []),
            }
            base = json.dumps(position, ensure_ascii=False, sort_keys=True)
            ordinals[base] += 1
            entries.append(
                {
                    "position": position,
                    "occurrence": ordinals[base],
                    "resolution": {
                        "dst_key": str(row.get("dst_key") or ""),
                        "dst_path": list(row.get("dst_path") or []),
                        "para": int(row.get("para", 0) or 0),
                        "item": int(row.get("item", 0) or 0),
                        "ext": str(row.get("ext") or ""),
                        "dst_namespace": str(row.get("dst_namespace") or "main"),
                        "suppl_qualifier": str(row.get("suppl_qualifier") or ""),
                        "unresolvable": bool(row.get("unresolvable")),
                    },
                    "series": row["series"],
                    "ctx": str(row.get("ctx") or ""),
                }
            )
        output[case["name"]] = {
            "title": report.get("law", {}).get("title"),
            "relative_rows": len(entries),
            "entries": entries,
        }
    return output


def _entry_key(entry: dict) -> str:
    return json.dumps(
        {"position": entry["position"], "occurrence": entry["occurrence"]},
        ensure_ascii=False,
        sort_keys=True,
    )


def compare(before: dict, after: dict) -> dict:
    result = {"cases": {}, "totals": Counter()}
    for name in ROKUPO_CASES:
        old_entries = {_entry_key(entry): entry for entry in before.get(name, {}).get("entries", [])}
        new_entries = {_entry_key(entry): entry for entry in after.get(name, {}).get("entries", [])}
        changed = []
        unchanged = 0
        for key, old in sorted(old_entries.items()):
            new = new_entries.get(key)
            if new is None:
                changed.append({"status": "missing-after", "before": old, "after": None})
                result["totals"]["missing-after"] += 1
                continue
            if old["resolution"] == new["resolution"]:
                unchanged += 1
                result["totals"]["unchanged"] += 1
            else:
                changed.append(
                    {
                        "status": "resolution-changed",
                        "before": old,
                        "after": new,
                        "ctx": old.get("ctx") or new.get("ctx"),
                    }
                )
                result["totals"]["resolution-changed"] += 1
        for key, new in sorted(new_entries.items()):
            if key not in old_entries:
                changed.append({"status": "new-after", "before": None, "after": new})
                result["totals"]["new-after"] += 1
        result["cases"][name] = {
            "title": after.get(name, {}).get("title") or before.get(name, {}).get("title"),
            "before_rows": before.get(name, {}).get("relative_rows", 0),
            "after_rows": after.get(name, {}).get("relative_rows", 0),
            "unchanged": unchanged,
            "changed": changed,
        }
    result["totals"] = dict(result["totals"])
    return result


def main() -> int:
    parser = argparse.ArgumentParser()
    parser.add_argument("--write-baseline", default=None)
    parser.add_argument("--baseline", default=None)
    parser.add_argument("--json-out", default=None)
    args = parser.parse_args()

    current = freeze()
    if args.write_baseline:
        path = Path(args.write_baseline)
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(json.dumps(current, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        print(f"wrote {path}")
        return 0

    if not args.baseline:
        parser.error("--baseline is required unless --write-baseline is used")
    before = json.loads(Path(args.baseline).read_text(encoding="utf-8"))
    diff = compare(before, current)
    if args.json_out:
        path = Path(args.json_out)
        path.parent.mkdir(parents=True, exist_ok=True)
        path.write_text(json.dumps(diff, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(diff["totals"], ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
