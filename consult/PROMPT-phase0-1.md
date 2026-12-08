# 実装委譲: TRIAGE-PLAN Phase 0 + Phase 1 (機械修正の最初の一手)

`TRIAGE-PLAN.md` (repo ルート) の Phase 0 と Phase 1 を実装してください。
計画書の §2 P1 と §3 の Phase 0 / Phase 1 の記述が仕様です。

## 作業範囲

- ブランチ `triage-phase0-1` を切って作業する (main から分岐)。
- Phase 0: baseline freeze と再現ハーネス
  - 現行の fault 集計 (results/summary.json の値) と、六法・電子署名法・
    会社法施行令・会社法施行規則の report を golden として固定し、
    参照単位で diff できる仕組み (テストまたはスクリプト) を作る。
  - P1 の代表 ctx から最小 failing test を先に作る: 施行令フルネーム、
    略称「令」、同令、読点入り法律名 (社債、株式等の振替に関する法律 型)。
- Phase 1: P1 の実装
  - 法令名の解決を、suffix パターン依存からコーパス語彙ベースへ。
    施行令・政令・省令・規則を外部法令の宛先として正しく認識すること。
  - 略称「令」・同令 の解決、alias の拡充。
  - check_corpus.py の代表法令セットでも同じ解決が効くこと
    (corpus 側の候補 preselection と矛盾しないこと)。

## 不変条件 (ゲート)

1. `python3 -B -m unittest discover -s tests` が全件 pass (新規テスト含む)。
2. 六法・電子署名法・政令等の正しさ指標が不変:
   - 六法の内部 dangling は刑訴の既知 2 件だけ、外部参照切れ 0、相対 dangling 0
   - 電子署名法: 内部 dangling 0、外部 4 件とも存在
   - 会社法施行令: 全参照クリーン
   - 会社法施行規則: dangling は旧令参照 1 件だけ、外部参照切れ 0
3. 参照総数や内部分類が変わる場合は、法令ごとの差分に類型ラベルを付けて
   結果 md に全件説明すること。「fault が減った」だけでは完了にしない。
4. 再生成した六法・政令等の Lean ファイルは Lean 4.33.1 でコンパイル通過
   (`elan run leanprover/lean4:v4.33.1 lean <file>`)。
5. フェーズ末に全件再チェックを 1 回行う。注意: check_corpus.py は
   results/per-law/ のキャッシュを再利用するため、再チェック前に
   キャッシュを消すこと (消し方はスクリプト側の小さな改修でも可)。
   baseline 145,117 件からの減少量を実測で報告すること
   (計画の期待値は 25,000〜45,000 件減、最低ライン 20,000 件減)。

## 触らないもの

- TRIAGE-PLAN.md / SCALE.md / README.md など既存ドキュメントの内容変更は
  しない (結果報告は下記の結果 md に分ける)。
- Phase 2 以降 (表の構造化、孫枝番、附則 namespace、相対参照の作り替え)
  には手を出さない。Phase 1 の過程で必要になった最小限の基盤変更は、
  理由を結果 md に書けば可。
- git push はしない。コミットはブランチ上に積んでよい。
- 外部サービスへの送信はしない。e-Gov API の再取得もしない
  (data/corpus/ のローカルデータを使う)。

## 成果物

- ブランチ `triage-phase0-1` 上のコミット。
- `consult/RESULT-phase0-1.md`: 実装内容、ゲート結果 (テスト件数・golden
  diff の要約・Lean コンパイル結果)、全件再チェックの before/after
  (kind 別・失敗レベル別・上位法令の変化)、分類が変わった参照の差分説明、
  残った問題と Phase 2 への申し送り。
