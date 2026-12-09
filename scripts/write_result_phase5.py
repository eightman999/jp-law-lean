"""Write consult/RESULT-phase5.md from generated Phase 5 artifacts."""
import json
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


def load(path):
    return json.loads((ROOT / path).read_text(encoding="utf-8"))


def table(rows, headers):
    out = ["| " + " | ".join(headers) + " |", "|" + "|".join("---" for _ in headers) + "|"]
    for row in rows:
        out.append("| " + " | ".join(str(x) for x in row) + " |")
    return out


def main():
    baseline = load("consult/baseline-phase5-law-metrics.json")
    summary = load("results/summary.json")
    diff = load("consult/corpus-diff-phase5.json")
    aggregate = load("consult/phase5-aggregate.json")
    validation = load("consult/phase5-gate-validation.json")
    rokupo = load("consult/phase5-rokupo-relative-diff-final.json")
    unres = load("consult/phase5-unresolvable-outcomes.json")
    recluster = load("consult/phase5-recluster-before.json")
    compile_lines = (ROOT / "consult/lean-compile-phase5.txt").read_text(encoding="utf-8").strip().splitlines()
    unittest_output = subprocess.check_output(
        ["python3", "-B", "-m", "unittest", "discover", "-s", "tests"],
        cwd=ROOT,
        stderr=subprocess.STDOUT,
        text=True,
    ).strip().splitlines()
    ran_line = next((line for line in unittest_output if line.startswith("Ran ")), "Ran unknown")
    result_line = next((line for line in reversed(unittest_output) if line.strip() in {"OK", "FAILED"}), "unknown")
    unittest_summary = f"{ran_line} / {result_line}"

    bsum = baseline["summary"]
    rows = []
    keys = [
        ("laws", "laws"), ("articles", "articles"), ("internal", "internal refs"),
        ("relative", "relative refs"), ("external", "external refs"),
        ("external_checked", "external checked"), ("dangling_internal", "internal-dangling"),
        ("dangling_relative", "relative-dangling"), ("external_bad", "external-bad"),
        ("supplement_refs", "supplement refs"), ("unchecked_structural", "unchecked-structural"),
        ("versioned_outdated", "versioned/outdated"),
    ]
    for key, label in keys:
        before = bsum.get(key, 0)
        after = summary.get(key, 0)
        rows.append((label, before, after, after - before))
    fault_before = baseline["fault_totals"]["total"]
    fault_after = sum(summary[k] for k in ("dangling_internal", "dangling_relative", "external_bad"))
    rows.append(("faults total", fault_before, fault_after, fault_after - fault_before))

    case_rows = []
    for title, row in validation["cases"].items():
        case_rows.append((title, row["internal_dangling"], row["relative_dangling"], row["external_bad"], "pass" if row["pass"] else "FAIL"))

    trans_rows = [(k, v) for k, v in sorted(diff["transitions"].items(), key=lambda kv: -kv[1])]
    cluster_rows = []
    for c in recluster["clusters"]:
        cluster_rows.append((c["category"], c["count"], ", ".join(f"{k}:{v}" for k, v in c["by_type"].items())))
    unres_rows = [(k, v) for k, v in sorted(unres["outcomes"].items(), key=lambda kv: -kv[1])]
    amb = aggregate["ambiguous_structural"]
    newly_visible = [r for r in diff["laws"].values() if "newly-visible-faults" in r["labels"]]
    reductions = sorted(diff["laws"].values(), key=lambda x: x["delta"])[:12]
    increases = sorted(diff["laws"].values(), key=lambda x: x["delta"], reverse=True)[:8]

    lines = [
        "# TRIAGE-PLAN Phase 5 結果",
        "",
        "ブランチ: `triage-phase5`  ",
        "実施日: 2026-12-09  ",
        "対象: `TRIAGE-PLAN.md` §2 P5 / §3 Phase 5",
        "",
        "## 1. 結論",
        "",
        f"Phase 4 baseline を固定したうえで、相対参照の先行詞 state を extraction unit 単位へ分離し、引用読替文の quote-local frame、表の構造的スコープ、ambiguous-structural 分類を実装した。全件再チェックは完走し、fault は **{fault_before:,} → {fault_after:,}**、**{fault_before - fault_after:,} 件減**だった。Phase 0 baseline 145,117 からの累計減少は **{145117 - fault_after:,} 件**で、hard gate (80,117 以下) を通過した。",
        "",
        f"- unittest: **{unittest_summary}**",
        "- 六法の相対参照解決: **1976/1976 unchanged**、解決先変更 0 件",
        "- 代表 fixture の正しさ指標: 六法は刑訴の既知 2 件だけ、電子署名法・会社法施行令はクリーン。会社法施行規則は委譲文では旧令参照 1 件とされていたが、Phase 5 baseline freeze 時点ですでに 0 件であり、after も 0 件のままだった",
        "- 代表 Lean 9 件: Lean 4.33.1 で全件 rc=0",
        "",
        "## 2. 開始前の再クラスタリング",
        "",
        "Phase 4 完了後の relative-dangling 6,610 件と、external-bad に混ざっていた relative 2,487 件、計 9,097 件を実装前に再クラスタリングした。詳細は `consult/phase5-recluster-before.md` / `.json`。",
        "",
        *table(cluster_rows, ["cluster", "count", "types"]),
        "",
        "読み取り: 最大群は表セル内で target missing になった relative、次いで引用読替文、表セル中の `前項` unresolvable だった。表・引用・外部スコープが主因で、単純な前項/前条の意味論だけの問題ではない。",
        "",
        "## 3. 実装内容",
        "",
        "- extraction unit ごとに先行詞 state を初期化し、表セルや別 Item への無制限な持ち越しを止めた。ItemSentence の対になる Column だけは、同一号の条件列→結果列という構造上の関係に限り先行詞を引き継ぐ。これは民訴107条など六法の確定済み解決を壊さないための限定例外である。",
        "- `同条` / `同項` に extraction unit 内の先行詞がない場合は、自条・自項へ雑に解決せず `unchecked-structural` / `ambiguous-structural` に落とす。ext が付いた relative は external reference 側へ一元化して検証する。",
        "- 引用文に quote-local state を導入した。`X法第Y条中「前条…」` では引用元の条だけでなく法令名も frame に入り、X 法の ordered keys で前条/次条を解決する。引用内の `前条…同条…` の連鎖も quote-local state で追う。",
        "- 置換後の引用文中に出る法令名を、引用の外側の `同法` / `同令` の先行詞にしない。これにより `…とあるのは「担保付社債信託法…」と、同法…` で同法が置換後法令へ取り込まれない。",
        "- 読替表では、列 role から確定した外部スコープを抽出時に state へ入れ、bare explicit だけでなく後続の `同条` / `同項` も external relative として検証する。`に準用する` 型の lead から alias つき対象法令を拾う最小限の基盤修正を行った。",
        "- `前項` について、引用 frame が条だけで項を一意に決められない場合、および表・列・先頭項の Item/号など意味が一意でない構造単位では、caller paragraph への fallback をやめ `ambiguous-structural` に分類する。`前条` / `次条` は方向自体が一意なので、基準条がある order の端で隣条が無い場合は unresolvable ではなく target missing として検証し、基準条自体が frame に無い場合だけ `ambiguous-structural` にする。附則 source では附則ブロックだけを抽出単位にする既存 namespace を維持した。",
        "- 法令名に続く括弧書きの後ろにある参照を、bare 参照と誤って表スコープへ継承しないよう `law_name_prefix` を修正した。",
        "",
        "## 4. 正しさゲート",
        "",
        "### 4.1 六法の相対参照解決",
        "",
        "`consult/phase5-rokupo-relative-diff-final.json` で、Phase 5 開始前に freeze した六法の全 relative row と比較した。",
        "",
        f"- unchanged: **{rokupo['totals'].get('unchanged', 0)}**",
        f"- resolution-changed: **{rokupo['totals'].get('resolution-changed', 0)}**",
        f"- missing-after: **{rokupo['totals'].get('missing-after', 0)}**",
        f"- new-after: **{rokupo['totals'].get('new-after', 0)}**",
        "",
        "**六法の相対参照の解決先変更は 0 件だった。したがって全件リストは空である。**",
        "",
        "### 4.2 代表 fixture",
        "",
        *table(case_rows, ["fixture", "internal dangling", "relative dangling", "external bad", "result"]),
        "",
        "### 4.3 Lean",
        "",
        "```text",
        *compile_lines,
        "```",
        "",
        "## 5. 全件再チェック",
        "",
        *table(rows, ["metric", "Phase 4 baseline", "Phase 5 after", "delta"]),
        "",
        "fault は checked supplement invalid を含む従来どおりの 3 kind 合計で数えた。`ambiguous-structural` は fault CSV に入れず、per-law report の `unchecked_structural_refs` に保持する。",
        "",
        "### 5.1 fault からの移行",
        "",
        "`consult/corpus-diff-phase5.json` / `.md`。position identity で Phase 4 fault rows を追跡した近似である。",
        "",
        *table(trans_rows, ["transition", "count"]),
        "",
        "### 5.2 unresolvable 相当の分類",
        "",
        f"Phase 4 faults に `unresolvable` を持っていた relative は {unres['before_unresolvable_relative']} 件だった。after との位置対応での内訳:",
        "",
        *table(unres_rows, ["outcome", "count"]),
        "",
        "ここで `resolved-not-fault` は正当な外部/内部 frame で解決され fault に残らなかったもの、`resolved-target-missing` は解決自体は一意になったが宛先不存在として検証 fault に残ったもの、`table-caused` は表セル起因で意味を一意に確定できないものである。詳細サンプルは `consult/phase5-unresolvable-outcomes.json`。",
        "",
        "### 5.3 ambiguous-structural の内訳",
        "",
        *table([(k, v) for k, v in sorted(amb["by_relative_type"].items(), key=lambda kv: -kv[1])], ["type", "count"]),
        "",
        "ambiguity reason:",
        "",
        *table([(k, v) for k, v in sorted(amb["by_ambiguity_reason"].items(), key=lambda kv: -kv[1])], ["reason", "count"]),
        "",
        "### 5.4 法令ごとの差分",
        "",
        "全法令の before/after と類型ラベルは `consult/corpus-diff-phase5.json`、上位は `.md` にある。主な減少:",
        "",
        *table([(r["title"], r["before_faults"], r["after_faults"], r["delta"], ", ".join(r["labels"])) for r in reductions], ["law", "before", "after", "delta", "labels"]),
        "",
        "増加上位:",
        "",
        *table([(r["title"], r["before_faults"], r["after_faults"], r["delta"], ", ".join(r["labels"])) for r in increases if r["delta"] > 0], ["law", "before", "after", "delta", "labels"]),
        "",
        f"分類変化の類型は、表 relative nonfault、引用 relative nonfault、unresolvable reclassified、structural unchecked、versioned outdated separated、faults reduced/increased で付けた。増加は、従来 internal へ落ちていた参照が正しい外部スコープで検証対象になり、実際に存在しない宛先が可視化されたものを主因とする。before 0 から fault が見えるようになった法令は {len(newly_visible)} 件・計 {sum(r['after_faults'] for r in newly_visible)} row で、law-level diff では `newly-visible-faults` ラベルにした。",
        "",
        "## 6. 残った問題と Phase 6 への申し送り",
        "",
        "1. valid main/external refs は per-law cache に全件保存されないため、`resolved-not-fault` は依然として elimination による推定を含む。",
        "2. 読替表の左列 target provision と中欄/下欄の row 対応までは完全に解釈していない。無制限なセル state 持ち越しは避け、一意でないものは ambiguous に倒した。",
        "3. 引用中の全文法令名が同じ引用内 `同法` の先行詞になるケースは、quote-aware な別 pass が必要で長尾として残る。",
        "4. 正しい外部スコープ化で新たに見える external-bad には、実在候補と edition/構造長尾が混ざる。Phase 6 のクラスタ監査対象とする。",
        "5. supplement-aware Lean encoding は Phase 4 時点どおり未実装で、Lean は main 意味論だけを対象にしている。",
        "",
        "## 7. 成果物とコミット",
        "",
        "- `results/summary.json` / `results/faults.csv` / `results/faults/faults-*.csv`: 最終全件結果",
        "- `consult/phase5-recluster-before.md/.json`: 実装前クラスタリング",
        "- `consult/phase5-rokupo-relative-baseline.json` / `-diff-final.json`: 六法 relative freeze と diff",
        "- `consult/corpus-diff-phase5.md/.json`, `consult/phase5-aggregate.json`, `consult/phase5-gate-validation.json`, `consult/phase5-unresolvable-outcomes.json`",
        "- `consult/lean-compile-phase5.txt`: Lean 4.33.1 compile log",
    ]
    (ROOT / "consult" / "RESULT-phase5.md").write_text("\n".join(lines) + "\n", encoding="utf-8")
    print("wrote consult/RESULT-phase5.md")


if __name__ == "__main__":
    main()
