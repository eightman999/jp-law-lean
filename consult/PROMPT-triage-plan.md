# 相談: jp-law-lean 全法令チェックの fault triage 計画 (算段)

あなたは計画立案の相談役です。実装はしません。成果物は計画書 1 本だけです。

## リポジトリの現状 (作業ディレクトリ = この repo)

- 日本の法令 (e-Gov 法令API v2) から条文参照を抽出し、参照先の条・項・号の
  存在を Lean 4 で証明するツール。抽出器は `src/jp_law_lean/`
  (parse.py / extract.py / lean_gen.py / lint.py / cli.py)。
- 六法+電子署名法+会社法施行令・施行規則は精密に検証済みで、dangling は
  刑事訴訟法の意図的な前方参照 2 件のみ (経緯は README.md / ROKUPO.md /
  ORDERS.md / LINT.md / RESULT.md)。
- 全法令スケール (SCALE.md が正本): 取得 9,582 本・248,573 条・参照
  1,237,691 件を一括チェック済み。raw fault は 145,117 件
  (internal-dangling 90,608 / relative-dangling 15,570 / external-bad 38,939)。
  fault の実データは `results/faults/faults-000.csv` 〜 `faults-009.csv`
  (列: law, law_id, kind, ref。ref は JSON で ctx=引用文脈を含む)。
  集計は `results/summary.json`、法令別は `results/per-law/*.json`
  (gitignore 対象だがローカルに存在する)。
- fault の集中先: 租税特別措置法施行規則 5,381・同施行令 4,112・
  地方自治法施行令 2,306。external-bad の宛先上位は租税特別措置法 6,123・
  法人税法 1,896・金融商品取引法 1,553。「同法」を ctx に含む fault は 2,857 件。
- 既知の切り分け類型 (SCALE.md 記載): 施行法の「同法」=親法、旧字体・
  旧仮名の明治期法令、実在の stale 参照。
- 参考にする完成形: Lexifina lean-us-law (米国)。fault を
  mechanical (機械検出) → reading (読み直しで確認) の二段で確定し、
  family 分類 (reference / numbering / wording / logic / outdated) で
  公開している。日本版も最終的にはその水準を目指す。

## やってほしいこと

`TRIAGE-PLAN.md` を repo ルートに新規作成し、次を具体的に書くこと:

1. **fault の実態調査**: results/faults/*.csv を実際にサンプリングして
   (kind 別・上位法令別に ctx を読む)、raw fault 145,117 件が
   どんな類型に分かれるかを、類型ごとの推定件数つきで示す。
   推定はサンプルに基づく根拠 (何件読んで何件がその類型だったか) を添える。
2. **抽出器の修正リスト**: 類型ごとに、extract.py / parse.py の
   どこをどう直せば解消するか、優先順位つきで。修正ごとの想定削減件数、
   回帰リスク (六法側の確定値を壊す危険) も書く。
3. **段階的な実行計画**: フェーズ分けし、各フェーズの完了ゲート
   (例: 六法+電子署名法+政令等の確定値が不変、unittest 全 pass、
   全件再チェックでの fault 減少量) を定義する。
4. **実在 fault の確定フロー**: 機械的に潰し切った後に残る候補を、
   Lexifina 流の「読み直し確認」で確定させる手順と、その規模感
   (何件くらいが人手/AI の読み直し対象になりそうか)。
5. **工数見積もりと未決事項**: フェーズごとの工数感と、着手前に
   オーナー (eightman) の判断が要る点を分けて書く。

## 制約 (厳守)

- 変更してよいのは `TRIAGE-PLAN.md` の新規作成だけ。コード、既存ドキュメント、
  results/ の中身は一切変更しない。
- git commit / push はしない。外部サービスへの送信もしない。
- `scripts/check_corpus.py` の全件実行はしない (重い)。サンプリングは
  既存の results/ と data/corpus/ (ローカルに存在する) の読み取りで済ませる。
- unittest の実行と、小さな Python 集計スクリプトの実行は可。
- 不確かな推定は「推定」と明記し、実測と混ぜない。
