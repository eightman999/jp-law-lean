# 委譲タスク: extractor-remaining heuristic の独立監査 (SWE-2 系統)

## 背景

jp-law-lean の Phase 6 で、残候補 63,524 件に機械ラベルを付けた。そのうち
extractor-remaining の最大理由 `internal-target-beyond-own-article-space`
(11,977 件) は「内部参照の参照先条番号が自法令の条の範囲を超えているので、
実は別法令への参照を抽出器が自法令宛と誤記録したものだろう」という
heuristic である。この heuristic が正しいかを、10% 抜き取り (1,198 件、
seed 固定) で監査している。Genspark GPT-6.2 Sol による監査が並行して
走っている。あなたの仕事は、同じ標本に対する **もう一つの独立系統の判定**
である。

## 入力

- `consult/audit-extractor/batch-aud-001.md` 〜 `batch-aud-030.md`
  (各ファイル冒頭に rubric がある。各 40 件前後、合計 1,198 件)
- 各ケースには row 番号、法令名と law_id、自法令の条数と最大条番号、
  引用位置、参照先、自法令として記録された参照先、引用文脈 (ctx) が
  含まれている。

## やること

1. 全 30 バッチを順に読み、各ケースを rubric の4値で判定する:
   correct / wrong-real / wrong-other / unverifiable。
   confidence (high/medium/low) と 50 字以内の reason (日本語) を付ける。
2. 判定はケースに提示された情報 (特に ctx の文脈) に基づいて行う。
   外部データの取得や推測での補完はしない。判断材料が足りなければ
   unverifiable に倒す。
3. 結果を `consult/audit-extractor/verdicts-swe2/aud-NNN.jsonl`
   (NNN はバッチ番号、1行1件の JSON: {"row","verdict","confidence","reason"})
   に書く。
4. 5 バッチごとに git コミットする (メッセージ例: "audit-swe2: aud-001..005")。
   push は禁止。ブランチは audit-swe2 のまま作業する。
5. 全バッチ完了後、`consult/audit-extractor/SWE2-AUDIT-RESULT.md` に
   集計 (verdict 別件数、confidence 別件数、wrong-real の row 一覧と
   その理由の要約) を書いて最終コミットする。

## 進め方 (重要)

- 最初のセッションが 26 分で成果物ゼロだった。今回は読み込みを最小化し、
  **バッチを1つ読んだら、そのバッチの verdict ファイルを書いてコミット
  してから次に進む**こと。30 バッチ全部を読んでから書き始める進め方は禁止。
- コミットはバッチごと (メッセージ: "audit-swe2: aud-NNN")。
- 各バッチの所要を意識し、1 バッチを読み切るのに時間がかかる場合は
  ctx の文脈だけで判定を進める (追加のファイル探索はしない)。

## 制約

- 触ってよいのは `consult/audit-extractor/verdicts-swe2/` と
  `consult/audit-extractor/SWE2-AUDIT-RESULT.md` だけ。他のファイルは
  変更しない。
- 既存の verdicts (Genspark 分、`consult/audit-extractor/verdicts/`) は
  読まない。独立判定が目的なので、先行判定に引きずられないこと。
- 全 1,198 件を欠けなく判定する。バッチ内の件数と JSONL の行数が
  一致することを各バッチで確認する。
