# Phase 2 corpus diff

faults: 110627 -> 102683 (-7944); changed laws 585 (reduced 390, increased 195)

## kind totals

| kind | before | after | delta |
|---|---:|---:|---:|
| internal-dangling | 74326 | 67539 | -6787 |
| relative-dangling | 12974 | 13004 | +30 |
| external-bad | 23327 | 22140 | -1187 |

## reference totals

| kind | before | after | delta |
|---|---:|---:|---:|
| internal_refs | 399219 | 392880 | -6339 |
| relative_refs | 248429 | 248493 | +64 |
| external_refs | 590043 | 596289 | +6246 |

## top reductions

| law | before | after | delta | before by kind | after by kind |
|---|---:|---:|---:|---|---|
| 投資信託及び投資法人に関する法律施行令 | 755 | 59 | -696 | `{'internal-dangling': 708, 'relative-dangling': 32, 'external-bad': 15}` | `{'internal-dangling': 13, 'relative-dangling': 31, 'external-bad': 15}` |
| 地方自治法施行令 | 1850 | 1273 | -577 | `{'internal-dangling': 1510, 'relative-dangling': 96, 'external-bad': 244}` | `{'internal-dangling': 966, 'relative-dangling': 95, 'external-bad': 212}` |
| 資産の流動化に関する法律施行令 | 556 | 127 | -429 | `{'internal-dangling': 497, 'relative-dangling': 41, 'external-bad': 18}` | `{'internal-dangling': 78, 'relative-dangling': 40, 'external-bad': 9}` |
| 医療法施行令 | 466 | 69 | -397 | `{'internal-dangling': 402, 'relative-dangling': 35, 'external-bad': 29}` | `{'internal-dangling': 25, 'relative-dangling': 30, 'external-bad': 14}` |
| 金融商品取引法施行令 | 881 | 518 | -363 | `{'internal-dangling': 724, 'relative-dangling': 59, 'external-bad': 98}` | `{'internal-dangling': 369, 'relative-dangling': 54, 'external-bad': 95}` |
| 保険業法施行令 | 494 | 134 | -360 | `{'internal-dangling': 407, 'relative-dangling': 42, 'external-bad': 45}` | `{'internal-dangling': 61, 'relative-dangling': 42, 'external-bad': 31}` |
| 貸金業法施行令 | 492 | 169 | -323 | `{'internal-dangling': 450, 'relative-dangling': 42, 'external-bad': 0}` | `{'internal-dangling': 127, 'relative-dangling': 42, 'external-bad': 0}` |
| 市町村の合併の特例に関する法律施行令 | 474 | 249 | -225 | `{'internal-dangling': 434, 'relative-dangling': 21, 'external-bad': 19}` | `{'internal-dangling': 208, 'relative-dangling': 20, 'external-bad': 21}` |
| 技術研究組合法施行令 | 224 | 33 | -191 | `{'internal-dangling': 147, 'relative-dangling': 22, 'external-bad': 55}` | `{'internal-dangling': 7, 'relative-dangling': 24, 'external-bad': 2}` |
| 国民健康保険法施行令 | 1313 | 1128 | -185 | `{'internal-dangling': 777, 'relative-dangling': 237, 'external-bad': 299}` | `{'internal-dangling': 583, 'relative-dangling': 231, 'external-bad': 314}` |
| 中小企業等協同組合法施行令 | 234 | 53 | -181 | `{'internal-dangling': 165, 'relative-dangling': 15, 'external-bad': 54}` | `{'internal-dangling': 19, 'relative-dangling': 15, 'external-bad': 19}` |
| 高齢者の医療の確保に関する法律施行令 | 1033 | 853 | -180 | `{'internal-dangling': 793, 'relative-dangling': 230, 'external-bad': 10}` | `{'internal-dangling': 618, 'relative-dangling': 227, 'external-bad': 8}` |
| 長期信用銀行法施行令 | 357 | 190 | -167 | `{'internal-dangling': 237, 'relative-dangling': 13, 'external-bad': 107}` | `{'internal-dangling': 49, 'relative-dangling': 13, 'external-bad': 128}` |
| 刑事収容施設及び被収容者等の処遇に関する法律施行令 | 263 | 99 | -164 | `{'internal-dangling': 243, 'relative-dangling': 20, 'external-bad': 0}` | `{'internal-dangling': 79, 'relative-dangling': 20, 'external-bad': 0}` |
| 大都市地域における特別区の設置に関する法律施行令 | 396 | 257 | -139 | `{'internal-dangling': 359, 'relative-dangling': 14, 'external-bad': 23}` | `{'internal-dangling': 217, 'relative-dangling': 13, 'external-bad': 27}` |
| 預金保険法施行令 | 274 | 137 | -137 | `{'internal-dangling': 204, 'relative-dangling': 19, 'external-bad': 51}` | `{'internal-dangling': 68, 'relative-dangling': 19, 'external-bad': 50}` |
| 商店街振興組合法施行令 | 157 | 21 | -136 | `{'internal-dangling': 122, 'relative-dangling': 13, 'external-bad': 22}` | `{'internal-dangling': 8, 'relative-dangling': 13, 'external-bad': 0}` |
| 建築基準法施行規則 | 211 | 93 | -118 | `{'internal-dangling': 147, 'relative-dangling': 18, 'external-bad': 46}` | `{'internal-dangling': 53, 'relative-dangling': 18, 'external-bad': 22}` |
| 金融機関の合併及び転換に関する法律施行令 | 185 | 72 | -113 | `{'internal-dangling': 169, 'relative-dangling': 16, 'external-bad': 0}` | `{'internal-dangling': 56, 'relative-dangling': 16, 'external-bad': 0}` |
| 信用金庫法施行令 | 175 | 71 | -104 | `{'internal-dangling': 142, 'relative-dangling': 11, 'external-bad': 22}` | `{'internal-dangling': 42, 'relative-dangling': 11, 'external-bad': 18}` |
| 労働金庫法施行令 | 124 | 30 | -94 | `{'internal-dangling': 106, 'relative-dangling': 3, 'external-bad': 15}` | `{'internal-dangling': 18, 'relative-dangling': 3, 'external-bad': 9}` |
| 企業価値担保登記規則 | 159 | 69 | -90 | `{'internal-dangling': 111, 'relative-dangling': 1, 'external-bad': 47}` | `{'internal-dangling': 67, 'relative-dangling': 2, 'external-bad': 0}` |
| 中小事業主が行う事業に従事する者等の労働災害等に係る共済事業に関する法律 | 114 | 25 | -89 | `{'internal-dangling': 93, 'relative-dangling': 6, 'external-bad': 15}` | `{'internal-dangling': 13, 'relative-dangling': 6, 'external-bad': 6}` |
| 特定複合観光施設区域整備法施行令 | 225 | 138 | -87 | `{'internal-dangling': 196, 'relative-dangling': 27, 'external-bad': 2}` | `{'internal-dangling': 109, 'relative-dangling': 27, 'external-bad': 2}` |
| 事業性融資の推進等に関する法律施行令 | 181 | 98 | -83 | `{'internal-dangling': 168, 'relative-dangling': 2, 'external-bad': 11}` | `{'internal-dangling': 89, 'relative-dangling': 2, 'external-bad': 7}` |

## top increases

| law | before | after | delta | before by kind | after by kind |
|---|---:|---:|---:|---|---|
| 公的年金制度の健全性及び信頼性の確保のための厚生年金保険法等の一部を改正する法律の施行に伴う経過措置に関する政令 | 1709 | 1805 | +96 | `{'internal-dangling': 740, 'relative-dangling': 81, 'external-bad': 888}` | `{'internal-dangling': 824, 'relative-dangling': 88, 'external-bad': 893}` |
| 電波法施行規則 | 596 | 685 | +89 | `{'internal-dangling': 558, 'relative-dangling': 38, 'external-bad': 0}` | `{'internal-dangling': 640, 'relative-dangling': 45, 'external-bad': 0}` |
| 公共用地の取得に関する特別措置法施行令 | 116 | 200 | +84 | `{'internal-dangling': 100, 'relative-dangling': 0, 'external-bad': 16}` | `{'internal-dangling': 194, 'relative-dangling': 0, 'external-bad': 6}` |
| 被用者年金制度の一元化等を図るための厚生年金保険法等の一部を改正する法律の施行及び国家公務員の退職給付の給付水準の見直し等のための国家公務員退職手当法等の一部を改正する法律の一部の施行に伴う国家公務員共済組合法による長期給付等に関する経過措置に関する省令 | 699 | 766 | +67 | `{'internal-dangling': 633, 'relative-dangling': 41, 'external-bad': 25}` | `{'internal-dangling': 712, 'relative-dangling': 41, 'external-bad': 13}` |
| 保険医療機関及び保険医療養担当規則 | 29 | 71 | +42 | `{'internal-dangling': 24, 'relative-dangling': 3, 'external-bad': 2}` | `{'internal-dangling': 58, 'relative-dangling': 4, 'external-bad': 9}` |
| 被用者年金制度の一元化等を図るための厚生年金保険法等の一部を改正する法律の施行及び国家公務員の退職給付の給付水準の見直し等のための国家公務員退職手当法等の一部を改正する法律の一部の施行に伴う国家公務員共済組合法による長期給付等に関する経過措置に関する政令 | 1379 | 1419 | +40 | `{'internal-dangling': 1024, 'relative-dangling': 141, 'external-bad': 214}` | `{'internal-dangling': 1026, 'relative-dangling': 140, 'external-bad': 253}` |
| 国民年金法等の一部を改正する法律の施行に伴う経過措置に関する政令 | 984 | 1021 | +37 | `{'internal-dangling': 722, 'relative-dangling': 91, 'external-bad': 171}` | `{'internal-dangling': 768, 'relative-dangling': 91, 'external-bad': 162}` |
| 公的年金制度の健全性及び信頼性の確保のための厚生年金保険法等の一部を改正する法律の施行に伴う厚生労働省関係省令の整備等及び経過措置に関する省令 | 1138 | 1170 | +32 | `{'internal-dangling': 844, 'relative-dangling': 38, 'external-bad': 256}` | `{'internal-dangling': 889, 'relative-dangling': 38, 'external-bad': 243}` |
| 新型コロナウイルス感染症を指定感染症として定める等の政令 | 72 | 103 | +31 | `{'internal-dangling': 62, 'relative-dangling': 5, 'external-bad': 5}` | `{'internal-dangling': 94, 'relative-dangling': 5, 'external-bad': 4}` |
| 租税条約等の実施に伴う所得税法、法人税法及び地方税法の特例等に関する法律の施行に関する省令 | 408 | 439 | +31 | `{'internal-dangling': 335, 'relative-dangling': 54, 'external-bad': 19}` | `{'internal-dangling': 358, 'relative-dangling': 62, 'external-bad': 19}` |
| 職業安定法施行規則 | 298 | 329 | +31 | `{'internal-dangling': 278, 'relative-dangling': 18, 'external-bad': 2}` | `{'internal-dangling': 302, 'relative-dangling': 25, 'external-bad': 2}` |
| 東日本大震災からの復興のための施策を実施するために必要な財源の確保に関する特別措置法 | 290 | 316 | +26 | `{'internal-dangling': 186, 'relative-dangling': 14, 'external-bad': 90}` | `{'internal-dangling': 223, 'relative-dangling': 14, 'external-bad': 79}` |
| 厚生年金保険法等の一部を改正する法律の施行に伴う経過措置に関する政令 | 684 | 708 | +24 | `{'internal-dangling': 562, 'relative-dangling': 35, 'external-bad': 87}` | `{'internal-dangling': 555, 'relative-dangling': 34, 'external-bad': 119}` |
| 企業再建整備法施行規則 | 101 | 122 | +21 | `{'internal-dangling': 86, 'relative-dangling': 11, 'external-bad': 4}` | `{'internal-dangling': 104, 'relative-dangling': 14, 'external-bad': 4}` |
| 保険薬局及び保険薬剤師療養担当規則 | 16 | 34 | +18 | `{'internal-dangling': 13, 'relative-dangling': 3, 'external-bad': 0}` | `{'internal-dangling': 22, 'relative-dangling': 4, 'external-bad': 8}` |
| たばこ耕作組合法施行規則 | 25 | 41 | +16 | `{'internal-dangling': 25, 'relative-dangling': 0, 'external-bad': 0}` | `{'internal-dangling': 41, 'relative-dangling': 0, 'external-bad': 0}` |
| 金融機関再建整備法施行規則 | 62 | 78 | +16 | `{'internal-dangling': 57, 'relative-dangling': 5, 'external-bad': 0}` | `{'internal-dangling': 70, 'relative-dangling': 8, 'external-bad': 0}` |
| 東日本大震災の被災者に対する援助のための日本司法支援センターの業務の特例に関する法律 | 48 | 63 | +15 | `{'internal-dangling': 40, 'relative-dangling': 8, 'external-bad': 0}` | `{'internal-dangling': 54, 'relative-dangling': 9, 'external-bad': 0}` |
| 輸出差止申立て等又は輸入差止申立て等に係る損害賠償供託金に関する規則 | 95 | 109 | +14 | `{'internal-dangling': 54, 'relative-dangling': 25, 'external-bad': 16}` | `{'internal-dangling': 84, 'relative-dangling': 25, 'external-bad': 0}` |
| 外国居住者等の所得に対する相互主義による所得税等の非課税等に関する法律施行規則 | 318 | 331 | +13 | `{'internal-dangling': 152, 'relative-dangling': 54, 'external-bad': 112}` | `{'internal-dangling': 175, 'relative-dangling': 50, 'external-bad': 106}` |
| 建設労働者の雇用の改善等に関する法律 | 50 | 63 | +13 | `{'internal-dangling': 46, 'relative-dangling': 4, 'external-bad': 0}` | `{'internal-dangling': 57, 'relative-dangling': 6, 'external-bad': 0}` |
| 湾岸地域における平和回復活動を支援するため平成二年度において緊急に講ずべき財政上の措置に必要な財源の確保に係る臨時措置に関する法律 | 34 | 47 | +13 | `{'internal-dangling': 26, 'relative-dangling': 2, 'external-bad': 6}` | `{'internal-dangling': 39, 'relative-dangling': 2, 'external-bad': 6}` |
| たばこ特別税に関する政令 | 7 | 19 | +12 | `{'internal-dangling': 7, 'relative-dangling': 0, 'external-bad': 0}` | `{'internal-dangling': 19, 'relative-dangling': 0, 'external-bad': 0}` |
| 刑法等の一部を改正する法律及び刑法等の一部を改正する法律の施行に伴う関係法律の整理等に関する法律の施行に伴う関係政令の整理等及び経過措置に関する政令 | 79 | 91 | +12 | `{'internal-dangling': 62, 'relative-dangling': 5, 'external-bad': 12}` | `{'internal-dangling': 81, 'relative-dangling': 5, 'external-bad': 5}` |
| 地方公務員等共済組合法等の一部を改正する法律の施行に伴う経過措置に関する政令 | 723 | 735 | +12 | `{'internal-dangling': 443, 'relative-dangling': 85, 'external-bad': 195}` | `{'internal-dangling': 438, 'relative-dangling': 85, 'external-bad': 212}` |
