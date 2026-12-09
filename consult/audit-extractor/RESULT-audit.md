# extractor-remaining 抜き取り監査 最終結果

対象: Phase 6 で `extractor-remaining` とラベルされた 17,524 件のうち、最大 reason
`internal-target-beyond-own-article-space` (11,977 件、全件 internal-dangling) から
10% 抜き取りした **1,198 件** (seed 20261210)。標本は `consult/audit-sample-ids.json`、
ケース詳細は `consult/audit-extractor/sample-cases.json`、バッチは
`consult/audit-extractor/batch-aud-001.md` 〜 `batch-aud-030.md`。

rubric (4値): correct = ヒューリスティクス (参照先は自法令の条空間に無いので
internal-dangling として正しい) が正しい / wrong-real = 法令側の誤り候補 /
wrong-other = ヒューリスティクスは外れているが実エラーではない / unverifiable。

## 二系統の結果

| 系統 | correct | wrong-real | wrong-other | unverifiable |
|---|---:|---:|---:|---:|
| Genspark GPT-6.2 Sol | 1,180 (98.5%) | **0** | 18 | 0 |
| Devin SWE-2.1-high | 1,184 (98.8%) | **0** | 5 | 9 |

- verdict レベルの一致率: **97.4%** (不一致 31 件)。不一致は全て
  correct / wrong-other / unverifiable の振り分けの差で、**wrong-real の有無に
  関する不一致はゼロ**。
- パイロット (aud-001, 40件) では両系統とも全件 correct で完全一致。

## 不一致の内訳

- Genspark の wrong-other 18 件 (`verdicts-genspark-exceptions.jsonl` に理由全文):
  大半は**読替表の行指定** (aud-020 の 13 件が典型) と、定義された総称・略称
  (「第八十三条の九等の規定」「第十五条等減額」) で、「条文参照そのものではない」
  という分類。SWE-2 はこれらを「参照先が実在しないという結論は正しい」として
  17 件を correct、1 件 (row 58416) を unverifiable とした。
- SWE-2 の wrong-other 5 件は内部参照と読める列挙などで、Genspark は全件 correct。
- SWE-2 の unverifiable 9 件は「裸の条項列挙で参照先法令を特定不能」型。

## 結論

- **このヒューリスティクスに法令側の実エラーは隠れていない**ことが、独立した
  二系統 (GPT 系と SWE-2 系) の双方で裏付けられた (wrong-real 0/1,198 ×2系統)。
- したがって `internal-target-beyond-own-article-space` の 11,977 件は、
  extractor-remaining の backlog として確定させてよい。
- 副次的な知見: 標本の約 1.5% は読替表の行指定や総称・略称であり、そもそも
  条文参照として数えるべきでないものが混ざっている。抽出器側で表の行見出しを
  参照として拾わないようにするのが、残りの精度改善として最も効く一点。

## 保管上の注記

- SWE-2 系統の verdict は全件ファイル化した (`verdicts-swe2/aud-001..030.jsonl`、
  集計は `SWE2-AUDIT-RESULT.md`)。
- Genspark 系統はチャット形式のため、全件の JSONL はローカルに保存していない。
  集計 (correct 1,180 / wrong-other 18 / wrong-real 0) と、wrong-other 18 件の
  理由全文 (`verdicts-genspark-exceptions.jsonl`) を本結果の根拠とする。
  全文は Genspark 側の各チャット (aud-001〜030) に残っている。
