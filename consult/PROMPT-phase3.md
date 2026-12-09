# 実装委譲: TRIAGE-PLAN Phase 3 (多段枝番・範囲参照)

`TRIAGE-PLAN.md` の Phase 3 を実装してください。仕様は計画書 §2 の P3 と
§3 の Phase 3 の記述です。Phase 0〜2 は完了済みで、golden diff ハーネス、
法令名のコーパス語彙解決、構造単位抽出が前提になります。

**条番号の表現変更 (多段枝番キーへの一般化) は、依頼者が明示的に承認
済みです。** 現行の (num, branch) 表現と Lean の ArticleId を壊して
よいので、移行として正しく実施してください。

## 現在の baseline (Phase 2 完了時点)

- 全件: 法令 9,582・条 248,573・参照 internal 392,880 / relative 248,493 /
  external 596,289 (照合済 559,555)
- fault 合計 102,683 (dangling_internal 67,539・dangling_relative 13,004・
  external_bad 22,140)。results/summary.json が正本。
- Phase 3 の開始前に、この状態を Phase 3 用 baseline として固定すること。
- Phase 2 の申し送り: range signature は 3,991 → 6,565 に増えて見える
  (表セル分離で断片が可視化された影響を含む) が、range expansion の
  意味検証は未完了。Phase 3 の ordered keys 展開でここを正すこと。

## 作業範囲 (P3)

- ブランチ `triage-phase3` で作業する (作成済み・checkout 済み)。
- 条キーを (num, branch_path...) の immutable path に一般化する
  (例: 第2条の25の2 は (2,25,2))。JSON / Lean / レポートの互換形式を
  決めて結果 md に明記すること。
- 引用側も 第X条のYのZ を repeated suffix として parse する。
- range 展開を、整数連番の仮定から「対象法令の ordered article keys 上で
  start から end まで」へ変える。欠番・枝番・孫枝番を自然に扱い、
  欠番を false positive にしない。
- Lean 生成 (lean_gen.py の ArticleId) へも波及させる。現行 (num, branch)
  の generated Lean を golden にし、1 段枝番では意味的内容が不変で
  あることを先に確認してから表現を切り替える。generated Lean の
  golden diff を必須とする。

## 不変条件 (ゲート)

1. `python3 -B -m unittest discover -s tests` が全件 pass (新規テスト含む)。
2. 六法・電子署名法・政令等の正しさ指標が不変: 六法の内部 dangling は
   刑訴の既知 2 件だけ、外部参照切れ 0、相対 dangling 0。電子署名法・
   会社法施行令はクリーン、会社法施行規則の dangling は旧令参照 1 件だけ。
3. 1 段枝番だけの六法 fixture で generated Lean の意味的内容が不変
   (ArticleId 表現を変えても検証結果が不変)。
4. 第X条のYのZ が構造側・参照側で同じ key に解決されること。
5. 枝番を含む範囲参照が ordered keys 上で展開され、欠番を
   false positive にしないこと。
6. 再生成した六法・政令等の Lean ファイルは Lean 4.33.1 で
   コンパイル通過。
7. 参照総数や分類が変わる場合は、法令ごとの差分に類型ラベルを付けて
   結果 md に説明すること。
8. フェーズ末に全件再チェックを 1 回 (キャッシュが新しい抽出器を反映
   すること)。期待: Phase 2 からさらに 5,000〜12,000 件減。
   hard gate: baseline 145,117 からの累計減少 45,000 件以上
   (fault 100,117 以下)。期待累計レンジは 50,000〜80,000 件減。

## 触らないもの

- Phase 4 以降 (附則 namespace、版依存参照、相対参照の作り替え) には
  手を出さない。Phase 3 の過程で必要になった最小限の基盤変更は、
  理由を結果 md に書けば可。
- 既存ドキュメント (TRIAGE-PLAN.md 等) の内容変更はしない。
- git push はしない。コミットは節目ごとにブランチへ積むこと
  (実行環境の再起動に備えるため)。
- e-Gov API の再取得はしない (data/corpus/ のローカルデータを使う)。

## 成果物

- ブランチ `triage-phase3` 上のコミット。
- `consult/RESULT-phase3.md`: 新しい条キーの互換形式の定義、実装内容、
  generated Lean の golden diff 要約、ゲート結果、全件再チェックの
  before (Phase 2) / after (kind 別・上位法令の変化)、分類が変わった
  参照の差分説明、残った問題と Phase 4 への申し送り。
- results/faults/ の分割 CSV を新しい fault 件数で再生成し、
  results/summary.json と一致させること (scripts/split_faults.py が
  Phase 2 で追加済み)。
