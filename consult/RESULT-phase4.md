# TRIAGE-PLAN Phase 4 結果

ブランチ: `triage-phase4`  
実施日: 2026-12-09  
対象: `TRIAGE-PLAN.md` §2 P4 / §3 Phase 4

## 1. 結論

附則参照を本則と同じ条番号へ混ぜない `(law, namespace, article)` モデルへ移行し、旧法・改正前・従前の例による参照を fault から分離した。全件 cache refresh 付き再チェックは完走し、hard gate を大きく通過した。

- unittest: **56/56 pass**
- faults: **88,637 → 66,654**、**21,983 件減**
- Phase 0 baseline 145,117 からの累計減少: **78,463 件**
- hard gate: fault 90,117 以下 → **66,654 で pass**
- Phase 4 の期待減少 8,000〜16,000 件を **5,983 件上回る**
- split CSV: `results/faults/faults-000.csv`〜`faults-004.csv` の合計 **66,654 行**で `results/summary.json` と一致
- 代表 Lean 9 件: Lean 4.33.1 で **すべて compile pass**
- 代表 fixture の本則正しさ: 六法・電子署名法・会社法施行令は不変、刑訴は既知 2 件だけ、会社法施行規則は fixture では旧令参照 1 件を維持

## 2. namespace / 版依存モデル

参照は `(law, namespace, article)` で考える。`namespace` は `main` または `suppl`。

- `src_namespace` / `dst_namespace` を参照レコードへ出力する
- `附則第X条`、`法附則第X条`、`同法附則第X条` は `dst_namespace="suppl"`
- 附則ブロックは `SupplementBlock` として label・`AmendLawNum`・`Extract`・条/項/号構造を保持する
- corpus structure index も法令ごとの `supplements` を持ち、外部法令照合はこの簡略構造を使う
- 一意な附則だけを検証する。一意でない場合は fault にせず `classification="unchecked-structural"` とする
- `旧法`、`改正前`、`従前の例による/により` は `classification="versioned-outdated-candidate"` に分離する。公開ポリシーには触れていない

附則選択の解決種別は `suppl_resolution` に残る。

- `single-supplement`: 附則が 1 個だけ
- `amendment-law-num`: 元号つき法令番号が AmendLawNum と一意一致
- `amendment-law-num-text` / `amendment-era-year`: 法令番号・元号年テキストから一意選択
- `amendment-act-own-supplement`: 改正法自身で AmendLawNum 空の原本則附則を選択
- `ambiguous-supplement`: 一意でない
- `target-law-structure-unavailable`: 対象法令構造が corpus にない
- `partial-supplement-extract`: `Extract="true"` で対象条が抜粋外
- `unresolved-qualified-supplement`: 内部参照だが qualifier が未解決の外部・改正法略称

## 3. 実装内容

- `parse.py`: `SupplementBlock` に `extract`、条 key、項/号存在表を追加。`LawStructure.law_num`、外部法令用 `ExternalSupplement` を追加
- `extract.py`:
  - `附則` marker と直前 qualifier を抽出
  - `及び`、`並びに` だけでなく `乃至`、`若ハ`、`又ハ` の列挙でも namespace を継続
  - 附則参照を一意な supplement block へ照合し、非一意なら unchecked へ移す
  - 版依存指定を main/附則の両方で分離。`改正前の法附則第X条`、alias 定義括弧 `(以下「旧法」という。)`、`ノ` の旧仮名遣い、`法律` で終わる正式名にも対応
  - 相対参照の先行詞 state にも namespace / qualifier を保持
- `check_corpus.py`: structure index に `law_num` と supplement 構造を格納。summary に `supplement_refs`、`unchecked_structural`、`versioned_outdated` を追加
- `lean_gen.py`: 現行 Lean checker には main namespace 参照だけを出力する。supplement-aware Lean 表現は Phase 5 以降の申し送りとし、既存 main 意味論を変えない
- `scripts/compare_phase4.py`, `scripts/summarize_phase4.py`, `scripts/validate_phase4.py`: 差分・分類集計・ゲート監査を追加

## 4. 正しさゲート

### 4.1 unittest

```sh
python3 -B -m unittest discover -s tests
```

結果: **56 tests, OK**。追加テストは次を直接確認する。

- `附則第X条` が main article X にならない
- 複数附則では ambiguous が fault でなく unchecked-structural になる
- AmendLawNum で一意な附則を選べる
- `法附則` / `同法附則` が external supplement namespace になる
- `Extract="true"` の抜粋外参照は unchecked になる
- 旧法・改正前・従前の例は external-bad ではなく versioned になる
- `改正前の法附則`、alias 定義括弧つき旧令、旧仮名遣い `ノ`、旧式列挙 `乃至/若ハ/又ハ` を扱える

### 4.2 代表 fixture

`consult/golden-diff-phase4.json` の current metrics は Phase 3 fixture と変わらず、本則側の参照数も不変だった。

| fixture | internal dangling | relative dangling | external bad |
|---|---:|---:|---:|
| 電子署名法 | 0 | 0 | 0 |
| 日本国憲法 | 0 | 0 | 0 |
| 民法 | 0 | 0 | 0 |
| 商法 | 0 | 0 | 0 |
| 刑法 | 0 | 0 | 0 |
| 民事訴訟法 | 0 | 0 | 0 |
| 刑事訴訟法 | 2 (既知) | 0 | 0 |
| 会社法施行令 | 0 | 0 | 0 |
| 会社法施行規則 | 1 (旧令参照) | 0 | 0 |

corpus 全体照合では会社法施行規則が Phase 3 baseline 時点で既に 0 件だった。これは fixture 用の簡略 external data と full corpus structure index の差による既存差異であり、Phase 4 での退行ではない。before/after とも 0 件だった。

### 4.3 Lean

再生成した 9 件はすべて Lean 4.33.1 で rc=0 (`consult/lean-compile-phase4.txt`)。generated file は本則意味論が変わらないよう main namespace のみを出力するため、代表ファイルの Lean semantic comparison は Phase 3 と一致した (`consult/lean-golden-diff-phase4.json`)。

## 5. 全件再チェック

最終抽出器で `python3 -B scripts/check_corpus.py --refresh` を 1 回完走した。`results/check-phase4-final.log`、9,582 法令。

| 指標 | Phase 3 baseline | Phase 4 after | delta |
|---|---:|---:|---:|
| laws | 9,582 | 9,582 | 0 |
| articles | 248,573 | 248,573 | 0 |
| internal refs | 399,573 | 367,408 | -32,165 |
| relative refs | 246,706 | 243,277 | -3,429 |
| external refs | 604,684 | 599,972 | -4,712 |
| external checked | 568,651 | 567,209 | -1,442 |
| internal-dangling | 64,128 | 46,587 | -17,541 |
| relative-dangling | 8,938 | 6,610 | -2,328 |
| external-bad | 15,571 | 13,457 | -2,114 |
| **faults total** | **88,637** | **66,654** | **-21,983** |
| supplement refs | - | 28,669 | - |
| unchecked-structural | - | 28,169 | - |
| versioned/outdated | - | 12,194 | - |

参照総数が減るのは、fault だった参照を消したのではなく、supplement / versioned / unchecked の別分類へ移したためである。`supplement_refs` は checked 500 件 + unchecked 28,169 件 = 28,669 件と一致する。

### 5.1 附則照合の内訳

`consult/phase4-aggregate.json`。

- checked supplement refs: **500**
  - exists=true: **275**
  - exists=false: **225** (これらは引き続き fault)
- unchecked-structural: **28,169**
  - `ambiguous-supplement`: 21,947
  - `target-law-structure-unavailable`: 4,939
  - `partial-supplement-extract`: 780
  - `unresolved-qualified-supplement`: 503
- checked の解決種別: single 261・AmendLawNum 160・era/year 79

checked が少ない理由は、附則参照の多くが複数改正法を持つ年金・共済・恩給系法令に集中し、年だけでは一意にならないためである。空の AmendLawNum を任意 qualifier へ一致させる初期実装は false positive になり得るため排除し、一意性が確認できる場合だけ照合する保守的な実装にした。

### 5.2 版依存参照

versioned/outdated candidate は **12,194** 件。

- `改正前`: 7,581
- `旧法`: 4,446
- `従前の例`: 167

これらは faults CSV に出さず、per-law report の `versioned_refs` にだけ保持する。公開ポリシーは変更していない。

### 5.3 fault から移った参照の三分内訳

`consult/corpus-diff-phase4.json` / `.md`。structural identity (source path・destination key・unit type、external target は loose fallback) で Phase 3 fault rows を追跡した。

| 再分類 | 件数 | 説明 |
|---|---:|---|
| 検証できるようになったもの | **7,294** | supplement valid として直接確認できた 149 件 + fault に残らず別分類にも一致しなかった 7,145 件。後者は主に `乃至/及ヒ` 列挙で外部法令 scope が継続し、internal dangling ではなく外部法令構造へ照合できるようになったもの。per-law cache は valid main refs を保存しないため逆引き推定を含む |
| unchecked-structural | **15,649** | 一意でない附則、対象構造なし、抜粋附則、未解決 qualifier |
| versioned-outdated | **4,468** | 旧法・改正前・従前の例 |
| fault に残る | 61,226 | 同一または loose identity で引き続き fault |

件数は参照 identity の多重出現を multiset で処理した近似である。特に「検証できるようになったもの」の 7,145 件は、after の per-law report が valid main/external refs を保持しない設計上、直接 key 一致ではなく elimination による推定である。逆方向監査では after fault に新規一致しない行は 258 件だけで、大きな未説明の fault 増加はない。

### 5.4 法令別差分

主な減少は年金・共済の経過措置政令に集中した。全件は `consult/corpus-diff-phase4.md` を参照。

| law | before | after | delta |
|---|---:|---:|---:|
| 地方公務員等共済組合法による長期給付等経過措置政令 | 1,656 | 357 | -1,299 |
| 厚生年金保険の保険給付等経過措置政令 | 1,444 | 306 | -1,138 |
| 国家公務員共済組合法による長期給付等経過措置政令 | 1,416 | 311 | -1,105 |
| 公的年金経過措置政令 | 1,782 | 895 | -887 |
| 国民年金法等改正法施行経過措置政令 | 1,120 | 300 | -820 |
| 移行農林共済年金等経過措置政令 | 985 | 241 | -744 |
| 厚生年金保険法施行令 | 677 | 188 | -489 |

増加したのはごく少数で、最大は租税条約等実施特例法の +46。主に外部 scope が正しくつながったことで、従来は拾えなかった外部参照を検証対象へ入れたためである。

## 6. faults CSV の扱い

`results/faults.csv` は引き続き fault だけを含む。`unchecked-structural` と `versioned-outdated-candidate` は CSV に出さず、per-law report に保持する。checked supplement で exists=false のものは引き続き fault として出る。split 後の行数は 66,654 で summary と一致する。

## 7. 残った問題と Phase 5 への申し送り

1. supplement-aware Lean encoding は未実装。現行 Lean は main のみで、supplement refs は Lean checker に出していない。
2. valid main refs が per-law cache にないため、fault から外れた参照の一部は elimination 推定になる。Phase 5 では compact な参照 identity index を cache に入れるべき。
3. `ambiguous-supplement` が 21,947 件と大きい。改正法略称と法令番号の alias environment を条単位で引き継げば、一意解決できるものがある。
4. 構造がない廃止済み改正法は 4,939 件あり、corpus 内だけでは検証できない。e-Gov 再取得は今回の範囲外。
5. 旧仮名遣い `第八条ノ十五` の多段表記は条番号 parse が不完全で、versioned 分離はできても fine-grained validation は残る。
6. `従前の例により` は versioned candidate に分離したが、outdated の公開判断は依頼どおり後フェーズへ残す。
7. ctx 文字列だけからの後監査では、引用文・準用文言中の附則言及と対象参照 token を完全には区別できない。将来は参照レコードに match span を保存すべき。

## 8. コミット

- `87f27d5` Phase 4 baseline freeze
- `5d6ccd7` supplementary namespace implementation
- `f652bcc` versioned supplement separation
- `c9ce577` representative Lean verification
- `333daad` restart recovery checkpoint
- 最終コミット: 全件結果・差分集計・本報告
