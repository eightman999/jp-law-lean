# TRIAGE-PLAN Phase 2 結果

ブランチ: `triage-phase2`  
実施日: 2026-12-09  
対象: `TRIAGE-PLAN.md` §2 P2 および §3 Phase 2

## 1. 結論

条文テキストの平坦化を止め、ParagraphSentence / Item / Subitem / TableColumn / Column を独立した extraction unit として抽出する構造抽出器を本経路へ切り替えた。最終ゲートは hard gate を含めて通過した。

- unittest: **32/32 pass**
- 代表法令の正しさ不変条件: **すべて維持**
- 地方自治法施行令の表セル分離: pass。`第九十五条の三地方自治法...` 型の無区切り連結は extraction unit に **0 件**
- 企業価値担保登記規則の読替表: `読替対象` / `準用元法令` / `準用先` が row/column つきで出力される
- Lean 4.33.1: 再生成した 9 件すべて **pass** (`consult/lean-compile-phase2.txt`)
- 全件 faults: **110,627 → 102,683**、**7,944 件減**
- Phase 0 baseline 145,117 からの累計減少: **42,434 件**、hard gate の 35,000 件以上を達成
- Phase 2 の期待レンジ 8,000〜18,000 件減には **56 件届かなかった**。hard gate は達成したが、この点は隠さず残課題として記録する

全件再チェックは cache を使わず、約 695 秒で実行した。

```sh
python3 scripts/check_corpus.py --skip-index --refresh
```

## 2. 実装内容

### 2.1 extraction unit

`src/jp_law_lean/parse.py` に `ExtractionUnit` を追加し、`Paragraph.units` に保持する。unit は少なくとも次を持つ。

- `text`
- `unit_type`: `ParagraphSentence` / `Item` / `Subitem1` / `Subitem2` / `Subitem3` / `TableColumn` / `Column` / `List`
- `structural_path`: 例 `条213/項1/表1/行2/列1`
- `paragraph_num` / `item_num` / `subitem_nums`
- `table_index` / `table_row` / `table_column` / `column_index`
- `table_role`: `読替対象` / `準用元法令` / `準用先`

従来の `Paragraph.text` は互換用に残し、structural mode では extraction input としては使わない。unit ごとに `_split_sentences` を掛けるため、表セルや号の境界をまたいだ無区切り連結文は extractor に入らない。

`StyleStruct` は調査した範囲では図版 PDF (`Fig src="./pict/..."`) の wrapper で、テキスト参照を持たないため extraction unit 化しなかった。

### 2.2 structural / legacy 並行抽出

`extract_from_articles(..., extraction_mode=...)` と `analyze_structure(..., extraction_mode=...)` を実装した。現在の default は `structural` で、`legacy` は診断用に残る。`scripts/check_corpus.py` と CLI `generate` にも `--extraction-mode` があり、default は `structural`。

並行 diff は `scripts/structural_diff.py` が生成し、結果は次に保存した。

- `consult/structural-diff-phase2.json`
- `consult/structural-diff-phase2.md`

### 2.3 読替表の限定スコープ

読替表では、本文または表頭に明示された基準法令だけを同じ構造列の bare reference に伝播する。

- `読替対象`: 表頭または前文から確定した対象法令
- `準用元法令`: 前文に明示された準用元法令
- `準用先`: 同じく準用元法令。`Xにおいて準用する第Y条` 形式は準用後の条文として扱う
- 同じ文に明示外部参照がある場合は列スコープを推測適用しない
- `この法律第…` / `○○規則第…` のように参照直前が法令名・法令略称で終わる参照は bare reference ではないので、列スコープへ移動しない (`law_name_prefix`)

最後の補正は監査で見つかった過剰伝播を止めるものである。例えば企業価値担保登記規則の準用先セルにある `企業価値担保登記規則第七条` は、準用元の不動産登記規則ではなく ordinance 自身の条を指すため internal に残す。

表内で定義された alias は同じ表内にだけ局所適用し、条文冒頭の全局 alias を表外まで不可逆に上書きしない。

### 2.4 structural_path の出力

internal / external / relative の各参照に `structural_path`, `unit_type`, row/column metadata, `table_role` を保持する。`results/faults.csv` と分割 CSV の `ref` JSONにも残る。

## 3. 代表法令の旧/新並行 diff

代表 5 法令合計で faults は **2,975 → 1,932**、**1,043 件減**だった。

| 法令 | refs変化 (internal / external) | faults legacy → structural | 主な内訳 |
|---|---|---:|---|
| 地方自治法施行令 | 2,428→1,895 / 3,105→3,639 | **1,850→1,273 (-577)** | internal dangling 1,510→966、external bad 244→212 |
| 企業価値担保登記規則 | 117→71 / 173→218 | **159→69 (-90)** | external bad 47→0 |
| 金融商品取引法施行令 | 1,206→798 / 3,371→3,784 | **881→518 (-363)** | internal dangling 724→369 |
| 電気事業法施行規則 | 277→309 / 1,016→984 | **71→59 (-12)** | external bad 22→10 |
| 社債、株式等の振替に関する命令 | 170→171 / 506→505 | **14→13 (-1)** | 小規模な改善 |

参照差分 label の主なもの:

- `context-boundary-adjusted`: 大半。参照そのものではなく ctx が unit 境界に合わせて短くなった差分。
- `internal-to-external`: 表セルを独立させたことで、無関係な本文スコープを借りない代わりに、読替表列で確定した外部法令へ移った参照。
- `external-to-internal`: 逆に、孤立した上欄セルの bare `第八条` などが外部親法ではなく ordinance/rule 自身の対象規定として見えるようになった参照。
- `external-target-changed`: alias や canonical title の適用範囲が構造化によって修正された参照。

企業価値担保登記規則では `読替対象` / `準用元法令` / `準用先` の役割つき unit が得られ、代表 diff では `TableColumn=201`、role 付き参照が row/column つきで出力されている。

## 4. 正しさゲート

### 4.1 unittest

```sh
python3 -B -m unittest discover -s tests
```

結果: **32 tests, OK**。追加した主要テスト:

- legacy mode が並行 diff 用に残ること
- 表セルが別 unit で無区切り連結しないこと
- 参照が structural_path を持つこと
- 読替表 role が row/column を持つこと
- 明示された外部基準法令が読替対象列へ使われること
- 表内 alias が表内で全局 alias を上書きできること
- 法令名つき参照を準用先列の基準法令へ過剰伝播しないこと

### 4.2 golden 正しさ

| 法令 | internal dangling | relative dangling | external bad | 結果 |
|---|---:|---:|---:|---|
| 電子署名及び認証業務に関する法律 | 0 | 0 | 0 | pass |
| 日本国憲法 | 0 | 0 | 0 | pass |
| 民法 | 0 | 0 | 0 | pass |
| 商法 | 0 | 0 | 0 | pass |
| 刑法 | 0 | 0 | 0 | pass |
| 民事訴訟法 | 0 | 0 | 0 | pass |
| 刑事訴訟法 | 2 | 0 | 0 | pass (既知 2 件のみ) |
| 会社法施行令 | 0 | 0 | 0 | pass |
| 会社法施行規則 | 1 | 0 | 0 | pass (旧令参照 1 件のみ) |

六法では参照件数は不変で、差分の大部分は `context-boundary-adjusted`。例外的な `external-target-changed` は、従来の平坦化で欠けていた正式名 prefix が復元された修正である。例: 刑事訴訟法の `児童ポルノに係る...` が `児童買春、児童ポルノに係る...` になる。

会社法施行規則では external unchecked が **91 → 2** に減った。`一指名委員会等法` のような連結由来の pseudo-law 名が消え、会社法などの canonical target へ修正された。internal 179→178・external 1,842→1,843 の 1 件は、表セル分離によって裸の参照が外部化したもので、fault は増えていない。

### 4.3 Lean

再生成した 9 件すべて `leanprover/lean4:v4.33.1` で pass した。

- `DenshiShomei.lean`
- `lean/Kenpo.lean`, `Minpo`, `Shoho`, `Keiho`, `Minso`, `Keiso`
- `lean/KaishahoSeirei.lean`, `KaishahoKisoku.lean`

## 5. 全件再チェック before/after

### 5.1 総数

| 指標 | Phase 1 before | Phase 2 after | delta |
|---|---:|---:|---:|
| laws | 9,582 | 9,582 | 0 |
| articles | 248,573 | 248,573 | 0 |
| internal refs | 399,219 | 392,880 | -6,339 |
| relative refs | 248,429 | 248,493 | +64 |
| external refs | 590,043 | 596,289 | +6,246 |
| external checked | 550,580 | 559,555 | +8,975 |
| external unchecked | 39,463 | 36,734 | -2,729 |
| internal-dangling | 74,326 | 67,539 | **-6,787** |
| relative-dangling | 12,974 | 13,004 | **+30** |
| external-bad | 23,327 | 22,140 | **-1,187** |
| faults total | **110,627** | **102,683** | **-7,944** |

`results/summary.json` と `results/faults.csv` は一致している。分割 CSV は 16,000 行単位で再生成し、`faults-000.csv` 〜 `faults-006.csv` の合計 102,683 行が summary の fault 合計と一致する。

### 5.2 failure level

| kind | level | before | after | delta |
|---|---|---:|---:|---:|
| internal-dangling | article | 60,658 | 54,470 | -6,188 |
| internal-dangling | paragraph | 9,190 | 8,731 | -459 |
| internal-dangling | item | 4,478 | 4,338 | -140 |
| relative-dangling | article | 4,907 | 4,914 | +7 |
| relative-dangling | paragraph | 5,152 | 5,173 | +21 |
| relative-dangling | item | 2,915 | 2,917 | +2 |
| external-bad | article | 11,395 | 10,410 | -985 |
| external-bad | paragraph | 7,758 | 7,724 | -34 |
| external-bad | item | 4,174 | 4,006 | -168 |

### 5.3 法令別の変化

機械可読な全集計は `consult/corpus-diff-phase2.json`、label 付き差分は `consult/law-delta-labels-phase2.json` / `.md` にある。per-law 集計では changed laws 585、reduced 390、increased 195。label 集計は baseline snapshot が title 単位なので changed 582 / reduced 390 / increased 192 となり、同名法令の扱いで微小に異なる。

大きな減少:

| 法令 | before | after | delta |
|---|---:|---:|---:|
| 投資信託及び投資法人に関する法律施行令 | 755 | 59 | -696 |
| 地方自治法施行令 | 1,850 | 1,273 | -577 |
| 資産の流動化に関する法律施行令 | 556 | 127 | -429 |
| 医療法施行令 | 466 | 69 | -397 |
| 金融商品取引法施行令 | 881 | 518 | -363 |
| 保険業法施行令 | 494 | 134 | -360 |
| 貸金業法施行令 | 492 | 169 | -323 |
| 市町村の合併の特例に関する法律施行令 | 474 | 249 | -225 |
| 技術研究組合法施行令 | 224 | 33 | -191 |
| 国民健康保険法施行令 | 1,313 | 1,128 | -185 |

減少側の主要 label は「表・号分離による内部dangling減少」と「読替表スコープ限定によるexternal-bad減少」である。読替表のない法令でも、号・枝号・Column の分離で、無関係な前文スコープを借りた疑似 internal reference が減った。

増加側の上位は、公的年金経過措置政令 (+96)、電波法施行規則 (+89)、公共用地取得特別措置法施行令 (+84) などである。これらは主に、平坦化時に偶然つながっていた外部スコープが切れ、alias 定義を持たない `法第…` などが conservative に internal として可視化されたものである。参照を消さずに残した結果なので、Phase 2 の「推測しない」方針に従った増加であり、Phase 3 以降の明示的な scope/relative 再設計で扱う。

### 5.4 after の上位 fault 法令

| 法令 | faults |
|---|---:|
| 租税特別措置法施行令 | 3,465 |
| 租税特別措置法施行規則 | 2,619 |
| 公的年金制度の健全性及び信頼性の確保のための厚生年金保険法等の一部を改正する法律の施行に伴う経過措置に関する政令 | 1,805 |
| 被用者年金制度の一元化等を図るための…地方公務員等共済組合法による長期給付等に関する経過措置に関する政令 | 1,648 |
| 国民年金法等の一部を改正する法律の施行に伴う経過措置に関する政令 | 1,592 |
| 地方自治法施行令 | 1,273 |

## 6. 小さな regressions / anomalies の説明

- 企業価値担保登記規則の relative dangling は **1→2**。legacy では連結文字列中の `同項各号前項各号` が 1 件に潰れていたが、structural では中欄の `同項各号` と下欄の `前項各号` が別々に可視化された。いずれも読替表内 relative であり、ordinance 内部の前項/同項として解決すべきか、準用元法令側として解決すべきかは Phase 3 の設計事項。
- 金融商品取引法施行令の relative dangling は **59→54**。表内重複の連結参照が減った一方、セル独立化で cell-local relative が見えるようになった。`第二十七条の二十二の二第二項において準用する...` 型は多段枝番であり Phase 3 対象。
- 全件 relative dangling は **+30** と微増。relative 総数も +64 だけ増えており、表セル分離で参照の発見数が増えた影響が主因。大規模な relative 解決 regression ではない。
- `external-target-changed` が会社法施行規則で 90 件あるのは、連結文字列で作られた pseudo-law 名や alias 適用の漏れが消え、canonical target に修正されたため。fault を増やす変更ではない。
- `internal-to-external` が多いのは読替表列スコープの効果だが、`law_name_prefix` つき参照は移動しないため、企業価値担保登記規則第七条型の過剰伝播は防いでいる。

## 7. 残った問題と Phase 3 への申し送り

1. **多段枝番**: `第X条のYのZ` は依然として `(num, branch)` model に潰れる。準用後参照では見かけ上存在する条項に解決される false negative もあり得る。Phase 3 で raw multi-stage key を解決モデルへ入れる。
2. **附則 namespace**: `附則第` は after にも 15,687 件残る。本則と附則を分ける namespace が必要。
3. **読替表内 relative**: `同項` / `前項` を表のどの列・どの法令の文脈で解決するか未設計。今回は抽出位置を structural_path で残すに留めた。
4. **階層 unit の scope**: 項本文・号・枝号の構造的親子関係に沿った scope 継承は未実装。今回は漏らさない代わりに推測もしない方針で、一部法令では internal 可視化が増えた。
5. **range 参照**: range signature は 3,991 → 6,565 に増えて見える。これは range 解決の悪化ではなく、表セル分離で ctx が短文化し、従来は他 signature 側に埋もれていた range 断片が残るようになった影響を含む。range expansion の意味検証は未完了。
6. **行単位の基準法令**: 現状は表/段落から明示的に確定できる基準法令だけを列単位で使う。複数法令が 1 表の行ごとに混在する場合の row-local scope は未実装。
7. **期待値との差**: 7,944 件減は hard gate を大きく満たすが、期待下限 8,000 に 56 件届かない。次は増加上位法令の scope 継承を個別 audit し、推測で埋めずに構造的根拠を持つ場合だけ回収する。

## 8. 成果物

- `src/jp_law_lean/parse.py`: extraction unit / structural_path / table role
- `src/jp_law_lean/extract.py`: structural extractor、読替表 scope、table-local alias、default structural
- `scripts/structural_diff.py`: 旧/新並行 diff
- `scripts/check_corpus.py`, `src/jp_law_lean/cli.py`: `--extraction-mode`
- `scripts/compare_phase2_corpus.py`: Phase 1 baseline との全件比較
- `scripts/classify_law_deltas_phase2.py`: 法令別 delta label
- `scripts/split_faults.py`: 分割 CSV 再生成
- `consult/structural-diff-phase2.{json,md}`
- `consult/golden-diff-phase2.{json,md}`
- `consult/corpus-diff-phase2.{json,md}`
- `consult/law-delta-labels-phase2.{json,md}`
- `consult/lean-compile-phase2.txt`
- `results/summary.json`, `results/faults.csv`, `results/faults/faults-000.csv` 〜 `faults-006.csv`
