# reading confirmation pilot 設計

Phase 6 で mechanical freeze が成立した。次工程 reading confirmation の
本量産の前に、pilot 200 件で rubric・一致率・実コストを較正する。
オーナー承認済みの推奨パッケージ (2026-12-09) に基づく。

## 対象

- 母集団: mechanical label が `candidate-real` の 7,423 rows。
- pilot: 重複を除いた case から層化抽出で 200 件。
  層は kind (internal-dangling / external-bad) と法令種別。
- extractor-remaining の抜き取り監査と ambiguous は pilot の結果を
  見てから別途設計する (本 pilot には含めない)。

## 判定 rubric (一次・二次共通)

判定は現行施行テキスト (data/corpus の CurrentEnforced 版) を基準にする。
各 case に次のいずれか 1 つを付ける。

- `real`: 参照先が現行テキストに本当に存在しない。法令側の参照誤り
  候補。subcode: `article-missing` / `para-missing` / `item-missing` /
  `target-law-missing`。
- `extractor`: 正しく読めば現行テキスト内で解決する。抽出・解決側の
  誤り。subcode: `branch-article` (枝番条が実在) / `supplement`
  (附則側に実在) / `renumbered-same-law` (同一法令内の条ずれで
  対応先が一意) / `name-resolution` (法令名・略称の解決違い) /
  `other-reading`。
- `versioned`: 旧番号・旧法・改正前への参照で、歴史的には正しかった
  が現行番号とは合わないもの。subcode: `stale-renumbering`
  (他法令の改正で番号がずれた) / `old-law-reference`。
- `ambiguous`: 提示されたテキストと構造情報だけでは確定できない。

各判定に confidence (`high` / `medium` / `low`) と、根拠を 1〜2 行
(どの条・項・号を見てそう判断したか) を付ける。

### 判定の作法

- `real` は、対象法令の現行テキストで対象の条・項・号が欠けている
  ことを実際に確認した場合にだけ付ける。「見つけられなかった」では
  なく「条の一覧を見て無いことを確認した」と言える場合に限る。
- 枝番条・附則・同一法令内の対応先など、正当な読みで救える場合は
  `extractor` か `versioned` に寄せる。迷ったら `ambiguous`。
- 旧法の条番号引用 (例: 旧民法の番号) は、現行法に同番号が別内容で
  存在していても、文脈が旧法を指していれば `versioned`。

## 進め方

1. 一次読み: 200 件全件。batch 40 件 x 5。
2. 二次読み (別プロンプト・反証姿勢): 一次で `real` の全件と、
   それ以外の無作為 25%。
3. 集計: 一次/二次一致率、verdict 分布、confidence 分布、
   1 件あたりの所要 (agent 時間) を測り、本量産 (10,207 clusters)
   の回し方と公開基準への含意を結果 md にまとめる。

## 成果物

- `consult/reading-pilot/packets.jsonl`: 全 200 件の case packet。
- `consult/reading-pilot/batch-N.md`: 読み手用バッチ (N=1..5)。
- `consult/reading-pilot/verdicts-primary-batch-N.jsonl`
- `consult/reading-pilot/verdicts-secondary.jsonl`
- `consult/RESULT-reading-pilot.md`: 集計と本量産への提言。
