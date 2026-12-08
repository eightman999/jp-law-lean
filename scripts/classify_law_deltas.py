"""Phase 0 baseline と現行 faults.csv の法令別差分へ signature ベースの類型ラベルを付ける。"""
from __future__ import annotations

import csv
import json
from collections import Counter
from pathlib import Path
import re

ROOT = Path(__file__).resolve().parents[1]
OUT_JSON = ROOT / "consult" / "law-delta-labels-phase0-1.json"
OUT_MD = ROOT / "consult" / "law-delta-labels-phase0-1.md"
KINDS = ("internal-dangling", "relative-dangling", "external-bad")


def signature_names(ctx: str, ext: str, unresolvable: bool) -> list[str]:
    names: list[str] = []
    if "同令第" in ctx:
        names.append("同令")
    if re.search(r"第[〇零一二三四五六七八九十百千0-9]+条の[〇零一二三四五六七八九十百千0-9]+の[〇零一二三四五六七八九十百千0-9]+", ctx):
        names.append("孫枝番")
    if "附則第" in ctx:
        names.append("附則")
    if re.search(r"から第[〇零一二三四五六七八九十百千0-9]+条", ctx):
        names.append("range")
    if re.search(r"[項号]第[〇零一二三四五六七八九十百千0-9]+条", ctx):
        names.append("項号直後")
    if re.search(r"旧法|改正前|従前の例", ctx):
        names.append("旧法")
    if ext.endswith("令"):
        names.append("令宛先")
    if unresolvable:
        names.append("unresolvable")
    return names


def read_rows(paths: list[Path]) -> dict[str, dict[str, Counter]]:
    data: dict[str, dict[str, Counter]] = {}
    for path in paths:
        with open(path, encoding="utf-8") as file:
            for row in csv.DictReader(file):
                ref = json.loads(row["ref"])
                law = row["law"]
                entry = data.setdefault(law, {"kind": Counter(), "signature": Counter()})
                entry["kind"][row["kind"]] += 1
                for name in signature_names(str(ref.get("ctx") or ""), str(ref.get("ext") or ""), bool(ref.get("unresolvable"))):
                    entry["signature"][name] += 1
    return data


def labels_for(law: str, before: dict[str, Counter], after: dict[str, Counter], delta: int) -> list[str]:
    labels: list[str] = []
    before_sig = before["signature"]
    after_sig = after["signature"]
    before_kind = before["kind"]
    after_kind = after["kind"]
    reduced_signatures = {
        name: before_sig[name] - after_sig[name]
        for name in set(before_sig) | set(after_sig)
        if before_sig[name] - after_sig[name] > 0
    }
    increased_signatures = {
        name: after_sig[name] - before_sig[name]
        for name in set(before_sig) | set(after_sig)
        if after_sig[name] - before_sig[name] > 0
    }
    if delta < 0:
        if reduced_signatures.get("同令"):
            labels.append("同令解決による減少")
        if after_sig.get("令宛先") or reduced_signatures.get("同令"):
            labels.append("施行令・政令の外部参照化")
        if reduced_signatures.get("孫枝番"):
            labels.append("孫枝番参照の外部化による減少")
        if reduced_signatures.get("range"):
            labels.append("range参照の外部化による減少")
        if reduced_signatures.get("項号直後"):
            labels.append("項号直後参照の外部化による減少")
        if not labels:
            labels.append("法令名・alias解決による減少")
    elif delta > 0:
        if after_kind["external-bad"] > before_kind["external-bad"]:
            labels.append("外部参照の可視化による増加")
        if after_kind["internal-dangling"] > before_kind["internal-dangling"]:
            labels.append("内部dangling増加(要audit)")
        if after_kind["relative-dangling"] > before_kind["relative-dangling"]:
            labels.append("相対dangling増加(要audit)")
        if increased_signatures:
            major = sorted(increased_signatures, key=increased_signatures.get, reverse=True)[:2]
            labels.extend(f"残存/増加signature:{name}" for name in major)
        if not labels:
            labels.append("要個別調査の増加")
    else:
        labels.append("件数不変")
    return labels


def main() -> int:
    before_paths = sorted((ROOT / "results" / "faults").glob("faults-*.csv"))
    before = read_rows(before_paths)
    after = read_rows([ROOT / "results" / "faults.csv"])
    rows = []
    for law in sorted(set(before) | set(after)):
        b = before.get(law, {"kind": Counter(), "signature": Counter()})
        a = after.get(law, {"kind": Counter(), "signature": Counter()})
        b_total = sum(b["kind"].values())
        a_total = sum(a["kind"].values())
        delta = a_total - b_total
        if delta == 0:
            continue
        rows.append({
            "law": law,
            "before": b_total,
            "after": a_total,
            "delta": delta,
            "labels": labels_for(law, b, a, delta),
            "before_by_kind": {kind: b["kind"][kind] for kind in KINDS},
            "after_by_kind": {kind: a["kind"][kind] for kind in KINDS},
            "before_signatures": dict(b["signature"]),
            "after_signatures": dict(a["signature"]),
        })
    rows.sort(key=lambda row: (row["delta"], row["law"]))
    payload = {
        "note": "signature は fault row ctx に対する heuristic で排他ではない。法令名解決で fault から消えた参照は after に残らないため、減少側の label は dominant-signature による分類である。",
        "changed_laws": len(rows),
        "reduced_laws": sum(row["delta"] < 0 for row in rows),
        "increased_laws": sum(row["delta"] > 0 for row in rows),
        "rows": rows,
    }
    OUT_JSON.write_text(json.dumps(payload, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    with OUT_MD.open("w", encoding="utf-8") as file:
        file.write("# Phase 0-1 法令別 fault 差分ラベル\n\n")
        file.write(payload["note"] + "\n\n")
        file.write(f"changed laws: {payload['changed_laws']} / reduced: {payload['reduced_laws']} / increased: {payload['increased_laws']}\n\n")
        file.write("| 法令 | before | after | delta | labels |\n|---|---:|---:|---:|---|\n")
        for row in rows:
            law = row["law"].replace("|", "\\|")
            labels = "<br>".join(row["labels"]).replace("|", "\\|")
            file.write(f"| {law} | {row['before']} | {row['after']} | {row['delta']} | {labels} |\n")
    print(json.dumps({key: payload[key] for key in ("changed_laws", "reduced_laws", "increased_laws")}, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
