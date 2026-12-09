# reading confirmation pilot 結果

Phase 6 の mechanical freeze を受け、推奨パッケージ (2026-12-09
オーナー承認) に基づき candidate-real から層化抽出した 200 cases
(重複除き母集団 6,528 cases) で pilot を実施した。

- 一次読み: 200 件全件 (40 件 x 5 batch 並列)。
- 二次読み: blind 再判定 60 件 (一次 real の全 14 件 + その他 46 件)。
- rubric と packet の設計は consult/READING-PILOT.md。

## 一次読みの分布 (200 件)

| verdict | 件数 | 比率 |
|---|---|---|
| extractor | 127 | 63.5% |
| versioned | 51 | 25.5% |
| real | 14 | 7.0% |
| ambiguous | 8 | 4.0% |

extractor の内訳の大半は name-resolution: 準用・読替・列挙の文脈で
他法令の条を自法令や同名・類似名の法令へ誤帰属したもの。「同法」の
解決先違い (土地再評価法を金商法へ、担保附社債信託法を信託法へ等)
も複数。versioned は旧商法会社編・旧民法番号・改正で消えた条への
経過措置法令からの引用が中心。

## 一次/二次の一致

- 全体一致率: 50/60 = 83.3%。
- **一次 real の精度は低い: 14 件中、二次でも real は 6 件のみ
  (43%)**。残りは ambiguous 4、extractor 2、versioned 2 へ反転。
  反転理由は主に「現行での欠落は確認できるが、旧版での存在を
  corpus から排除できない」(P109・P119・P145 型) と「附則・読替
  規定として実在した」(P016 型)。
- 二重一致した confirmed-real は 6 件 (P002・P014・P069・P091・
  P121・P149)。pilot 標本では candidate-real の約 3%。
- 逆方向の反転は versioned -> real が 1 件のみで、一次は real を
  過大に数える方向に偏っている。

## 外挿

- candidate-real 6,528 cases に対し、単独読みの real は約 7%、
  二重確認できる real は約 3% (約 200 件規模) と推定される。
- つまり機械ラベルの candidate-real をそのまま「法令の参照ミス」
  として公開することはできない。reading confirmation は必須で、
  かつ公開は二重一致したものに限るべき、という設計前提が実測で
  裏づけられた。

## 本量産への含意 (提言)

1. **読みの前に抽出器をもう一段直す方が安い**。一次の 63.5% は
   法令名スコープの継承失敗 (準用・読替列挙の帰属) という単一の
   型に集中している。これを機械修正できれば candidate-real は
   大幅に縮み、reading の対象自体が減る。「Phase 7 = 法令名
   スコープ継承の修正」を先にやることを推奨する。
2. **packet の改修が量産の前提**: (a) 削除 placeholder 条を存在と
   表示しない (deleted フラグ反映)、(b) 対象法令の収録条数・最大
   条番号を併記 (corpus 収録が部分的な法令での誤判定防止)、
   (c) 引用文の文脈ウィンドウ拡大 (参照箇所と直前の法令名・略称
   定義を必ず含める)、(d) 近傍の条が空になる構造取得の失敗を
   packet 生成側で検出して注記する。
3. **rubric の明確化**: renumbered-same-law (extractor) と
   stale-renumbering (versioned) の境界は「内容が現行テキスト内に
   一意の対応先として残っていれば extractor、規定自体が消滅して
   いれば versioned」で運用可能 (batch-4 の作法)。削除条を端点と
   する範囲参照の扱いと、ambiguous の subcode は明文化が要る。
4. **量産の体制**: 一次読みは 40 件/batch の並列で wall-clock
   約 15 分/200 件だった。全量 10,207 clusters でも並列度を上げ
   れば時間は現実的だが、トークン消費は大きい。上記 1 の機械
   修正で対象を削ってから回すのが費用対効果で勝る。二次読みは
   real 全件 + 抜き取りを維持する。
