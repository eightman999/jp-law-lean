# TRIAGE-PLAN Phase 5 結果

ブランチ: `triage-phase5`  
実施日: 2026-12-09  
対象: `TRIAGE-PLAN.md` §2 P5 / §3 Phase 5

## 1. 結論

Phase 4 baseline を固定したうえで、相対参照の先行詞 state を extraction unit 単位へ分離し、引用読替文の quote-local frame、表の構造的スコープ、ambiguous-structural 分類を実装した。全件再チェックは完走し、fault は **66,654 → 63,335**、**3,319 件減**だった。Phase 0 baseline 145,117 からの累計減少は **81,782 件**で、hard gate (80,117 以下) を通過した。

- unittest: **Ran 69 tests in 0.098s / OK**
- 六法の相対参照解決: **1976/1976 unchanged**、解決先変更 0 件
- 代表 fixture の正しさ指標: 六法は刑訴の既知 2 件だけ、電子署名法・会社法施行令はクリーン。会社法施行規則は委譲文では旧令参照 1 件とされていたが、Phase 5 baseline freeze 時点ですでに 0 件であり、after も 0 件のままだった
- 代表 Lean 9 件: Lean 4.33.1 で全件 rc=0

## 2. 開始前の再クラスタリング

Phase 4 完了後の relative-dangling 6,610 件と、external-bad に混ざっていた relative 2,487 件、計 9,097 件を実装前に再クラスタリングした。詳細は `consult/phase5-recluster-before.md` / `.json`。

| cluster | count | types |
|---|---|---|
| resolved-table-or-column-target-missing | 2612 | 同条:1103, 同項:780, 次条:185, 前条:493, 前項:51 |
| resolved-quoted-reading-target-missing | 2476 | 同条:1401, 同項:941, 前項:56, 前条:62, 次条:16 |
| unresolvable-table-or-column | 1327 | 前項:1271, 次条:35, 前条:21 |
| resolved-internal-plain-target-missing | 1067 | 同条:547, 同項:480, 前項:21, 次条:6, 前条:13 |
| resolved-external-plain-target-missing | 797 | 同条:467, 同項:319, 次条:4, 前項:5, 前条:2 |
| resolved-item-context-target-missing | 724 | 同項:317, 同条:391, 前条:4, 次条:5, 前項:7 |
| unresolvable-quoted-reading | 70 | 次条:13, 前条:33, 前項:24 |
| unresolvable-no-prior-in-source | 14 | 前項:10, 前条:4 |
| unresolvable-next-boundary | 10 | 次条:10 |

読み取り: 最大群は表セル内で target missing になった relative、次いで引用読替文、表セル中の `前項` unresolvable だった。表・引用・外部スコープが主因で、単純な前項/前条の意味論だけの問題ではない。

## 3. 実装内容

- extraction unit ごとに先行詞 state を初期化し、表セルや別 Item への無制限な持ち越しを止めた。ItemSentence の対になる Column だけは、同一号の条件列→結果列という構造上の関係に限り先行詞を引き継ぐ。これは民訴107条など六法の確定済み解決を壊さないための限定例外である。
- `同条` / `同項` に extraction unit 内の先行詞がない場合は、自条・自項へ雑に解決せず `unchecked-structural` / `ambiguous-structural` に落とす。ext が付いた relative は external reference 側へ一元化して検証する。
- 引用文に quote-local state を導入した。`X法第Y条中「前条…」` では引用元の条だけでなく法令名も frame に入り、X 法の ordered keys で前条/次条を解決する。引用内の `前条…同条…` の連鎖も quote-local state で追う。
- 置換後の引用文中に出る法令名を、引用の外側の `同法` / `同令` の先行詞にしない。これにより `…とあるのは「担保付社債信託法…」と、同法…` で同法が置換後法令へ取り込まれない。
- 読替表では、列 role から確定した外部スコープを抽出時に state へ入れ、bare explicit だけでなく後続の `同条` / `同項` も external relative として検証する。`に準用する` 型の lead から alias つき対象法令を拾う最小限の基盤修正を行った。
- `前項` について、引用 frame が条だけで項を一意に決められない場合、および表・列・先頭項の Item/号など意味が一意でない構造単位では、caller paragraph への fallback をやめ `ambiguous-structural` に分類する。`前条` / `次条` は方向自体が一意なので、基準条がある order の端で隣条が無い場合は unresolvable ではなく target missing として検証し、基準条自体が frame に無い場合だけ `ambiguous-structural` にする。附則 source では附則ブロックだけを抽出単位にする既存 namespace を維持した。
- 法令名に続く括弧書きの後ろにある参照を、bare 参照と誤って表スコープへ継承しないよう `law_name_prefix` を修正した。

## 4. 正しさゲート

### 4.1 六法の相対参照解決

`consult/phase5-rokupo-relative-diff-final.json` で、Phase 5 開始前に freeze した六法の全 relative row と比較した。

- unchanged: **1976**
- resolution-changed: **0**
- missing-after: **0**
- new-after: **0**

**六法の相対参照の解決先変更は 0 件だった。したがって全件リストは空である。**

### 4.2 代表 fixture

| fixture | internal dangling | relative dangling | external bad | result |
|---|---|---|---|---|
| 日本国憲法 | 0 | 0 | 0 | pass |
| 民法 | 0 | 0 | 0 | pass |
| 商法 | 0 | 0 | 0 | pass |
| 刑法 | 0 | 0 | 0 | pass |
| 民事訴訟法 | 0 | 0 | 0 | pass |
| 刑事訴訟法 | 2 | 0 | 0 | pass |
| 電子署名及び認証業務に関する法律 | 0 | 0 | 0 | pass |
| 会社法施行令 | 0 | 0 | 0 | pass |
| 会社法施行規則 | 0 | 0 | 0 | pass |

### 4.3 Lean

```text
DenshiShomei.lean rc=0 elapsed=37s
lean/KaishahoKisoku.lean rc=0 elapsed=160s
lean/KaishahoSeirei.lean rc=0 elapsed=45s
lean/Keiho.lean rc=0 elapsed=12s
lean/Keiso.lean rc=0 elapsed=90s
lean/Kenpo.lean rc=0 elapsed=7s
lean/Minpo.lean rc=0 elapsed=64s
lean/Minso.lean rc=0 elapsed=78s
lean/Shoho.lean rc=0 elapsed=47s
```

## 5. 全件再チェック

| metric | Phase 4 baseline | Phase 5 after | delta |
|---|---|---|---|
| laws | 9582 | 9582 | 0 |
| articles | 248573 | 248573 | 0 |
| internal refs | 367408 | 365401 | -2007 |
| relative refs | 243277 | 239553 | -3724 |
| external refs | 599972 | 600818 | 846 |
| external checked | 567209 | 571312 | 4103 |
| internal-dangling | 46587 | 45290 | -1297 |
| relative-dangling | 6610 | 4228 | -2382 |
| external-bad | 13457 | 13817 | 360 |
| supplement refs | 28669 | 28401 | -268 |
| unchecked-structural | 28169 | 33189 | 5020 |
| versioned/outdated | 12194 | 12194 | 0 |
| faults total | 66654 | 63335 | -3319 |

fault は checked supplement invalid を含む従来どおりの 3 kind 合計で数えた。`ambiguous-structural` は fault CSV に入れず、per-law report の `unchecked_structural_refs` に保持する。

### 5.1 fault からの移行

`consult/corpus-diff-phase5.json` / `.md`。position identity で Phase 4 fault rows を追跡した近似である。

| transition | count |
|---|---|
| still-fault | 61336 |
| ambiguous-structural | 2358 |
| explicit-now-nonfault | 1584 |
| quoted-relative-now-nonfault | 787 |
| relative-now-nonfault | 385 |
| table-relative-now-nonfault | 170 |
| unresolvable-now-nonfault | 21 |
| unchecked-structural | 13 |

### 5.2 unresolvable 相当の分類

Phase 4 faults に `unresolvable` を持っていた relative は 1421 件だった。after との位置対応での内訳:

| outcome | count |
|---|---|
| ambiguous-structural | 1344 |
| table-caused | 47 |
| resolved-not-fault | 21 |
| resolved-target-missing | 9 |

ここで `resolved-not-fault` は正当な外部/内部 frame で解決され fault に残らなかったもの、`resolved-target-missing` は解決自体は一意になったが宛先不存在として検証 fault に残ったもの、`table-caused` は表セル起因で意味を一意に確定できないものである。詳細サンプルは `consult/phase5-unresolvable-outcomes.json`。

### 5.3 ambiguous-structural の内訳

| type | count |
|---|---|
| 同項 | 2294 |
| 同条 | 1564 |
| 前項 | 1310 |
| 前条 | 97 |
| 次条 | 45 |

ambiguity reason:

| reason | count |
|---|---|
| no-paragraph-antecedent-in-extraction-unit | 2294 |
| no-article-antecedent-in-extraction-unit | 1564 |
| non-unique-zenko-in-structural-unit | 1307 |
| no-neighbor-frame-in-extraction-unit | 142 |
| quote-frame-has-article-but-no-unique-paragraph | 3 |

### 5.4 法令ごとの差分

全法令の before/after と類型ラベルは `consult/corpus-diff-phase5.json`、上位は `.md` にある。主な減少:

| law | before | after | delta | labels |
|---|---|---|---|---|
| 介護保険法施行令 | 913 | 640 | -273 | relative-ambiguous-structural, table-relative-nonfault, quoted-relative-nonfault, faults-reduced |
| 国民健康保険法施行令 | 1054 | 871 | -183 | relative-ambiguous-structural, table-relative-nonfault, faults-reduced |
| 高齢者の医療の確保に関する法律施行令 | 816 | 654 | -162 | relative-ambiguous-structural, table-relative-nonfault, faults-reduced |
| 貸金業法施行令 | 144 | 8 | -136 | relative-ambiguous-structural, table-relative-nonfault, faults-reduced |
| 資産の流動化に関する法律施行令 | 127 | 46 | -81 | relative-ambiguous-structural, table-relative-nonfault, faults-reduced |
| 輸出差止申立て等又は輸入差止申立て等に係る損害賠償供託金に関する規則 | 109 | 33 | -76 | relative-ambiguous-structural, table-relative-nonfault, faults-reduced |
| 地方自治法施行令 | 1203 | 1131 | -72 | relative-ambiguous-structural, unresolvable-reclassified, quoted-relative-nonfault, relative-nonfault, faults-reduced |
| 外国居住者等の所得に対する相互主義による所得税等の非課税等に関する法律施行規則 | 253 | 182 | -71 | relative-ambiguous-structural, table-relative-nonfault, faults-reduced |
| 船員に関する育児休業、介護休業等育児又は家族介護を行う労働者の福祉に関する法律施行規則 | 424 | 361 | -63 | relative-ambiguous-structural, table-relative-nonfault, faults-reduced |
| 船員職業安定法 | 148 | 89 | -59 | quoted-relative-nonfault, faults-reduced |
| 金融機関の合併及び転換に関する法律施行令 | 72 | 14 | -58 | relative-ambiguous-structural, faults-reduced |
| 北朝鮮当局によって拉致された被害者等の支援に関する法律施行規則 | 64 | 6 | -58 | relative-ambiguous-structural, faults-reduced |

増加上位:

| law | before | after | delta | labels |
|---|---|---|---|---|
| 保険業法 | 662 | 775 | 113 | relative-ambiguous-structural, quoted-relative-nonfault, relative-nonfault, faults-increased |
| 租税特別措置法施行令 | 1482 | 1561 | 79 | relative-ambiguous-structural, table-relative-nonfault, quoted-relative-nonfault, relative-nonfault, faults-increased |
| 商標法施行規則 | 55 | 100 | 45 | relative-nonfault, faults-increased |
| 廃棄物の処理及び清掃に関する法律施行規則 | 50 | 95 | 45 | quoted-relative-nonfault, faults-increased |
| 水産業協同組合法 | 308 | 344 | 36 | quoted-relative-nonfault, relative-nonfault, faults-increased |
| 法人税法施行規則 | 357 | 392 | 35 | relative-ambiguous-structural, quoted-relative-nonfault, faults-increased |
| 温室効果ガス算定排出量等の集計の方法等を定める省令 | 54 | 82 | 28 | faults-increased |
| 資産の流動化に関する法律 | 411 | 438 | 27 | relative-ambiguous-structural, quoted-relative-nonfault, relative-nonfault, faults-increased |

分類変化の類型は、表 relative nonfault、引用 relative nonfault、unresolvable reclassified、structural unchecked、versioned outdated separated、faults reduced/increased で付けた。増加は、従来 internal へ落ちていた参照が正しい外部スコープで検証対象になり、実際に存在しない宛先が可視化されたものを主因とする。before 0 から fault が見えるようになった法令は 22 件・計 36 row で、law-level diff では `newly-visible-faults` ラベルにした。

## 6. 残った問題と Phase 6 への申し送り

1. valid main/external refs は per-law cache に全件保存されないため、`resolved-not-fault` は依然として elimination による推定を含む。
2. 読替表の左列 target provision と中欄/下欄の row 対応までは完全に解釈していない。無制限なセル state 持ち越しは避け、一意でないものは ambiguous に倒した。
3. 引用中の全文法令名が同じ引用内 `同法` の先行詞になるケースは、quote-aware な別 pass が必要で長尾として残る。
4. 正しい外部スコープ化で新たに見える external-bad には、実在候補と edition/構造長尾が混ざる。Phase 6 のクラスタ監査対象とする。
5. supplement-aware Lean encoding は Phase 4 時点どおり未実装で、Lean は main 意味論だけを対象にしている。

## 7. 成果物とコミット

- `results/summary.json` / `results/faults.csv` / `results/faults/faults-*.csv`: 最終全件結果
- `consult/phase5-recluster-before.md/.json`: 実装前クラスタリング
- `consult/phase5-rokupo-relative-baseline.json` / `-diff-final.json`: 六法 relative freeze と diff
- `consult/corpus-diff-phase5.md/.json`, `consult/phase5-aggregate.json`, `consult/phase5-gate-validation.json`, `consult/phase5-unresolvable-outcomes.json`
- `consult/lean-compile-phase5.txt`: Lean 4.33.1 compile log
