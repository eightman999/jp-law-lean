# Phase 6 result: 長尾潰しと mechanical freeze

ブランチ: `triage-phase6`。Phase 6 は機械修正の freeze と残候補の全件ラベル付けまでであり、reading confirmation 本体には入っていない。

## 1. 実施内容

P6 として `src/jp_law_lean/extract.py` に次を実装した。

- 旧式枝番 `第X条ノY` を canonical article path へ入れる。
- 接続詞に `及び` 系旧字体 (`及ビ`, `及ヒ`)、`或は/或ハ`, `乃至`, `若ハ`, `又ハ`, `並ニ`、単独の `及` を追加する。
- `規程`, `基準`, `細則`, `要領`, `指針`, `規約`, `内規`, `訓令`, `命令`, `条例` を suffix 長尾として外部スコープに入れる。`条例` は `条` を含むため canonical name の例外にした。
- `第X条第Y項第Z号又は第W号` 型の後段省略を 2 本目の明示参照へ展開し、`omitted_item_expansion` を付ける。
- 省略展開で anchor 号自体が無い場合は cascade 重複を抑止し、anchor が存在する場合だけ trailing 号を独立に検査する。

回帰テストは `tests/test_extract.py` の `Phase6LongTailTest` に追加した。

## 2. 全件再チェック before/after

before は `consult/baseline-phase6-law-metrics.json`、after は `results/summary.json`。

| metric | Phase 5 baseline | Phase 6 after | delta |
|---|---:|---:|---:|
| laws | 9,582 | 9,582 | 0 |
| articles | 248,573 | 248,573 | 0 |
| internal refs | 365,401 | 379,319 | +13,918 |
| relative refs | 239,553 | 239,492 | -61 |
| external refs | 600,818 | 614,294 | +13,476 |
| external checked | 571,312 | 583,946 | +12,634 |
| internal dangling | 45,290 | 45,139 | -151 |
| relative dangling | 4,228 | 4,211 | -17 |
| external bad | 13,817 | 14,174 | +357 |
| **fault total** | **63,335** | **63,524** | **+189** |
| supplement refs | 28,401 | 28,669 | +268 |
| unchecked structural | 33,189 | 33,453 | +264 |
| versioned/outdated | 12,194 | 12,374 | +180 |

fault 総数は +189 だが、これは悪化ではなく recall 増加による新規可視化が主因である。baseline 位置ベースの遷移は `consult/corpus-diff-phase6.json/md` の通り:

- 変わらず fault: 62,968
- fault でなくなったもの: 362
  - old orthography: 257
  - suffix longtail: 50
  - plain explicit: 44
  - quoted explicit: 5
  - relative: 5
  - law-name prefix: 1
- fault から versioned/unchecked 側へ分離: 5
- 新たに可視化された fault: 556

新規可視化 556 の内訳は、old-orthography context 369、omitted-item expansion 152 を含む。代表増加は阪神・淡路大震災特別財政援助法 (+68)、国民年金法施行経過措置政令 (+36)、阪神・淡路大震災厚生省特例省令 (+22)、指定公証人電磁記録省令 (+21)。これらは旧式接続詞・省略列挙を読めるようになった結果、以前は抽出されなかった参照が検査対象に入ったものである。削減上位は船舶安全法施行令 (-23)、船舶安全法 (-16)、農村負債整理組合法 (-15)、民法施行法 (-10)。

参照総数が増えたのは同じ recall 増加による。主な類型ラベルは `old-orthography-scope-fixed`, `suffix-longtail-externalized`, `internal-externalized`, `reference-recall-increased`, `omitted-item expansion` である。法令ごとの delta とラベルは `consult/corpus-diff-phase6.json/md` に記録した。

## 3. mechanical freeze 判定

freeze 判定は **成立** とする。根拠:

- 直近の Phase 6 全件再チェックで、baseline fault 63,335 のうち機械修正により fault でなくなったのは 362 件、versioned/unchecked 側への分離まで入れても 367 件である。
- 367 / 63,335 = **0.58%** で、完了ゲートの「新たに機械的と判明した fault の減少が 1% 未満」を満たす。
- 参考として、4 つの P6 機構群 (旧接続詞/旧枝番、省略列挙、suffix 長尾、cascade 抑止) 単純平均でも 367/4 = 91.8 件/機構で、もう一方の閾値「新規修正 1 件あたり 100 件未満」も満たす。
- 新規可視化 556 件は既存 fault を機械的に消せた量ではなく、recall 増加で検査対象が増えた量である。freeze 判定は「危険なく rule で消せる残量」に対するものなので、gross resolution の 0.58% を使う。

累計減少は 145,117 - 63,524 = **81,593 件**で、75,000 件以上のゲートを維持している。Phase 5 終点の 81,782 件からは 189 件戻ったが、これは上記の recall 増加であり、修正済み fault の復活ではない。

## 4. 共通ゲート

- `python3 -B -m unittest discover -s tests`: **77 tests pass**。
- 9 fixture law の正しさ指標: `scripts/validate_phase6.py` で **すべて pass**。
  - 六法の internal dangling は刑訴の既知 2 件のみ。
  - 六法の external-bad 0、relative dangling 0。
  - 電子署名法・会社法施行令・会社法施行規則はクリーン。
  - 詳細は `consult/phase6-gate-validation.json`。
- 六法の相対参照解決先: `consult/phase6-rokupo-relative-diff-current.json` で **変更なし**。1,976/1,976 件が unchanged で、`keiso` を含め changed は空。したがって全件リストアップ対象の変更は無い。
- Lean 4.33.1 compile: 9 件すべて pass。
  - `DenshiShomei.lean`, `lean/Kenpo.lean`, `lean/Minpo.lean`, `lean/Shoho.lean`, `lean/Keiho.lean`, `lean/Minso.lean`, `lean/Keiso.lean`, `lean/KaishahoSeirei.lean`, `lean/KaishahoKisoku.lean`。
  - 実行ログは `/tmp/lean-*.log`; 終了ステータスはすべて 0 だった。
- `results/faults/` は `scripts/split_faults.py` で再生成し、63,524 rows / 4 files。`results/summary.json` と一致する。

fixture law の参照総数変化は、抽出 recall 増加によるもので正しさ指標は不変だった。六法では民法 internal +2、民事訴訟法 internal +3、刑事訴訟法 internal +31/external +6。電子署名法 internal +7。会社法施行規則 internal +23/external +69。いずれも dangling/external-bad/relative-dangling は増えていない。

## 5. 上位 100 クラスタの調査と処置

クラスタリングは kind / law / src article / ext / structural_path で行い、pre-implementation baseline では 35,901 clusters、上位 100 で 4,410 rows をカバーした。上位 100 はすべて読み、`修正する` 4、`ラベルのみ` 23、`対象外` 73 とした。

処置の意味:

- `修正する`: P6 で安全に rule 化できるもの。実際には省略列挙クラスタ 4 件を実装した。
- `ラベルのみ`: 読替・引用・複雑列挙・相対照応などで、機械的に確定できず reading confirmation 候補に残すもの。
- `対象外`: 表/列の構造片、明示的な版依存、または抽出器残課題として分離すべきもので、reading confirmation の実在 fault 候補には入れないもの。`extractor-remaining` は「実在 fault ではない確定」ではなく、抽出器 backlog へ戻す意味である。

全 100 行の一覧を次に残す。機械可読版は `consult/phase6-top100-treatments.json`、元のクラスタ詳細は `consult/phase6-clusters-before.json/md`。

| rank | count | law / path | signatures | dominant label | treatment | reason |
|---:|---:|---|---|---|---|---|
| 1 | 119 | 大都市地域における特別区の設置に関する法律施行令 / 条5/項1 | plain | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 2 | 109 | 市町村の合併の特例に関する法律施行令 / 条19/項1 | plain | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 3 | 101 | 道路整備特別措置法施行令 / 条15/項2/表1/行4/列2 | table-or-column | structural | 対象外 | 表・列の構造片であり reading confirmation の fault 候補から外す |
| 4 | 81 | 地方自治法施行令 / 条213_7/項1 | plain | ambiguous | ラベルのみ | 機械的に確定できず reading confirmation 候補として残す |
| 5 | 80 | 地方自治法施行令 / 条109/項1 | plain | ambiguous | ラベルのみ | 機械的に確定できず reading confirmation 候補として残す |
| 6 | 80 | 地方自治法施行令 / 条187/項1 | plain | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 7 | 72 | 高速自動車国道法施行令 / 条12/項1/表1/行4/列2 | table-or-column | structural | 対象外 | 表・列の構造片であり reading confirmation の fault 候補から外す |
| 8 | 70 | 武力攻撃事態等における国民の保護のための措置に関する法律施行令 / 条22/項2 | quoted-text,plain | ambiguous | ラベルのみ | 機械的に確定できず reading confirmation 候補として残す |
| 9 | 69 | 職業安定法施行規則 / 条25/項1 | quoted-text | ambiguous | ラベルのみ | 機械的に確定できず reading confirmation 候補として残す |
| 10 | 66 | 厚生年金保険法等の一部を改正する法律等の施行に伴う存続組合及び指定基金に係る特例業務等に関する省令 / 条14/項2 | plain,quoted-text | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 11 | 64 | 古物営業法施行規則 / 条1/項1/号2 | plain | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 12 | 64 | 国家公安委員会関係自動車運転代行業の業務の適正化に関する法律施行規則 / 条1/項1/号2 | plain | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 13 | 64 | 暴力団員による不当な行為の防止等に関する法律施行規則 / 条1/項1/号2 | plain | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 14 | 64 | 確認事務の委託の手続等に関する規則 / 条3/項1/号2 | plain | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 15 | 64 | 警備業の要件に関する規則 / 条2/項1/号2 | plain | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 16 | 60 | 風俗営業等の規制及び業務の適正化等に関する法律施行規則 / 条6/項1/号2 | plain | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 17 | 55 | 道路法施行令 / 条1_7/項3/表1/行10/列2 | table-or-column | structural | 対象外 | 表・列の構造片であり reading confirmation の fault 候補から外す |
| 18 | 54 | 企業価値担保権に関する信託業務に関する内閣府令 / 条23/項1 | external,quoted-text | ambiguous | ラベルのみ | 機械的に確定できず reading confirmation 候補として残す |
| 19 | 54 | 国家公安委員会関係自動車運転代行業の業務の適正化に関する法律施行規則 / 条1/項1/号8 | plain | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 20 | 54 | 大都市地域における特別区の設置に関する法律施行令 / 条8/項1 | plain | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 21 | 54 | 確認事務の委託の手続等に関する規則 / 条3/項1/号8 | plain | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 22 | 54 | 警備業の要件に関する規則 / 条2/項1/号8 | plain | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 23 | 54 | 資産の流動化に関する法律 / 条129/項2 | plain,quoted-text | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 24 | 53 | 古物営業法施行規則 / 条1/項1/号8 | plain | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 25 | 53 | 暴力団員による不当な行為の防止等に関する法律施行規則 / 条1/項1/号8 | plain | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 26 | 52 | 風俗営業等の規制及び業務の適正化等に関する法律施行規則 / 条6/項1/号8 | plain | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 27 | 51 | 企業価値担保登記規則 / 条13/項1 | plain | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 28 | 51 | 商標法施行規則 / 条22/項1 | external,quoted-text | candidate-real | ラベルのみ | 機械的に確定できず reading confirmation 候補として残す |
| 29 | 50 | 市町村の合併の特例に関する法律施行令 / 条22/項1 | plain | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 30 | 49 | 船舶登記規則 / 条49/項1 | plain | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 31 | 49 | 行政手続における特定の個人を識別するための番号の利用等に関する法律施行規則 / 条19/項1 | plain | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 32 | 49 | 輸出水産業の振興に関する法律 / 条20/項1 | plain,quoted-text | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 33 | 48 | 保険業法 / 条61_8/項2 | plain,quoted-text | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 34 | 48 | 犯罪被害者等の権利利益の保護を図るための刑事手続に付随する措置に関する法律 / 条45/項1 | plain | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 35 | 48 | 道路法施行令 / 条1_7/項6/表1/行13/列2 | table-or-column | structural | 対象外 | 表・列の構造片であり reading confirmation の fault 候補から外す |
| 36 | 47 | 道路法施行令 / 条1_7/項4/表1/行6/列2 | table-or-column | structural | 対象外 | 表・列の構造片であり reading confirmation の fault 候補から外す |
| 37 | 46 | 農業用動産抵当登記規則 / 条40/項1 | plain | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 38 | 45 | 企業価値担保権に関する信託業務に関する内閣府令 / 条11/項1 | external,quoted-text | ambiguous | ラベルのみ | 機械的に確定できず reading confirmation 候補として残す |
| 39 | 44 | 地方自治法施行令 / 条106/項1 | plain | ambiguous | ラベルのみ | 機械的に確定できず reading confirmation 候補として残す |
| 40 | 44 | 地方自治法施行令 / 条114/項1 | plain | ambiguous | ラベルのみ | 機械的に確定できず reading confirmation 候補として残す |
| 41 | 44 | 地方自治法施行令 / 条117/項1 | plain | ambiguous | ラベルのみ | 機械的に確定できず reading confirmation 候補として残す |
| 42 | 44 | 地方自治法施行令 / 条213_5/項1 | plain | ambiguous | ラベルのみ | 機械的に確定できず reading confirmation 候補として残す |
| 43 | 44 | 地方自治法施行令 / 条214_4/項1 | plain | ambiguous | ラベルのみ | 機械的に確定できず reading confirmation 候補として残す |
| 44 | 44 | 地方自治法施行令 / 条215_4/項1 | plain | ambiguous | ラベルのみ | 機械的に確定できず reading confirmation 候補として残す |
| 45 | 43 | 土地収用法施行令 / 条7/項1/号2/表2/行2/列1 | table-or-column | structural | 対象外 | 表・列の構造片であり reading confirmation の fault 候補から外す |
| 46 | 43 | 沖縄の復帰に伴う地方税法の適用の特別措置等に関する政令 / 条2/項2 | plain | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 47 | 42 | 道路整備特別措置法施行令 / 条11_3/項1/表1/行7/列2 | table-or-column | structural | 対象外 | 表・列の構造片であり reading confirmation の fault 候補から外す |
| 48 | 42 | 道路整備特別措置法施行令 / 条15/項1/表1/行24/列2 | table-or-column | structural | 対象外 | 表・列の構造片であり reading confirmation の fault 候補から外す |
| 49 | 41 | 企業価値担保権に関する信託業務に関する内閣府令 / 条11/項1 | relative,quoted-text | ambiguous | ラベルのみ | 機械的に確定できず reading confirmation 候補として残す |
| 50 | 40 | 不動産特定共同事業法施行規則 / 条71/項1 | quoted-text,omitted-item-enumeration | ambiguous | 修正する | P6 の後段省略号展開で対処 |
| 51 | 40 | 事業性融資の推進等に関する法律施行令 / 条13/項1/表1/行2/列2 | table-or-column | structural | 対象外 | 表・列の構造片であり reading confirmation の fault 候補から外す |
| 52 | 40 | 商標法施行規則 / 条22/項1 | plain,quoted-text | ambiguous | ラベルのみ | 機械的に確定できず reading confirmation 候補として残す |
| 53 | 40 | 投資事業有限責任組合契約及び有限責任事業組合契約登記規則 / 条8/項1 | plain,quoted-text | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 54 | 39 | 働き方改革を推進するための関係法律の整備に関する法律の一部の施行に伴う経過措置に関する政令 / 条3/項2 | quoted-text,plain,omitted-item-enumeration | extractor-remaining | 修正する | P6 の後段省略号展開で対処 |
| 55 | 38 | 投資信託及び投資法人に関する法律 / 条139_10/項2 | plain,quoted-text | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 56 | 37 | 地方自治法施行令 / 条184/項1 | plain | ambiguous | ラベルのみ | 機械的に確定できず reading confirmation 候補として残す |
| 57 | 37 | 森林組合法 / 条92/項1 | plain,quoted-text | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 58 | 37 | 水産業協同組合法 / 条77/項1 | plain,quoted-text | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 59 | 37 | 農業協同組合法 / 条72_3/項1 | plain,quoted-text | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 60 | 36 | 意匠法施行規則 / 条19/項1 | plain,quoted-text | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 61 | 36 | 消費者の財産的被害等の集団的な回復のための民事の裁判手続の特例に関する法律 / 条53/項1 | plain | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 62 | 36 | 行政手続法施行令 / 条4/項1/号4 | plain | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 63 | 36 | 電波法施行規則 / 条51_15/項1/号1 | plain | ambiguous | ラベルのみ | 機械的に確定できず reading confirmation 候補として残す |
| 64 | 35 | 公職選挙法施行令 / 条1_2/項1 | plain | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 65 | 35 | 農林中央金庫法 / 条95/項1 | plain,quoted-text | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 66 | 34 | 投資信託及び投資法人に関する法律 / 条94/項1 | quoted-text,plain | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 67 | 33 | 働き方改革を推進するための関係法律の整備に関する法律の一部の施行に伴う経過措置に関する政令 / 条5/項2 | quoted-text,plain,omitted-item-enumeration | extractor-remaining | 修正する | P6 の後段省略号展開で対処 |
| 68 | 33 | 地方独立行政法人法 / 条123/項5 | plain,quoted-text | candidate-real | ラベルのみ | 機械的に確定できず reading confirmation 候補として残す |
| 69 | 32 | 森林組合法 / 条100/項2 | quoted-text,plain | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 70 | 32 | 船員法の一部を改正する法律の一部の施行に伴う国土交通省関係省令の整備及び経過措置に関する省令 / 条13/項1 | quoted-text,plain | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 71 | 32 | 道路整備特別措置法施行令 / 条16/項1/表1/行5/列2 | table-or-column | structural | 対象外 | 表・列の構造片であり reading confirmation の fault 候補から外す |
| 72 | 31 | 宅地建物取引業法施行令 / 条3/項1/号2 | plain | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 73 | 31 | 租税特別措置法施行規則 / 条23_8/項28 | quoted-text | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 74 | 30 | 市町村の合併の特例に関する法律 / 条47/項1 | plain,quoted-text | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 75 | 30 | 復興特別所得税に関する省令 / 条8/項4/号2 | plain | ambiguous | ラベルのみ | 機械的に確定できず reading confirmation 候補として残す |
| 76 | 30 | 沖縄振興開発金融公庫による産業労働者住宅資金の融通に関する命令 / 条2/項1 | plain,quoted-text,omitted-item-enumeration | extractor-remaining | 修正する | P6 の後段省略号展開で対処 |
| 77 | 30 | 証券取引等監視委員会の職員が検査及び犯則事件の調査をするときに携帯すべき証票等の様式を定める内閣府令 / 条1/項1/号1/枝1-1 | plain | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 78 | 30 | 警備業の要件に関する規則 / 条1/項1/号2/枝1-1 | plain | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 79 | 29 | 限定責任信託登記規則 / 条8/項1 | quoted-text,plain | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 80 | 29 | 電気事業法等の一部を改正する等の法律の施行に伴う経過措置に関する政令 / 条4/項1/表1/行73/列2 | table-or-column | structural | 対象外 | 表・列の構造片であり reading confirmation の fault 候補から外す |
| 81 | 29 | 電気事業法等の一部を改正する等の法律の施行に伴う経過措置に関する政令 / 条6/項1/表1/行70/列2 | table-or-column | structural | 対象外 | 表・列の構造片であり reading confirmation の fault 候補から外す |
| 82 | 28 | 原子力損害賠償補償契約に関する法律施行令 / 条1/項1/号1 | plain | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 83 | 28 | 地方自治法施行令 / 条121_3/項1/号1 | plain | ambiguous | ラベルのみ | 機械的に確定できず reading confirmation 候補として残す |
| 84 | 28 | 金融商品取引法施行令 / 条38_2/項2 | plain | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 85 | 27 | 内航海運組合法 / 条41/項1 | plain,quoted-text | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 86 | 27 | 各種法人等登記規則 / 条5/項1 | plain,quoted-text | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 87 | 26 | 一般社団法人等登記規則 / 条3/項1 | quoted-text,plain | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 88 | 26 | 医薬品、医療機器等の品質、有効性及び安全性の確保等に関する法律施行令 / 条75/項6 | plain,quoted-text | ambiguous | ラベルのみ | 機械的に確定できず reading confirmation 候補として残す |
| 89 | 26 | 土地収用法施行令 / 条7/項1/号3/表3/行3/列1 | table-or-column | structural | 対象外 | 表・列の構造片であり reading confirmation の fault 候補から外す |
| 90 | 26 | 税理士法 / 条48_21/項2 | plain,quoted-text | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 91 | 26 | 行政書士法 / 条13_21/項2 | plain,quoted-text | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 92 | 26 | 資産の流動化に関する法律 / 条38/項1 | external,quoted-text,relative | ambiguous | ラベルのみ | 機械的に確定できず reading confirmation 候補として残す |
| 93 | 26 | 輸出入取引法 / 条19/項1 | plain,quoted-text | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 94 | 26 | 長期信用銀行法 / 条17/項1 | plain | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 95 | 25 | 企業価値担保権に関する信託業務に関する内閣府令 / 条23/項1 | relative,quoted-text | ambiguous | ラベルのみ | 機械的に確定できず reading confirmation 候補として残す |
| 96 | 25 | 司法書士法 / 条46/項3 | plain,quoted-text | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 97 | 25 | 土地家屋調査士法 / 条41/項3 | plain,quoted-text | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 98 | 25 | 弁理士法 / 条55/項2 | plain,quoted-text | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 99 | 25 | 弁護士法 / 条30_30/項2 | plain,quoted-text | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |
| 100 | 25 | 社会保険労務士法 / 条25_25/項2 | plain,quoted-text | extractor-remaining | 対象外 | 抽出器残課題として分離し reading confirmation の fault 候補から外す |

## 6. 残候補の mechanical triage ラベル

出力は既存 `results/faults.csv` の schema を変えず、別ファイル **`results/faults-mechanical-labels.csv`** にした。`row_number` は `results/faults.csv` の 1-based row order で、`law,law_id,kind,ref,mechanical_label,label_reason` を持つ。集計 JSON は `consult/phase6-mechanical-labels.json`。`results/faults.csv` と同様に未圧縮 CSV は gitignore 対象なので、ブランチ上の保存物として **`consult/phase6-faults-mechanical-labels.csv.gz`** も置いた。

| label | rows |
|---|---:|
| structural | 25,067 |
| extractor-remaining | 17,524 |
| ambiguous | 13,121 |
| candidate-real | 7,423 |
| versioned | 389 |
| **total** | **63,524** |

主な reason:

| label / reason | rows |
|---|---:|
| structural / table-or-list-layout | 25,067 |
| extractor-remaining / internal-target-beyond-own-article-space | 11,977 |
| candidate-real / plain-explicit-reference | 7,423 |
| ambiguous / quoted-or-reading-replacement-context | 5,464 |
| extractor-remaining / law-name-prefix-not-resolved | 5,171 |
| ambiguous / relative-resolution-requires-reading | 4,573 |
| ambiguous / complex-enumeration-in-subordinate-law | 3,084 |
| versioned / historical-version-marker | 389 |
| extractor-remaining / old-orthography-longtail | 368 |
| extractor-remaining / suffix-scope-longtail | 8 |

注意: `internal-target-beyond-own-article-space` は「自法の最大条番号 +5 を超える internal 参照は外部スコープ欠落の可能性が高い」という heuristic であり、確定判定ではない。この約 1.2 万件をすべて extractor backlog に入れるか、reading confirmation で抜き取り監査するかはオーナー判断が要る。`complex-enumeration-in-subordinate-law` は同様に、下位法令内の複数条列挙を ambiguous 側へ寄せる保守的 heuristic である。

## 7. シナリオ再判定と reading confirmation 工数

reading confirmation の候補を `candidate-real + ambiguous` とすると:

- raw rows: **20,544**
- dedup clusters: **10,207**
  - dominant candidate-real: 4,570
  - dominant ambiguous: 5,637
- シナリオ判定: **base の下端** (楽観寄り)

raw rows は楽観上限 20,000 をわずかに超えるが、dedup clusters は base 帯 6,000〜14,000 の中で 10,207 であり、保守帯 15,000〜25,000 には達しない。したがって現在地は base。ただし base の中央ではなく下端で、楽観との境界にある。

工数見直し: TRIAGE-PLAN §5 の base 6,000〜14,000 clusters = 15〜40 人日を線形化すると、AI 一次読み + 監査で概ね 2.5〜3 人日 / 1,000 clusters。10,207 clusters では **約 26〜31 人日**。計画の base 見積もり 15〜40 人日の範囲内であり、中央寄りではあるが保守シナリオ追加 (+15〜30 人日) は現時点では不要と見る。人/オーナーが独立に読む量は、従前どおり confirmed 上位・uncertain を中心に 1,000〜3,000 clusters を想定する。AI だけで確定公開しない方針は変えない。

## 8. オーナー判断が要る事項

1. **reading confirmation の対象範囲**: `candidate-real + ambiguous` の 20,544 rows / 10,207 clusters を対象とし、`structural/versioned` を外すことでよいか。
2. **extractor-remaining の扱い**: 17,524 rows を抽出器 backlog へ戻してよいか。特に `internal-target-beyond-own-article-space` の 11,977 件は heuristic が強いので、10〜20% 抜き取り監査を入れるか。
3. **ambiguous の優先順位**: quoted/reading replacement, relative resolution, complex enumeration のどれを先に読むか。公開影響の大きい六法・税法人金・地方自治を優先するか。
4. **確認体制**: AI 一次読みに加える独立二次読みを人にするか別モデル/別プロンプトにするか、confirmed fault の公開基準をどこに置くか。
5. **outdated/versioned の公開方針**: Phase 6 の scope 外なので未決のまま。現行版 mismatch として公開しないことだけは reading confirmation の前提として確認が要る。

## 9. 成果物索引

- baseline: `consult/baseline-phase6-law-metrics.json`, `consult/baseline-phase6-faults.csv.gz`
- cluster review: `consult/phase6-clusters-before.json/md`, `consult/phase6-top100-treatments.json/md`
- corpus diff: `consult/corpus-diff-phase6.json/md`
- gate: `consult/phase6-gate-validation.json`, `consult/phase6-rokupo-relative-diff-current.json`
- labels: `results/faults-mechanical-labels.csv`, `consult/phase6-faults-mechanical-labels.csv.gz`, `consult/phase6-mechanical-labels.json`
- reading estimate: `consult/phase6-reading-estimate.json`
- final corpus: `results/summary.json`, `results/faults.csv`, `results/faults/faults-*.csv`
