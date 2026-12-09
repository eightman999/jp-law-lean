"""Phase 3 baseline と現行 per-law の参照種別件数差分へ類型ラベルを付ける。"""
from __future__ import annotations

import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT_JSON = ROOT / "consult" / "reference-delta-labels-phase3.json"
OUT_MD = ROOT / "consult" / "reference-delta-labels-phase3.md"
KEYS = ("internal_refs", "external_refs", "relative_refs")


def labels_for(di: int, de: int, dr: int) -> list[str]:
    labels: list[str] = []
    if di < 0 and de > 0:
        labels.append("internal-to-external(外部scope/宛先解決の可視化)")
    if di > 0 and de < 0:
        labels.append("external-to-internal(自法令参照としての再分類)")
    if di > 0 and de >= 0:
        labels.append("ordered keys range展開または枝番分離による内部参照増加")
    if de > 0 and di >= 0:
        labels.append("ordered keys range展開または外部宛先分離による外部参照増加")
    if di < 0 and de <= 0:
        labels.append("参照span/scope境界修正による参照数減少")
    if de < 0 and di <= 0 and not labels:
        labels.append("外部参照の内部化または重複解消")
    if dr < 0:
        labels.append("相対参照の解決改善またはexplicit参照への再分類")
    if dr > 0:
        labels.append("相対参照の可視化増加")
    return labels or ["件数変動(個別audit対象)"]


def main() -> int:
    baseline = json.loads((ROOT / "consult" / "baseline-phase3-law-metrics.json").read_text(encoding="utf-8"))["per_law"]
    rows = []
    totals_before = {key: 0 for key in KEYS}
    totals_after = {key: 0 for key in KEYS}
    for path in sorted((ROOT / "results" / "per-law").glob("*.json")):
        after = json.loads(path.read_text(encoding="utf-8"))
        law_id = after["law_id"]
        before = baseline.get(law_id)
        if not before:
            continue
        deltas = {key: after["counts"][key] - before["counts"][key] for key in KEYS}
        for key in KEYS:
            totals_before[key] += before["counts"][key]
            totals_after[key] += after["counts"][key]
        if any(deltas.values()):
            rows.append({
                "law_id": law_id,
                "law": after["title"],
                "before": before["counts"],
                "after": after["counts"],
                "delta": deltas,
                "labels": labels_for(deltas["internal_refs"], deltas["external_refs"], deltas["relative_refs"]),
            })
    rows.sort(key=lambda row: -max(abs(v) for v in row["delta"].values()))
    payload = {
        "note": "参照件数差分の label は causal proof ではなく、内部/外部/相対の増減方向と Phase 3 の変更点から付けた類型。fault 差分の label は law-delta-labels-phase3 を参照。",
        "changed_laws": len(rows),
        "totals": {
            key: {"before": totals_before[key], "after": totals_after[key], "delta": totals_after[key] - totals_before[key]}
            for key in KEYS
        },
        "rows": rows,
    }
    OUT_JSON.write_text(json.dumps(payload, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    with OUT_MD.open("w", encoding="utf-8") as file:
        file.write("# Phase 3 参照件数差分ラベル\n\n")
        file.write(payload["note"] + "\n\n")
        file.write(f"changed laws: {len(rows)}\n\n")
        file.write("| 法令 | internal Δ | external Δ | relative Δ | labels |\n|---|---:|---:|---:|---|\n")
        for row in rows[:100]:
            law = row["law"].replace("|", "\\|")
            labels = "<br>".join(row["labels"]).replace("|", "\\|")
            file.write(f"| {law} | {row['delta']['internal_refs']:+} | {row['delta']['external_refs']:+} | {row['delta']['relative_refs']:+} | {labels} |\n")
    print(json.dumps({"changed_laws": len(rows), "totals": payload["totals"]}, ensure_ascii=False))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
