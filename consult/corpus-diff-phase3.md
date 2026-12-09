# Phase 3 corpus diff

faults: 102683 -> 88637 (-14046); changed laws 966 (reduced 749, increased 217)

## kind totals

| kind | before | after | delta |
|---|---:|---:|---:|
| internal-dangling | 67539 | 64128 | -3411 |
| relative-dangling | 13004 | 8938 | -4066 |
| external-bad | 22140 | 15571 | -6569 |

## reference totals

| kind | before | after | delta |
|---|---:|---:|---:|
| internal_refs | 392880 | 399573 | +6693 |
| relative_refs | 248493 | 246706 | -1787 |
| external_refs | 596289 | 604684 | +8395 |

## top reductions

| law | before | after | delta | before by kind | after by kind |
|---|---:|---:|---:|---|---|
| 租税特別措置法施行令 | 3465 | 1554 | -1911 | `{'internal-dangling': 1227, 'relative-dangling': 755, 'external-bad': 1483}` | `{'internal-dangling': 1028, 'relative-dangling': 204, 'external-bad': 322}` |
| 租税特別措置法施行規則 | 2619 | 824 | -1795 | `{'internal-dangling': 518, 'relative-dangling': 476, 'external-bad': 1625}` | `{'internal-dangling': 481, 'relative-dangling': 139, 'external-bad': 204}` |
| 租税特別措置法 | 968 | 466 | -502 | `{'internal-dangling': 268, 'relative-dangling': 534, 'external-bad': 166}` | `{'internal-dangling': 219, 'relative-dangling': 53, 'external-bad': 194}` |
| 地方税法施行令 | 830 | 378 | -452 | `{'internal-dangling': 306, 'relative-dangling': 200, 'external-bad': 324}` | `{'internal-dangling': 301, 'relative-dangling': 26, 'external-bad': 51}` |
| 金融商品取引業等に関する内閣府令 | 437 | 87 | -350 | `{'internal-dangling': 71, 'relative-dangling': 5, 'external-bad': 361}` | `{'internal-dangling': 69, 'relative-dangling': 4, 'external-bad': 14}` |
| 地方税法施行規則 | 418 | 92 | -326 | `{'internal-dangling': 127, 'relative-dangling': 74, 'external-bad': 217}` | `{'internal-dangling': 62, 'relative-dangling': 15, 'external-bad': 15}` |
| 地方税法 | 264 | 47 | -217 | `{'internal-dangling': 121, 'relative-dangling': 117, 'external-bad': 26}` | `{'internal-dangling': 14, 'relative-dangling': 19, 'external-bad': 14}` |
| 租税条約等の実施に伴う所得税法、法人税法及び地方税法の特例等に関する法律施行令 | 616 | 411 | -205 | `{'internal-dangling': 432, 'relative-dangling': 13, 'external-bad': 171}` | `{'internal-dangling': 359, 'relative-dangling': 12, 'external-bad': 40}` |
| 医薬品、医療機器等の品質、有効性及び安全性の確保等に関する法律施行規則 | 357 | 198 | -159 | `{'internal-dangling': 172, 'relative-dangling': 62, 'external-bad': 123}` | `{'internal-dangling': 150, 'relative-dangling': 40, 'external-bad': 8}` |
| 動物用医薬品等取締規則 | 214 | 56 | -158 | `{'internal-dangling': 69, 'relative-dangling': 11, 'external-bad': 134}` | `{'internal-dangling': 36, 'relative-dangling': 10, 'external-bad': 10}` |
| 法人税法施行規則 | 530 | 377 | -153 | `{'internal-dangling': 305, 'relative-dangling': 70, 'external-bad': 155}` | `{'internal-dangling': 300, 'relative-dangling': 37, 'external-bad': 40}` |
| 銀行法施行規則 | 199 | 52 | -147 | `{'internal-dangling': 44, 'relative-dangling': 86, 'external-bad': 69}` | `{'internal-dangling': 22, 'relative-dangling': 1, 'external-bad': 29}` |
| 廃棄物の処理及び清掃に関する法律施行規則 | 191 | 50 | -141 | `{'internal-dangling': 46, 'relative-dangling': 109, 'external-bad': 36}` | `{'internal-dangling': 24, 'relative-dangling': 26, 'external-bad': 0}` |
| 租税条約等の実施に伴う所得税法、法人税法及び地方税法の特例等に関する法律の施行に関する省令 | 439 | 298 | -141 | `{'internal-dangling': 358, 'relative-dangling': 62, 'external-bad': 19}` | `{'internal-dangling': 223, 'relative-dangling': 68, 'external-bad': 7}` |
| 法人税法施行令 | 545 | 408 | -137 | `{'internal-dangling': 289, 'relative-dangling': 94, 'external-bad': 162}` | `{'internal-dangling': 259, 'relative-dangling': 56, 'external-bad': 93}` |
| 外国居住者等の所得に対する相互主義による所得税等の非課税等に関する法律 | 315 | 186 | -129 | `{'internal-dangling': 234, 'relative-dangling': 52, 'external-bad': 29}` | `{'internal-dangling': 128, 'relative-dangling': 51, 'external-bad': 7}` |
| 東日本大震災の被災者等に係る国税関係法律の臨時特例に関する法律施行規則 | 200 | 71 | -129 | `{'internal-dangling': 8, 'relative-dangling': 21, 'external-bad': 171}` | `{'internal-dangling': 8, 'relative-dangling': 18, 'external-bad': 45}` |
| 地方公務員等共済組合法施行令 | 257 | 130 | -127 | `{'internal-dangling': 121, 'relative-dangling': 126, 'external-bad': 10}` | `{'internal-dangling': 107, 'relative-dangling': 15, 'external-bad': 8}` |
| 金融商品取引法施行令 | 518 | 395 | -123 | `{'internal-dangling': 369, 'relative-dangling': 54, 'external-bad': 95}` | `{'internal-dangling': 307, 'relative-dangling': 39, 'external-bad': 49}` |
| 保険業法施行規則 | 181 | 60 | -121 | `{'internal-dangling': 37, 'relative-dangling': 45, 'external-bad': 99}` | `{'internal-dangling': 21, 'relative-dangling': 4, 'external-bad': 35}` |
| 金融商品取引法 | 194 | 75 | -119 | `{'internal-dangling': 123, 'relative-dangling': 67, 'external-bad': 4}` | `{'internal-dangling': 63, 'relative-dangling': 10, 'external-bad': 2}` |
| 医薬品、医療機器等の品質、有効性及び安全性の確保等に関する法律 | 144 | 35 | -109 | `{'internal-dangling': 7, 'relative-dangling': 137, 'external-bad': 0}` | `{'internal-dangling': 0, 'relative-dangling': 35, 'external-bad': 0}` |
| 協同組合による金融事業に関する法律施行規則 | 131 | 22 | -109 | `{'internal-dangling': 28, 'relative-dangling': 9, 'external-bad': 94}` | `{'internal-dangling': 17, 'relative-dangling': 0, 'external-bad': 5}` |
| 信用金庫法施行規則 | 141 | 33 | -108 | `{'internal-dangling': 27, 'relative-dangling': 14, 'external-bad': 100}` | `{'internal-dangling': 18, 'relative-dangling': 2, 'external-bad': 13}` |
| 租税条約等の実施に伴う所得税法、法人税法及び地方税法の特例等に関する法律 | 326 | 221 | -105 | `{'internal-dangling': 273, 'relative-dangling': 34, 'external-bad': 19}` | `{'internal-dangling': 172, 'relative-dangling': 30, 'external-bad': 19}` |

## top increases

| law | before | after | delta | before by kind | after by kind |
|---|---:|---:|---:|---|---|
| 国民年金法等の一部を改正する法律の施行に伴う経過措置に関する政令 | 1021 | 1120 | +99 | `{'internal-dangling': 768, 'relative-dangling': 91, 'external-bad': 162}` | `{'internal-dangling': 847, 'relative-dangling': 91, 'external-bad': 182}` |
| 国民年金法施行規則 | 161 | 209 | +48 | `{'internal-dangling': 134, 'relative-dangling': 10, 'external-bad': 17}` | `{'internal-dangling': 175, 'relative-dangling': 17, 'external-bad': 17}` |
| 厚生年金保険制度及び農林漁業団体職員共済組合制度の統合を図るための農林漁業団体職員共済組合法等を廃止する等の法律の施行に伴う移行農林共済年金等に関する経過措置に関する政令 | 945 | 985 | +40 | `{'internal-dangling': 823, 'relative-dangling': 71, 'external-bad': 51}` | `{'internal-dangling': 859, 'relative-dangling': 72, 'external-bad': 54}` |
| 沖縄の復帰に伴う国税関係法令の適用の特別措置等に関する政令 | 126 | 157 | +31 | `{'internal-dangling': 12, 'relative-dangling': 5, 'external-bad': 109}` | `{'internal-dangling': 13, 'relative-dangling': 5, 'external-bad': 139}` |
| 金融機能の強化のための特別措置に関する法律施行令 | 210 | 230 | +20 | `{'internal-dangling': 182, 'relative-dangling': 26, 'external-bad': 2}` | `{'internal-dangling': 204, 'relative-dangling': 24, 'external-bad': 2}` |
| 温室効果ガス算定排出量等の集計の方法等を定める省令 | 38 | 54 | +16 | `{'internal-dangling': 20, 'relative-dangling': 0, 'external-bad': 18}` | `{'internal-dangling': 36, 'relative-dangling': 0, 'external-bad': 18}` |
| 国家公務員等共済組合法等の一部を改正する法律の施行に伴う経過措置に関する政令 | 238 | 253 | +15 | `{'internal-dangling': 196, 'relative-dangling': 36, 'external-bad': 6}` | `{'internal-dangling': 209, 'relative-dangling': 38, 'external-bad': 6}` |
| 国民健康保険法施行法 | 26 | 38 | +12 | `{'internal-dangling': 2, 'relative-dangling': 6, 'external-bad': 18}` | `{'internal-dangling': 2, 'relative-dangling': 6, 'external-bad': 30}` |
| 厚生年金保険法等の一部を改正する法律の施行に伴う経過措置に関する政令 | 708 | 719 | +11 | `{'internal-dangling': 555, 'relative-dangling': 34, 'external-bad': 119}` | `{'internal-dangling': 567, 'relative-dangling': 34, 'external-bad': 118}` |
| 船員に関する育児休業、介護休業等育児又は家族介護を行う労働者の福祉に関する法律施行規則 | 413 | 424 | +11 | `{'internal-dangling': 321, 'relative-dangling': 79, 'external-bad': 13}` | `{'internal-dangling': 332, 'relative-dangling': 79, 'external-bad': 13}` |
| 出入国管理及び難民認定法及び日本国との平和条約に基づき日本の国籍を離脱した者等の出入国管理に関する特例法の一部を改正する等の法律の施行に伴う法務省関係省令の整備及び経過措置に関する省令 | 93 | 103 | +10 | `{'internal-dangling': 78, 'relative-dangling': 14, 'external-bad': 1}` | `{'internal-dangling': 78, 'relative-dangling': 14, 'external-bad': 11}` |
| 工業所有権に関する手続等の特例に関する法律施行規則 | 96 | 106 | +10 | `{'internal-dangling': 79, 'relative-dangling': 4, 'external-bad': 13}` | `{'internal-dangling': 91, 'relative-dangling': 4, 'external-bad': 11}` |
| 行政改革を推進するため当面講ずべき措置の一環としての国の補助金等の縮減その他の臨時の特例措置に関する法律 | 28 | 38 | +10 | `{'internal-dangling': 15, 'relative-dangling': 0, 'external-bad': 13}` | `{'internal-dangling': 25, 'relative-dangling': 0, 'external-bad': 13}` |
| 沖縄の復帰に伴う労働省関係法令の適用の特別措置等に関する政令 | 106 | 115 | +9 | `{'internal-dangling': 21, 'relative-dangling': 3, 'external-bad': 82}` | `{'internal-dangling': 20, 'relative-dangling': 2, 'external-bad': 93}` |
| 職業安定法施行規則 | 329 | 338 | +9 | `{'internal-dangling': 302, 'relative-dangling': 25, 'external-bad': 2}` | `{'internal-dangling': 311, 'relative-dangling': 25, 'external-bad': 2}` |
| 国民年金法等の一部を改正する法律の施行に伴う経過措置に関する政令 | 527 | 535 | +8 | `{'internal-dangling': 435, 'relative-dangling': 85, 'external-bad': 7}` | `{'internal-dangling': 435, 'relative-dangling': 85, 'external-bad': 15}` |
| 平成十六年度、平成十七年度、平成十九年度及び平成二十年度の国民年金制度及び厚生年金保険制度並びに国家公務員共済組合制度の改正に伴う厚生労働省関係法令に関する経過措置に関する政令 | 484 | 492 | +8 | `{'internal-dangling': 390, 'relative-dangling': 61, 'external-bad': 33}` | `{'internal-dangling': 390, 'relative-dangling': 61, 'external-bad': 41}` |
| 被用者年金制度の一元化等を図るための厚生年金保険法等の一部を改正する法律及び地方公務員等共済組合法及び被用者年金制度の一元化等を図るための厚生年金保険法等の一部を改正する法律の一部を改正する法律の施行に伴う地方公務員等共済組合法による長期給付等に関する経過措置に関する政令 | 1648 | 1656 | +8 | `{'internal-dangling': 1229, 'relative-dangling': 145, 'external-bad': 274}` | `{'internal-dangling': 1229, 'relative-dangling': 148, 'external-bad': 279}` |
| 平成二十三年度における子ども手当の支給等に関する特別措置法 | 18 | 25 | +7 | `{'internal-dangling': 14, 'relative-dangling': 0, 'external-bad': 4}` | `{'internal-dangling': 14, 'relative-dangling': 0, 'external-bad': 11}` |
| 普通交付税に関する省令 | 143 | 150 | +7 | `{'internal-dangling': 115, 'relative-dangling': 10, 'external-bad': 18}` | `{'internal-dangling': 115, 'relative-dangling': 10, 'external-bad': 25}` |
| 沖縄の復帰に伴う労働省令等の適用の特別措置等に関する省令 | 95 | 102 | +7 | `{'internal-dangling': 60, 'relative-dangling': 11, 'external-bad': 24}` | `{'internal-dangling': 65, 'relative-dangling': 11, 'external-bad': 26}` |
| 阪神・淡路大震災の被災者等に係る国税関係法律の臨時特例に関する法律施行令 | 183 | 190 | +7 | `{'internal-dangling': 70, 'relative-dangling': 3, 'external-bad': 110}` | `{'internal-dangling': 68, 'relative-dangling': 2, 'external-bad': 120}` |
| 刑法等の一部を改正する法律の施行に伴う関係法律の整理等に関する法律 | 158 | 164 | +6 | `{'internal-dangling': 133, 'relative-dangling': 5, 'external-bad': 20}` | `{'internal-dangling': 133, 'relative-dangling': 5, 'external-bad': 26}` |
| 商法施行法 | 59 | 65 | +6 | `{'internal-dangling': 7, 'relative-dangling': 0, 'external-bad': 52}` | `{'internal-dangling': 11, 'relative-dangling': 0, 'external-bad': 54}` |
| 沖縄の復帰に伴う国税関係以外の大蔵省関係法令の適用の特別措置等に関する政令 | 26 | 32 | +6 | `{'internal-dangling': 12, 'relative-dangling': 4, 'external-bad': 10}` | `{'internal-dangling': 16, 'relative-dangling': 4, 'external-bad': 12}` |
