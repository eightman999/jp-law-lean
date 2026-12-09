# TRIAGE-PLAN Phase 3 結果

ブランチ: `triage-phase3`  
実施日: 2026-12-09  
対象: `TRIAGE-PLAN.md` §2 P3 および §3 Phase 3

## 1. 結論

条キーを `(num, branch)` から immutable path `(num, branch...)` へ一般化し、引用側の `第X条のYのZ`、相対参照状態、外部法令構造、range 展開、Lean `ArticleId` を同じ canonical key に揃えた。range は整数連番ではなく、対象法令の ordered article keys 上で展開する。統合 XML の削除 placeholder は存在表・ordered keys から除外する。

最終ゲートは hard gate を含めて通過した。

- unittest: **41/41 pass**
- 代表法令の正しさ不変条件: **すべて維持**
- generated Lean: 9 件すべて Lean 4.33.1 で **compile pass** (`consult/lean-compile-phase3.txt`)
- Lean semantic audit: 削除 placeholder 除去を調整した structure exact **9/9**、reference list exact は会社法施行規則だけ **31/32**、残りはすべて exact
- 全件 faults: **102,683 → 88,637**、**14,046 件減**
- Phase 0 baseline 145,117 からの累計減少: **56,480 件**
- hard gate: fault 100,117 以下 → **88,637 で pass**
- Phase 3 の期待レンジ 5,000〜12,000 件減を **2,046 件上回る**

全件再チェックは cache refresh 付きで 1 回実行した。`results/summary.json` の fault 3 種合計 88,637 と `results/faults/faults-000.csv` 〜 `faults-005.csv` の合計行数 88,637 は一致する。

## 2. 新しい条キーの互換形式

### 2.1 canonical representation

内部表現は immutable tuple である。

```text
ArticleKey = Tuple[int, ...]
第2条             -> (2,)
第2条の25         -> (2, 25)
第2条の25の2      -> (2, 25, 2)
第11条の3の6の4   -> (11, 3, 6, 4)
```

JSON/report では lossless な 2 形式を出力する。

- `src_path` / `dst_path`: 整数配列。例 `[2, 25, 2]`
- `src_key` / `dst_key`: underscore 文字列。例 `"2_25_2"`

旧 `(num, branch)` consumer 向けに `src`, `src_branch`, `dst`, `dst_branch` も残るが、これは **先頭 2 要素への lossy projection** にすぎない。例えば `(11,3,6,4)` は `num=11, branch=3` に投影される。多段の等価判定や存在確認に旧 field を使ってはいけない。

`data/corpus/structure-index.json` の article entry も `num` / `branch` に加えて `path` / `key` を持つ。外部参照用の簡略 `external-*.json` は e-Gov の raw Num (`2_25_2` など) を保持する。

### 2.2 Lean representation

generated Lean の `ArticleId` は次の形式へ移行した。

```lean
structure ArticleId where
  path : List Nat  -- [条, 枝番, 孫枝番, ...]

def aid (path : List Nat) : ArticleId := { path := path }
```

`pc`, `ic`, `mkRef` も同じ path list を受け取る。例: 第31条の2 は `aid [31, 2]`、第31条の2の4 は `aid [31, 2, 4]`。`sameArticle` は `path` 全体の equality である。

### 2.3 削除 placeholder

e-Gov 統合 XML では、削除済みの条が `Article` node として残る。単一条だけでなく、`Num="32:500"` や `Num="9_7_3:9_7_4"` のような範囲 placeholder があり、本文は `削除` だけである。これらは現行法上の存在条ではないので、ordered keys・存在表・外部構造表から除外する。

監査結果 (`consult/deleted-articles-phase3.json`):

- corpus 9,582 件中 **1,347 法令**に削除 placeholder がある
- 削除 main article node: **3,642 件**
- うち colon 型範囲 placeholder: **1,146 件**
- colon 型 Num を持つ main article 1,146 件を個別 parse し、**すべて本文「削除」判定**であることを確認した
- existing article key 総数は **244,931** で、`summary.articles` 248,573 - 削除 placeholder 3,642 と一致する
- key depth: 1 段 186,434・2 段 51,272・3 段 6,980・4 段 245。枝番を持つのは 58,497 条、2,409 法令

この削除補正は当初の P3 列挙には明示されていなかったが、ordered keys range 展開で `32:500` を `(32,)` の実在条として扱うと false positive になるため、必要最小限の基盤修正として実施した。`data/*/external-*.json` 92 件は e-Gov API を使わずローカル corpus から再生成し、削除 placeholder を外した。将来の fetch script も削除条を出力しないように更新した。

## 3. 実装内容

### 3.1 構造側・参照側の多段 key 化

- `parse_article_num` は underscore/hyphen 区切りの多段 raw Num を immutable path へ分解する
- `Article.path` を canonical key とし、旧 `num` / `branch` は projection として維持する
- `LawStructure.para_counts` / `item_counts` / `article_keys` は full path を使う
- `ExternalLaw` も full path へ正規化する
- 相対参照の state は旧 `(num, branch)` pair ではなく full key tuple を保持する

### 3.2 repeated suffix reference parsing

引用側 regex は `第X条` に続く `のYのZ...` を repeated suffix として parse する。例えば `第十一条の三の六の四` は `(11,3,6,4)` になる。これにより、構造側の raw Num と参照側の引用が同じ canonical key に解決される。

repeated suffix の導入で、従来は取りこぼしていた後続 `第N項` も正しく取れるようになった。会社法施行規則の `金融商品取引法第二十七条の二十二の二第二項` は、legacy projection では同じ `[27,22]` でも `dstPara` が golden の `0` から正しい `2` へ変わった。これが semantic audit に残る唯一の reference diff である。

### 3.3 ordered keys 上の range 展開

range は整数 `start..end` で生成しない。対象が自法令なら自法令の ordered keys、外部法令ならその target law の ordered keys を使い、両端が見つかれば文書順の inclusive slice を返す。

効果:

- 欠番を生成しない
- 枝番・孫枝番は実在するものだけが入る
- 削除 placeholder は ordered keys に入らないので range に混入しない
- 端点が存在しない場合は、検証可能な両端だけを返し、存在確認へ回す

代表例として、民法の `第五百二十条の八から第五百二十条の十二まで` では、実在する枝番 `(520,8)`, `(520,9)`, `(520,10)`, `(520,11)`, `(520,12)` だけが展開される。テストでは `(2,25,2)` と `(2,25,4)` だけがある ordered keys で `(2,25,3)` が生成されないこと、end point が無い range で整数 hole を補わないことを確認した。

### 3.4 性能補正

ordered keys の正規化を文ごとに行うと、外部法令数 × 文数の二重ループになり、租税特別措置法施行規則級で顕著に遅くなることが分かった。`extract_from_articles` 側で 1 回だけ正規化するように修正した。unit test 全体は 0.1 秒程度、全件 check は index rebuild を含めて約 10 分で完走した。

## 4. 正しさゲート

### 4.1 unittest

```sh
python3 -B -m unittest discover -s tests
```

結果: **41 tests, OK**。Phase 3 で追加した主要テスト:

- `parse_article_num` / `normalize_article_key` の path 表現
- 構造側 `7_2_2` と参照側 `第七条の二の二` が同じ key になること
- ordered keys range が欠番を生成しないこと
- branch endpoint range が孫枝番の hole を false positive にしないこと
- external target law の ordered keys が使われること
- external existence が full multistage key を見ること
- 削除条が ordered keys / existence table に入らないこと
- colon range placeholder が外部簡略 JSON の存在条にならないこと

### 4.2 代表法令の抽出正しさ

`consult/golden-diff-phase3.json` / `.md`。fault condition はすべて不変である。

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

刑事訴訟法の 2 件は引き続き `第九十八条の十七` と `第九十八条の十八` の既知 dangling。会社法施行規則の 1 件は `法施行令第十四条の十二` の旧令参照である。

reference 件数の主な変化:

| fixture | internal refs | external refs | relative refs | 類型 |
|---|---:|---:|---:|---|
| 電子署名法 | 138 → 138 | 4 → 4 | 59 → 59 | context boundary のみ |
| 民法 | 659 → 672 | 20 → 20 | 599 → 599 | ordered range で枝番 13 件を追加 |
| 刑法 | 206 → 222 | 0 → 0 | 155 → 155 | ordered range で枝番 16 件を追加 |
| 民事訴訟法 | 471 → 476 | 25 → 25 | 456 → 456 | ordered range で枝番 5 件を追加 |
| 刑事訴訟法 | 1,264 → 1,302 | 239 → 257 | 618 → 618 | range 53 件中心、external 刑法 18 件を追加 |
| 会社法施行規則 | 179 → 178 | 1,842 → 1,843 | 130 → 130 | 1 件 internal-to-external、項番号 parse 修正 |

### 4.3 Lean compile

再生成した次の 9 件すべて `leanprover/lean4:v4.33.1` で rc=0 だった。

- `DenshiShomei.lean`
- `lean/Kenpo.lean`, `lean/Minpo.lean`, `lean/Shoho.lean`, `lean/Keiho.lean`, `lean/Minso.lean`, `lean/Keiso.lean`
- `lean/KaishahoSeirei.lean`, `lean/KaishahoKisoku.lean`

### 4.4 Lean golden diff

重要な audit 上の修正として、Phase 3 開始時に freeze した semantic golden は空 `List Ref` の parse を誤り、空 list の後続 list へ帰属をずらしていた。Phase 2 時点の generated Lean は git commit `2368af2` に残っているため、`scripts/rebuild_lean_golden_phase2.py` で golden を再構築し、空 list も正しく帰属するように直した。比較 script 側の regex も修正した。

最終 audit は 3 段階で見る。

1. **legacy numbering mode** (`--legacy-numbering`) で多段化・ordered range を抑止し、ArticleId 表現移行の影響を分離する
2. 削除 placeholder 除去は意図した semantic correction なので、その分を調整して structure table を比較する
3. final mode との差で多段枝番・ordered range の効果を測る

結果 (`consult/lean-golden-diff-phase3-deletion-adjusted.json`):

- main structure exact after removing deleted placeholders: **9/9**
- reference list exact: 会社法施行規則だけ **31/32**、他はすべて exact
- 会社法施行規則の残 1 件は上記の `第二十七条の二十二の二第二項` で、`dstPara 0 → 2` の正しい parse 修正

final mode と legacy numbering mode の差 (`consult/lean-multistage-effect-phase3.json`):

| fixture | list | 増加 | missing |
|---|---|---:|---:|
| 民法 | refs | +13 | 0 |
| 刑法 | refs | +16 | 0 |
| 民事訴訟法 | refs | +5 | 0 |
| 刑事訴訟法 | refs | +38 | 0 |
| 刑事訴訟法 | 外部刑法 refs | +18 | 0 |
| その他 5 fixture | - | 0 | 0 |

これらはほぼすべて range context で、従来は拾えなかった実在枝番を ordered keys 上で追加したものである。sample には `第五百二十条の八から第五百二十条の十二まで`、`第百六十三条の二から第百六十三条の五まで`、`第二百二十四条から第二百二十八条まで` が含まれる。

## 5. 全件再チェック before/after

### 5.1 総数

| 指標 | Phase 2 baseline | Phase 3 after | delta |
|---|---:|---:|---:|
| laws | 9,582 | 9,582 | 0 |
| articles (placeholder 含む) | 248,573 | 248,573 | 0 |
| internal refs | 392,880 | 399,573 | **+6,693** |
| relative refs | 248,493 | 246,706 | **-1,787** |
| external refs | 596,289 | 604,684 | **+8,395** |
| external checked | 559,555 | 568,651 | **+9,096** |
| external unchecked | 36,734 | 36,033 | **-701** |
| internal-dangling | 67,539 | 64,128 | **-3,411** |
| relative-dangling | 13,004 | 8,938 | **-4,066** |
| external-bad | 22,140 | 15,571 | **-6,569** |
| faults total | **102,683** | **88,637** | **-14,046** |

internal/external refs が増えているのは矛盾ではない。ordered keys range が実在枝番を展開するため参照発見数が増える一方、full key によって今まで先祖 key へ潰れて dangling だった参照が正しく存在確認されるため、fault は大きく減る。relative refs が減るのは、多段枝番をまたぐ前条・次条・同条の解決が改善し、explicit 参照との重複や誤解決が減ったためである。

### 5.2 failure level

`consult/fault-levels-phase3.json`。

| kind | level | before | after | delta |
|---|---|---:|---:|---:|
| internal-dangling | article | 54,470 | 52,040 | -2,430 |
| internal-dangling | paragraph | 8,731 | 8,467 | -264 |
| internal-dangling | item | 4,338 | 3,621 | -717 |
| relative-dangling | article | 4,914 | 4,982 | +68 |
| relative-dangling | paragraph | 5,173 | 2,577 | -2,596 |
| relative-dangling | item | 2,917 | 1,379 | -1,538 |
| external-bad | article | 10,410 | 10,952 | +542 |
| external-bad | paragraph | 7,724 | 2,912 | -4,812 |
| external-bad | item | 4,006 | 1,707 | -2,299 |

article level は相対・外部で微増する一方、paragraph/item level が大きく減った。これは「条だけは存在するが項号が違う」粗い failure ではなく、full key で条自体の有無が正しく判定されるようになったことと、repeated suffix の後続項番号が正しく parse されるようになったことの組み合わせである。増加した article level は附則・改正前法令など version-dependent な対象に集中する。

### 5.3 法令別 fault 差分

機械可読な全集計は次にある。

- `consult/corpus-diff-phase3.json` / `.md`: law_id 単位の before/after
- `consult/law-delta-labels-phase3.json` / `.md`: fault signature ベースの類型ラベル
- `consult/reference-delta-labels-phase3.json` / `.md`: internal/external/relative 件数差分の類型ラベル

per-law 集計では changed laws 966。title 単位に集計する label 集計では changed 963、reduced 748、increased 215。同名法令の集約差で件数がわずかに異なる。

大きな減少:

| 法令 | before | after | delta | after (internal/relative/external) |
|---|---:|---:|---:|---|
| 租税特別措置法施行令 | 3,465 | 1,554 | **-1,911** | 1,028 / 204 / 322 |
| 租税特別措置法施行規則 | 2,619 | 824 | **-1,795** | 481 / 139 / 204 |
| 租税特別措置法 | 968 | 466 | **-502** | 219 / 53 / 194 |
| 地方税法施行令 | 830 | 378 | **-452** | 301 / 26 / 51 |
| 金融商品取引業等に関する内閣府令 | 437 | 87 | **-350** | 69 / 4 / 14 |
| 地方税法施行規則 | 418 | 92 | **-326** | 62 / 15 / 15 |
| 地方税法 | 264 | 47 | **-217** | 14 / 19 / 14 |
| 租税条約等の実施に伴う所得税法、法人税法及び地方税法の特例等に関する法律施行令 | 616 | 411 | **-205** | 359 / 12 / 40 |
| 医薬品、医療機器等の品質、有効性及び安全性の確保等に関する法律施行規則 | 357 | 198 | **-159** | 150 / 40 / 8 |
| 動物用医薬品等取締規則 | 214 | 56 | **-158** | 36 / 10 / 10 |

減少側 label の頻度:

- `多段枝番key/ordered range解決によるexternal-bad減少`: 437 法令
- `多段枝番key解決による内部dangling減少`: 386 法令
- `孫枝番を含む参照のfull key化による減少`: 286 法令
- `ordered keys上のrange展開による減少`: 162 法令

fault signature 総数でも、孫枝番を含む fault は **6,407 → 4,729 (-1,678)**、range signature は **3,804 → 2,517 (-1,287)** 減った。label は causal proof ではなく、ctx/unit metadata に対する heuristic として artifact に注記してある。

代表 11 法令の before/after:

| 法令 | before | after | delta |
|---|---:|---:|---:|
| 租税特別措置法施行令 | 3,465 | 1,554 | -1,911 |
| 租税特別措置法施行規則 | 2,619 | 824 | -1,795 |
| 地方自治法施行令 | 1,273 | 1,207 | -66 |
| 企業価値担保登記規則 | 69 | 53 | -16 |
| 金融商品取引法施行令 | 518 | 395 | -123 |
| 電気事業法施行規則 | 59 | 34 | -25 |
| 社債、株式等の振替に関する命令 | 13 | 12 | -1 |
| 公的年金経過措置政令 | 1,805 | 1,782 | -23 |
| 健康保険法 | 7 | 6 | -1 |
| 健康保険法施行規則 | 78 | 63 | -15 |
| 中小企業等協同組合法 | 109 | 79 | -30 |

### 5.4 増加側の説明

最大の増加は次の通り。

| 法令 | before | after | delta |
|---|---:|---:|---:|
| 国民年金法等の一部を改正する法律の施行に伴う経過措置に関する政令 | 1,021 | 1,120 | +99 |
| 国民年金法施行規則 | 161 | 209 | +48 |
| 統合農林共済年金等経過措置政令 | 945 | 985 | +40 |
| 沖縄の復帰に伴う国税関係法令の適用の特別措置等に関する政令 | 126 | 157 | +31 |
| 金融機能の強化のための特別措置に関する法律施行令 | 210 | 230 | +20 |

上位増加を row 単位で監査すると、range の欠番 false positive ではなく、附則・改正前法令への参照で次が起きている。

- `第九条の二の二第一項` などで、従来は後続 `第一項` を取れず article-level fault だったものが、正しく paragraph-specified fault として別 row に見える
- `(12,7,5)` のような full key が旧 `(12,7)` に潰れなくなり、現行本則 key と一致しない version-dependent 参照が可視化される
- 国民年金法附則・旧通則法附則・改正前共済法附則のように、そもそも Phase 4 の附則 namespace / version-dependent resolution が必要な参照が多い

実際、附則 signature fault は全体で **15,687 → 15,896 (+209)** と増えた。これは Phase 3 regression というより、多段 key と項番号を正しく見るようになった結果、従来潰れていた附則参照が明示化したものである。逆に `unit:ParagraphSentence` signature fault は -8,411、孫枝番 signature fault は -1,678 減っている。

## 6. 残った問題と Phase 4 への申し送り

1. **附則 namespace が最大の残件**: 附則 signature fault 15,896 件。`附則第X条` を本則 namespace と混ぜないこと、amendment law / enforcement version を扱うことが Phase 4 の中心課題。
2. **旧法・改正前参照**: 旧法 signature 3,317 件。`改正前…の規定` は現行 revision の existence table で判定できない。
3. **range の残件 2,517 件**: ordered keys 展開そのものは動くが、range endpoint が現行版に無い場合は endpoint fault になる。historical version の ordered keys を引く必要がある。
4. **孫枝番 fault 4,729 件**: full key 化で false positive/negative は減ったが、現行版に存在しない多段 key は残る。準用後の仮想条文・改正前条文・附則条文を区別する必要がある。
5. **relative dangling 8,938 件**: article level は 4,982 件とむしろ微増した。多段枝番 tree 上の前条/次条の意味、表内 relative、附則 relative の namespace が未設計。
6. **unresolvable 1,454 件**: 法名語彙に現れない略称・階層 scope は Phase 2 からの残件。
7. **読替表の row-local scope**: Phase 2 からの申し送りどおり未実装。Phase 4 の附則/準用設計と一緒に扱うべきである。

## 7. 成果物索引

- 結果本文: `consult/RESULT-phase3.md`
- baseline: `consult/baseline-phase3-law-metrics.json`
- corpus diff: `consult/corpus-diff-phase3.json` / `.md`
- fault law delta labels: `consult/law-delta-labels-phase3.json` / `.md`
- reference count delta labels: `consult/reference-delta-labels-phase3.json` / `.md`
- failure levels: `consult/fault-levels-phase3.json`
- extraction golden diff: `consult/golden-diff-phase3.json` / `.md`
- Lean compile log: `consult/lean-compile-phase3.txt`
- Lean final semantic diff: `consult/lean-golden-diff-phase3-final.json`
- Lean legacy-numbering semantic diff: `consult/lean-golden-diff-phase3-legacy-numbering-final.json`
- deletion-adjusted audit: `consult/lean-golden-diff-phase3-deletion-adjusted.json`
- multistage/range effect: `consult/lean-multistage-effect-phase3.json`
- deleted article audit: `consult/deleted-articles-phase3.json`
