# TRIAGE-PLAN Phase 0 + Phase 1 結果

ブランチ: `triage-phase0-1`  
実施日: 2025-12-09  
対象: `TRIAGE-PLAN.md` §2 P1 および §3 Phase 0 / Phase 1

## 1. 結論

Phase 0 の baseline freeze / golden diff ハーネスと、Phase 1 のコーパス語彙ベース法令名解決を実装した。最終ゲートはすべて通過した。

- unittest: **25/25 pass**
- 代表法令の golden 正しさ不変条件: **すべて維持**
- Lean 4.33.1 コンパイル: 再生成した 9 件すべて **pass**
- 全件再チェック: faults **145,117 → 110,627**、**34,490 件減**
  - 計画の期待値 25,000〜45,000 件減の範囲内
  - 最低ライン 20,000 件減も達成
- 外部参照 checked: **497,264 → 550,580** (**+53,316**)
- 外部 unchecked: **64,465 → 39,463** (**-25,002**)
- `ext` が `令` で終わる fault 行: **0 → 3,389**。施行令・政令・省令が従来の内部参照や unchecked ではなく、外部法令の宛先として可視化された。

全件再チェックは最終版 extractor に対して `results/per-law/` cache を再利用しないよう、次を実行した。

```sh
python3 scripts/check_corpus.py --skip-index --refresh
```

所要時間はログ上約 400 秒だった。

## 2. Phase 0 で固定したもの

### 2.1 baseline

`tests/golden/baseline-phase0.json` に、現行 `results/summary.json` と fault 集計を固定した。

baseline:

| 指標 | 件数 |
|---|---:|
| laws | 9,582 |
| articles | 248,573 |
| internal refs | 424,187 |
| relative refs | 251,775 |
| external refs | 561,729 |
| external checked | 497,264 |
| external-bad | 38,939 |
| internal-dangling | 90,608 |
| relative-dangling | 15,570 |
| faults total | 145,117 |

failure level 別 baseline:

| kind | article | paragraph | item |
|---|---:|---:|---:|
| internal-dangling | 72,610 | 11,379 | 6,619 |
| relative-dangling | 6,644 | 5,660 | 3,266 |
| external-bad | 22,780 | 8,855 | 7,304 |

### 2.2 golden diff ハーネス

`scripts/golden_diff.py` は代表法令の report を再生成し、golden report と参照単位で比較する。単なる件数比較ではなく、引用元条・項、宛先条・枝番・項・号、ctx をキーにそろえ、次の label を付ける。

- `external-target-changed`
- `internal-to-external`
- `external-to-internal`
- `internal-target-changed`
- `relative-target-changed`
- `internal-or-external-added/removed`
- `relative-added/removed`

JSON の全差分は `consult/golden-diff-phase0-1.json` に保存した。

## 3. Phase 1 の実装内容

### 3.1 コーパス語彙ベースの法令名検出

`src/jp_law_lean/extract.py` に、法令名 suffix regex だけに頼らない検出を実装した。

- corpus title 語彙を Aho-Corasick で検索する `_vocabulary_law_spans` を追加。
- 重複候補は最長一致を優先。
- 語彙一致を authoritative とし、それと重なる legacy regex 候補は捨てる。
- `会社法` が `会社法施行令` / `会社法施行規則` / `会社法の施行に伴う…` の prefix として誤発火しないよう、後続文字列による continuation guard を追加。
- 読点を含む正式名 (`社債、株式等の振替に関する法律`) をそのまま語彙一致させる。
- corpus に存在しない最高裁判所規則等は legacy fallback で unchecked external として残すが、corpus 語彙を上書きしない。

### 3.2 施行令・政令・省令・規則

`施行令` / `政令` / `省令` / `規則` で終わる正式名を外部法令宛先として検出できるようにした。`check_corpus.py` 側でも corpus title preselection と同じ語彙を使うため、代表法令と全件チェックで候補解決が矛盾しない。

### 3.3 略称 alias

`以下「法」という` / `以下「令」という` / `以下「施行令」という` などの定義を抽出し、参照中の `法第…` / `令第…` / `施行令第…` を定義された正式名に解決する。

重要な補正:

- alias は長いものから試す。
- corpus 語彙で確定した正式名の内部では alias を発火させない。
- alias は legacy fallback 候補より優先する。
- 条号・項号・号番号の断片、item heading の漢数字、`十一設立時取締役法` のような見出し断片を alias と誤認しない。
- 略称 key が external law データに登録されていても、出力 `ext` は canonical title に正規化する。これにより、例えば `入管法` と `出入国管理及び難民認定法` が別々の Lean table に分裂しない。
- 親法が現行 corpus に無い場合でも、略称定義の宛先を内部参照へ落とさず unchecked external として保持する。例: `農業災害補償法…以下「法」`。
- 法令番号の括弧内にある `昭和二十二年法律` や `平成十七年法律` を法令名と誤認しない。

### 3.4 同法・同令

- `同法` / `同令` は、同じ条内で直前に明示された法令を先行詞にする。
- `同令` は直前の政令・施行令に解決する。
- 同条内に先行詞がない場合は、定義済み alias の `令` または `施行令` に fallback する。

## 4. テストと正しさゲート

### 4.1 unittest

```sh
python3 -B -m unittest discover -s tests
```

結果: **25 tests, OK**

Phase 1 の最小ケースとして、少なくとも以下を直接テストした。

- 施行令フルネーム: `所得税法施行令（昭和四十年政令第九十六号）第四条第一項`
- bare 施行令名: `関税法施行令第九条の二第一項`
- alias: `社会福祉法施行令（以下「令」という。）` の後の `令第二条`
- 同令: `所得税法施行令第四条及び同令第五条`
- 同令 fallback: alias `施行令` だけが先行する場合の `同令第二条`
- 読点入り法律名: `社債、株式等の振替に関する法律第五十八条第一項`
- corpus に無い親法の alias を internal に落とさないこと
- external law に alias key があっても canonical title を出力すること

### 4.2 代表法令の不変条件

| 法令 | internal dangling | relative dangling | external bad | 結果 |
|---|---:|---:|---:|---|
| 電子署名及び認証業務に関する法律 | 0 | 0 | 0 / external 4 refs | pass |
| 日本国憲法 | 0 | 0 | 0 | pass |
| 民法 | 0 | 0 | 0 | pass |
| 商法 | 0 | 0 | 0 | pass |
| 刑法 | 0 | 0 | 0 | pass |
| 民事訴訟法 | 0 | 0 | 0 | pass |
| 刑事訴訟法 | 2 | 0 | 0 | pass |
| 会社法施行令 | 0 | 0 | 0 | pass |
| 会社法施行規則 | 1 | 0 | 0 | pass |

刑事訴訟法の 2 件は既知の意図的 forward reference のみ:

- 第96条第7項 → 第98条の17第1項第2号
- 第98条の4第2項 → 第98条の18第3項

会社法施行規則の 1 件は既知の旧会社法施行令参照。

## 5. golden の参照差分

`external-target-changed` だけが残り、`internal-to-external` / `external-to-internal` の分類変更は 0 件。参照総数・内部参照数・relative 数も代表法令では変わっていない。差分は 28 件で、すべて target 文字列の正式名化である。

| 法令 | 件数 | before → after | 説明 |
|---|---:|---|---|
| 民事訴訟法 | 1 | `株式等の振替に関する法律` → `社債、株式等の振替に関する法律` | 読点を含む corpus 正式名を最長一致。宛先 law id は同一で、存在確認結果は変わらない。 |
| 刑事訴訟法 | 25 | `児童ポルノに係る行為等の規制及び処罰並びに児童の保護等に関する法律` → `児童買春、児童ポルノに係る行為等の規制及び処罰並びに児童の保護等に関する法律` | 改正後の正式題名を corpus 語彙から採用。25 件とも同一類型。 |
| 刑事訴訟法 | 1 | `難民認定法` → `出入国管理及び難民認定法` | 長い正式名の suffix 部分ではなく corpus 正式名全体に解決。 |
| 刑事訴訟法 | 1 | `組織的犯罪処罰法` → `組織的な犯罪の処罰及び犯罪収益の規制等に関する法律` | alias/通称 key を canonical title に正規化。同一 ExternalLaw なので存在確認は不変。 |

`入管法` や `組織的犯罪処罰法` の略称 key は external data 上に残るが、抽出結果の `ext` は canonical title に統一した。これは Lean 生成時に同じ法令が複数 table に分かれるのを防ぐためである。

なお、会社法施行規則の external unchecked 91 件は golden 時点でも残っている表形式・項号断片由来の既存ノイズであり、Phase 1 では増減させなかった。これは Phase 2 の表構造化で扱う。

## 6. Lean 4.33.1 コンパイル

再生成対象 9 件を `leanprover/lean4:v4.33.1` でコンパイルした。結果はすべて exit code 0。

- `DenshiShomei.lean`
- `lean/Kenpo.lean`
- `lean/Minpo.lean`
- `lean/Shoho.lean`
- `lean/Keiho.lean`
- `lean/Minso.lean`
- `lean/Keiso.lean`
- `lean/KaishahoSeirei.lean`
- `lean/KaishahoKisoku.lean`

実際に内容が変わったのは `lean/Minso.lean` と `lean/Keiso.lean` で、変更内容は主に canonical title への統一である。

- 民事訴訟法: `株式等の振替に関する法律` table が `社債、株式等の振替に関する法律` table になる。
- 刑事訴訟法: `入管法` / `組織的犯罪処罰法` の duplicate table が canonical title table に統合される。
- 刑事訴訟法: 児童買春・児童ポルノ法の table 名が正式題名になる。

## 7. 全件再チェック before/after

### 7.1 総数

| 指標 | before | after | delta |
|---|---:|---:|---:|
| laws | 9,582 | 9,582 | 0 |
| articles | 248,573 | 248,573 | 0 |
| internal refs | 424,187 | 399,219 | -24,968 |
| relative refs | 251,775 | 248,429 | -3,346 |
| external refs | 561,729 | 590,043 | +28,314 |
| external checked | 497,264 | 550,580 | +53,316 |
| external unchecked | 64,465 | 39,463 | -25,002 |
| external-bad | 38,939 | 23,327 | -15,612 |
| internal-dangling | 90,608 | 74,326 | -16,282 |
| relative-dangling | 15,570 | 12,974 | -2,596 |
| faults total | 145,117 | 110,627 | **-34,490** |

internal/relative の減少と external の増加は、参照消失ではなく分類変更である。従来は親法参照と誤って内部化していた施行令・省令参照や、語彙未検出で unchecked だった外部参照が、正式な外部参照として数えられるようになった。

### 7.2 fault failure level

| kind | level | before | after | delta |
|---|---|---:|---:|---:|
| internal-dangling | article | 72,610 | 60,658 | -11,952 |
| internal-dangling | paragraph | 11,379 | 9,190 | -2,189 |
| internal-dangling | item | 6,619 | 4,478 | -2,141 |
| relative-dangling | article | 6,644 | 4,907 | -1,737 |
| relative-dangling | paragraph | 5,660 | 5,152 | -508 |
| relative-dangling | item | 3,266 | 2,915 | -351 |
| external-bad | article | 22,780 | 11,395 | -11,385 |
| external-bad | paragraph | 8,855 | 7,758 | -1,097 |
| external-bad | item | 7,304 | 4,174 | -3,130 |

### 7.3 signature 別の変化

fault row の ctx に対する粗い signature 集計。1 行が複数 signature に該当し得るので排他分類ではない。

| signature | before | after | delta | 解釈 |
|---|---:|---:|---:|---|
| `同令第` | 2,698 | 796 | -1,902 | 同令が先行政令または `施行令` alias に解決されるようになった。 |
| 孫枝番風 `第X条のYのZ` | 10,326 | 7,071 | -3,255 | 法令名解決で外部化された分は減ったが、本体の孫枝番問題は Phase 2 以降。 |
| range (`から第X条`) | 4,658 | 3,991 | -667 | 一部は正しい外部参照へ移動。range 展開自体の問題は残る。 |
| `[項号]第X条` 無接続詞 | 9,510 | 9,350 | -160 | 表構造・読み替えに起因するため Phase 1 ではほぼ不変。 |
| `附則第` | 16,111 | 16,108 | -3 | 附則 namespace 未実装のためほぼ不変。 |
| `旧法/改正前/従前` | 3,737 | 3,699 | -38 | 旧法参照の作り替えは Phase 2 以降。 |
| `unresolvable` flag | 1,493 | 1,467 | -26 | Phase 1 の直接対象外。 |

### 7.4 法令別の大きな減少

| 法令 | before | after | delta |
|---|---:|---:|---:|
| 租税特別措置法施行規則 | 5,381 | 2,631 | -2,750 |
| 法人税法施行規則 | 2,019 | 536 | -1,483 |
| 所得税法施行規則 | 1,078 | 146 | -932 |
| 建築基準法施行規則 | 950 | 211 | -739 |
| 租税特別措置法施行令 | 4,112 | 3,480 | -632 |
| 危険物の規制に関する規則 | 677 | 91 | -586 |
| 廃棄物の処理及び清掃に関する法律施行規則 | 696 | 214 | -482 |
| 地方税法施行規則 | 876 | 418 | -458 |
| 地方自治法施行令 | 2,306 | 1,850 | -456 |
| 平成二十二年四月以降…健康保険法施行令等の臨時特例に関する政令 | 505 | 115 | -390 |

これらの減少は主に、施行規則中の `法` / `令` / `同令` が親法・施行令の外部参照として解決され、従来の internal dangling を脱したことによる。

### 7.5 after の上位 fault 法令

| 法令 | faults |
|---|---:|
| 租税特別措置法施行令 | 3,480 |
| 租税特別措置法施行規則 | 2,631 |
| 地方自治法施行令 | 1,850 |
| 公的年金制度の健全性及び信頼性の確保のための厚生年金保険法等の一部を改正する法律の施行に伴う経過措置に関する政令 | 1,709 |
| 被用者年金制度の一元化等を図るための…地方公務員等共済組合法による長期給付等に関する経過措置に関する政令 | 1,644 |
| 国民年金法等の一部を改正する法律の施行に伴う経過措置に関する政令 | 1,555 |
| 被用者年金制度の一元化等を図るための…厚生年金保険の保険給付等に関する経過措置に関する政令 | 1,444 |
| 被用者年金制度の一元化等を図るための…国家公務員共済組合法による長期給付等に関する経過措置に関する政令 | 1,379 |

上位は年金経過措置政令と大規模税務施行令・規則に集中している。これらは附則、経過措置、孫枝番、表構造が多く、Phase 1 の法令名解決だけでは消えない。

### 7.6 fault が増えた法令

大きな増加は以下。

| 法令 | before | after | delta |
|---|---:|---:|---:|
| 動物用医薬品等取締規則 | 76 | 265 | +189 |
| 資産の流動化に関する法律 | 279 | 413 | +134 |
| 医薬品、医療機器等の品質、有効性及び安全性の確保等に関する法律施行規則 | 248 | 380 | +132 |
| 保険業法 | 598 | 708 | +110 |
| 船員職業安定法 | 58 | 152 | +94 |
| 医薬品、医療機器等…関係手数料令 | 71 | 124 | +53 |
| 刑法等の一部を改正する法律の施行に伴う関係法律の整理等に関する法律 | 100 | 148 | +48 |
| 昭和四十二年度以後における国家公務員等共済組合等からの年金の額の改定に関する法律施行令 | 90 | 128 | +38 |

増加は必ずしも抽出 regression ではない。例えば動物用医薬品等取締規則では、`法第十三条の三第三項` 等が内部参照ではなく親法 `医薬品、医療機器等の品質、有効性及び安全性の確保等に関する法律` への外部参照として解決され、external checked になった結果、宛先側の項号不存在が初めて `external-bad` として可視化されている。つまり、従来は種類違いの fault か unchecked だったものが、正しい対象法令に対する fault へ移動した。

一方で、資産の流動化に関する法律・保険業法などの増加には、alias 検出が法令以外の名詞句を拾う残余ノイズ、表/項号断片、相対参照の既存問題が混ざっている可能性がある。これらは Phase 1 の代表 golden では regression として現れなかったが、Phase 2 の個別 audit 対象とする。

### 7.7 法令別差分の全件ラベル

fault 件数が変わった法令は **2,965 件**で、内訳は減少 **2,751 件**、増加 **214 件**だった。全件に signature ベースの類型ラベルを付け、`consult/law-delta-labels-phase0-1.md` (453 KB) と `consult/law-delta-labels-phase0-1.json` に出力した。

label 頻度の上位:

| label | 法令数 |
|---|---:|
| 法令名・alias解決による減少 | 1,906 |
| 施行令・政令の外部参照化 | 662 |
| 同令解決による減少 | 492 |
| 孫枝番参照の外部化による減少 | 252 |
| 外部参照の可視化による増加 | 152 |
| range参照の外部化による減少 | 113 |
| 内部dangling増加(要audit) | 77 |
| 項号直後参照の外部化による減少 | 54 |

注意: この法令別 label は fault row ctx に対する heuristic で排他ではない。特に減少側は、正しく解決された参照が fault から消えるため after row に直接証拠が残らず、before/after の dominant signature から分類している。参照単位で確定的に検証できる代表法令については §5 の golden diff が正本であり、こちらは全件規模の triage 用分類である。

## 8. 残った問題と Phase 2 への申し送り

1. **附則 namespace は未対応**  
   `附則第` signature は 16,111 → 16,108 とほぼ不変。本則と附則を分ける設計が必要。

2. **孫枝番は未解決**  
   `第X条のYのZ` を `(X, Y)` へ潰す現行構造が残っている。signature は外部化で減ったが、7,071 件残存。

3. **表・項号の構造的参照は未解決**  
   `[項号]第X条` 無接続詞は 9,350 件残存。会社法施行規則の unchecked 91 件のような item-heading 断片もここに属する。

4. **range 参照の展開/検証は限定的**  
   range signature は 3,991 件残存。外部法令側 range の意味付けを Phase 2 以降で決める必要がある。

5. **旧法・改正前・従前参照は未対応**  
   3,699 件残存。現行法構造と旧法構造を区別する必要がある。

6. **alias 検出には residual noise がある**  
   `個人番号` / `暴力団員等` / `年金証書等` のような法令でない略称が拾われる例が残る。現状は canonical title 側で多くを抑制しているが、定義文の対象が法令名かどうかの判定をさらに厳格化する余地がある。

7. **fault 増加法令の個別 audit**  
   外部化によって真の不整合が見えるようになったものと、alias/表構造ノイズが増えたものを分ける必要がある。特に資産の流動化に関する法律、保険業法、医薬品医療機器等法施行規則。

8. **baseline faults の再計算は行っていない**  
   before は Phase 0 で freeze した正確な baseline。after は最終版 extractor の cache-clear 再チェック。今後 extractor を変えた場合は `scripts/compare_corpus.py` で同じ baseline と比較できる。

## 9. 成果物とコミット

主な成果物:

- `tests/golden/baseline-phase0.json`
- `scripts/golden_diff.py`
- `scripts/compare_corpus.py`
- `scripts/check_corpus.py` の cache refresh / law-id 対象指定
- `src/jp_law_lean/extract.py` の語彙ベース法令名解決・alias・同令解決
- `tests/test_extract.py` の Phase 0/Phase 1 テスト
- `consult/golden-diff-phase0-1.json`
- `consult/corpus-diff-phase0-1.json`
- `consult/law-delta-labels-phase0-1.md` / `.json`
- `scripts/classify_law_deltas.py`
- 再生成した `lean/Minso.lean`, `lean/Keiso.lean`

ブランチ上の主要コミット:

- `69c348c` Phase 0 baseline freeze / golden diff harness
- `e79038d` restart 前 checkpoint
- `17029e5` fallback external candidates の保持と alias 優先
- `fe17de0` `同令` の `施行令` alias fallback
- `58899b6` corpus comparison / targeted refresh support
- `42713ea` corpus-absent alias target の external 保持
- `71c7a82` alias-backed external name の canonical 化
- `6f64ba3` representative Lean outputs regeneration

push は行っていない。
