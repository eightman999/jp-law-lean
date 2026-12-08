# jp-law-lean

日本の法令 (e-Gov 法令API v2 のJSON) から条文参照を抽出し、参照先の条・項・号が存在することを Lean 4 で検査するためのファイルを生成するツールです。

証明は、生成した Lean ファイル内の Bool チェッカを `native_decide` で評価する方式です。`sorry` や独自 `axiom` は使いません。

## 構成

- `src/jp_law_lean/parse.py`
  - 漢数字変換
  - 法令JSONから条・項・号構造を抽出
  - 枝番条文を `(条, 枝番)` で表現 (`5_2` は第5条の2)
  - 本則と `SupplProvision` ごとの附則ブロックを分離
- `src/jp_law_lean/extract.py`
  - `第X条` / `第X条第Y項` / `第X条第Y項第Z号` の明示参照を抽出
  - `第X条から第Y条まで` の範囲参照を中間の条まで展開
  - `前条`・`前項`・`同条`・`同項`・`次条` の相対参照を具体的な条・項・号へ解決して検証
  - 法名スコープの外部参照を分離し、外部構造JSONと突合
  - `同法` を同じ条の中で直前に名前が出た法令として解決
  - 附則ブロックごとの構造と参照数を集計
- `src/jp_law_lean/lean_gen.py`
  - 条・項・号の存在チェックを行う Lean 4 ファイルを生成
  - 外部参照先法令の条・項・号リストも別名で定義し、外部参照を theorem で検査
- `src/jp_law_lean/cli.py`
  - CLIエントリポイント
- `generate.py`
  - 旧スクリプト互換の薄いラッパ

`jp_law_lean/` は、依存インストールなしでリポジトリ直下から `python3 -m jp_law_lean` を実行するための薄い shim です。実装本体は `src/jp_law_lean/` にあります。

## 使い方

リポジトリ直下で次を実行します。

```sh
python3 -m jp_law_lean generate --law data/law.json --out DenshiShomei.lean
```

`--law` と `--out` は省略可能で、既定値は上記です。`data/law.json` と同じディレクトリにある `external-*.json` は外部参照先の構造データとして自動で読み込みます。

抽出レポートJSONも保存する場合:

```sh
python3 -m jp_law_lean generate \
  --law data/law.json \
  --out DenshiShomei.lean \
  --report refs-report.json
```

外部構造JSONを明示する場合:

```sh
python3 -m jp_law_lean generate \
  --law data/law.json \
  --out DenshiShomei.lean \
  --external data/external-gyofuku.json \
  --external data/external-keiho.json
```

生成した Lean ファイルの検査:

```sh
export PATH="$HOME/.elan/bin:$PATH"
elan run leanprover/lean4:v4.33.1 lean DenshiShomei.lean
```

テスト:

```sh
python3 -m unittest discover -s tests -v
```

## 電子署名法での確認対象

同梱の fixture は電子署名及び認証業務に関する法律 (平成十二年法律第百二号)、e-Gov 法令API v2 の `law_id` `412AC0000000102`、revision `412AC0000000102_20250601_504AC0000000068` です。

テストでは次を確認します。

- 本則が47条抽出できること
- 内部参照について条・項・号の dangling がないこと
- 外部参照が行政不服審査法3件・刑法1件に分離され、対象法令側でも存在確認できること
- 第15条第2項の「第五条から第七条まで」が展開され、第6条への参照が現れること

現行実装を再実行した測定値は `RESULT.md` に記録します。

## 六法への適用

公開されている六法すべて (憲法・民法・商法・刑法・民事訴訟法・刑事訴訟法) にも適用済み (2026-12-08)。

| 法令 | 本則の条 | 内部明示参照 | dangling | 相対参照 | 外部参照 |
|---|---:|---:|---:|---:|---:|
| 日本国憲法 | 103 | 1 | 0 | 8 | 0 |
| 民法 | 1,173 | 659 | 0 | 599 | 20 |
| 商法 | 264 | 96 | 0 | 123 | 14 |
| 刑法 | 301 | 206 | 0 | 155 | 0 |
| 民事訴訟法 | 475 | 471 | 0 | 456 | 25 |
| 刑事訴訟法 | 724 | 1,305 | **2** | 618 | 198 |
| 合計 | 3,040 | 2,738 | 2 | 1,959 | 257 |

- 内部明示参照の dangling は刑事訴訟法の2件だけで、いずれも令和5年改正法で新設される
  未施行の条 (第98条の17・第98条の18) への前方参照。附則の読替経過措置で処理される
  意図的なもので、起草ミスではない。
- 相対参照は別途 17 件が「直前に引かれた他法令の条への参照」と判明し、外部参照として照合した
  (相対参照の出現総数は 1,976 件)。全件、解決先の条・項・号の存在を Lean で証明した。
- 外部参照 257 件は、六法相互の参照に加えて、六法が参照する他法令 32 本
  (会社法・民事執行法・組織的犯罪処罰法など、`data/rokupo/external-*.json`) まで
  構造データを揃えて全件照合し、参照切れは 0 件だった。

詳細は [ROKUPO.md](ROKUPO.md)、生成物は lean/ 配下。ビジュアルな要約は
[site/index.html](site/index.html) (eightman.dev 名義で公開予定の解説ページ)。

### 相対参照の解決規則

- `前条` / `次条`: 自条の前後 (枝番を含む条の並び順)。`前項`: 自項の直前。同条・同項は原則として自条・自項。
- ただし読替規定の引用文 (`第X条第Y項中「前条…」`) の中では、引用直前の言及が基準になる。
- `同条` は段落内で直前に言及された条 (列挙の最後の条など)、`同項` は直前に項まで
  特定された言及の組を先行詞とする。素の `第X項` という言及は自条の項として扱う。
- `同法` は同じ条の中で直前に名前が出た法令を指すものとして解決する。

## 制限

- 準用 (`第X項において準用する...` など) は参照として抽出しますが、読替え後の意味論はモデル化していません。
- 附則は `SupplProvision` ブロックごとに構造と参照数を集計しますが、Lean証明の対象にはしません。
- `第X条第Y号` のように項が省略された号参照は、その条のいずれかの項に当該号が存在するかで検査します。
- `第X条第Y項第Z号又は第W号` の後段のような省略形の号参照は、現状では個別参照として展開していません。
- 法令JSONの文章構造を対象とした抽出であり、自然言語の意味解釈全般を行うものではありません。

## 別法令への適用

1. e-Gov 法令API v2 で対象法令のJSONを取得し、例えば `data/other-law.json` に置きます。
2. 外部参照を存在確認したい場合は、参照先法令について次の形の構造JSONを用意します。

```json
{
  "law_id": "...",
  "title": "参照先法令名",
  "law_num": "...",
  "articles": [
    {"num": "1", "paras": [0]},
    {"num": "5_2", "paras": [0, 3]}
  ]
}
```

`paras` は項ごとの号数の一覧です。`num` の `5_2` は第5条の2を表します。ファイル名を `external-xxx.json` にして対象法令JSONと同じディレクトリに置くと自動で読み込まれます。

3. 次を実行します。

```sh
python3 -m jp_law_lean generate --law data/other-law.json --out OtherLaw.lean
elan run leanprover/lean4:v4.33.1 lean OtherLaw.lean
```

内部参照に dangling がある場合、CLIは終了コード1を返します。レポートJSONの `dangling.article` / `dangling.paragraph` / `dangling.item` で該当参照を確認できます。相対参照の解決結果は `relative_refs` (解決先つき) と `relative_dangling` に、外部参照の照合結果は `externals` の `checked` / `exists` に記録されます。

## ライセンス

Apache License 2.0 ([LICENSE](LICENSE))。

法令データの出典は e-Gov 法令API v2 (https://laws.e-gov.go.jp/api/2) です。
