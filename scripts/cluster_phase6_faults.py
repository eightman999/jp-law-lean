"""Cluster remaining Phase 6 fault rows for mechanical triage review."""
from __future__ import annotations

import csv
import json
import re
import sys
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RESULTS = ROOT / "results"
CONSULT = ROOT / "consult"

VERSIONED_RE = re.compile(r"旧法|改正前|従前の例|施行前|廃止前")
OLD_STYLE_RE = re.compile(r"乃至|又ハ|若ハ|並ニ|[\u30f0-\u30ff]|ノ")
OMITTED_ITEM_RE = re.compile(r"第[〇零一二三四五六七八九十百千0-9]+条(?:の[〇零一二三四五六七八九十百千0-9]+)*第[〇零一二三四五六七八九十百千0-9]+項第[〇零一二三四五六七八九十百千0-9]+号(?:又は|若しくは|乃至|及|又ハ|並ニ)第[〇零一二三四五六七八九十百千0-9]+号")
SUFFIX_LONGTAIL_RE = re.compile(r"[一-龥ァ-ヶーぁ-ん]{2,50}(?:基準|規程|要領|指針|細則|規約|内規|訓令|通知)第")


def failure_level(ref: dict) -> str:
    if ref.get("article_exists") is False:
        return "article"
    if ref.get("paragraph_exists") is False:
        return "paragraph"
    if ref.get("item_exists") is False:
        return "item"
    return "unknown"


def signatures(row: dict, ref: dict) -> list[str]:
    ctx = str(ref.get("ctx") or "")
    out: list[str] = []
    if ref.get("kind") == "relative" or row["kind"] == "relative-dangling":
        out.append("relative")
    if ref.get("ext"):
        out.append("external")
    if str(ref.get("unit_type") or "").startswith(("Table", "Column")):
        out.append("table-or-column")
    if "「" in ctx or "」" in ctx:
        out.append("quoted-text")
    if VERSIONED_RE.search(ctx) or ref.get("versioned_outdated"):
        out.append("versioned-marker")
    if OLD_STYLE_RE.search(ctx):
        out.append("old-orthography")
    if OMITTED_ITEM_RE.search(ctx):
        out.append("omitted-item-enumeration")
    if SUFFIX_LONGTAIL_RE.search(ctx):
        out.append("suffix-longtail")
    if str(ref.get("dst_namespace") or "") == "suppl":
        out.append("supplement")
    if not out:
        out.append("plain")
    return out


def main() -> int:
    clusters: dict[tuple, dict] = {}
    total = 0
    with (RESULTS / "faults.csv").open(encoding="utf-8") as f:
        for row in csv.DictReader(f):
            total += 1
            ref = json.loads(row["ref"])
            src_key = str(ref.get("src_key") or "")
            key = (
                row["kind"],
                row["law"],
                src_key,
                str(ref.get("ext") or ""),
                str(ref.get("structural_path") or ""),
            )
            slot = clusters.setdefault(key, {
                "kind": row["kind"],
                "law": row["law"],
                "law_id": row["law_id"],
                "src_key": src_key,
                "ext": str(ref.get("ext") or ""),
                "structural_path": str(ref.get("structural_path") or ""),
                "count": 0,
                "failure_levels": Counter(),
                "ref_kinds": Counter(),
                "relative_types": Counter(),
                "unit_types": Counter(),
                "dst_keys": Counter(),
                "signatures": Counter(),
                "samples": [],
            })
            slot["count"] += 1
            slot["failure_levels"][failure_level(ref)] += 1
            slot["ref_kinds"][str(ref.get("kind") or "")] += 1
            if ref.get("type"):
                slot["relative_types"][str(ref.get("type"))] += 1
            slot["unit_types"][str(ref.get("unit_type") or "")] += 1
            slot["dst_keys"][str(ref.get("dst_key") or "")] += 1
            for sig in signatures(row, ref):
                slot["signatures"][sig] += 1
            if len(slot["samples"]) < 3:
                slot["samples"].append({
                    "ctx": str(ref.get("ctx") or ""),
                    "dst_key": str(ref.get("dst_key") or ""),
                    "para": int(ref.get("para") or 0),
                    "item": int(ref.get("item") or 0),
                    "failure_level": failure_level(ref),
                })

    ordered = sorted(clusters.values(), key=lambda c: (-c["count"], c["law"], c["structural_path"]))
    serializable = []
    for rank, cluster in enumerate(ordered, 1):
        item = dict(cluster)
        item["rank"] = rank
        for key in ("failure_levels", "ref_kinds", "relative_types", "unit_types", "dst_keys", "signatures"):
            item[key] = dict(item[key].most_common())
        serializable.append(item)
    payload = {
        "description": "Phase 6 pre-implementation clustering of results/faults.csv by kind/law/src article/ext/structural_path",
        "total_faults": total,
        "cluster_count": len(serializable),
        "top100_count": sum(c["count"] for c in serializable[:100]),
        "clusters": serializable,
    }
    (CONSULT / "phase6-clusters-before.json").write_text(
        json.dumps(payload, ensure_ascii=False, indent=1) + "\n", encoding="utf-8"
    )

    lines = [
        "# Phase 6 pre-implementation fault clusters",
        "",
        f"total faults: {total}",
        f"clusters: {len(serializable)}",
        f"top100 coverage: {payload['top100_count']} rows",
        "",
        "| rank | count | kind | law | src | ext | structural_path | signatures | sample ctx |",
        "|---|---:|---|---|---|---|---|---|---|",
    ]
    for c in serializable[:100]:
        sample = str(c["samples"][0]["ctx"] if c["samples"] else "").replace("|", "\\|")
        sig = ",".join(f"{k}:{v}" for k, v in list(c["signatures"].items())[:4]).replace("|", "\\|")
        lines.append(
            f"| {c['rank']} | {c['count']} | {c['kind']} | {c['law']} | {c['src_key']} | {c['ext']} | {c['structural_path']} | {sig} | {sample} |"
        )
    (CONSULT / "phase6-clusters-before.md").write_text("\n".join(lines) + "\n", encoding="utf-8")
    print(json.dumps({"total_faults": total, "clusters": len(serializable), "top100_count": payload["top100_count"]}, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    sys.exit(main())
