# 実装委譲: TRIAGE-PLAN Phase 2 (構造単位・表・号リスト)

`TRIAGE-PLAN.md` の Phase 2 を実装してください。仕様は計画書 §2 の P2 と
§3 の Phase 2 の記述です。Phase 0+1 は完了済みで、その成果 (golden diff
ハーネス scripts/golden_diff.py、tests/golden/baseline-phase0.json、
法令名のコーパス語彙解決) が前提になります。

## 現在の baseline (Phase 1 完了時点)

- 全件: 法令 9,582・条 248,573・参照 internal 399,219 / relative 248,429 /
  external 590,043 (照合済 550,580)
- fault 合計 110,627 (dangling_internal 74,326・dangling_relative 12,974・
  external_bad 23,327)。results/summary.json が正本。
- Phase 2 の開始前に、この状態を Phase 2 用 baseline として固定すること。

## 作業範囲 (P2)

- ブランチ `triage-phase2` で作業する (作成済み・checkout 済み)。
- 条文テキストを構造単位で保持し、表・号・様式の平坦化を止める:
  - ParagraphSentence / Item / Subitem / TableColumn / Column を別々の
    extraction unit として保持する。unit 境界では文を切り、表セル同士を
    無区切りで連結しない。
  - 初期実装では表セルは単に分離し、スコープを漏らさない代わりに推測も
    しない。次に読替表では「対象規定列 / 読み替え字句列 / 準用先列」の
    構造を利用し、行内の基準法令だけを限定伝播する。
  - extraction unit に structural_path (条・項・号・表・行・列) を持たせ、
    relative 解決と fault 出力に残す。
- 回帰リスクが非常に高い変更なので、まずフラグ付き並行抽出 (旧/新の
  diff レポート) を作り、代表法令セットで差分を確認してから切り替える。
- 代表検証法令: 地方自治法施行令、企業価値担保登記規則、
  金融商品取引法施行令、電気事業法施行規則、社債株式等振替命令。

## 不変条件 (ゲート)

1. `python3 -B -m unittest discover -s tests` が全件 pass (新規テスト含む)。
2. 六法・電子署名法・政令等の正しさ指標が不変 (Phase 0 の golden 条件と
   同じ): 六法の内部 dangling は刑訴の既知 2 件だけ、外部参照切れ 0、
   相対 dangling 0。電子署名法・会社法施行令はクリーン、会社法施行規則の
   dangling は旧令参照 1 件だけ。
3. 地方自治法施行令の表セルが別 unit になり、
   `第九十五条の三地方自治法...` のような無区切り連結が extraction
   input に残らないこと。
4. 企業価値担保登記規則の読替表で、少なくとも「準用元法令」「読替対象」
   「準用先」が row/column 情報つきで出力されること。
5. 参照総数や分類が変わる場合は、法令ごとの差分に類型ラベルを付けて
   結果 md に説明すること。
6. 再生成した代表法令の Lean ファイルは Lean 4.33.1 でコンパイル通過。
7. フェーズ末に全件再チェックを 1 回 (キャッシュが新しい抽出器を反映
   すること)。期待: Phase 1 からさらに 8,000〜18,000 件減。
   hard gate: baseline 145,117 からの累計減少 35,000 件以上
   (fault 110,117 以下)。期待累計レンジは 40,000〜65,000 件減。

## 触らないもの

- Phase 3 以降 (多段枝番、附則 namespace、相対参照の作り替え) には
  手を出さない。Phase 2 の過程で必要になった最小限の基盤変更は、
  理由を結果 md に書けば可。
- 既存ドキュメント (TRIAGE-PLAN.md 等) の内容変更はしない。
- git push はしない。コミットは節目ごとにブランチへ積むこと
  (実行環境の再起動に備えるため)。
- e-Gov API の再取得はしない (data/corpus/ のローカルデータを使う)。

## 成果物

- ブランチ `triage-phase2` 上のコミット。
- `consult/RESULT-phase2.md`: 実装内容、旧/新 diff の要約、ゲート結果、
  全件再チェックの before (Phase 1) / after (kind 別・上位法令の変化)、
  分類が変わった参照の差分説明、残った問題と Phase 3 への申し送り。
- あわせて results/faults/ の分割 CSV を新しい fault 件数で再生成し、
  results/summary.json と一致させること。
