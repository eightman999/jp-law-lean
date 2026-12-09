# 実装委譲: TRIAGE-PLAN Phase 6 (長尾潰しと mechanical freeze)

`TRIAGE-PLAN.md` の Phase 6 を実装してください。仕様は計画書 §2 の P6 と
§3 の Phase 6 の記述です。Phase 0〜5 は完了済みです。これは機械修正の
最終フェーズで、成果物は「これ以上 rule で危険なく直せるものが無い」
ことの判定 (mechanical freeze) と、残候補への全件ラベル付けです。

**Phase 6 の先 (reading confirmation) には入らないこと。** reading
confirmation の進め方はオーナー判断待ちです。Phase 6 では、その判断
材料としてシナリオ再判定と工数の見直しまでを行います。

## 現在の baseline (Phase 5 完了時点)

- 全件: 法令 9,582・条 248,573・参照 internal 365,401 / relative 239,553 /
  external 600,818 (照合済 571,312)、supplement_refs 28,401 /
  unchecked_structural 33,189 / versioned_outdated 12,194
- fault 合計 63,335 (dangling_internal 45,290・dangling_relative 4,228・
  external_bad 13,817)。results/summary.json が正本。
- Phase 6 の開始前に、この状態を Phase 6 用 baseline として固定すること。

## 作業範囲

- ブランチ `triage-phase6` で作業する (作成済み・checkout 済み)。
- 残った fault を kind / law / src article / ext / structural_path で
  クラスタリングし、上位 100 クラスタを全部読む。クラスタ一覧と
  各クラスタへの処置 (修正する / ラベルのみ / 対象外) を結果 md に残す。
- P6 の長尾修正: 旧仮名・旧式接続詞 (`乃至`、`及`、`又ハ`、`並ニ` 等) を
  connector に入れる。`第X条第Y項第Z号又は第W号` 型の後段省略を
  明示参照に展開する。基準・規程など suffix 長尾。
- **回帰リスクへの注意 (計画書 P6)**: 接続詞を広げると、六法で防止した
  「文節を越えた外部スコープ持続」が復活し得る。六法の相対参照の
  解決先が変わる場合は Phase 5 と同様に全件リストアップ＋理由必須。
  変わらないのが理想で、変わらない場合はその旨を明記すること。
- 残候補すべてに mechanical triage ラベルを付ける:
  `extractor-remaining` / `structural` / `versioned` /
  `candidate-real` / `ambiguous`。ラベル付けの出力先 (faults CSV の
  列追加か別ファイルか) は、既存形式を壊さない形で選び、結果 md に
  明記すること。
- freeze 判定: 直近 2 回の全件再チェックで、新たに機械的と判明した
  fault の減少が 1% 未満、または新規修正 1 件あたりの削減が 100 件
  未満であることを実測で示す。Phase 5 の全件再チェックを「直近1回」
  として使ってよいが、Phase 6 内でも最低 1 回は全件再チェックを
  行い、判定の根拠を結果 md に書くこと。
- 実測残量に応じて保守 / base / 楽観のどのシナリオに居るかを再判定し、
  reading confirmation の工数を見直す (計画書 §4 の推定と比較する)。

## 不変条件 (ゲート)

1. `python3 -B -m unittest discover -s tests` が全件 pass (新規テスト含む)。
2. 六法・電子署名法・政令等の正しさ指標が不変: 六法の内部 dangling は
   刑訴の既知 2 件だけ、外部参照切れ 0、相対 dangling 0。電子署名法・
   会社法施行令・会社法施行規則はクリーン (Phase 5 終点の状態を維持)。
3. 六法の相対参照の解決先が変わる場合は全件リストアップ＋理由必須。
4. 再生成した六法・政令等の Lean ファイルは Lean 4.33.1 で
   コンパイル通過。
5. 参照総数や分類が変わる場合は、法令ごとの差分に類型ラベルを付けて
   結果 md に説明すること。
6. 累計減少 (baseline 145,117 から) が 75,000 件以上であること
   (Phase 5 終点で 81,782 件、到達済み。これを維持すること)。
   P6 自体の想定削減は 1,000〜3,000 件。

## 触らないもの

- reading confirmation 本体 (候補の読み直し・実在判定) には入らない。
  ラベル付けと工数見直しまで。
- 公開ポリシー (outdated を公開するか等) には触れない。
- 既存ドキュメント (TRIAGE-PLAN.md 等) の内容変更はしない。
- git push はしない。コミットは節目ごとにブランチへ積むこと
  (実行環境の再起動に備えるため)。
- e-Gov API の再取得はしない (data/corpus/ のローカルデータを使う)。

## 成果物

- ブランチ `triage-phase6` 上のコミット。
- `consult/RESULT-phase6.md`: 上位 100 クラスタの処置一覧、P6 実装
  内容、ゲート結果 (六法の相対参照の変更有無を含む)、全件再チェック
  の before (Phase 5) / after、freeze 判定とその実測根拠、残候補の
  ラベル別件数、シナリオ再判定と reading confirmation 工数の見直し、
  オーナー判断が要る事項 (§6 の未決項目のうち、次に決めるべきもの)。
- results/faults/ の分割 CSV を新しい fault 件数で再生成し、
  results/summary.json と一致させること (scripts/split_faults.py)。
