"""Summarize Phase 6 mechanical labels into reading-confirmation workload estimates."""
from __future__ import annotations

import csv
import json
import sys
from collections import Counter, defaultdict
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
RESULTS = ROOT / "results"
CONSULT = ROOT / "consult"
READING_LABELS = {"candidate-real", "ambiguous"}


def scenario_for(raw: int, clusters: int) -> str:
    if raw <= 20_000 and clusters <= 7_000:
        return "楽観"
    if raw <= 45_000 and clusters <= 14_000:
        return "base"
    return "保守"


def main() -> int:
    labels_path = RESULTS / "faults-mechanical-labels.csv"
    counts = Counter()
    reasons = Counter()
    clusters = {}
    cluster_labels = defaultdict(Counter)
    rows = 0
    with labels_path.open(encoding="utf-8") as f:
        for row in csv.DictReader(f):
            rows += 1
            label = row["mechanical_label"]
            counts[label] += 1
            reasons[(label, row["label_reason"])] += 1
            if label in READING_LABELS:
                ref = json.loads(row["ref"])
                key = (row["kind"], row["law"], str(ref.get("src_key") or ""), str(ref.get("ext") or ""), str(ref.get("structural_path") or ""))
                clusters[key] = row
                cluster_labels[key][label] += 1
    cluster_count = len(clusters)
    raw_pool = counts["candidate-real"] + counts["ambiguous"]
    scenario = scenario_for(raw_pool, cluster_count)
    dominant = Counter()
    for key, counter in cluster_labels.items():
        dominant[counter.most_common(1)[0][0]] += 1
    payload = {
        "rows": rows,
        "label_counts": dict(counts),
        "label_reason_counts": [
            {"label": label, "reason": reason, "count": count}
            for (label, reason), count in sorted(reasons.items(), key=lambda x: (-x[1], x[0]))
        ],
        "reading_pool": {
            "raw_rows": raw_pool,
            "dedup_clusters": cluster_count,
            "dominant_cluster_labels": dict(dominant),
            "scenario": scenario,
            "scenario_thresholds": {
                "楽観": {"raw_rows": "10,000-20,000", "clusters": "3,000-7,000"},
                "base": {"raw_rows": "25,000-45,000", "clusters": "6,000-14,000"},
                "保守": {"raw_rows": "55,000-70,000", "clusters": "15,000-25,000"},
            },
            "effort_note": "TRIAGE-PLAN §4/§5 の base 6,000-14,000 クラスタ=15-40 人日を線形化すると、AI 一次読み+監査は概ね 2.5-3 人日/1,000 クラスタ。confirmed 上位と uncertain の人/オーナー読みは別途 1,000-3,000 クラスタ。",
        },
    }
    (CONSULT / "phase6-reading-estimate.json").write_text(json.dumps(payload, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(json.dumps(payload["reading_pool"] | {"label_counts": dict(counts)}, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    sys.exit(main())
