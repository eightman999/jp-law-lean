# GitHub Pages 解説ページ整備の結果 (2026-12-10)

対象ブランチ: `site-github-pages`。push はしていない。

## 1. 変更したもの

### `site/index.html`

六法中心だった既存ページを、全法令検証の到達点と限界を最初に示す構成へ作り替えた。
単一 HTML・ビルド不要・外部アセットなしの形は維持している。

- 冒頭: 「何をしたか」が分かるリード文と 30 秒要約
- 主要な数字: 対象法令、条数、Lean で決着した参照、dangling、confirmed-real、コンパイル通過数の統計カード
- 仕組み: e-Gov 法令API v2 → 参照抽出・相対参照解決 → Lean 4 の定理生成 → kernel 検証 → 二重読み確認
- 実例:
  - 刑事訴訟法の第98条の17・第98条の18への前方参照は起草ミスではなく、完全施行版では dangling 0 になること
  - 下水道法第16条の「前二条」→「前三条、第三十一条の五及び道路法第二十条の三」という版依存の変化と、第31条の5が未施行版で新設される前方参照であること
- 保証の範囲: Lean が証明するのは抽出済み参照グラフの内部整合性までで、抽出の忠実さ・条文の意味・附則や版をまたぐ実務判断は証明しないことを明示
- 判例レイヤー: 最高裁・民事・直近10年 439 件、引用 8,296 件、strict P=0.9211 / R=0.9484、目標 P 99% / R 95% 未達であることを明記
- 制限と今後: 版をまたぐ検証、附則の形式化、抽出器の忠実さ、深刻度評価、判例照応の残件

読みやすさのために、見出し階層・ページ内目次・統計カード・横スクロール可能な表・モバイル幅向けグリッド調整・ライト/ダーク両対応の配色・日本語フォント指定・フォーカス表示・`prefers-reduced-motion` 対応を入れた。

### `README.md`

不正確だった「現行法令のほぼ全数である 9,582 本」を修正した。現在の表現は、e-Gov 法令データベースに登録され本文を取得できた 9,582 本であり、現行法令約 9,000 本に廃止・失効分と未施行分を含む、というもの。`site/index.html` を GitHub Pages 公開用ページの正本とする表現にも直した。

### `docs/`

- `docs/index.html`: `site/index.html` と同一内容の GitHub Pages 用コピー
- `docs/README.md`: 正本は `site/index.html` で、`docs/` は Pages 用コピーであることと、編集時の同期手順を明記

### VM 再起動前後で残っていた未コミット差分

セッション再開時に残っていた `site/index.html` / `docs/index.html` の差分は、すべてこの作業の意図に沿う最終調整だったため取り込んだ。内容は次の 4 点。

1. meta description で、231 件が「現行施行テキスト基準」の二重確認であることを明確化
2. リンクと表のフォーカス表示、`prefers-reduced-motion` の追加
3. 判例レイヤーが Lean 証明済みの法令本文パイプラインそのものではなく、精度測定中の別工程であることを明示
4. confirmed-real の深刻度について「公開時に必要」ではなく「深刻度評価と専門家レビューは別工程」とする表現へ修正

意図不明な差分はなかった。

## 2. 数字の出典

### 全法令 Lean 化

出典: `consult/RESULT-lean-full.md`

- 法令 9,582 本
- 条 244,931
- Lean ファイル 119.5 MB
- コンパイル総時間 29,326 秒 (約 8.1 core-hours)
- 9,582 / 9,582 ファイル通過
- Lean で決着した参照 1,202,757 件
- 実在 1,139,233 / dangling 63,524
- 内訳: 内部 334,180 / 45,139、相対 235,281 / 4,211、外部 569,772 / 14,174
- 証明対象外: 外部未照合 30,348、附則 namespace 宛 496、unchecked structural 33,453、versioned 12,374

### reading confirmation

出典: `consult/RESULT-reading-full.md`

- 一次読み対象 16,666 cases
- 一次 real 308 件
- confirmed-real 231 件
- 一致率 85.5%、一次 real の二重確認率 75.0%

ページ本体では読み込みすぎにならないよう 231 件を中心に使い、現行施行テキスト基準であることを併記した。

### 判例レイヤー

出典: `consult/HANREI-H1R3-RESULT.md`

- 対象: 最高裁・民事・直近10年の 439 件
- 抽出総数 8,296 件
- ok-current 7,428 / unresolved 404 / not-checked 464
- ゴールデン 100 件・1,724 エッジ
- H1R3 strict P=0.9211 / R=0.9484、tp 1,635 / pred 1,775
- H1R2 strict P=0.8966 / R=0.9200、tp 1,586 / pred 1,769
- 完了条件 strict P 99% / R 95% は未達

### 刑事訴訟法の例

出典: `ROKUPO.md` と `LINT.md`

- 現行施行版の dangling: 第96条第7項 → 第98条の17第1項第2号、第98条の4第2項 → 第98条の18第3項
- 令和5年改正法で新設される条への段階施行に伴う前方参照であり、起草ミスではない
- 完全施行版 2028年5月16日施行版: 本則 761 条、内部明示参照 1,519 件、相対参照 786 件、外部参照 241 件、dangling 0 件

### 下水道法の例

指示書 `consult/PROMPT-site-pages.md` の指定に加え、e-Gov 法令API v2 の revision を実際に取得して確認した。

- `333AC0000000079_20260723_508AC0000000065` (令和8年7月23日施行版): 第16条第1項は「前二条」
- `333AC0000000079_20260817_508AC0000000065` (令和8年8月17日施行版): 第16条第1項は「前三条、第三十一条の五及び道路法第二十条の三」
- `333AC0000000079_20270112_508AC0000000065` (令和9年1月12日施行版・未施行): 第31条の5が存在する
- ローカルコーパス `data/corpus/333AC0000000079.json` は 2026-08-17 施行版を `CurrentEnforced` として保持している

また、道路法第二十条の三についても `327AC1000000180_20270112_508AC0000000065` に条が存在することを確認したが、指示になかった追加数値をページへ増やさない方針とし、ページでは第31条の5の前方参照だけを明示した。

### 「現行法令約 9,000 本」

指示書 `consult/PROMPT-site-pages.md` の文言を採用した。参考として、ローカルコーパスの `revision_info.current_revision_status` を集計しても、「約 9,000 本」と整合する分布だった。

## 3. 検証結果

最終状態について次を確認した。

- `site/index.html` と `docs/index.html` が完全一致
  - SHA-256: `032b2bb372d2b96f67662dd62e7efc2ad16a100781ae586711a339ca8429570a`
  - サイズ: どちらも 30,075 bytes
- HTML の簡易妥当性チェック (Python `html.parser`)
  - タグ開閉エラー 0
  - 未閉鎖タグ 0
  - 重複 id 0
  - ページ内アンカー欠損 0
- 外部アセットなし
  - 外部 `<script src>` なし、外部 stylesheet なし、外部画像 URL なし、CSS 内の外部 `url()` なし
- 外部リンク 8 件はすべて HTTP 200
  - `https://github.com/eightman999/jp-law-lean`
  - `https://github.com/eightman999/jp-law-lean/blob/main/LINT.md`
  - `https://github.com/eightman999/jp-law-lean/blob/main/ROKUPO.md`
  - `https://github.com/eightman999/jp-law-lean/blob/main/consult/RESULT-lean-full.md`
  - `https://github.com/eightman999/jp-law-lean/blob/main/consult/RESULT-reading-full.md`
  - `https://laws.e-gov.go.jp/`
  - `https://laws.e-gov.go.jp/api/2/swagger-ui/`
  - `https://www.apache.org/licenses/LICENSE-2.0`
- 数値突合: `consult/RESULT-lean-full.md`、`consult/RESULT-reading-full.md`、`consult/HANREI-H1R3-RESULT.md`、`LINT.md` に対し、ページで使った主要数値がソースに存在することを確認
- `README.md` に「現行法令のほぼ全数」という表現が残っていないことを確認
- `git diff --check` で空白エラーなし

なお、API ルート `https://laws.e-gov.go.jp/api/2` 自体は 404 を返したため、人が読むリンクは公式仕様表示の `https://laws.e-gov.go.jp/api/2/swagger-ui/` に変更した。

## 4. リンク上の注意

`consult/HANREI-H1R3-RESULT.md` はローカルの `main` にはあるが、現時点の公開 GitHub `main` では 404 だった。push しない指示なので、ページ内ではこのファイルだけ直接リンクにせず、リポジトリ内パスとして記載した。公開ブランチまたは `main` に反映された後なら、直接リンクへ戻せる。

## 5. 残課題

- GitHub Pages の公開設定そのもの (対象ブランチと `/docs` の選択) はリポジトリ側の設定であり、今回の作業では変更・確認していない。
- モバイル向けは CSS の responsive 設計と簡易妥当性チェックまで。実機またはブラウザ幅を変えたスクリーンショット確認は未実施。
- `docs/index.html` は手動コピー運用。今後 `site/index.html` を更新したら同期が必要。
- 下水道法の例が示すように、confirmed-real 231 件は現行施行テキスト基準の確定数であり、未施行版・附則・経過措置を統合した最終的な起草ミス件数ではない。版をまたぐ再分類は今後の本題。
- 判例レイヤーは strict P 99% / R 95% に未達であり、版照合・話題区間・条約名などの課題が残る。
- 作業ツリーには本件と無関係な大量の untracked ファイル (生成物・読み確認バッチなど) があるが、今回のコミットには含めていない。

## 6. コミット

- `c4264b1` 解説ページを全法令検証中心に再構成し対象件数の表現を是正
- `435e9da` GitHub Pages用にdocsへ解説ページを配置
- 最終コミット: 本ファイルと最終調整分 (ハッシュは `git log` を参照)
