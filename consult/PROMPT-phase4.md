# 実装委譲: TRIAGE-PLAN Phase 4 (附則 namespace と版依存参照の分離)

`TRIAGE-PLAN.md` の Phase 4 を実装してください。仕様は計画書 §2 の P4 と
§3 の Phase 4 の記述です。Phase 0〜3 は完了済みで、golden diff ハーネス、
法令名解決、構造単位抽出、多段枝番キーが前提になります。

**方針 (依頼者が承認済み)**: 附則は本則に混ぜず namespace を分離し、
一意に解ける附則だけを検証する。旧法・改正前・従前の例は fault では
なく versioned / outdated の別分類にする。この方針転換はオーナー
判断済みなので、その前提で実装してください。なお「outdated を公開
するか」の最終判断は後のフェーズに残すため、分類は分離するが
公開ポリシーには触れないこと。

## 現在の baseline (Phase 3 完了時点)

- 全件: 法令 9,582・条 248,573・参照 internal 399,573 / relative 246,706 /
  external 604,684 (照合済 568,651)
- fault 合計 88,637 (dangling_internal 64,128・dangling_relative 8,938・
  external_bad 15,571)。results/summary.json が正本。
- Phase 4 の開始前に、この状態を Phase 4 用 baseline として固定すること。

## 作業範囲 (P4)

- ブランチ `triage-phase4` で作業する (作成済み・checkout 済み)。
- 参照先を (law, namespace, article) にする。namespace は main / suppl
  (可能なら改正法番号つき附則も区別する)。
- `附則第X条` `法附則第X条` `同法附則第X条` を通常の第 X 条と区別する。
- 附則が複数ある場合は、文脈の改正法名・附則ラベル・AmendLawNum で
  一意なものだけ検証し、一意でないものは fault ではなく
  `unchecked-structural` に分類する。
- `旧法` `改正前X法` `従前の例によるX法` は現行版への参照として
  解決しない。版不明参照として分離し、versioned / outdated candidate
  に分類する。
- check_corpus.py の構造 index に附則構造も入れる。

## 不変条件 (ゲート)

1. `python3 -B -m unittest discover -s tests` が全件 pass (新規テスト含む)。
2. 六法・電子署名法・政令等の正しさ指標が不変: 六法の内部 dangling は
   刑訴の既知 2 件だけ、外部参照切れ 0、相対 dangling 0。電子署名法・
   会社法施行令はクリーン、会社法施行規則の dangling は旧令参照 1 件だけ。
   (六法の確定値は本則基準なので、附則の分離で本則側が変わらないこと。)
3. `附則第X条` が main article X の参照として出力されないこと。
4. `同法附則` が外部法令の附則 namespace つき参照、または
   structural unchecked に分類されること。
5. `旧法` `改正前` `従前の例` が external-bad ではなく
   versioned / outdated candidate に分類されること。
6. 再生成した六法・政令等の Lean ファイルは Lean 4.33.1 で
   コンパイル通過。
7. 参照総数や分類が変わる場合は、法令ごとの差分に類型ラベルを付けて
   結果 md に説明すること。再分類で fault から移った件数は、
   「検証できるようになったもの / unchecked-structural /
   versioned-outdated」の三分で内訳を示すこと。
8. フェーズ末に全件再チェックを 1 回 (キャッシュが新しい抽出器を反映
   すること)。期待: 8,000〜16,000 件が fault から正しく検証/別分類へ
   移る。hard gate: baseline 145,117 からの累計減少 55,000 件以上
   (fault 90,117 以下)。期待累計レンジは 60,000〜95,000 件減。

## 触らないもの

- Phase 5 以降 (相対参照の先行詞状態、長尾の正規化) には手を出さない。
  Phase 4 の過程で必要になった最小限の基盤変更は、理由を結果 md に
  書けば可。
- 既存ドキュメント (TRIAGE-PLAN.md 等) の内容変更はしない。
- git push はしない。コミットは節目ごとにブランチへ積むこと
  (実行環境の再起動に備えるため)。
- e-Gov API の再取得はしない (data/corpus/ のローカルデータを使う)。

## 成果物

- ブランチ `triage-phase4` 上のコミット。
- `consult/RESULT-phase4.md`: namespace モデルの定義、実装内容、
  ゲート結果、全件再チェックの before (Phase 3) / after (kind 別・
  再分類の三分内訳・上位法令の変化)、分類が変わった参照の差分説明、
  残った問題と Phase 5 への申し送り。
- results/faults/ の分割 CSV を新しい fault 件数で再生成し、
  results/summary.json と一致させること (scripts/split_faults.py)。
  再分類された参照が faults CSV からどう扱われるかも結果 md に
  明記すること。
