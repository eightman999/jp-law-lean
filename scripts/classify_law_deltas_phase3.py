"""Phase 2 完了時点 baseline と現行 faults.csv の法令別差分へ多段枝番・range 由来の類型ラベルを付ける。"""
from __future__ import annotations

import csv
import json
import re
from collections import Counter
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT_JSON = ROOT / "consult" / "law-delta-labels-phase3.json"
OUT_MD = ROOT / "consult" / "law-delta-labels-phase3.md"
KINDS = ("internal-dangling", "relative-dangling", "external-bad")
MULTI_STAGE = re.compile(r"第[〇零一二三四五六七八九十百千0-9]+条の[〇零一二三四五六七八九十百千0-9]+の[〇零一二三四五六七八九十百千0-9]+")


def signature_names(ref: dict) -> list[str]:
    ctx = str(ref.get("ctx") or "")
    ext = str(ref.get("ext") or "")
    names: list[str] = []
    if "同令第" in ctx:
        names.append("同令")
    if MULTI_STAGE.search(ctx):
        names.append("孫枝番")
    if "附則第" in ctx:
        names.append("附則")
    if re.search(r"から第[〇零一二三四五六七八九十百千0-9]+条", ctx):
        names.append("range")
    if re.search(r"旧法|改正前|従前の例", ctx):
        names.append("旧法")
    if ext.endswith("令"):
        names.append("令宛先")
    if ref.get("unresolvable"):
        names.append("unresolvable")
    if ref.get("unit_type"):
        names.append("unit:" + str(ref["unit_type"]))
    if ref.get("table_role"):
        names.append("table-role:" + str(ref["table_role"]))
    if "/表" in str(ref.get("structural_path") or ""):
        names.append("table-path")
    return names


def read_rows(paths: list[Path]) -> dict[str, dict[str, Counter]]:
    data: dict[str, dict[str, Counter]] = {}
    for path in paths:
        with open(path, encoding="utf-8") as file:
            for row in csv.DictReader(file):
                ref = json.loads(row["ref"])
                entry = data.setdefault(row["law"], {"kind": Counter(), "signature": Counter()})
                entry["kind"][row["kind"]] += 1
                for name in signature_names(ref):
                    entry["signature"][name] += 1
    return data


def labels_for(before: dict[str, Counter], after: dict[str, Counter], delta: int) -> list[str]:
    labels: list[str] = []
    bk, ak = before["kind"], after["kind"]
    bs, asig = before["signature"], after["signature"]
    reduced = {n: bs[n] - asig[n] for n in set(bs) | set(asig) if bs[n] - asig[n] > 0}
    increased = {n: asig[n] - bs[n] for n in set(bs) | set(asig) if asig[n] - bs[n] > 0}
    if delta < 0:
        if bk["internal-dangling"] - ak["internal-dangling"] > 0:
            labels.append("多段枝番key解決による内部dangling減少")
        if bk["external-bad"] - ak["external-bad"] > 0:
            labels.append("多段枝番key/ordered range解決によるexternal-bad減少")
        if reduced.get("孫枝番"):
            labels.append("孫枝番を含む参照のfull key化による減少")
        if reduced.get("range"):
            labels.append("ordered keys上のrange展開による減少")
        if reduced.get("同令"):
            labels.append("同令参照の解決改善による減少")
        if not labels:
            labels.append("多段枝番・range解決による減少")
    elif delta > 0:
        if ak["external-bad"] > bk["external-bad"]:
            labels.append("ordered range/枝番展開で外部参照が可視化された増加")
        if ak["internal-dangling"] > bk["internal-dangling"]:
            labels.append("内部dangling増加(range端点・枝番可視化の可能性,要audit)")
        if ak["relative-dangling"] > bk["relative-dangling"]:
            labels.append("相対dangling増加(要audit)")
        major = sorted(increased, key=increased.get, reverse=True)[:2]
        labels.extend(f"増加signature:{name}" for name in major)
        if not labels:
            labels.append("要個別調査の増加")
    else:
        labels.append("件数不変")
    return labels


def baseline_rows() -> dict[str, dict[str, Counter]]:
    snapshot = json.loads((ROOT / "consult" / "baseline-phase3-law-metrics.json").read_text(encoding="utf-8"))["faults_by_law"]
    return {
        law: {
            "kind": Counter(row.get("by_kind", {})),
            "signature": Counter(row.get("signatures", {})),
        }
        for law, row in snapshot.items()
    }


def main() -> int:
    before = baseline_rows()
    after = read_rows([ROOT / "results" / "faults.csv"])
    rows = []
    for law in sorted(set(before) | set(after)):
        b = before.get(law, {"kind": Counter(), "signature": Counter()})
        a = after.get(law, {"kind": Counter(), "signature": Counter()})
        bt, at = sum(b["kind"].values()), sum(a["kind"].values())
        if at == bt:
            continue
        rows.append({
            "law": law,
            "before": bt,
            "after": at,
            "delta": at - bt,
            "labels": labels_for(b, a, at - bt),
            "before_by_kind": {kind: b["kind"][kind] for kind in KINDS},
            "after_by_kind": {kind: a["kind"][kind] for kind in KINDS},
            "before_signatures": dict(b["signature"]),
            "after_signatures": dict(a["signature"]),
        })
    rows.sort(key=lambda row: (row["delta"], row["law"]))
    signature_before = Counter()
    signature_after = Counter()
    for entry in before.values():
        signature_before.update(entry["signature"])
    for entry in after.values():
        signature_after.update(entry["signature"])
    payload = {
        "note": "Phase 2 完了時点に固定した consult/baseline-phase3-law-metrics.json を before、現行 results/faults.csv を after とする（同名法令は baseline 作成時点で title 単位に集計済み）。signature は fault row の ctx/unit metadata に対する heuristic で排他ではない。",
        "changed_laws": len(rows),
        "reduced_laws": sum(row["delta"] < 0 for row in rows),
        "increased_laws": sum(row["delta"] > 0 for row in rows),
        "signature_totals": {
            name: {
                "before": signature_before[name],
                "after": signature_after[name],
                "delta": signature_after[name] - signature_before[name],
            }
            for name in sorted(set(signature_before) | set(signature_after))
        },
        "rows": rows,
    }
    OUT_JSON.write_text(json.dumps(payload, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    with OUT_MD.open("w", encoding="utf-8") as file:
        file.write("# Phase 3 法令別 fault 差分ラベル\n\n")
        file.write(payload["note"] + "\n\n")
        file.write(f"changed laws: {payload['changed_laws']} / reduced: {payload['reduced_laws']} / increased: {payload['increased_laws']}\n\n")
        file.write("| 法令 | before | after | delta | labels |\n|---|---:|---:|---:|---|\n")
        for row in rows:
            law = row["law"].replace("|", "\\|")
            labels = "<br>".join(row["labels"]).replace("|", "\\|")
            file.write(f"| {law} | {row['before']} | {row['after']} | {row['delta']} | {labels} |\n")
    print(json.dumps({k: payload[k] for k in ("changed_laws", "reduced_laws", "increased_laws")}, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
