# Phase 3 法令別 fault 差分ラベル

Phase 2 完了時点に固定した consult/baseline-phase3-law-metrics.json を before、現行 results/faults.csv を after とする（同名法令は baseline 作成時点で title 単位に集計済み）。signature は fault row の ctx/unit metadata に対する heuristic で排他ではない。

changed laws: 963 / reduced: 748 / increased: 215

| 法令 | before | after | delta | labels |
|---|---:|---:|---:|---|
| 租税特別措置法施行令 | 3465 | 1554 | -1911 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 租税特別措置法施行規則 | 2619 | 824 | -1795 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少<br>同令参照の解決改善による減少 |
| 租税特別措置法 | 968 | 466 | -502 | 多段枝番key解決による内部dangling減少 |
| 地方税法施行令 | 830 | 378 | -452 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 金融商品取引業等に関する内閣府令 | 437 | 87 | -350 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 地方税法施行規則 | 418 | 92 | -326 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少<br>同令参照の解決改善による減少 |
| 地方税法 | 264 | 47 | -217 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 租税条約等の実施に伴う所得税法、法人税法及び地方税法の特例等に関する法律施行令 | 616 | 411 | -205 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 医薬品、医療機器等の品質、有効性及び安全性の確保等に関する法律施行規則 | 357 | 198 | -159 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 動物用医薬品等取締規則 | 214 | 56 | -158 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 法人税法施行規則 | 530 | 377 | -153 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 銀行法施行規則 | 199 | 52 | -147 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少 |
| 廃棄物の処理及び清掃に関する法律施行規則 | 191 | 50 | -141 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 租税条約等の実施に伴う所得税法、法人税法及び地方税法の特例等に関する法律の施行に関する省令 | 439 | 298 | -141 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少<br>同令参照の解決改善による減少 |
| 法人税法施行令 | 545 | 408 | -137 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少<br>同令参照の解決改善による減少 |
| 外国居住者等の所得に対する相互主義による所得税等の非課税等に関する法律 | 315 | 186 | -129 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 東日本大震災の被災者等に係る国税関係法律の臨時特例に関する法律施行規則 | 200 | 71 | -129 | 多段枝番key/ordered range解決によるexternal-bad減少<br>同令参照の解決改善による減少 |
| 地方公務員等共済組合法施行令 | 257 | 130 | -127 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 金融商品取引法施行令 | 518 | 395 | -123 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 保険業法施行規則 | 181 | 60 | -121 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 金融商品取引法 | 194 | 75 | -119 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 医薬品、医療機器等の品質、有効性及び安全性の確保等に関する法律 | 144 | 35 | -109 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 協同組合による金融事業に関する法律施行規則 | 131 | 22 | -109 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 信用金庫法施行規則 | 141 | 33 | -108 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 租税条約等の実施に伴う所得税法、法人税法及び地方税法の特例等に関する法律 | 326 | 221 | -105 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 東日本大震災の被災者等に係る国税関係法律の臨時特例に関する法律 | 195 | 92 | -103 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少 |
| 介護保険法施行規則 | 215 | 115 | -100 | 多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 国家公務員共済組合法施行令 | 220 | 123 | -97 | 多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 信用金庫法 | 297 | 210 | -87 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 国民健康保険法施行規則 | 113 | 32 | -81 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 協同組合による金融事業に関する法律 | 342 | 262 | -80 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 労働金庫法施行規則 | 102 | 25 | -77 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 児童福祉法施行規則 | 154 | 80 | -74 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 沖縄の復帰に伴う地方税法の適用の特別措置等に関する政令 | 313 | 240 | -73 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>ordered keys上のrange展開による減少 |
| 租税特別措置の適用状況の透明化等に関する法律施行令 | 79 | 9 | -70 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 農業協同組合及び農業協同組合連合会の信用事業に関する命令 | 91 | 21 | -70 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 東日本大震災の被災者等に係る国税関係法律の臨時特例に関する法律施行令 | 280 | 212 | -68 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少<br>同令参照の解決改善による減少 |
| 漁業協同組合等の信用事業等に関する命令 | 116 | 48 | -68 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 地方自治法施行令 | 1273 | 1207 | -66 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 長期信用銀行法施行規則 | 135 | 69 | -66 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 危険物の規制に関する規則 | 90 | 26 | -64 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 割賦販売法 | 65 | 4 | -61 | 孫枝番を含む参照のfull key化による減少 |
| 医療法施行規則 | 112 | 51 | -61 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 医薬品、医療機器等の品質、有効性及び安全性の確保等に関する法律関係手数料令 | 122 | 61 | -61 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 国家公務員共済組合法施行規則 | 342 | 283 | -59 | 多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 医薬品、医療機器等の品質、有効性及び安全性の確保等に関する法律施行令 | 439 | 382 | -57 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 労働者派遣事業の適正な運営の確保及び派遣労働者の保護等に関する法律施行規則 | 136 | 80 | -56 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 原動機を用いる歩行補助車等の型式認定の手続等に関する規則 | 56 | 0 | -56 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 私立学校教職員共済法施行規則 | 297 | 244 | -53 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 中小企業等協同組合法施行規則 | 68 | 17 | -51 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 商標法施行規則 | 112 | 61 | -51 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少<br>同令参照の解決改善による減少 |
| 国民健康保険法施行令 | 1128 | 1079 | -49 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 銀行法 | 138 | 91 | -47 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 厚生労働省組織令 | 49 | 4 | -45 | 多段枝番key/ordered range解決によるexternal-bad減少<br>ordered keys上のrange展開による減少 |
| 農林中央金庫法施行規則 | 81 | 36 | -45 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少 |
| 労働金庫法 | 186 | 142 | -44 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 保険業法 | 705 | 662 | -43 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 地方自治法 | 71 | 28 | -43 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 平成二十二年四月以降において発生が確認された口蹄疫に起因して生じた事態に対処するための手当金等についての健康保険法施行令等の臨時特例に関する政令 | 115 | 72 | -43 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 特定有価証券の内容等の開示に関する内閣府令 | 51 | 8 | -43 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 貸金業法施行規則 | 45 | 6 | -39 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 道路交通法施行令 | 71 | 32 | -39 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 自衛官等に対する療養の給付等に関する省令 | 40 | 2 | -38 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 農業協同組合法 | 289 | 251 | -38 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 長期信用銀行法 | 118 | 80 | -38 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 水産業協同組合法 | 344 | 308 | -36 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 医療法 | 55 | 20 | -35 | 多段枝番key解決による内部dangling減少 |
| 国民健康保険の事務費負担金等の交付額等の算定に関する省令 | 34 | 0 | -34 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 農林中央金庫法 | 236 | 202 | -34 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 防衛省の職員の給与等に関する法律施行令 | 46 | 12 | -34 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少 |
| 介護保険法 | 45 | 12 | -33 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 割賦販売法施行規則 | 34 | 1 | -33 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 電気通信事業法施行規則 | 41 | 8 | -33 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 児童福祉法 | 37 | 5 | -32 | 多段枝番・range解決による減少 |
| 大都市地域における特別区の設置に関する法律施行令 | 257 | 225 | -32 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 輸出水産業の振興に関する法律 | 81 | 49 | -32 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 農業用動産抵当登記規則 | 94 | 62 | -32 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 高圧ガス保安法に基づく指定試験機関等に関する省令 | 32 | 0 | -32 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 我が国の防衛力の抜本的な強化等のために必要な財源の確保に関する特別措置法 | 86 | 55 | -31 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 中小企業等協同組合法 | 109 | 79 | -30 | 多段枝番key解決による内部dangling減少 |
| 船舶登記規則 | 97 | 67 | -30 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 預金保険法施行令 | 137 | 107 | -30 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 公認会計士法 | 100 | 71 | -29 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 市町村の合併の特例に関する法律施行令 | 249 | 220 | -29 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>ordered keys上のrange展開による減少 |
| 障害者の日常生活及び社会生活を総合的に支援するための法律施行規則 | 94 | 65 | -29 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 雇用保険法施行規則 | 52 | 23 | -29 | 多段枝番・range解決による減少 |
| 電気事業法 | 30 | 1 | -29 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 電波法 | 40 | 11 | -29 | 多段枝番・range解決による減少 |
| 割賦販売法施行令 | 54 | 26 | -28 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 意匠法 | 83 | 55 | -28 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 企業内容等の開示に関する内閣府令 | 37 | 10 | -27 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少 |
| 核原料物質、核燃料物質及び原子炉の規制に関する法律 | 27 | 0 | -27 | 孫枝番を含む参照のfull key化による減少 |
| 長期信用銀行法施行令 | 190 | 163 | -27 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 出入国管理及び難民認定法 | 42 | 16 | -26 | 多段枝番・range解決による減少 |
| 国民健康保険の国庫負担金等の算定に関する政令 | 27 | 1 | -26 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 建築基準法施行規則 | 93 | 67 | -26 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 船舶登記令 | 54 | 28 | -26 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 道路交通法施行規則 | 44 | 18 | -26 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 預金保険法施行規則 | 49 | 23 | -26 | 多段枝番key/ordered range解決によるexternal-bad減少<br>同令参照の解決改善による減少 |
| 地方公務員等共済組合法施行規程 | 216 | 191 | -25 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 建設機械登記令 | 47 | 22 | -25 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 金融サービスの提供及び利用環境の整備等に関する法律 | 58 | 33 | -25 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 電気事業法施行規則 | 59 | 34 | -25 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 建築士法に基づく中央指定登録機関等に関する省令 | 24 | 0 | -24 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 貸金業法施行令 | 169 | 145 | -24 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 銀行法施行令 | 69 | 45 | -24 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 保険契約者等の保護のための特別の措置等に関する命令 | 27 | 4 | -23 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 公的年金制度の健全性及び信頼性の確保のための厚生年金保険法等の一部を改正する法律の施行に伴う経過措置に関する政令 | 1805 | 1782 | -23 | 多段枝番key/ordered range解決によるexternal-bad減少<br>ordered keys上のrange展開による減少 |
| 社債、株式等の振替に関する法律 | 208 | 185 | -23 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 住民基本台帳法別表第一から別表第六までの総務省令で定める事務を定める省令 | 165 | 143 | -22 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| コンビナート等保安規則 | 23 | 2 | -21 | 多段枝番・range解決による減少 |
| 一般高圧ガス保安規則 | 22 | 1 | -21 | 多段枝番・range解決による減少 |
| 中小企業等協同組合法による信用協同組合及び信用協同組合連合会の事業に関する内閣府令 | 23 | 2 | -21 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 介護保険法施行令 | 968 | 947 | -21 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 保険業法施行令 | 134 | 113 | -21 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 厚生年金保険法施行令 | 698 | 677 | -21 | 多段枝番key解決による内部dangling減少 |
| 国民健康保険保険給付費等交付金、国民健康保険事業費納付金、財政安定化基金及び標準保険料率に関する省令 | 21 | 0 | -21 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 地方公務員等共済組合法施行規則 | 320 | 299 | -21 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 海洋汚染等及び海上災害の防止に関する法律施行規則 | 50 | 29 | -21 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 社会保障協定の実施に伴う国民年金法施行規則及び厚生年金保険法施行規則の特例等に関する省令 | 94 | 73 | -21 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 貸金業法 | 23 | 2 | -21 | 多段枝番・range解決による減少 |
| 風俗営業等の規制及び業務の適正化等に関する法律施行規則 | 230 | 209 | -21 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 中小企業等協同組合法施行令 | 53 | 33 | -20 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 公職選挙法施行令 | 139 | 119 | -20 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 労働安全衛生規則 | 31 | 11 | -20 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 液化石油ガス保安規則 | 23 | 3 | -20 | 多段枝番・range解決による減少 |
| 私立学校教職員共済法施行令 | 117 | 97 | -20 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少<br>同令参照の解決改善による減少 |
| 国民健康保険の調整交付金等の交付額の算定に関する省令 | 20 | 1 | -19 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 国税質問検査章規則 | 19 | 0 | -19 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 実用新案法施行規則 | 45 | 26 | -19 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 廃棄物の処理及び清掃に関する法律 | 28 | 9 | -19 | 多段枝番key解決による内部dangling減少 |
| 意匠法施行規則 | 67 | 48 | -19 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 無線設備規則 | 125 | 106 | -19 | 多段枝番・range解決による減少 |
| 独立行政法人医薬品医療機器総合機構法 | 34 | 15 | -19 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 信用金庫法施行令 | 71 | 53 | -18 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 東日本大震災からの復興のための施策を実施するために必要な財源の確保に関する特別措置法 | 316 | 298 | -18 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 行政手続における特定の個人を識別するための番号の利用等に関する法律第十九条第八号に基づく利用特定個人情報の提供に関する命令 | 158 | 140 | -18 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少<br>同令参照の解決改善による減少 |
| 金融サービス仲介業者等に関する内閣府令 | 49 | 31 | -18 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 高圧ガス保安法施行令 | 37 | 19 | -18 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 地方独立行政法人法別表及び地方独立行政法人法施行令第五条第一項の総務省令で定める事務を定める省令 | 125 | 108 | -17 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少<br>同令参照の解決改善による減少 |
| 揮発油等の品質の確保等に関する法律施行規則 | 18 | 1 | -17 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 港湾法施行規則 | 20 | 3 | -17 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 無尽業法施行細則 | 22 | 5 | -17 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 社会保険労務士法 | 55 | 38 | -17 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 農業協同組合法施行規則 | 38 | 21 | -17 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少 |
| 防衛特別所得税に関する省令 | 185 | 168 | -17 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 企業価値担保登記規則 | 69 | 53 | -16 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 児童福祉法施行令 | 294 | 278 | -16 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 再生医療等製品の臨床試験の実施の基準に関する省令 | 21 | 5 | -16 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 出入国管理及び難民認定法施行規則 | 28 | 12 | -16 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 厚生年金保険法施行規則 | 239 | 223 | -16 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少 |
| 外国債等の発行者の内容等の開示に関する内閣府令 | 22 | 6 | -16 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 輸出入取引法 | 47 | 31 | -16 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>ordered keys上のrange展開による減少 |
| 健康保険法施行規則 | 78 | 63 | -15 | 多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 労働基準法施行規則 | 28 | 13 | -15 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 協同組合による金融事業に関する法律施行令 | 55 | 40 | -15 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 宅地建物取引業法施行規則 | 22 | 7 | -15 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 実用発電用原子炉の設置、運転等に関する規則 | 18 | 3 | -15 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 復興特別所得税に関する省令 | 195 | 180 | -15 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 水産業協同組合法施行規則 | 49 | 34 | -15 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 奄美群島の復帰に伴う農林省関係法令の適用の暫定措置等に関する政令 | 54 | 40 | -14 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>ordered keys上のrange展開による減少 |
| 損害保険料率算出団体に関する法律 | 24 | 10 | -14 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 研究開発段階発電用原子炉の設置、運転等に関する規則 | 18 | 4 | -14 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 航空法 | 14 | 0 | -14 | 多段枝番・range解決による減少 |
| 行政書士法 | 57 | 43 | -14 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 金融機能の強化のための特別措置に関する内閣府令 | 98 | 84 | -14 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 防衛特別所得税に関する政令 | 612 | 598 | -14 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 健康保険法施行令 | 66 | 53 | -13 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 児童福祉法に基づく指定通所支援の事業等の人員、設備及び運営に関する基準 | 65 | 52 | -13 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 公認会計士法施行令 | 16 | 3 | -13 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 厚生年金保険制度及び農林漁業団体職員共済組合制度の統合を図るための農林漁業団体職員共済組合法等を廃止する等の法律の施行に伴う存続組合が支給する特例一時金等に関する省令 | 46 | 33 | -13 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 原子力災害対策特別措置法に基づく緊急事態応急対策等拠点施設等に関する内閣府令 | 13 | 0 | -13 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 外国居住者等の所得に対する相互主義による所得税等の非課税等に関する法律施行令 | 249 | 236 | -13 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 政治資金規正法施行規則 | 16 | 3 | -13 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 特定商取引に関する法律施行令 | 16 | 3 | -13 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 租税特別措置の適用状況の透明化等に関する法律施行規則 | 24 | 11 | -13 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 船員保険法施行令 | 54 | 41 | -13 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 警備業の要件に関する規則 | 276 | 263 | -13 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 金融機能の強化のための特別措置に関する法律 | 133 | 120 | -13 | 孫枝番を含む参照のfull key化による減少 |
| 高圧ガス保安法 | 19 | 6 | -13 | 多段枝番key解決による内部dangling減少 |
| 高齢者の医療の確保に関する法律施行令 | 853 | 840 | -13 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 事業性融資の推進等に関する法律施行令 | 98 | 86 | -12 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 公的年金制度の健全性及び信頼性の確保のための厚生年金保険法等の一部を改正する法律の施行に伴う厚生労働省関係省令の整備等及び経過措置に関する省令 | 1170 | 1158 | -12 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>ordered keys上のrange展開による減少 |
| 労働金庫及び労働金庫連合会の金融機能の強化のための特別措置に関する命令 | 65 | 53 | -12 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 医療法施行令 | 69 | 57 | -12 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 地価税法施行規則 | 128 | 116 | -12 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 地域における医療及び介護の総合的な確保を推進するための関係法律の整備等に関する法律の一部の施行に伴う関係政令の整備等及び経過措置に関する政令 | 47 | 35 | -12 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 有価証券の取引等の規制に関する内閣府令 | 13 | 1 | -12 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 消防法施行規則 | 36 | 24 | -12 | 多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 競馬法 | 12 | 0 | -12 | 多段枝番key解決による内部dangling減少 |
| 航空法施行規則 | 33 | 21 | -12 | 多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 行政手続における特定の個人を識別するための番号の利用等に関する法律別表第二の主務省令で定める事務及び情報を定める命令 | 147 | 135 | -12 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少<br>同令参照の解決改善による減少 |
| 衛星一般放送に関する送信の標準方式 | 32 | 20 | -12 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 資金決済に関する法律 | 40 | 28 | -12 | 多段枝番・range解決による減少 |
| 銃砲刀剣類所持等取締法施行規則 | 15 | 3 | -12 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 再生可能エネルギー電気の利用の促進に関する特別措置法施行規則 | 15 | 4 | -11 | 多段枝番key解決による内部dangling減少 |
| 危険物船舶運送及び貯蔵規則 | 16 | 5 | -11 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 地方公務員法 | 18 | 7 | -11 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 地方自治法施行規則 | 67 | 56 | -11 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 弁護士法 | 57 | 46 | -11 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 消費者安全法施行規則 | 13 | 2 | -11 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 港湾法 | 13 | 2 | -11 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 船員保険法施行規則 | 44 | 33 | -11 | 多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 道路交通法 | 28 | 17 | -11 | 多段枝番・range解決による減少 |
| 道路法施行令 | 424 | 413 | -11 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 金融商品取引法第二条に規定する定義に関する内閣府令 | 22 | 11 | -11 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 公立の義務教育諸学校等の教育職員の給与等に関する特別措置法施行規則 | 13 | 3 | -10 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 公職選挙法施行規則 | 30 | 20 | -10 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少 |
| 労働者災害補償保険法施行規則 | 35 | 25 | -10 | 孫枝番を含む参照のfull key化による減少 |
| 動物用再生医療等製品の臨床試験の実施の基準に関する省令 | 17 | 7 | -10 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 司法書士法 | 48 | 38 | -10 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 国家公安委員会関係自動車運転代行業の業務の適正化に関する法律施行規則 | 233 | 223 | -10 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 土地家屋調査士法 | 49 | 39 | -10 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 土地改良法施行規則 | 28 | 18 | -10 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 弁理士法 | 50 | 40 | -10 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 政党助成法 | 16 | 6 | -10 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 暴力団員による不当な行為の防止等に関する法律施行規則 | 225 | 215 | -10 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 森林法 | 11 | 1 | -10 | 孫枝番を含む参照のfull key化による減少 |
| 森林組合法施行規則 | 38 | 28 | -10 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 産業競争力強化法施行規則 | 37 | 27 | -10 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 確認事務の委託の手続等に関する規則 | 230 | 220 | -10 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 税理士法 | 50 | 40 | -10 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 船員法施行規則 | 15 | 5 | -10 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 預金保険法 | 50 | 40 | -10 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| ガス事業法施行令 | 66 | 57 | -9 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 勤労者財産形成促進法施行規則 | 10 | 1 | -9 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 医療分野の研究開発に資するための匿名加工医療情報及び仮名加工医療情報に関する法律施行規則 | 32 | 23 | -9 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 古物営業法施行規則 | 222 | 213 | -9 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 家畜伝染病予防法施行規則 | 14 | 5 | -9 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 建築物のエネルギー消費性能の向上等に関する法律 | 11 | 2 | -9 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 所得税法施行規則 | 146 | 137 | -9 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 民事保全法 | 15 | 6 | -9 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 特別法人事業税及び特別法人事業譲与税に関する法律 | 23 | 14 | -9 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 精神保健及び精神障害者福祉に関する法律 | 12 | 3 | -9 | 多段枝番・range解決による減少 |
| 自動車損害賠償保障法 | 20 | 11 | -9 | 多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 行政手続における特定の個人を識別するための番号の利用等に関する法律 | 49 | 40 | -9 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 連結財務諸表の用語、様式及び作成方法に関する規則 | 15 | 6 | -9 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少 |
| 道路整備特別措置法施行令 | 498 | 489 | -9 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 都市の低炭素化の促進に関する法律 | 16 | 7 | -9 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 都市再生特別措置法 | 28 | 19 | -9 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 金融商品取引所等に関する内閣府令 | 48 | 39 | -9 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 高齢者、障害者等の移動等の円滑化の促進に関する法律 | 9 | 0 | -9 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 事業用電気通信設備規則 | 8 | 0 | -8 | 多段枝番key解決による内部dangling減少 |
| 使用済燃料の貯蔵の事業に関する規則 | 8 | 0 | -8 | 多段枝番・range解決による減少 |
| 出入国管理及び難民認定法施行令 | 104 | 96 | -8 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 危険物の規制に関する政令 | 22 | 14 | -8 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 土地改良法 | 22 | 14 | -8 | 多段枝番・range解決による減少 |
| 在外選挙執行規則 | 10 | 2 | -8 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 地球温暖化対策の推進に関する法律施行令 | 90 | 82 | -8 | 多段枝番key/ordered range解決によるexternal-bad減少<br>ordered keys上のrange展開による減少 |
| 廃棄物の処理及び清掃に関する法律施行令 | 15 | 7 | -8 | 多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 感染症の予防及び感染症の患者に対する医療に関する法律施行規則 | 23 | 15 | -8 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 核原料物質、核燃料物質及び原子炉の規制に関する法律施行令 | 9 | 1 | -8 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 法人税法 | 12 | 4 | -8 | 多段枝番key解決による内部dangling減少 |
| 津波防災地域づくりに関する法律 | 8 | 0 | -8 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 特定複合観光施設区域整備法施行令 | 138 | 130 | -8 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 特許法施行規則 | 37 | 29 | -8 | 多段枝番・range解決による減少 |
| 金融サービスの提供及び利用環境の整備等に関する法律施行令 | 25 | 17 | -8 | 多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 銃砲刀剣類所持等取締法施行令 | 42 | 34 | -8 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>ordered keys上のrange展開による減少 |
| 風俗営業等の規制及び業務の適正化等に関する法律に基づく許可申請書の添付書類等に関する内閣府令 | 11 | 3 | -8 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 中国残留邦人等の円滑な帰国の促進並びに永住帰国した中国残留邦人等及び特定配偶者の自立の支援に関する法律施行令 | 114 | 107 | -7 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 国家公務員及び公共企業体職員に係る共済組合制度の統合に伴う国家公務員共済組合法の長期給付の特例に関する政令 | 22 | 15 | -7 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 地方独立行政法人法 | 113 | 106 | -7 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 投資事業有限責任組合契約及び有限責任事業組合契約登記規則 | 56 | 49 | -7 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 放射性同位元素等の規制に関する法律施行規則 | 8 | 1 | -7 | 多段枝番・range解決による減少 |
| 政治資金規正法 | 12 | 5 | -7 | 多段枝番・range解決による減少 |
| 株式会社国際協力銀行法 | 17 | 10 | -7 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 水産業協同組合法施行令 | 47 | 40 | -7 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 沖縄振興開発金融公庫による産業労働者住宅資金の融通に関する命令 | 68 | 61 | -7 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>ordered keys上のrange展開による減少 |
| 液化石油ガスの保安の確保及び取引の適正化に関する法律施行規則 | 9 | 2 | -7 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 自動車運転代行業の業務の適正化に関する法律 | 33 | 26 | -7 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 船舶のトン数の測度に関する法律施行規則 | 9 | 2 | -7 | 多段枝番key/ordered range解決によるexternal-bad減少<br>ordered keys上のrange展開による減少 |
| 被用者年金制度の一元化等を図るための厚生年金保険法等の一部を改正する法律の施行及び国家公務員の退職給付の給付水準の見直し等のための国家公務員退職手当法等の一部を改正する法律の一部の施行に伴う国家公務員共済組合法による長期給付等に関する経過措置に関する省令 | 766 | 759 | -7 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少 |
| 財務諸表等の用語、様式及び作成方法に関する規則 | 14 | 7 | -7 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 農業協同組合法施行令 | 39 | 32 | -7 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 道路運送車両法施行規則 | 8 | 1 | -7 | 多段枝番・range解決による減少 |
| 公認会計士法施行規則 | 8 | 2 | -6 | 多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 原子力利用における安全対策の強化のための核原料物質、核燃料物質及び原子炉の規制に関する法律等の一部を改正する法律の一部の施行に伴う関係政令の整備等及び経過措置に関する政令 | 12 | 6 | -6 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 原子力損害賠償補償契約に関する法律 | 6 | 0 | -6 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 各種法人等登記規則 | 38 | 32 | -6 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 地方公営企業法施行規則 | 6 | 0 | -6 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 宅地建物取引業法施行令 | 102 | 96 | -6 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 建築基準法に基づく指定建築基準適合判定資格者検定機関等に関する省令 | 6 | 0 | -6 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 技術研究組合法 | 61 | 55 | -6 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 投資信託及び投資法人に関する法律施行規則 | 21 | 15 | -6 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 政治資金規正法施行令 | 48 | 42 | -6 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 新型コロナウイルス感染症等の影響に対応するための国税関係法律の臨時特例に関する法律 | 86 | 80 | -6 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 旅行業法施行規則 | 8 | 2 | -6 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 核燃料物質の使用等に関する規則 | 10 | 4 | -6 | 多段枝番key解決による内部dangling減少 |
| 法科大学院への裁判官及び検察官その他の一般職の国家公務員の派遣に関する法律施行令 | 74 | 68 | -6 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 海洋汚染防止設備及び大気汚染防止検査対象設備型式承認規則 | 6 | 0 | -6 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 独立行政法人中小企業基盤整備機構の産業基盤整備業務を除く業務に係る業務運営、財務及び会計並びに人事管理に関する省令 | 8 | 2 | -6 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 石油公団法及び金属鉱業事業団法の廃止等に関する法律の一部の施行に伴う関係政令の整備等及び経過措置に関する政令 | 35 | 29 | -6 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 薬事法施行令の一部を改正する政令の施行に伴う関係省令の整備及び経過措置に関する省令 | 11 | 5 | -6 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 農水産業協同組合の金融機能の強化のための特別措置に関する命令 | 43 | 37 | -6 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 高齢者の医療の確保に関する法律施行規則 | 32 | 26 | -6 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 介護保険法第百二十二条の二第二項に規定する交付金の額の算定に関する省令 | 5 | 0 | -5 | 多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 信託業法施行規則 | 36 | 31 | -5 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少 |
| 再生医療等製品の安全性に関する非臨床試験の実施の基準に関する省令 | 8 | 3 | -5 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 再生医療等製品の製造販売後の調査及び試験の実施の基準に関する省令 | 5 | 0 | -5 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 刑事施設及び被収容者の処遇に関する規則 | 12 | 7 | -5 | 多段枝番key解決による内部dangling減少 |
| 労働金庫法施行令 | 30 | 25 | -5 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 動物用医療機器の臨床試験の実施の基準に関する省令 | 8 | 3 | -5 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 医療機器の安全性に関する非臨床試験の実施の基準に関する省令 | 10 | 5 | -5 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 土地改良法施行令 | 26 | 21 | -5 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 地域における一般乗合旅客自動車運送事業及び銀行業に係る基盤的なサービスの提供の維持を図るための私的独占の禁止及び公正取引の確保に関する法律の特例に関する法律施行規則 | 6 | 1 | -5 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 地方法人特別税等に関する暫定措置法 | 23 | 18 | -5 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 地方法人特別税等に関する暫定措置法施行令 | 20 | 15 | -5 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 投資信託及び投資法人に関する法律 | 263 | 258 | -5 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 放送法施行規則 | 15 | 10 | -5 | 多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 新型コロナウイルス感染症に対処するための廃棄物の処理及び清掃に関する法律施行規則の特例を定める省令 | 6 | 1 | -5 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 朝鮮総督府交通局共済組合の本邦内にある財産の整理に関する政令 | 28 | 23 | -5 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 海洋汚染等及び海上災害の防止に関する法律の規定に基づく船舶の設備等の検査等に関する規則 | 5 | 0 | -5 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 消費者の財産的被害等の集団的な回復のための民事の裁判手続の特例に関する法律 | 46 | 41 | -5 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 火薬類取締法施行規則 | 8 | 3 | -5 | 多段枝番・range解決による減少 |
| 特定化学物質障害予防規則 | 16 | 11 | -5 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 犯罪被害者等の権利利益の保護を図るための刑事手続に付随する措置に関する法律 | 66 | 61 | -5 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 自衛隊法施行規則 | 33 | 28 | -5 | 多段枝番・range解決による減少 |
| 財務諸表等の監査証明に関する内閣府令 | 5 | 0 | -5 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 資源循環の促進のための再資源化事業等の高度化に関する法律 | 11 | 6 | -5 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 食品安全基本法 | 15 | 10 | -5 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| ガス事業法施行規則 | 42 | 38 | -4 | 多段枝番key/ordered range解決によるexternal-bad減少<br>ordered keys上のrange展開による減少<br>同令参照の解決改善による減少 |
| 一般廃棄物の最終処分場及び産業廃棄物の最終処分場に係る技術上の基準を定める省令 | 4 | 0 | -4 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 不動産特定共同事業法施行令 | 49 | 45 | -4 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 交通安全活動推進センターに関する規則 | 6 | 2 | -4 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 介護労働者の雇用管理の改善等に関する法律施行規則 | 5 | 1 | -4 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 働き方改革を推進するための関係法律の整備に関する法律の施行に伴う関係政令の整備及び経過措置に関する政令 | 45 | 41 | -4 | 多段枝番key/ordered range解決によるexternal-bad減少<br>ordered keys上のrange展開による減少 |
| 公共用地の取得に関する特別措置法施行令 | 200 | 196 | -4 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 再生医療等の安全性の確保等に関する法律施行規則 | 7 | 3 | -4 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 出入国管理及び難民認定法等の一部を改正する法律の施行に伴う関係政令の整備等及び経過措置に関する政令 | 7 | 3 | -4 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 労働安全衛生法及びこれに基づく命令に係る登録及び指定に関する省令 | 18 | 14 | -4 | 多段枝番・range解決による減少 |
| 動物用再生医療等製品の安全性に関する非臨床試験の実施の基準に関する省令 | 4 | 0 | -4 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 動物用医療機器の安全性に関する非臨床試験の実施の基準に関する省令 | 6 | 2 | -4 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 勤労者財産形成促進法 | 4 | 0 | -4 | 多段枝番key解決による内部dangling減少 |
| 医療情報基盤・診療報酬審査支払機構法 | 4 | 0 | -4 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 医療機器の臨床試験の実施の基準に関する省令 | 9 | 5 | -4 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 医療機器及び体外診断用医薬品の製造管理及び品質管理の基準に関する省令 | 6 | 2 | -4 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 医療法の一部を改正する法律の一部の施行に伴う関係政令の整備及び経過措置に関する政令 | 6 | 2 | -4 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 協同組合による金融事業に関する法律第六条第一項において準用する銀行法第二十六条第二項に規定する区分等を定める命令 | 4 | 0 | -4 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 商標法 | 31 | 27 | -4 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 国税局課税部等の統括国税調査官等の所掌に属する事務の範囲を定める省令 | 4 | 0 | -4 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 国際規制物資の使用等に関する規則 | 15 | 11 | -4 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 地方公営企業法 | 13 | 9 | -4 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 外国為替令 | 18 | 14 | -4 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 容器保安規則 | 5 | 1 | -4 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 建築基準法施行令 | 60 | 56 | -4 | 多段枝番・range解決による減少 |
| 所有者不明土地の利用の円滑化等に関する特別措置法 | 17 | 13 | -4 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 指定都市の設置する高等学校の定時制課程の校長等に係る退職年金及び退職一時金の基礎となるべき在職期間の通算等の経過措置に関する政令 | 19 | 15 | -4 | 多段枝番key/ordered range解決によるexternal-bad減少<br>同令参照の解決改善による減少 |
| 旅行業法施行令 | 11 | 7 | -4 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 日本国とアメリカ合衆国との間の相互協力及び安全保障条約第六条に基づく施設及び区域並びに日本国における合衆国軍隊の地位に関する協定の実施に伴う土地等の使用等に関する特別措置法施行令 | 109 | 105 | -4 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 日本国における国際連合の軍隊の地位に関する協定の実施に伴う所得税法等の臨時特例に関する法律施行令 | 11 | 7 | -4 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 武力攻撃事態等における国民の保護のための措置に関する法律施行令 | 117 | 113 | -4 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 水道法施行規則 | 68 | 64 | -4 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 海賊多発海域における日本船舶の警備に関する特別措置法施行令 | 37 | 33 | -4 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 特殊貨物船舶運送規則 | 4 | 0 | -4 | 孫枝番を含む参照のfull key化による減少 |
| 犯罪による収益の移転防止に関する法律施行令 | 28 | 24 | -4 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 独立行政法人中小企業基盤整備機構法 | 12 | 8 | -4 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 生活保護法 | 6 | 2 | -4 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 畜舎等の建築等及び利用の特例に関する法律施行規則 | 8 | 4 | -4 | 多段枝番key/ordered range解決によるexternal-bad減少<br>同令参照の解決改善による減少 |
| 相続税法施行令 | 89 | 85 | -4 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 社会福祉法 | 17 | 13 | -4 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 老人福祉法施行規則 | 5 | 1 | -4 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少 |
| 育児休業、介護休業等育児又は家族介護を行う労働者の福祉に関する法律施行規則 | 172 | 168 | -4 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 船舶職員及び小型船舶操縦者法施行規則 | 12 | 8 | -4 | 多段枝番・range解決による減少 |
| 行政手続における特定の個人を識別するための番号の利用等に関する法律施行令 | 40 | 36 | -4 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 証券情報等の提供又は公表に関する内閣府令 | 4 | 0 | -4 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 農林中央金庫及び特定農水産業協同組合等による信用事業の再編及び強化に関する法律施行規則 | 14 | 10 | -4 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 道路法施行規則 | 12 | 8 | -4 | 多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 金融商品取引清算機関等に関する内閣府令 | 6 | 2 | -4 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 金融機関の信託業務の兼営等に関する法律施行規則 | 17 | 13 | -4 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少 |
| 防衛特別法人税に関する政令 | 27 | 23 | -4 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 中国残留邦人等の円滑な帰国の促進並びに永住帰国した中国残留邦人等及び特定配偶者の自立の支援に関する法律施行規則 | 27 | 24 | -3 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 中小企業等協同組合法等による倉荷証券発行許可等に関する省令 | 3 | 0 | -3 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 住民基本台帳法 | 3 | 0 | -3 | 多段枝番・range解決による減少 |
| 住民基本台帳法施行令 | 109 | 106 | -3 | 多段枝番・range解決による減少 |
| 児童福祉施設の設備及び運営に関する基準 | 13 | 10 | -3 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 公認会計士等の懲戒事件等に関する調書の謄本等の交付に関する内閣府令 | 3 | 0 | -3 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 内国税の適正な課税の確保を図るための国外送金等に係る調書の提出等に関する法律施行令 | 14 | 11 | -3 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 労働基準法 | 3 | 0 | -3 | 多段枝番key解決による内部dangling減少 |
| 医薬品、医療機器等の品質、有効性及び安全性の確保等に関する法律関係手数料規則 | 9 | 6 | -3 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 厚生年金保険制度及び農林漁業団体職員共済組合制度の統合を図るための農林漁業団体職員共済組合法等を廃止する等の法律の施行に伴う存続組合が支給する特例一時金等に関する政令 | 95 | 92 | -3 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 国際相互承認に係る容器保安規則 | 4 | 1 | -3 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 地域における医療及び介護の総合的な確保の促進に関する法律施行規則 | 17 | 14 | -3 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 地方公共団体情報システムの標準化に関する法律第二条第一項に規定する標準化対象事務を定める政令に規定するデジタル庁令・総務省令で定める事務を定める命令第十二条各号に規定する事務の処理に係るシステムに必要とされる機能等に関する標準化基準を定める命令 | 22 | 19 | -3 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 地方公務員等共済組合法 | 8 | 5 | -3 | 多段枝番・range解決による減少 |
| 地球温暖化対策の推進に関する法律 | 8 | 5 | -3 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 外国人の技能実習の適正な実施及び技能実習生の保護に関する法律施行令 | 8 | 5 | -3 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 工業所有権の手数料等を現金により納付する場合における手続に関する省令 | 30 | 27 | -3 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 復興特別所得税に関する政令 | 439 | 436 | -3 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 所得税法施行令 | 122 | 119 | -3 | 多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 旅館業法 | 3 | 0 | -3 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 日本国憲法の改正手続に関する法律施行規則 | 5 | 2 | -3 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 昭和四十二年度以後における国家公務員等共済組合等からの年金の額の改定に関する法律 | 91 | 88 | -3 | 多段枝番・range解決による減少 |
| 暗号資産交換業者に関する内閣府令 | 4 | 1 | -3 | 多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 有機溶剤中毒予防規則 | 7 | 4 | -3 | 多段枝番・range解決による減少 |
| 東京電力株式会社福島第一原子力発電所原子炉施設の保安及び特定核燃料物質の防護に関する規則 | 3 | 0 | -3 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 核原料物質又は核燃料物質の製錬の事業に関する規則 | 4 | 1 | -3 | 多段枝番・range解決による減少 |
| 森林法施行規則 | 8 | 5 | -3 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 森林環境税及び森林環境譲与税に関する法律 | 5 | 2 | -3 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 森林環境税及び森林環境譲与税に関する法律施行令 | 4 | 1 | -3 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 検疫法 | 4 | 1 | -3 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 法人特別税法 | 26 | 23 | -3 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 湾岸地域における平和回復活動を支援するため平成二年度において緊急に講ずべき財政上の措置に必要な財源の確保に係る臨時措置に関する法律 | 47 | 44 | -3 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 火薬類取締法施行令 | 21 | 18 | -3 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 無尽業法施行令 | 3 | 0 | -3 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 特定技能雇用契約及び一号特定技能外国人支援計画の基準等を定める省令 | 12 | 9 | -3 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 特許法施行令 | 25 | 22 | -3 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 環境省の所管する法令に係る民間事業者等が行う書面の保存等における情報通信の技術の利用に関する法律施行規則 | 8 | 5 | -3 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 生活衛生関係営業等の事業活動の継続に資する環境の整備を図るための旅館業法等の一部を改正する法律の施行に伴う経過措置に関する政令 | 3 | 0 | -3 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 産業競争力強化法 | 124 | 121 | -3 | 多段枝番・range解決による減少 |
| 社会経済の変化を踏まえた年金制度の機能強化のための国民年金法等の一部を改正する等の法律の一部の施行に伴う経過措置に関する省令 | 39 | 36 | -3 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 粉じん障害防止規則 | 7 | 4 | -3 | 多段枝番・range解決による減少 |
| 自衛官に対する入院時食事療養費等の額についての特例を定める省令 | 3 | 0 | -3 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 船舶の再資源化解体の適正な実施に関する法律施行規則 | 9 | 6 | -3 | 多段枝番key/ordered range解決によるexternal-bad減少<br>同令参照の解決改善による減少 |
| 被用者年金制度の一元化等を図るための厚生年金保険法等の一部を改正する法律の施行及び国家公務員の退職給付の給付水準の見直し等のための国家公務員退職手当法等の一部を改正する法律の一部の施行に伴う国家公務員共済組合法による長期給付等に関する経過措置に関する政令 | 1419 | 1416 | -3 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 認可特定保険業者等に関する命令 | 148 | 145 | -3 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 財務計算に関する書類その他の情報の適正性を確保するための体制に関する内閣府令 | 5 | 2 | -3 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 資産の流動化に関する法律 | 414 | 411 | -3 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>ordered keys上のrange展開による減少 |
| 資金決済に関する法律施行令 | 38 | 35 | -3 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 資金移動業者に関する内閣府令 | 101 | 98 | -3 | 多段枝番key解決による内部dangling減少 |
| 農業災害補償法施行規則 | 15 | 12 | -3 | 多段枝番key解決による内部dangling減少 |
| 農業用動産抵当登記令 | 9 | 6 | -3 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 農水産業協同組合の組織再編成の促進のための特別措置に関する命令 | 11 | 8 | -3 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 道路法 | 6 | 3 | -3 | 多段枝番・range解決による減少 |
| 金融機関の合併及び転換の手続等に関する内閣府令 | 10 | 7 | -3 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 金融機関等の更生手続の特例等に関する法律 | 504 | 501 | -3 | 多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 金融機関等の組織再編成の促進のための特別措置に関する内閣府令 | 47 | 44 | -3 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 鉛中毒予防規則 | 7 | 4 | -3 | 多段枝番・range解決による減少 |
| 電気事業法等の一部を改正する等の法律の施行に伴う経過措置に関する政令 | 621 | 618 | -3 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 電波法施行規則 | 685 | 682 | -3 | 多段枝番・range解決による減少 |
| ハンセン病問題の解決の促進に関する法律施行規則 | 12 | 10 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 一般送配電事業者による託送供給等に係る収入の見通しに関する省令 | 3 | 1 | -2 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 中小企業における経営の承継の円滑化に関する法律施行規則 | 66 | 64 | -2 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 人事院規則九―一四六（令和元年改正法附則第三条の規定による住居手当） | 9 | 7 | -2 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 介護サービスの基盤強化のための介護保険法等の一部を改正する法律の施行に伴う関係政令の整備等及び経過措置に関する政令 | 5 | 3 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 令和七年に開催される国際博覧会の準備及び運営のために必要な特別措置に関する法律施行令 | 43 | 41 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 令和三年東京オリンピック競技大会・東京パラリンピック競技大会特別措置法施行令 | 42 | 40 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 会社分割に伴う労働契約の承継等に関する法律施行規則 | 2 | 0 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 会社法 | 17 | 15 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 会社法施行規則 | 2 | 0 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 会社計算規則 | 2 | 0 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 住民基本台帳法施行規則 | 7 | 5 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 使用済燃料の再処理の事業に関する規則 | 3 | 1 | -2 | 多段枝番・range解決による減少 |
| 公的年金制度の財政基盤及び最低保障機能の強化等のための国民年金法等の一部を改正する法律の一部の施行に伴う経過措置に関する政令 | 133 | 131 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 公認会計士・監査審査会事務局組織規則 | 2 | 0 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 再生可能エネルギー電気の利用の促進に関する特別措置法 | 2 | 0 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 出納官吏事務規程 | 2 | 0 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 労働審判法 | 39 | 37 | -2 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 動物用再生医療等製品の製造販売後の調査及び試験の実施の基準に関する省令 | 2 | 0 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 動物用医薬品の安全性に関する非臨床試験の実施の基準に関する省令 | 5 | 3 | -2 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 医療機器の製造販売後の調査及び試験の実施の基準に関する省令 | 6 | 4 | -2 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 医薬品、医療機器等の品質、有効性及び安全性の確保等に関する法律第二十三条の二十五第七項に規定する再生医療等製品の製造工程の区分を定める省令 | 2 | 0 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 医薬品、医薬部外品、化粧品、医療機器及び再生医療等製品の製造販売後安全管理の基準に関する省令 | 3 | 1 | -2 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 医薬品の製造販売後の調査及び試験の実施の基準に関する省令 | 7 | 5 | -2 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 協同組織金融機関の優先出資に関する法律 | 83 | 81 | -2 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 厚生労働省関係東日本大震災復興特別区域法第二条第四項に規定する省令の特例に関する措置及びその適用を受ける復興推進事業を定める命令 | 15 | 13 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 口座管理機関に関する命令 | 2 | 0 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 国土交通省の所管する法律の規定に基づく立入検査等の際に携帯する職員の身分を示す証明書の様式に関する省令 | 45 | 43 | -2 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 国税通則法 | 5 | 3 | -2 | 多段枝番・range解決による減少 |
| 国際刑事裁判所に対する協力等に関する法律 | 41 | 39 | -2 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 土砂等を運搬する大型自動車による交通事故の防止等に関する特別措置法 | 2 | 0 | -2 | 多段枝番key解決による内部dangling減少 |
| 地域における医療及び介護の総合的な確保の促進に関する法律 | 2 | 0 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 地域における多様な需要に応じた公的賃貸住宅等の整備等に関する特別措置法施行令 | 2 | 0 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 地域人口の急減に対処するための特定地域づくり事業の推進に関する法律 | 29 | 27 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 地方公共団体情報システムの標準化に関する法律第二条第一項に規定する標準化対象事務を定める政令に規定するデジタル庁令・総務省令で定める事務を定める命令 | 51 | 49 | -2 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 地方教育行政の組織及び運営に関する法律 | 18 | 16 | -2 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 地方競馬全国協会の財務及び会計に関する省令 | 2 | 0 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 外国為替及び外国貿易法 | 4 | 2 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 大学等における修学の支援に関する法律施行令 | 12 | 10 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 奄美群島の復帰に伴う運輸省関係法令の適用の暫定措置等に関する政令 | 6 | 4 | -2 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 市町村の合併の特例に関する法律施行規則 | 32 | 30 | -2 | 多段枝番・range解決による減少 |
| 平成三十一年ラグビーワールドカップ大会特別措置法施行令 | 42 | 40 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 平成二十三年原子力事故による被害に係る緊急措置に関する法律施行令 | 44 | 42 | -2 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 平成八年分所得税の特別減税のための臨時措置法 | 30 | 28 | -2 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 廃棄物の最終処分場事業に係る環境影響評価の項目並びに当該項目に係る調査、予測及び評価を合理的に行うための手法を選定するための指針、環境の保全のための措置に関する指針等を定める省令 | 2 | 0 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 建築基準法 | 8 | 6 | -2 | 孫枝番を含む参照のfull key化による減少 |
| 投資信託及び投資法人に関する法律施行令 | 59 | 57 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 投資者保護基金に関する命令 | 4 | 2 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 指定地域密着型サービスの事業の人員、設備及び運営に関する基準 | 14 | 12 | -2 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 排他的経済水域における海洋汚染等及び海上災害の防止に関する法律等の適用関係の整理に関する政令 | 2 | 0 | -2 | 多段枝番key解決による内部dangling減少 |
| 新型コロナウイルス感染症等の影響に対応するための国税関係法律の臨時特例に関する法律施行令 | 42 | 40 | -2 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少 |
| 最高裁判所裁判官国民審査法施行令 | 3 | 1 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少<br>同令参照の解決改善による減少 |
| 株券等の大量保有の状況の開示に関する内閣府令 | 7 | 5 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 核燃料物質の加工の事業に関する規則 | 4 | 2 | -2 | 多段枝番key解決による内部dangling減少 |
| 核燃料物質又は核燃料物質によつて汚染された物の第二種廃棄物埋設の事業に関する規則 | 2 | 0 | -2 | 多段枝番・range解決による減少 |
| 民事再生法 | 15 | 13 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 民間の能力を活用した国管理空港等の運営等に関する法律 | 19 | 17 | -2 | 多段枝番・range解決による減少 |
| 沖縄の復帰に伴う公益事業関係法令の適用の特別措置等に関する省令 | 62 | 60 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少<br>ordered keys上のrange展開による減少 |
| 沖縄の復帰に伴う文部省関係省令の適用の特別措置等に関する省令 | 19 | 17 | -2 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 沖縄振興特別措置法に基づく通訳案内士法の特例に関する省令 | 21 | 19 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 法務省・厚生労働省関係国家戦略特別区域法施行規則 | 8 | 6 | -2 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 浄化槽工事業に係る登録等に関する省令 | 2 | 0 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 海上運送法施行規則 | 14 | 12 | -2 | 多段枝番・range解決による減少 |
| 消費者安全法施行令 | 16 | 14 | -2 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 消防法施行令 | 4 | 2 | -2 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 液化石油ガスの保安の確保及び取引の適正化に関する法律施行令 | 4 | 2 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 港湾法施行令 | 15 | 13 | -2 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 火薬類取締法 | 2 | 0 | -2 | 孫枝番を含む参照のfull key化による減少 |
| 無尽業法 | 33 | 31 | -2 | 多段枝番・range解決による減少 |
| 特別調達資金出納官吏事務規程 | 5 | 3 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 特定患者等の郵便等を用いて行う投票方法の特例に関する法律 | 33 | 31 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 特定複合観光施設区域整備法に基づくカジノ事業者又はカジノ施設供用事業者が行う設置運営事業等の監査及び会計に関する命令 | 3 | 1 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 特定複合観光施設区域整備法に基づく設置運営事業等の監査及び会計に関する省令 | 3 | 1 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 特許法 | 16 | 14 | -2 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 独立行政法人に係る改革を推進するための農林水産省関係法律の整備に関する法律の施行に伴う関係政令の整備及び経過措置に関する政令 | 98 | 96 | -2 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 独立行政法人日本学生支援機構法施行令 | 12 | 10 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 独立行政法人緑資源機構法の廃止に伴う関係政令の整備及び経過措置に関する政令 | 28 | 26 | -2 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 独立行政法人雇用・能力開発機構法の廃止に伴う関係政令の整備及び経過措置に関する政令 | 91 | 89 | -2 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 石油石炭税法施行令 | 6 | 4 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少<br>ordered keys上のrange展開による減少 |
| 社債、株式等の振替に関する法律施行令 | 41 | 39 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 福島復興再生特別措置法に基づく通訳案内士法の特例に関する省令 | 21 | 19 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 福島復興再生特別措置法施行令 | 51 | 49 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 経済産業省関係産業競争力強化法施行規則 | 11 | 9 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 老人福祉法 | 2 | 0 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 老人福祉法施行令 | 2 | 0 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 職業能力開発促進法施行規則 | 6 | 4 | -2 | 多段枝番・range解決による減少 |
| 臨床研究法 | 2 | 0 | -2 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 船員の雇用の促進に関する特別措置法 | 35 | 33 | -2 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 船員職業安定法 | 152 | 150 | -2 | 多段枝番key解決による内部dangling減少 |
| 船員職業安定法施行令 | 87 | 85 | -2 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 著作権法 | 4 | 2 | -2 | 多段枝番・range解決による減少 |
| 解体工事業に係る登録等に関する省令 | 2 | 0 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 財政制度等審議会令 | 2 | 0 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 貸付信託法 | 7 | 5 | -2 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 資源循環の促進のための再資源化事業等の高度化に関する法律施行規則 | 22 | 20 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 農林中央金庫法施行令 | 22 | 20 | -2 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 農水産業協同組合貯金保険法施行令 | 10 | 8 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 道路運送法施行規則 | 4 | 2 | -2 | 多段枝番key解決による内部dangling減少 |
| 道路運送車両法施行令 | 43 | 41 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 道路運送車両法関係手数料令 | 2 | 0 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 都市計画法 | 8 | 6 | -2 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 金融機能の再生のための緊急措置に関する法律 | 94 | 92 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少<br>ordered keys上のrange展開による減少 |
| 鉱山保安法施行規則 | 6 | 4 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 銃砲刀剣類所持等取締法 | 3 | 1 | -2 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少 |
| 開示用電子情報処理組織による手続の特例等に関する内閣府令 | 2 | 0 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 電子情報処理組織を使用して処理する場合における国税等の徴収関係事務等の取扱いの特例に関する省令 | 2 | 0 | -2 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 電子決済手段・暗号資産サービス仲介業者に関する内閣府令 | 17 | 15 | -2 | 多段枝番key解決による内部dangling減少<br>多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 電子署名等に係る地方公共団体情報システム機構の認証業務に関する法律 | 5 | 3 | -2 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 電気通信事業報告規則 | 4 | 2 | -2 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 電気通信事業法施行令 | 3 | 1 | -2 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 高速自動車国道法施行令 | 182 | 180 | -2 | 多段枝番key解決による内部dangling減少 |
| たばこ事業法施行令 | 19 | 18 | -1 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| たばこ税法施行令 | 4 | 3 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少<br>ordered keys上のrange展開による減少 |
| クリーニング業法施行規則 | 3 | 2 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| プラスチックに係る資源循環の促進等に関する法律 | 5 | 4 | -1 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| ポリ塩化ビフェニル廃棄物の適正な処理の推進に関する特別措置法施行規則 | 5 | 4 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 不動産の鑑定評価に関する法律施行規則 | 1 | 0 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 中央教育審議会令 | 1 | 0 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 中小企業倒産防止共済法施行令 | 18 | 17 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 中小企業団体の組織に関する法律 | 50 | 49 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 中小企業等経営強化法施行令 | 5 | 4 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 中小企業等経営強化法施行規則 | 2 | 1 | -1 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 二酸化炭素放出抑制対象船舶の二酸化炭素放出抑制指標等に関する基準を定める省令 | 2 | 1 | -1 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 人事院規則一〇―八（船員である職員に係る保健及び安全保持の特例） | 6 | 5 | -1 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 人事院規則一三―一（不利益処分についての審査請求） | 8 | 7 | -1 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 人事院規則一五―一四（職員の勤務時間、休日及び休暇） | 2 | 1 | -1 | 多段枝番・range解決による減少 |
| 人事院規則九―四〇（期末手当及び勤勉手当） | 20 | 19 | -1 | 多段枝番・range解決による減少 |
| 介護保険の国庫負担金の算定等に関する政令 | 8 | 7 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 令和元年八月から九月の前線に伴う大雨による災害により特に必要となった一般廃棄物の処理を行う場合に係る廃棄物の処理及び清掃に関する法律施行規則第十二条の七の十六第一項に規定する環境省令で定める一般廃棄物の特例に関する省令 | 1 | 0 | -1 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 令和元年台風第十九号及び同年台風第二十一号により特に必要となった一般廃棄物の処理を行う場合に係る廃棄物の処理及び清掃に関する法律施行規則第十二条の七の十六第一項に規定する環境省令で定める一般廃棄物の特例に関する省令 | 1 | 0 | -1 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 令和六年能登半島地震災害の被災者に係る所得税法及び災害被害者に対する租税の減免、徴収猶予等に関する法律の臨時特例に関する法律施行令 | 12 | 11 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少<br>同令参照の解決改善による減少 |
| 会社経理応急措置法施行令 | 29 | 28 | -1 | 多段枝番・range解決による減少 |
| 住宅宿泊事業法施行規則 | 1 | 0 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 住民基本台帳法第三十条の十五の二に規定する準法定事務及び準法定事務処理者に関する省令 | 5 | 4 | -1 | 多段枝番・range解決による減少 |
| 使用済自動車の再資源化等に関する法律施行規則 | 13 | 12 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 保険医療機関及び保険薬局の指定並びに保険医及び保険薬剤師の登録に関する省令 | 1 | 0 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 信用協同組合及び信用協同組合連合会の優先出資に関する内閣府令 | 1 | 0 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 信用金庫及び信用金庫連合会の優先出資に関する内閣府令 | 2 | 1 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 健康・医療戦略推進法 | 1 | 0 | -1 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 健康保険法 | 7 | 6 | -1 | 多段枝番・range解決による減少 |
| 児童手当法施行規則 | 5 | 4 | -1 | 多段枝番・range解決による減少 |
| 児童扶養手当法施行令 | 52 | 51 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 児童福祉法に基づく指定障害児入所施設等の人員、設備及び運営に関する基準 | 4 | 3 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 全国健康保険協会の財務及び会計に関する省令 | 2 | 1 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 公害紛争の処理手続等に関する規則 | 1 | 0 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 公立の義務教育諸学校等の教育職員の給与等に関する特別措置法 | 25 | 24 | -1 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 公職選挙郵便規則 | 1 | 0 | -1 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 公認会計士法の規定による課徴金に関する内閣府令 | 6 | 5 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 再生医療等製品の製造管理及び品質管理の基準に関する省令 | 1 | 0 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 刑事事件における第三者所有物の没収手続に関する応急措置法 | 6 | 5 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少<br>ordered keys上のrange展開による減少 |
| 労働安全衛生法 | 2 | 1 | -1 | 多段枝番・range解決による減少 |
| 労働時間等の設定の改善に関する特別措置法 | 16 | 15 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 労働者災害補償保険特別支給金支給規則 | 6 | 5 | -1 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 労働金庫及び労働金庫連合会の優先出資に関する命令 | 1 | 0 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 労働金庫法に係る民間事業者等が行う書面の保存等における情報通信の技術の利用に関する命令 | 53 | 52 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 動物の愛護及び管理に関する法律施行規則 | 2 | 1 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 動物用医療機器の製造販売後の調査及び試験の実施の基準に関する省令 | 1 | 0 | -1 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 動物用医薬品、動物用医薬部外品、動物用医療機器及び動物用再生医療等製品の製造販売後安全管理の基準に関する省令 | 3 | 2 | -1 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 勤労者財産形成促進法施行令 | 28 | 27 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 医薬品、医療機器等の品質、有効性及び安全性の確保等に関する法律施行規則第百十四条の四十九第一項第三号に規定する講習等を行う者の登録等に関する省令 | 5 | 4 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 医薬品、医療機器等の品質、有効性及び安全性の確保等に関する法律第十四条第七項に規定する医薬品又は医薬部外品の製造工程の区分を定める省令 | 1 | 0 | -1 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 医薬品、医療機器等の品質、有効性及び安全性の確保等に関する法律等の一部を改正する法律の一部の施行に伴う経過措置に関する政令 | 13 | 12 | -1 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 医薬品、医薬部外品、化粧品及び再生医療等製品の品質管理の基準に関する省令 | 1 | 0 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 原子力発電における使用済燃料の再処理等の実施及び廃炉の推進に関する法律 | 1 | 0 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 原子力発電工作物の保安に関する命令 | 5 | 4 | -1 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 国内外における経営資源活用の共同化に関する調査に関する省令 | 1 | 0 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 国家社会機能継続性確保施策及び副首都の整備に係る施策の推進に関する法律施行規則 | 1 | 0 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 国有財産特別措置法 | 2 | 1 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 国有財産特別措置法施行令 | 1 | 0 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 国有資産等所在市町村交付金法 | 1 | 0 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 国民健康保険法 | 1 | 0 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 国民年金基金令 | 17 | 16 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 国民年金基金及び国民年金基金連合会の財務及び会計に関する省令 | 5 | 4 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 国民年金基金規則 | 10 | 9 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 国税収納金整理資金に関する法律施行令 | 26 | 25 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 国税通則法施行令 | 4 | 3 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 国際受刑者移送法施行規則 | 21 | 20 | -1 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 土地改良法施行法 | 7 | 6 | -1 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 地すべり等防止法施行令 | 43 | 42 | -1 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 地域再生法 | 17 | 16 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 地域再生法第十七条の六の地方公共団体等を定める省令 | 1 | 0 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 地方公共団体の物品等又は特定役務の調達手続の特例を定める政令 | 1 | 0 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少<br>同令参照の解決改善による減少 |
| 地方公務員等共済組合法の長期給付等に関する施行法 | 189 | 188 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 地方分権の推進を図るための関係法律の整備等に関する法律の施行に伴う国民年金の保険料の納付に関する経過措置に関する政令 | 4 | 3 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 地方法人税法 | 6 | 5 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 地方法人税法施行令 | 2 | 1 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 地方自治法に係る民間事業者等が行う書面の保存等における情報通信の技術の利用に関する法律施行規則 | 2 | 1 | -1 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 地方自治法第二百五十二条の二十一の三第一項に規定する総務大臣の勧告の手続に関する省令 | 1 | 0 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 地方財政法 | 1 | 0 | -1 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 地理空間情報活用推進基本法第二条第三項の基盤地図情報に係る項目及び基盤地図情報が満たすべき基準に関する省令 | 1 | 0 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 塩事業法施行令 | 38 | 37 | -1 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 外国為替及び外国貿易法における主務大臣を定める政令 | 1 | 0 | -1 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 外国為替取引等取扱業者遵守基準を定める省令 | 1 | 0 | -1 | 多段枝番・range解決による減少 |
| 失業保険法及び労働者災害補償保険法の一部を改正する法律及び労働保険の保険料の徴収等に関する法律の施行に伴う労働省令の整備等に関する省令 | 20 | 19 | -1 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 宅地建物取引業法 | 1 | 0 | -1 | 多段枝番・range解決による減少 |
| 家畜伝染病予防法 | 1 | 0 | -1 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 小笠原諸島の復帰に伴う労働省関係法律の適用の特例に関する政令 | 6 | 5 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少<br>ordered keys上のrange展開による減少 |
| 平成三十年七月豪雨により特に必要となった一般廃棄物の処理を行う場合に係る廃棄物の処理及び清掃に関する法律施行規則第十二条の七の十六第一項に規定する環境省令で定める一般廃棄物の特例に関する省令 | 1 | 0 | -1 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 平成三十年北海道胆振東部地震により特に必要となった一般廃棄物の処理を行う場合に係る廃棄物の処理及び清掃に関する法律施行規則第十二条の七の十六第一項に規定する環境省令で定める一般廃棄物の特例に関する省令 | 1 | 0 | -1 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 平成二十三年三月十一日に発生した東北地方太平洋沖地震に伴う原子力発電所の事故により放出された放射性物質による環境の汚染への対処に関する特別措置法 | 6 | 5 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 平成二十三年三月十一日に発生した東北地方太平洋沖地震に伴う原子力発電所の事故により放出された放射性物質による環境の汚染への対処に関する特別措置法施行規則 | 4 | 3 | -1 | 多段枝番key解決による内部dangling減少 |
| 平成二十三年度における子ども手当の支給等に関する特別措置法施行令 | 99 | 98 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少<br>ordered keys上のrange展開による減少 |
| 平成二十九年七月九州北部豪雨により特に必要となった一般廃棄物の処理を行う場合に係る廃棄物の処理及び清掃に関する法律施行規則第十二条の七の十六第一項に規定する環境省令で定める一般廃棄物の特例に関する省令 | 1 | 0 | -1 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 平成二十二年四月以降において発生が確認された口蹄疫に起因して生じた事態に対処するための手当金等についての健康保険法施行規則等の臨時特例に関する省令 | 8 | 7 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 平成二十二年四月以降において発生が確認された口蹄疫に起因して生じた事態に対処するための手当金等についての地方公務員等共済組合法施行規則の臨時特例に関する省令 | 2 | 1 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 平成二十八年熊本地震により特に必要となった一般廃棄物の処理を行う場合に係る廃棄物の処理及び清掃に関する法律施行規則第十二条の七の十六第一項に規定する環境省令で定める一般廃棄物の特例に関する省令 | 1 | 0 | -1 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 年金生活者支援給付金の支給に関する法律の一部の施行に伴う経過措置に関する政令 | 12 | 11 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 年金生活者支援給付金の支給に関する法律施行令 | 37 | 36 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 広域的運営推進機関に関する省令 | 1 | 0 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 広域臨海環境整備センター法施行令 | 1 | 0 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 建築士法 | 1 | 0 | -1 | 多段枝番・range解決による減少 |
| 建築士法施行令 | 1 | 0 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 建築物の耐震改修の促進に関する法律施行令 | 1 | 0 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 建設業法施行規則 | 9 | 8 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 感染症の予防及び感染症の患者に対する医療に関する法律 | 5 | 4 | -1 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 投資信託財産の計算に関する規則 | 10 | 9 | -1 | 多段枝番・range解決による減少 |
| 担保付社債信託法 | 12 | 11 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 指定自動車整備事業規則 | 1 | 0 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 揮発油税法施行令 | 10 | 9 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少<br>ordered keys上のrange展開による減少 |
| 政党助成法施行令 | 19 | 18 | -1 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 文部科学省組織令 | 1 | 0 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 新型インフルエンザ等対策特別措置法 | 5 | 4 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 新型インフルエンザ等対策特別措置法施行令 | 38 | 37 | -1 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 旅行業者等が旅行者と締結する契約等に関する規則 | 1 | 0 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 日本道路公団等民営化関係法施行法 | 61 | 60 | -1 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 日本銀行の公庫預託金取扱規程 | 1 | 0 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 昭和四十二年度以後における国家公務員等共済組合等からの年金の額の改定に関する法律施行令 | 132 | 131 | -1 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 最高裁判所裁判官国民審査法 | 43 | 42 | -1 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 林業・木材産業改善資金助成法 | 1 | 0 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 林業・木材産業改善資金助成法施行令 | 1 | 0 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 林業労働力の確保の促進に関する法律施行令 | 1 | 0 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 株式会社日本政策金融公庫法 | 1 | 0 | -1 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 核燃料物質又は核燃料物質によって汚染された物の第一種廃棄物埋設の事業に関する規則 | 1 | 0 | -1 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 森林組合法施行令 | 27 | 26 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 森林経営管理法 | 1 | 0 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 武力攻撃事態等における国民の保護のための措置に関する法律 | 28 | 27 | -1 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 毒物及び劇物取締法施行規則 | 2 | 1 | -1 | 多段枝番・range解決による減少 |
| 民間の能力を活用した国管理空港等の運営等に関する法律施行規則 | 33 | 32 | -1 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少<br>ordered keys上のrange展開による減少 |
| 民間公益活動を促進するための休眠預金等に係る資金の活用に関する法律 | 13 | 12 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 民間公益活動を促進するための休眠預金等に係る資金の活用に関する法律施行令 | 16 | 15 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 沖縄の復帰に伴う地方税関係以外の自治省関係法令の適用の特別措置等に関する政令 | 44 | 43 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少<br>ordered keys上のrange展開による減少 |
| 沖縄の復帰に伴う法務省関係法令の適用の特別措置等に関する政令 | 15 | 14 | -1 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 法務省組織令 | 1 | 0 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 法務省組織規則 | 1 | 0 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 海洋汚染等及び海上災害の防止に関する法律 | 20 | 19 | -1 | 多段枝番・range解決による減少 |
| 海洋汚染等及び海上災害の防止に関する法律の規定に基づく事業場の認定に関する規則 | 1 | 0 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 海洋汚染等及び海上災害の防止に関する法律の規定に基づく船舶の設備等に関する技術上の基準等に関する省令 | 3 | 2 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 海洋汚染等及び海上災害の防止に関する法律施行令 | 128 | 127 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 消費税法施行規則 | 3 | 2 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少<br>ordered keys上のrange展開による減少 |
| 液化石油ガスの保安の確保及び取引の適正化に関する法律 | 1 | 0 | -1 | 多段枝番key解決による内部dangling減少 |
| 港湾労働法 | 50 | 49 | -1 | 多段枝番key解決による内部dangling減少 |
| 災害弔慰金の支給等に関する法律施行令 | 5 | 4 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 無線局免許手続規則 | 229 | 228 | -1 | 多段枝番・range解決による減少 |
| 特別児童扶養手当等の支給に関する法律施行令 | 34 | 33 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 特別調達資金会計官及び特別調達資金出納命令官支払事務規程 | 4 | 3 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 特定有害廃棄物等の輸出入等の規制に関する法律施行規則 | 3 | 2 | -1 | 孫枝番を含む参照のfull key化による減少 |
| 特定金融指標算出者に関する内閣府令 | 1 | 0 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 特定鉱業権関係登録令施行規則 | 23 | 22 | -1 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 特定障害者に対する特別障害給付金の支給に関する法律施行令 | 42 | 41 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 犯罪による収益の移転防止に関する法律 | 3 | 2 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 犯罪による収益の移転防止に関する法律施行規則 | 34 | 33 | -1 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 犯罪利用預金口座等に係る資金による被害回復分配金の支払等に関する法律 | 3 | 2 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 犯罪利用預金口座等に係る資金による被害回復分配金の支払等に関する法律施行令 | 1 | 0 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 独立行政法人日本万国博覧会記念機構法の廃止に伴う関係政令の整備及び経過措置に関する政令 | 22 | 21 | -1 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 独立行政法人福祉医療機構法施行令 | 4 | 3 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 独立行政法人農林漁業信用基金法 | 2 | 1 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 生活保護法施行規則 | 14 | 13 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 相続税法施行規則 | 2 | 1 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 石油の備蓄の確保等に関する法律施行規則 | 4 | 3 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 石油ガス税法施行令 | 3 | 2 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少<br>ordered keys上のrange展開による減少 |
| 社会保険労務士法施行規則 | 2 | 1 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 社会保険医療協議会法 | 1 | 0 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 社会保険診療報酬請求書審査委員会及び社会保険診療報酬請求書特別審査委員会規程 | 5 | 4 | -1 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 社会保障協定の実施に伴う国家公務員共済組合法施行規則の特例等に関する省令 | 23 | 22 | -1 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 社会福祉法施行令 | 83 | 82 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 社債、株式等の振替に関する命令 | 13 | 12 | -1 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 税理士法施行規則 | 2 | 1 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 競馬法施行規則 | 7 | 6 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 第二種指定電気通信設備接続料規則 | 3 | 2 | -1 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 精神保健及び精神障害者福祉に関する法律施行規則 | 17 | 16 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 総合特別区域法 | 11 | 10 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 聴聞等の秩序維持に関する規則 | 4 | 3 | -1 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 臨床検査技師等に関する法律 | 1 | 0 | -1 | 多段枝番key解決による内部dangling減少 |
| 臨床検査技師等に関する法律施行規則 | 1 | 0 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 自動車損害賠償保障法第二十八条の三第一項に規定する準備金の積立て等に関する命令 | 16 | 15 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少<br>孫枝番を含む参照のfull key化による減少 |
| 自治紛争処理委員の調停、審査及び処理方策の提示の手続に関する省令 | 1 | 0 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 船員に関する勤労者財産形成促進法施行規則 | 1 | 0 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 船舶の所有者等の責任の制限に関する法律 | 6 | 5 | -1 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 船舶救命設備規則 | 2 | 1 | -1 | 多段枝番・range解決による減少 |
| 船舶消防設備規則 | 2 | 1 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 著作権法施行規則 | 6 | 5 | -1 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 行政手続における特定の個人を識別するための番号の利用等に関する法律別表の主務省令で定める事務を定める命令 | 95 | 94 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 行政手続法施行令 | 112 | 111 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 覚醒剤取締法施行規則 | 2 | 1 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 貿易保険法 | 27 | 26 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 農水産業協同組合の優先出資に関する命令 | 2 | 1 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 通訳案内士法施行規則 | 12 | 11 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 運転免許取得者等教育の認定に関する規則 | 4 | 3 | -1 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 運転免許取得者等検査の認定に関する規則 | 1 | 0 | -1 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 道路交通事業抵当法 | 9 | 8 | -1 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 道路交通法の規定に基づく意見の聴取及び弁明の機会の付与に関する規則 | 2 | 1 | -1 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 道路運送車両法 | 1 | 0 | -1 | 多段枝番・range解決による減少 |
| 郵便貯金銀行及び郵便保険会社に係る移行期間中の業務の制限等に関する命令 | 7 | 6 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 都市再開発法 | 13 | 12 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 酒税法施行令 | 3 | 2 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少<br>ordered keys上のrange展開による減少 |
| 金融機関の合併及び転換に関する法律 | 82 | 81 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 銀行等の株式等の保有の制限等に関する法律 | 2 | 1 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 関税法 | 12 | 11 | -1 | 多段枝番key解決による内部dangling減少 |
| 障害者の日常生活及び社会生活を総合的に支援するための法律 | 1 | 0 | -1 | 多段枝番・range解決による減少 |
| 障害者の日常生活及び社会生活を総合的に支援するための法律及び児童福祉法の一部を改正する法律の施行に伴う関係政令の整備及び経過措置に関する政令 | 3 | 2 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 電気事業会計規則 | 1 | 0 | -1 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 電気事業法施行令 | 22 | 21 | -1 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| 電気事業法関係手数料規則 | 1 | 0 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 電気工事業の業務の適正化に関する法律施行令 | 14 | 13 | -1 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 電気関係報告規則 | 1 | 0 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 非訟事件手続法 | 32 | 31 | -1 | 多段枝番key解決による内部dangling減少<br>ordered keys上のrange展開による減少 |
| 高齢者の医療の確保に関する法律 | 1 | 0 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 高齢者の居住の安定確保に関する法律施行規則 | 24 | 23 | -1 | 多段枝番key/ordered range解決によるexternal-bad減少 |
| 麻薬及び向精神薬取締法 | 8 | 7 | -1 | 多段枝番key解決による内部dangling減少<br>孫枝番を含む参照のfull key化による減少 |
| ポツダム宣言の受諾に伴い発する命令に関する件に基く大蔵省関係諸命令の措置に関する法律 | 2 | 3 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence<br>増加signature:令宛先 |
| 一時保護委託者の登録等に関する基準 | 2 | 3 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:孫枝番<br>増加signature:unit:ParagraphSentence |
| 中小企業等協同組合法施行法 | 12 | 13 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence |
| 中心市街地の活性化に関する法律 | 10 | 11 | 1 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:ParagraphSentence |
| 予算決算及び会計令 | 1 | 2 | 1 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:range<br>増加signature:unit:ParagraphSentence |
| 予防接種法施行令 | 1 | 2 | 1 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:ParagraphSentence<br>増加signature:附則 |
| 人事院規則九―八（初任給、昇格、昇給等の基準） | 5 | 6 | 1 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:ParagraphSentence |
| 企業再建整備法施行規則 | 122 | 123 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:Subitem2<br>増加signature:令宛先 |
| 使用済燃料貯蔵施設の性能に係る技術基準に関する規則 | 0 | 1 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:孫枝番<br>増加signature:unit:ParagraphSentence |
| 供託振替国債取扱規程 | 0 | 1 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence |
| 供託有価証券取扱規程 | 1 | 2 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence |
| 信用金庫法施行法 | 6 | 7 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence |
| 元南西諸島官公署職員等の身分、恩給等の特別措置に関する法律施行令 | 7 | 8 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:旧法<br>増加signature:附則 |
| 公的給付の支給等の迅速かつ確実な実施のための預貯金口座の登録等に関する法律施行規則 | 84 | 85 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:Item |
| 共同溝の整備等に関する特別措置法 | 0 | 1 | 1 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:range<br>増加signature:unit:ParagraphSentence |
| 冷凍保安規則 | 0 | 1 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:孫枝番<br>増加signature:unit:ParagraphSentence |
| 出入国管理及び難民認定法及び日本国との平和条約に基づき日本の国籍を離脱した者等の出入国管理に関する特例法の一部を改正する等の法律の施行に伴う関係政令の整備及び経過措置に関する政令 | 39 | 40 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence |
| 刑法施行法 | 1 | 2 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:旧法<br>増加signature:unit:ParagraphSentence |
| 刑法等の一部を改正する法律及び刑法等の一部を改正する法律の施行に伴う関係法律の整理等に関する法律の施行に伴う関係政令の整理等及び経過措置に関する政令 | 91 | 92 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence |
| 加工施設の性能に係る技術基準に関する規則 | 0 | 1 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:孫枝番<br>増加signature:unit:ParagraphSentence |
| 動物用医療機器及び動物用体外診断用医薬品の製造管理及び品質管理に関する省令 | 1 | 2 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:孫枝番<br>増加signature:unit:ParagraphSentence |
| 厚生労働省組織規則 | 13 | 14 | 1 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:Item |
| 原子爆弾被爆者に対する援護に関する法律 | 0 | 1 | 1 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:附則<br>増加signature:unit:Item |
| 商品先物取引法施行規則 | 24 | 25 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:Subitem2<br>増加signature:孫枝番 |
| 商業登記規則 | 7 | 8 | 1 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:range<br>増加signature:unit:Subitem1 |
| 国と民間企業との間の人事交流に関する法律 | 6 | 7 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence |
| 国土交通省組織令 | 0 | 1 | 1 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:Item |
| 国家公務員共済組合法の長期給付に関する施行法 | 83 | 84 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence |
| 国民年金法施行令 | 279 | 280 | 1 | 相対dangling増加(要audit)<br>増加signature:table-path<br>増加signature:unit:TableColumn |
| 国立研究開発法人宇宙航空研究開発機構法 | 1 | 2 | 1 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:ParagraphSentence<br>増加signature:附則 |
| 国際航海船舶及び国際港湾施設の保安の確保等に関する法律施行規則 | 12 | 13 | 1 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:ParagraphSentence |
| 土地の再評価に関する法律 | 22 | 23 | 1 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:ParagraphSentence<br>増加signature:range |
| 地方公共団体情報システムの標準化に関する法律第二条第一項に規定する標準化対象事務を定める政令に規定するデジタル庁令・総務省令で定める事務を定める命令第十条に規定する事務の処理に係るシステムに必要とされる機能等に関する標準化基準を定める内閣府令 | 0 | 1 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:孫枝番<br>増加signature:unit:Item |
| 地方団体に対して交付すべき令和三年度分の震災復興特別交付税の額の算定方法、決定時期及び決定額並びに交付時期及び交付額等の特例に関する省令 | 26 | 27 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:旧法<br>増加signature:unit:Item |
| 地方団体に対して交付すべき令和二年度分の震災復興特別交付税の額の算定方法、決定時期及び決定額並びに交付時期及び交付額等の特例に関する省令 | 22 | 23 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:Item |
| 地方団体に対して交付すべき令和元年度分の震災復興特別交付税の額の算定方法、決定時期及び決定額並びに交付時期及び交付額等の特例に関する省令 | 22 | 23 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:Item |
| 地方団体に対して交付すべき平成三十年度分の震災復興特別交付税の額の算定方法、決定時期及び決定額並びに交付時期及び交付額等の特例に関する省令 | 20 | 21 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:Item |
| 地方団体に対して交付すべき平成二十七年度分の震災復興特別交付税の額の算定方法、決定時期及び決定額並びに交付時期及び交付額等の特例に関する省令 | 9 | 10 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:Item |
| 地方団体に対して交付すべき平成二十九年度分の震災復興特別交付税の額の算定方法、決定時期及び決定額並びに交付時期及び交付額等の特例に関する省令 | 19 | 20 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:Item |
| 地方団体に対して交付すべき平成二十五年度分の震災復興特別交付税の額の算定方法、決定時期及び決定額並びに交付時期及び交付額等の特例に関する省令 | 8 | 9 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:Item |
| 地方団体に対して交付すべき平成二十八年度分の震災復興特別交付税の額の算定方法、決定時期及び決定額並びに交付時期及び交付額等の特例に関する省令 | 20 | 21 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:Item |
| 地方団体に対して交付すべき平成二十六年度分の震災復興特別交付税の額の算定方法、決定時期及び決定額並びに交付時期及び交付額等の特例に関する省令 | 9 | 10 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:Item |
| 地方財政法第三十三条の五の二第一項の額の算定方法を定める省令 | 46 | 47 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence |
| 外国居住者等の所得に対する相互主義による所得税等の非課税等に関する法律施行規則 | 331 | 332 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:table-path<br>増加signature:unit:TableColumn |
| 大都市地域における住宅及び住宅地の供給の促進に関する特別措置法 | 8 | 9 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:Item |
| 失業保険法及び労働者災害補償保険法の一部を改正する法律及び労働保険の保険料の徴収等に関する法律の施行に伴う関係政令の整備等に関する政令 | 23 | 24 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence |
| 失業保険法及び労働者災害補償保険法の一部を改正する法律及び労働保険の保険料の徴収等に関する法律の施行に伴う関係法律の整備等に関する法律 | 45 | 46 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence |
| 奄美群島の復帰に伴う厚生省関係法律の適用の経過措置に関する政令 | 6 | 7 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence |
| 奄美群島の復帰に伴う通商産業省関係の法律の適用の暫定措置等に関する政令 | 6 | 7 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence |
| 実用新案法 | 24 | 25 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence |
| 実用新案法施行法 | 3 | 4 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:旧法<br>増加signature:unit:ParagraphSentence |
| 家庭的保育事業等の設備及び運営に関する基準 | 2 | 3 | 1 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:range<br>増加signature:unit:Column |
| 小笠原諸島の復帰に伴う大蔵省関係法令の適用の暫定措置等に関する政令 | 6 | 7 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:令宛先<br>増加signature:unit:ParagraphSentence |
| 就学前の子どもに関する教育、保育等の総合的な提供の推進に関する法律施行規則 | 11 | 12 | 1 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:ParagraphSentence |
| 市民農園整備促進法施行令 | 3 | 4 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence<br>増加signature:同令 |
| 平成二十三年度における子ども手当の支給等に関する特別措置法施行規則 | 35 | 36 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:range<br>増加signature:unit:ParagraphSentence |
| 平成二十二年度等における子ども手当の支給に関する法律施行規則 | 31 | 32 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:range<br>増加signature:unit:ParagraphSentence |
| 年金制度の機能強化のための国民年金法等の一部を改正する法律の施行に伴う関係政令の整備及び経過措置に関する政令 | 114 | 115 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:Item |
| 建設労働者の雇用の改善等に関する法律施行規則 | 46 | 47 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:孫枝番<br>増加signature:unit:Subitem3 |
| 復興特別法人税に関する政令 | 91 | 92 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:孫枝番<br>増加signature:unit:ParagraphSentence |
| 指定居宅サービス等の事業の人員、設備及び運営に関する基準 | 32 | 33 | 1 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:ParagraphSentence<br>増加signature:unit:Item |
| 政府管掌年金事業等の運営の改善のための国民年金法等の一部を改正する法律の一部の施行に伴う経過措置に関する政令 | 71 | 72 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:table-role:準用先<br>増加signature:附則 |
| 教育公務員特例法 | 8 | 9 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence |
| 新型コロナウイルス感染症を指定感染症として定める等の政令 | 103 | 104 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:range<br>増加signature:unit:ParagraphSentence |
| 新型コロナウイルス感染症を検疫法第三十四条第一項の感染症の種類として指定する等の政令 | 14 | 15 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence |
| 旅券法に係る行政手続等における情報通信の技術の利用に関する省令 | 1 | 2 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence |
| 旅券法施行規則 | 4 | 5 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence |
| 日本国とアメリカ合衆国との間の相互協力及び安全保障条約第六条に基づく施設及び区域並びに日本国における合衆国軍隊の地位に関する協定の実施に伴う土地等の使用等に関する特別措置法 | 41 | 42 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:range<br>増加signature:unit:ParagraphSentence |
| 日本国とアメリカ合衆国との間の相互協力及び安全保障条約第六条に基づく施設及び区域並びに日本国における合衆国軍隊の地位に関する協定の実施に伴う所得税法等の臨時特例に関する法律 | 3 | 4 | 1 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:ParagraphSentence |
| 日本国有鉄道改革法等施行法の施行に伴う経過措置等に関する政令 | 45 | 46 | 1 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:附則<br>増加signature:unit:ParagraphSentence |
| 日本国有鉄道改革法等施行法の施行に伴う経過措置等に関する省令 | 19 | 20 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:Item |
| 日本私立学校振興・共済事業団法施行令 | 36 | 37 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence<br>増加signature:同令 |
| 日本銀行国庫金取扱規程 | 41 | 42 | 1 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:ParagraphSentence |
| 日本電信電話株式会社法の一部を改正する法律の施行に伴う経過措置及び関係政令の整備に関する政令 | 35 | 36 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:Item |
| 旧軍人等の遺族に対する恩給等の特例に関する法律 | 7 | 8 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence<br>増加signature:旧法 |
| 旧軍関係債権の処理に関する法律 | 0 | 1 | 1 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:ParagraphSentence |
| 昭和二十二年総理庁・大蔵省・外務省・商工省・運輸省・農林省・厚生省・司法省令第三号（閉鎖機関の未払込株金等の払込に関する命令） | 25 | 26 | 1 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:ParagraphSentence |
| 有線電気通信法及び公衆電気通信法施行法 | 3 | 4 | 1 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:ParagraphSentence |
| 東日本大震災に対処するための特別の財政援助及び助成に関する法律の厚生労働省関係規定の施行等に関する政令 | 51 | 52 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:Column |
| 東日本大震災復興特別区域法 | 13 | 14 | 1 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:ParagraphSentence |
| 東日本大震災復興特別区域法施行令 | 16 | 17 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence |
| 核原料物質、核燃料物質及び原子炉の規制に関する法律の一部を改正する法律の施行に伴う経過措置を定める省令 | 6 | 7 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:Column |
| 構造改革特別区域法 | 59 | 60 | 1 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:ParagraphSentence |
| 死刑再審無罪者に対し国民年金の給付等を行うための国民年金の保険料の納付の特例等に関する法律施行令 | 33 | 34 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:table-role:準用先<br>増加signature:unit:TableColumn |
| 民法施行法 | 18 | 19 | 1 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:ParagraphSentence |
| 水産業協同組合法の施行等に関する政令 | 2 | 3 | 1 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:ParagraphSentence |
| 沖縄の復帰に伴う厚生省関係の特例に関する省令 | 17 | 18 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:range<br>増加signature:unit:ParagraphSentence |
| 沖縄の復帰に伴う国家公務員退職手当法の適用の特別措置等に関する政令 | 5 | 6 | 1 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:range<br>増加signature:unit:ParagraphSentence |
| 沖縄の復帰に伴う運輸省令の適用の特別措置等に関する省令 | 128 | 129 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:range<br>増加signature:unit:ParagraphSentence |
| 沖縄の復帰に伴う郵政省関係法令の適用の特別措置等に関する政令 | 54 | 55 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence |
| 法務省関係総合特別区域法第二十四条に規定する政令等規制事業に係る省令の特例に関する措置を定める命令 | 0 | 1 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence |
| 消費生活協同組合法施行規則 | 4 | 5 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:孫枝番<br>増加signature:unit:Subitem1 |
| 激<Ruby>甚<Rt>じん</Rt></Ruby>災害に対処するための特別の財政援助等に関する法律 | 2 | 3 | 1 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:ParagraphSentence |
| 特別会計に関する法律施行令 | 25 | 26 | 1 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:附則<br>増加signature:unit:Item |
| 特定無線局の開設の根本的基準 | 4 | 5 | 1 | 相対dangling増加(要audit)<br>増加signature:unit:Item |
| 特定第一種廃棄物埋設施設又は特定廃棄物管理施設の性能に係る技術基準に関する規則 | 0 | 1 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:孫枝番<br>増加signature:unit:ParagraphSentence |
| 独立行政法人原子力安全基盤機構の解散に関する法律 | 4 | 5 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence |
| 独立行政法人通則法 | 15 | 16 | 1 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:range<br>増加signature:unit:ParagraphSentence |
| 独立行政法人郵便貯金簡易生命保険管理・郵便局ネットワーク支援機構に関する省令 | 2 | 3 | 1 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:Subitem1<br>増加signature:附則 |
| 産業廃棄物の処理に係る特定施設の整備の促進に関する法律 | 0 | 1 | 1 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:ParagraphSentence |
| 畜産経営の安定に関する法律施行令 | 1 | 2 | 1 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:Item |
| 石油需給適正化法 | 0 | 1 | 1 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:ParagraphSentence |
| 社会保障協定の実施に伴う厚生年金保険法等の特例等に関する政令 | 288 | 289 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:table-path<br>増加signature:unit:TableColumn |
| 経済施策を一体的に講ずることによる安全保障の確保の推進に関する法律 | 8 | 9 | 1 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:ParagraphSentence |
| 経済産業省組織規則 | 3 | 4 | 1 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:Item<br>増加signature:附則 |
| 自動車登録規則 | 5 | 6 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence<br>増加signature:令宛先 |
| 自家用自動車の一時輸入に関する通関条約の実施に伴う関税法等の特例に関する法律 | 0 | 1 | 1 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:Item |
| 船員に関する労働施策の総合的な推進並びに労働者の雇用の安定及び職業生活の充実等に関する法律施行規則 | 13 | 14 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence |
| 行政手続等における情報通信の技術の利用に関する法律の施行に伴う行政機関の保有する情報の公開に関する法律に係る対象手続等を定める省令 | 4 | 5 | 1 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:ParagraphSentence<br>増加signature:range |
| 被用者年金制度の一元化等を図るための厚生年金保険法等の一部を改正する法律の施行に伴う経過措置に関する省令 | 122 | 123 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:Item<br>増加signature:孫枝番 |
| 貨物自動車運送事業法施行規則 | 2 | 3 | 1 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:ParagraphSentence |
| 資産再評価法 | 10 | 11 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence |
| 軌道法施行規則 | 5 | 6 | 1 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:ParagraphSentence |
| 農村負債整理組合法 | 31 | 32 | 1 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:ParagraphSentence |
| 農村負債整理組合法施行規則 | 0 | 1 | 1 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:ParagraphSentence |
| 農林水産省組織規則 | 6 | 7 | 1 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:ParagraphSentence |
| 通貨の単位及び貨幣の発行等に関する法律施行規則 | 0 | 1 | 1 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:ParagraphSentence<br>増加signature:附則 |
| 金融機関再建整備法 | 25 | 26 | 1 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:ParagraphSentence |
| 関税法施行令 | 104 | 105 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:Item<br>増加signature:同令 |
| 阪神・淡路大震災に対処するための特別の財政援助及び助成に関する法律の厚生省関係規定の施行等に関する政令 | 18 | 19 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence |
| 障害者の日常生活及び社会生活を総合的に支援するための法律に基づく指定障害福祉サービスの事業等の人員、設備及び運営に関する基準 | 29 | 30 | 1 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:ParagraphSentence |
| 障害者の日常生活及び社会生活を総合的に支援するための法律施行令 | 220 | 221 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:table-path<br>増加signature:unit:TableColumn |
| 集落地域整備法施行令 | 3 | 4 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence<br>増加signature:同令 |
| 預貯金者の意思に基づく個人番号の利用による預貯金口座の管理等に関する法律施行規則 | 16 | 17 | 1 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:Subitem1 |
| ドイツ財産管理令 | 48 | 50 | 2 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence<br>増加signature:令宛先 |
| 不動産登記令第四条の特例等を定める省令 | 24 | 26 | 2 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:range<br>増加signature:unit:ParagraphSentence |
| 労働者派遣事業の適正な運営の確保及び派遣労働者の保護等に関する法律 | 72 | 74 | 2 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:range<br>増加signature:unit:ParagraphSentence |
| 厚生年金保険制度及び農林漁業団体職員共済組合制度の統合を図るための農林漁業団体職員共済組合法等を廃止する等の法律の一部を改正する法律の施行に伴う関係政令の整備及び経過措置に関する政令 | 26 | 28 | 2 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:令宛先<br>増加signature:unit:ParagraphSentence |
| 厚生年金保険法等の一部を改正する法律の施行に伴う国家公務員共済組合法による長期給付等に関する経過措置に関する政令 | 742 | 744 | 2 | ordered range/枝番展開で外部参照が可視化された増加<br>相対dangling増加(要audit)<br>増加signature:unit:Column<br>増加signature:旧法 |
| 国家公務員等共済組合法の年金の額の改定に関する政令 | 90 | 92 | 2 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:令宛先<br>増加signature:unit:TableColumn |
| 地方公共団体の議会の議員及び長の選挙期日等の臨時特例に関する法律施行令 | 40 | 42 | 2 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:TableColumn<br>増加signature:table-path |
| 地方公務員等共済組合法の年金の額の改定に関する政令 | 110 | 112 | 2 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:令宛先<br>増加signature:unit:TableColumn |
| 地方団体に対して交付すべき令和七年度分の震災復興特別交付税の額の算定方法、決定時期及び決定額並びに交付時期及び交付額等の特例に関する省令 | 25 | 27 | 2 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:Item<br>増加signature:旧法 |
| 地方団体に対して交付すべき令和五年度分の震災復興特別交付税の額の算定方法、決定時期及び決定額並びに交付時期及び交付額等の特例に関する省令 | 25 | 27 | 2 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:Item<br>増加signature:旧法 |
| 地方団体に対して交付すべき令和八年度分の震災復興特別交付税の額の算定方法、決定時期及び決定額並びに交付時期及び交付額等の特例に関する省令 | 24 | 26 | 2 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:旧法<br>増加signature:unit:Item |
| 地方団体に対して交付すべき令和六年度分の震災復興特別交付税の額の算定方法、決定時期及び決定額並びに交付時期及び交付額等の特例に関する省令 | 25 | 27 | 2 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:Item<br>増加signature:旧法 |
| 地方団体に対して交付すべき令和四年度分の震災復興特別交付税の額の算定方法、決定時期及び決定額並びに交付時期及び交付額等の特例に関する省令 | 25 | 27 | 2 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:Item<br>増加signature:旧法 |
| 地方団体に対して交付すべき平成二十四年度分の震災復興特別交付税の額の算定方法、決定時期及び決定額並びに交付時期及び交付額等の特例に関する省令 | 4 | 6 | 2 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:Column<br>増加signature:unit:Item |
| 意匠法施行法 | 3 | 5 | 2 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:旧法<br>増加signature:unit:ParagraphSentence |
| 所得税法等の一部を改正する法律附則第九十六条の規定による改正前の東日本大震災復興特別区域法第四十三条の地方税の課税免除又は不均一課税に伴う措置が適用される場合等を定める省令 | 5 | 7 | 2 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence<br>増加signature:unit:Column |
| 日本国有鉄道清算事業団の債務等の処理に関する法律 | 12 | 14 | 2 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:旧法<br>増加signature:unit:ParagraphSentence |
| 日本学術会議会則 | 2 | 4 | 2 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence |
| 日本銀行特別調達資金出納取扱規程 | 6 | 8 | 2 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence |
| 旧外地特別会計の昭和十九年度及び昭和二十年度の歳入歳出の決算上の剰余金の処理等に関する政令 | 0 | 2 | 2 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence<br>増加signature:旧法 |
| 昭和二十二年法律第五十四号（私的独占の禁止及び公正取引の確保に関する法律） | 18 | 20 | 2 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:ParagraphSentence |
| 東日本大震災に伴う海区漁業調整委員会及び農業委員会の委員の選挙の臨時特例に関する法律 | 3 | 5 | 2 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence |
| 沖縄の復帰に伴う公害保安関係法令の適用の特別措置等に関する省令 | 26 | 28 | 2 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence |
| 沖縄の復帰に伴う国税関係法令の適用の特別措置等に関する省令 | 5 | 7 | 2 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:Item |
| 沖縄の復帰に伴う運輸省関係法令の適用の特別措置等に関する政令 | 138 | 140 | 2 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:range<br>増加signature:unit:ParagraphSentence |
| 無線従事者規則 | 91 | 93 | 2 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>相対dangling増加(要audit)<br>増加signature:unit:ParagraphSentence<br>増加signature:unit:Item |
| 物品管理法 | 0 | 2 | 2 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:range<br>増加signature:unit:ParagraphSentence |
| 特定二酸化炭素ガスの海底下廃棄の許可等に関する省令 | 34 | 36 | 2 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence |
| 特許法施行法 | 6 | 8 | 2 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:旧法<br>増加signature:unit:ParagraphSentence |
| 特許法等の一部を改正する法律の施行に伴う経過措置を定める政令 | 7 | 9 | 2 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence |
| 確定拠出年金法施行令 | 91 | 93 | 2 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:TableColumn<br>増加signature:table-path |
| 社会保険審査官及び社会保険審査会法 | 1 | 3 | 2 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:附則<br>増加signature:孫枝番 |
| 社会経済の変化を踏まえた年金制度の機能強化のための国民年金法等の一部を改正する等の法律の一部の施行に伴う経過措置に関する政令 | 89 | 91 | 2 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:旧法<br>増加signature:unit:TableColumn |
| 都市計画法施行規則 | 13 | 15 | 2 | 相対dangling増加(要audit)<br>増加signature:unit:ParagraphSentence |
| 金融機関経理応急措置法 | 1 | 3 | 2 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:Item |
| 食品の製造過程の管理の高度化に関する臨時措置法 | 2 | 4 | 2 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:ParagraphSentence |
| 奄美群島の復帰に伴う国税関係法令の適用の暫定措置等に関する政令 | 60 | 63 | 3 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:range<br>増加signature:unit:ParagraphSentence |
| 平成二十二年四月以降において発生が確認された口蹄疫に起因して生じた事態に対処するための手当金等についての児童福祉法施行令等の臨時特例に関する政令 | 12 | 15 | 3 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence<br>増加signature:令宛先 |
| 戦傷病者戦没者遺族等援護法 | 6 | 9 | 3 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:旧法<br>増加signature:unit:ParagraphSentence |
| 所得税法等の一部を改正する法律附則第百十九条の二の規定による経過措置を定める政令 | 25 | 28 | 3 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence<br>増加signature:table-role:読替対象 |
| 東日本大震災に対処するための特別の財政援助及び助成に関する法律 | 30 | 33 | 3 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:附則<br>増加signature:unit:Item |
| 沖縄の復帰に伴う厚生省関係法令の適用の特別措置等に関する政令 | 85 | 88 | 3 | ordered range/枝番展開で外部参照が可視化された増加<br>内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:Column<br>増加signature:附則 |
| 沖縄の復帰に伴う文部省関係法令の適用の特別措置等に関する政令 | 57 | 60 | 3 | ordered range/枝番展開で外部参照が可視化された増加<br>内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:ParagraphSentence<br>増加signature:range |
| 沖縄の復帰に伴う特別措置に関する法律 | 47 | 50 | 3 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence |
| 沖縄の復帰に伴う郵政省関係法令の適用の特別措置等に関する省令 | 13 | 16 | 3 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:ParagraphSentence<br>増加signature:unit:Column |
| 無線局（基幹放送局を除く。）の開設の根本的基準 | 25 | 28 | 3 | 相対dangling増加(要audit)<br>増加signature:unit:Item |
| 特許協力条約に基づく国際出願等に関する法律施行規則 | 0 | 3 | 3 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:ParagraphSentence<br>増加signature:unit:Item |
| 貿易関係貿易外取引等に関する省令 | 0 | 3 | 3 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:Item<br>増加signature:unit:ParagraphSentence |
| 金融機関再建整備法施行令 | 55 | 58 | 3 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:ParagraphSentence<br>増加signature:unit:Item |
| 厚生労働省関係東日本大震災復興特別区域法施行規則 | 4 | 8 | 4 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence |
| 四半期財務諸表等の用語、様式及び作成方法に関する規則 | 2 | 6 | 4 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:孫枝番<br>増加signature:unit:Column |
| 地方公務員等共済組合法等の一部を改正する法律の施行に伴う経過措置に関する政令 | 735 | 739 | 4 | ordered range/枝番展開で外部参照が可視化された増加<br>内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:ParagraphSentence<br>増加signature:unit:Column |
| 平成二十二年度等における子ども手当の支給に関する法律 | 4 | 8 | 4 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence<br>増加signature:range |
| 平成十二年度、平成十四年度及び平成十五年度の国民年金制度及び厚生年金保険制度の改正に伴う経過措置に関する政令 | 125 | 129 | 4 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:table-role:読替対象<br>増加signature:table-path |
| 恩給法 | 4 | 8 | 4 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:ParagraphSentence |
| 指定介護予防サービス等の事業の人員、設備及び運営並びに指定介護予防サービス等に係る介護予防のための効果的な支援の方法に関する基準 | 39 | 43 | 4 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>相対dangling増加(要audit)<br>増加signature:unit:ParagraphSentence<br>増加signature:附則 |
| 沖縄の復帰に伴う建設省関係法令の適用の特別措置等に関する政令 | 70 | 74 | 4 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence<br>増加signature:range |
| 沖縄の復帰に伴う農林水産省令の適用の特別措置等に関する省令 | 36 | 40 | 4 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:ParagraphSentence |
| 障がい者制度改革推進本部等における検討を踏まえて障害保健福祉施策を見直すまでの間において障害者等の地域生活を支援するための関係法律の整備に関する法律の施行に伴う関係政令の整備等及び経過措置に関する政令 | 21 | 25 | 4 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence<br>増加signature:孫枝番 |
| 四半期連結財務諸表の用語、様式及び作成方法に関する規則 | 2 | 7 | 5 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:孫枝番<br>増加signature:unit:Column |
| 森林法施行法 | 28 | 33 | 5 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence<br>増加signature:旧法 |
| 沖縄の復帰に伴う地方税法等の適用の特別措置等に関する省令 | 66 | 71 | 5 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence<br>増加signature:令宛先 |
| 沖縄の復帰に伴う通商産業省関係法令の適用の特別措置等に関する政令 | 90 | 95 | 5 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence<br>増加signature:unit:Item |
| 物品管理法施行令 | 2 | 7 | 5 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence |
| 連合国財産である株式の回復に関する政令 | 28 | 33 | 5 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:ParagraphSentence |
| 阪神・淡路大震災の被災者等に係る国税関係法律の臨時特例に関する法律 | 161 | 166 | 5 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:range<br>増加signature:unit:ParagraphSentence |
| 陸上交通事業調整法施行規則 | 20 | 25 | 5 | ordered range/枝番展開で外部参照が可視化された増加<br>内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:ParagraphSentence<br>増加signature:unit:Item |
| 刑法等の一部を改正する法律の施行に伴う関係法律の整理等に関する法律 | 158 | 164 | 6 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence<br>増加signature:unit:TableColumn |
| 商法施行法 | 59 | 65 | 6 | ordered range/枝番展開で外部参照が可視化された増加<br>内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:ParagraphSentence |
| 沖縄の復帰に伴う国税関係以外の大蔵省関係法令の適用の特別措置等に関する政令 | 26 | 32 | 6 | ordered range/枝番展開で外部参照が可視化された増加<br>内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:ParagraphSentence<br>増加signature:令宛先 |
| 平成二十三年度における子ども手当の支給等に関する特別措置法 | 18 | 25 | 7 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence<br>増加signature:range |
| 普通交付税に関する省令 | 143 | 150 | 7 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:table-path<br>増加signature:unit:TableColumn |
| 沖縄の復帰に伴う労働省令等の適用の特別措置等に関する省令 | 95 | 102 | 7 | ordered range/枝番展開で外部参照が可視化された増加<br>内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:table-role:読替対象<br>増加signature:table-path |
| 阪神・淡路大震災の被災者等に係る国税関係法律の臨時特例に関する法律施行令 | 183 | 190 | 7 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:range<br>増加signature:孫枝番 |
| 平成十六年度、平成十七年度、平成十九年度及び平成二十年度の国民年金制度及び厚生年金保険制度並びに国家公務員共済組合制度の改正に伴う厚生労働省関係法令に関する経過措置に関する政令 | 484 | 492 | 8 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:令宛先<br>増加signature:孫枝番 |
| 被用者年金制度の一元化等を図るための厚生年金保険法等の一部を改正する法律及び地方公務員等共済組合法及び被用者年金制度の一元化等を図るための厚生年金保険法等の一部を改正する法律の一部を改正する法律の施行に伴う地方公務員等共済組合法による長期給付等に関する経過措置に関する政令 | 1648 | 1656 | 8 | ordered range/枝番展開で外部参照が可視化された増加<br>相対dangling増加(要audit)<br>増加signature:range<br>増加signature:旧法 |
| 沖縄の復帰に伴う労働省関係法令の適用の特別措置等に関する政令 | 106 | 115 | 9 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence<br>増加signature:unit:Item |
| 職業安定法施行規則 | 329 | 338 | 9 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:ParagraphSentence<br>増加signature:unit:Column |
| 出入国管理及び難民認定法及び日本国との平和条約に基づき日本の国籍を離脱した者等の出入国管理に関する特例法の一部を改正する等の法律の施行に伴う法務省関係省令の整備及び経過措置に関する省令 | 93 | 103 | 10 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:附則<br>増加signature:孫枝番 |
| 工業所有権に関する手続等の特例に関する法律施行規則 | 96 | 106 | 10 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:附則<br>増加signature:unit:Item |
| 行政改革を推進するため当面講ずべき措置の一環としての国の補助金等の縮減その他の臨時の特例措置に関する法律 | 28 | 38 | 10 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:附則<br>増加signature:unit:ParagraphSentence |
| 厚生年金保険法等の一部を改正する法律の施行に伴う経過措置に関する政令 | 708 | 719 | 11 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:附則<br>増加signature:unit:ParagraphSentence |
| 船員に関する育児休業、介護休業等育児又は家族介護を行う労働者の福祉に関する法律施行規則 | 413 | 424 | 11 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:table-path<br>増加signature:unit:TableColumn |
| 国民健康保険法施行法 | 26 | 38 | 12 | ordered range/枝番展開で外部参照が可視化された増加<br>増加signature:unit:ParagraphSentence<br>増加signature:旧法 |
| 国家公務員等共済組合法等の一部を改正する法律の施行に伴う経過措置に関する政令 | 238 | 253 | 15 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>相対dangling増加(要audit)<br>増加signature:附則<br>増加signature:unit:ParagraphSentence |
| 温室効果ガス算定排出量等の集計の方法等を定める省令 | 38 | 54 | 16 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:ParagraphSentence |
| 金融機能の強化のための特別措置に関する法律施行令 | 210 | 230 | 20 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:TableColumn<br>増加signature:table-path |
| 沖縄の復帰に伴う国税関係法令の適用の特別措置等に関する政令 | 126 | 157 | 31 | ordered range/枝番展開で外部参照が可視化された増加<br>内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:unit:ParagraphSentence<br>増加signature:range |
| 厚生年金保険制度及び農林漁業団体職員共済組合制度の統合を図るための農林漁業団体職員共済組合法等を廃止する等の法律の施行に伴う移行農林共済年金等に関する経過措置に関する政令 | 945 | 985 | 40 | ordered range/枝番展開で外部参照が可視化された増加<br>内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>相対dangling増加(要audit)<br>増加signature:附則<br>増加signature:table-path |
| 国民年金法施行規則 | 161 | 209 | 48 | 内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>相対dangling増加(要audit)<br>増加signature:附則<br>増加signature:unit:ParagraphSentence |
| 国民年金法等の一部を改正する法律の施行に伴う経過措置に関する政令 | 1592 | 1699 | 107 | ordered range/枝番展開で外部参照が可視化された増加<br>内部dangling増加(range端点・枝番可視化の可能性,要audit)<br>増加signature:table-path<br>増加signature:unit:TableColumn |
