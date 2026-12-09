# 実装委譲: TRIAGE-PLAN Phase 5 (相対参照の残存修正)

`TRIAGE-PLAN.md` の Phase 5 を実装してください。仕様は計画書 §2 の P5 と
§3 の Phase 5 の記述です。Phase 0〜4 は完了済みで、golden diff ハーネス、
法令名解決、構造単位抽出、多段枝番キー、附則 namespace と版依存分離が
前提になります。

**最重要の注意 (計画書 P5 の回帰リスク)**: 六法の相対参照は全部確定済み
です。解決先が 1 件でも変われば必ず人が diff を見る対象になるので、
「減った = 良い」と自動では判断しないこと。六法の相対参照の解決先が
変わる場合は、変わった全件を結果 md にリストアップし、1 件ごとに
理由を付けること。変わらないのが理想です。

## 現在の baseline (Phase 4 完了時点)

- 全件: 法令 9,582・条 248,573・参照 internal 367,408 / relative 243,277 /
  external 599,972 (照合済 567,209)、supplement_refs 28,669 /
  unchecked_structural 28,169 / versioned_outdated 12,194
- fault 合計 66,654 (dangling_internal 46,587・dangling_relative 6,610・
  external_bad 13,457)。results/summary.json が正本。
- Phase 5 の開始前に、この状態を Phase 5 用 baseline として固定すること。

## 作業範囲 (P5)

- ブランチ `triage-phase5` で作業する (作成済み・checkout 済み)。
- **まず再クラスタリング**: 上流修正 (Phase 0〜4) 後に残った
  relative-dangling と external relative bad を再クラスタリングし、
  クラスタ結果を結果 md に残してから直すこと。先に直すと上流の
  ノイズに埋もれる、という計画書の順序を守る。
- extraction unit ごとに state を持ち、表セルや Item の連結で
  先行詞を跨がない。
- 引用読替文では、引用元の条文だけでなく引用元の法令名も frame に
  入れる。`X法第Y条中「前条...」` の前条は X 法側の ordered keys で
  解決する。
- `同条/同項` が外部参照を指した場合は internal relative ではなく
  external relative として検証する規則を一元化する。
- `前項` の意味を Item 内・号内・附則内で分ける。意味が一意でない
  場合は unresolvable ではなく `ambiguous-structural` に落とし、
  fault にしない。

## 不変条件 (ゲート)

1. `python3 -B -m unittest discover -s tests` が全件 pass (新規テスト含む)。
2. 六法・電子署名法・政令等の正しさ指標が不変: 六法の内部 dangling は
   刑訴の既知 2 件だけ、外部参照切れ 0、相対 dangling 0。電子署名法・
   会社法施行令はクリーン、会社法施行規則の dangling は旧令参照 1 件だけ。
3. **六法の相対参照の解決先が変わる場合は全件リストアップ＋理由必須**
   (上記の最重要注意)。解決先が変わらない場合はその旨を結果 md に
   明記すること。
4. `X法第Y条中「前条...」` が X 法の ordered keys で解決されること
   (テストで固定すること)。
5. unresolvable 相当が、正当な解決・構造的 ambiguous・表起因の
   いずれかに分類されること。分類の内訳を結果 md に示すこと。
6. 再生成した六法・政令等の Lean ファイルは Lean 4.33.1 で
   コンパイル通過。
7. 参照総数や分類が変わる場合は、法令ごとの差分に類型ラベルを付けて
   結果 md に説明すること。
8. フェーズ末に全件再チェックを 1 回 (キャッシュが新しい抽出器を反映
   すること)。期待: さらに 3,000〜8,000 件減。hard gate: baseline
   145,117 からの累計減少 65,000 件以上 (fault 80,117 以下)。

## 触らないもの

- Phase 6 以降 (長尾潰し・mechanical freeze・公開整備) には手を
  出さない。Phase 5 の過程で必要になった最小限の基盤変更は、理由を
  結果 md に書けば可。
- 既存ドキュメント (TRIAGE-PLAN.md 等) の内容変更はしない。
- git push はしない。コミットは節目ごとにブランチへ積むこと
  (実行環境の再起動に備えるため)。
- e-Gov API の再取得はしない (data/corpus/ のローカルデータを使う)。

## 成果物

- ブランチ `triage-phase5` 上のコミット。
- `consult/RESULT-phase5.md`: 再クラスタリング結果、実装内容、
  ゲート結果 (特に六法の相対参照の解決先の変更有無と、ある場合は
  全件リストと理由)、全件再チェックの before (Phase 4) / after
  (kind 別・上位法令の変化)、分類が変わった参照の差分説明、
  残った問題と Phase 6 への申し送り。
- results/faults/ の分割 CSV を新しい fault 件数で再生成し、
  results/summary.json と一致させること (scripts/split_faults.py)。
