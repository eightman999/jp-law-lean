set_option maxRecDepth 10000
-- 民事訴訟法 本則の参照構造 - 自動生成
-- law_id: 408AC0000000109
-- revision: 408AC0000000109_20260624_508AC0000000046
-- 相対参照・附則・準用の意味論は証明対象外

structure ArticleId where
  path : List Nat  -- [条, 枝番, 孫枝番, ...]
  deriving Repr, DecidableEq

structure ParaCount where
  article : ArticleId
  count : Nat
  deriving Repr, DecidableEq

structure ItemCount where
  article : ArticleId
  para : Nat
  count : Nat
  deriving Repr, DecidableEq

structure Ref where
  src : ArticleId
  srcPara : Nat
  dst : ArticleId
  dstPara : Nat  -- 0 = 項の指定なし
  dstItem : Nat  -- 0 = 号の指定なし
  deriving Repr, DecidableEq

def aid (path : List Nat) : ArticleId :=
  { path := path }

def pc (path : List Nat) (count : Nat) : ParaCount :=
  { article := aid path, count := count }

def ic (path : List Nat) (para count : Nat) : ItemCount :=
  { article := aid path, para := para, count := count }

def mkRef (srcPath : List Nat) (srcPara : Nat) (dstPath : List Nat) (dstPara dstItem : Nat) : Ref :=
  { src := aid srcPath,
    srcPara := srcPara,
    dst := aid dstPath,
    dstPara := dstPara,
    dstItem := dstItem }

def sameArticle (a b : ArticleId) : Bool :=
  a.path == b.path

def hasArticle (arts : List ArticleId) (article : ArticleId) : Bool :=
  arts.any (fun entry => sameArticle entry article)

def lookupParaCount (counts : List ParaCount) (article : ArticleId) : Option Nat :=
  match counts.find? (fun entry => sameArticle entry.article article) with
  | some entry => some entry.count
  | none => none

def paraExists (counts : List ParaCount) (article : ArticleId) (para : Nat) : Bool :=
  (para == 0) ||
    (match lookupParaCount counts article with
      | some count => Nat.ble para count
      | none => false)

def itemExists (counts : List ItemCount) (article : ArticleId) (para item : Nat) : Bool :=
  (item == 0) ||
    counts.any (fun entry =>
      sameArticle entry.article article &&
      ((para == 0) || (entry.para == para)) &&
      Nat.ble item entry.count)

def refOkIn (arts : List ArticleId) (paras : List ParaCount) (items : List ItemCount) (r : Ref) : Bool :=
  hasArticle arts r.dst &&
  paraExists paras r.dst r.dstPara &&
  itemExists items r.dst r.dstPara r.dstItem

def articles : List ArticleId := [aid [1], aid [2], aid [3], aid [3, 2], aid [3, 3], aid [3, 4], aid [3, 5], aid [3, 6], aid [3, 7], aid [3, 8], aid [3, 9], aid [3, 10], aid [3, 11], aid [3, 12], aid [4], aid [5], aid [6], aid [6, 2], aid [7], aid [8], aid [9], aid [10], aid [10, 2], aid [11], aid [12], aid [13], aid [14], aid [15], aid [16], aid [17], aid [18], aid [19], aid [20], aid [20, 2], aid [21], aid [22], aid [23], aid [24], aid [25], aid [26], aid [27], aid [28], aid [29], aid [30], aid [31], aid [32], aid [33], aid [34], aid [35], aid [36], aid [37], aid [38], aid [39], aid [40], aid [41], aid [42], aid [43], aid [44], aid [45], aid [46], aid [47], aid [48], aid [49], aid [50], aid [51], aid [52], aid [53], aid [54], aid [55], aid [56], aid [57], aid [58], aid [59], aid [60], aid [61], aid [62], aid [63], aid [64], aid [65], aid [66], aid [67], aid [68], aid [69], aid [70], aid [71], aid [72], aid [73], aid [74], aid [75], aid [76], aid [77], aid [78], aid [79], aid [80], aid [81], aid [82], aid [83], aid [84], aid [85], aid [86], aid [87], aid [87, 2], aid [88], aid [89], aid [90], aid [91], aid [91, 2], aid [91, 3], aid [92], aid [92, 2], aid [92, 3], aid [92, 4], aid [92, 5], aid [92, 6], aid [92, 7], aid [92, 8], aid [92, 9], aid [93], aid [94], aid [95], aid [96], aid [97], aid [98], aid [99], aid [100], aid [101], aid [102], aid [102, 2], aid [103], aid [104], aid [105], aid [106], aid [107], aid [108], aid [109], aid [109, 2], aid [109, 3], aid [109, 4], aid [110], aid [111], aid [112], aid [113], aid [114], aid [115], aid [116], aid [117], aid [118], aid [119], aid [120], aid [121], aid [122], aid [123], aid [124], aid [125], aid [126], aid [127], aid [128], aid [129], aid [130], aid [131], aid [132], aid [132, 2], aid [132, 3], aid [132, 4], aid [132, 5], aid [132, 6], aid [132, 7], aid [132, 8], aid [132, 9], aid [132, 10], aid [132, 11], aid [132, 12], aid [132, 13], aid [133], aid [133, 2], aid [133, 3], aid [133, 4], aid [134], aid [134, 2], aid [135], aid [136], aid [137], aid [137, 2], aid [138], aid [139], aid [140], aid [141], aid [142], aid [143], aid [144], aid [145], aid [146], aid [147], aid [147, 2], aid [147, 3], aid [148], aid [149], aid [150], aid [151], aid [152], aid [153], aid [154], aid [155], aid [156], aid [156, 2], aid [157], aid [157, 2], aid [158], aid [159], aid [160], aid [160, 2], aid [161], aid [162], aid [163], aid [164], aid [165], aid [166], aid [167], aid [168], aid [169], aid [170], aid [171], aid [172], aid [173], aid [174], aid [175], aid [176], aid [176, 2], aid [177], aid [178], aid [179], aid [180], aid [181], aid [182], aid [183], aid [184], aid [185], aid [186], aid [187], aid [188], aid [189], aid [190], aid [191], aid [192], aid [193], aid [194], aid [195], aid [196], aid [197], aid [198], aid [199], aid [200], aid [201], aid [202], aid [203], aid [203, 2], aid [203, 3], aid [204], aid [205], aid [206], aid [207], aid [208], aid [209], aid [210], aid [211], aid [212], aid [213], aid [214], aid [215], aid [215, 2], aid [215, 3], aid [215, 4], aid [216], aid [217], aid [218], aid [219], aid [220], aid [221], aid [222], aid [223], aid [224], aid [225], aid [226], aid [227], aid [228], aid [229], aid [230], aid [231], aid [231, 2], aid [231, 3], aid [232], aid [232, 2], aid [233], aid [234], aid [235], aid [236], aid [237], aid [238], aid [239], aid [240], aid [241], aid [242], aid [243], aid [244], aid [245], aid [246], aid [247], aid [248], aid [249], aid [250], aid [251], aid [252], aid [253], aid [254], aid [255], aid [256], aid [257], aid [258], aid [259], aid [260], aid [261], aid [262], aid [263], aid [264], aid [265], aid [266], aid [267], aid [267, 2], aid [268], aid [269], aid [269, 2], aid [270], aid [271], aid [272], aid [273], aid [274], aid [275], aid [275, 2], aid [276], aid [277], aid [277, 2], aid [278], aid [279], aid [280], aid [281], aid [282], aid [283], aid [284], aid [285], aid [286], aid [287], aid [288], aid [289], aid [290], aid [291], aid [292], aid [293], aid [294], aid [295], aid [296], aid [297], aid [298], aid [299], aid [300], aid [301], aid [302], aid [303], aid [304], aid [305], aid [306], aid [307], aid [308], aid [309], aid [310], aid [310, 2], aid [311], aid [312], aid [313], aid [314], aid [315], aid [316], aid [317], aid [318], aid [319], aid [320], aid [321], aid [322], aid [323], aid [324], aid [325], aid [326], aid [327], aid [328], aid [329], aid [330], aid [331], aid [332], aid [333], aid [334], aid [335], aid [336], aid [337], aid [338], aid [339], aid [340], aid [341], aid [342], aid [343], aid [344], aid [345], aid [346], aid [347], aid [348], aid [349], aid [350], aid [351], aid [352], aid [353], aid [354], aid [355], aid [356], aid [357], aid [358], aid [359], aid [360], aid [361], aid [362], aid [363], aid [364], aid [365], aid [366], aid [367], aid [368], aid [369], aid [370], aid [371], aid [372], aid [373], aid [374], aid [375], aid [376], aid [377], aid [378], aid [379], aid [380], aid [381], aid [381, 2], aid [381, 3], aid [381, 4], aid [381, 5], aid [381, 6], aid [381, 7], aid [381, 8], aid [382], aid [383], aid [384], aid [385], aid [386], aid [387], aid [388], aid [389], aid [390], aid [391], aid [392], aid [393], aid [394], aid [395], aid [396], aid [397], aid [398], aid [399], aid [403], aid [404], aid [405]]

def paraCounts : List ParaCount := [pc [1] 1, pc [2] 1, pc [3] 1, pc [3, 2] 3, pc [3, 3] 1, pc [3, 4] 3, pc [3, 5] 3, pc [3, 6] 1, pc [3, 7] 6, pc [3, 8] 1, pc [3, 9] 1, pc [3, 10] 1, pc [3, 11] 1, pc [3, 12] 1, pc [4] 6, pc [5] 1, pc [6] 3, pc [6, 2] 1, pc [7] 1, pc [8] 2, pc [9] 2, pc [10] 3, pc [10, 2] 1, pc [11] 3, pc [12] 1, pc [13] 2, pc [14] 1, pc [15] 1, pc [16] 2, pc [17] 1, pc [18] 1, pc [19] 2, pc [20] 2, pc [20, 2] 2, pc [21] 1, pc [22] 3, pc [23] 2, pc [24] 2, pc [25] 5, pc [26] 1, pc [27] 1, pc [28] 1, pc [29] 1, pc [30] 5, pc [31] 1, pc [32] 2, pc [33] 1, pc [34] 3, pc [35] 3, pc [36] 2, pc [37] 1, pc [38] 1, pc [39] 1, pc [40] 4, pc [41] 3, pc [42] 1, pc [43] 2, pc [44] 3, pc [45] 5, pc [46] 1, pc [47] 4, pc [48] 1, pc [49] 2, pc [50] 3, pc [51] 1, pc [52] 2, pc [53] 4, pc [54] 2, pc [55] 4, pc [56] 2, pc [57] 1, pc [58] 3, pc [59] 1, pc [60] 3, pc [61] 1, pc [62] 1, pc [63] 1, pc [64] 1, pc [65] 2, pc [66] 1, pc [67] 2, pc [68] 1, pc [69] 3, pc [70] 1, pc [71] 8, pc [72] 1, pc [73] 2, pc [74] 3, pc [75] 7, pc [76] 1, pc [77] 1, pc [78] 1, pc [79] 4, pc [80] 1, pc [81] 1, pc [82] 2, pc [83] 3, pc [84] 1, pc [85] 1, pc [86] 1, pc [87] 3, pc [87, 2] 3, pc [88] 1, pc [89] 5, pc [90] 1, pc [91] 5, pc [91, 2] 4, pc [91, 3] 1, pc [92] 10, pc [92, 2] 4, pc [92, 3] 1, pc [92, 4] 1, pc [92, 5] 4, pc [92, 6] 2, pc [92, 7] 1, pc [92, 8] 1, pc [92, 9] 2, pc [93] 4, pc [94] 3, pc [95] 3, pc [96] 2, pc [97] 2, pc [98] 2, pc [99] 3, pc [100] 2, pc [101] 2, pc [102] 1, pc [102, 2] 1, pc [103] 2, pc [104] 3, pc [105] 1, pc [106] 3, pc [107] 3, pc [108] 1, pc [109] 1, pc [109, 2] 3, pc [109, 3] 2, pc [109, 4] 2, pc [110] 3, pc [111] 1, pc [112] 3, pc [113] 1, pc [114] 2, pc [115] 2, pc [116] 2, pc [117] 2, pc [118] 1, pc [119] 1, pc [120] 1, pc [121] 1, pc [122] 1, pc [123] 1, pc [124] 5, pc [125] 3, pc [126] 1, pc [127] 1, pc [128] 2, pc [129] 1, pc [130] 1, pc [131] 2, pc [132] 2, pc [132, 2] 7, pc [132, 3] 3, pc [132, 4] 4, pc [132, 5] 2, pc [132, 6] 6, pc [132, 7] 1, pc [132, 8] 1, pc [132, 9] 1, pc [132, 10] 6, pc [132, 11] 3, pc [132, 12] 3, pc [132, 13] 1, pc [133] 5, pc [133, 2] 6, pc [133, 3] 2, pc [133, 4] 7, pc [134] 2, pc [134, 2] 1, pc [135] 1, pc [136] 1, pc [137] 3, pc [137, 2] 9, pc [138] 2, pc [139] 1, pc [140] 1, pc [141] 2, pc [142] 1, pc [143] 4, pc [144] 3, pc [145] 4, pc [146] 4, pc [147] 1, pc [147, 2] 1, pc [147, 3] 4, pc [148] 2, pc [149] 4, pc [150] 1, pc [151] 4, pc [152] 2, pc [153] 1, pc [154] 3, pc [155] 2, pc [156] 1, pc [156, 2] 1, pc [157] 2, pc [157, 2] 1, pc [158] 1, pc [159] 3, pc [160] 4, pc [160, 2] 3, pc [161] 3, pc [162] 2, pc [163] 3, pc [164] 1, pc [165] 2, pc [166] 1, pc [167] 1, pc [168] 1, pc [169] 2, pc [170] 5, pc [171] 3, pc [172] 1, pc [173] 1, pc [174] 1, pc [175] 1, pc [176] 3, pc [176, 2] 2, pc [177] 1, pc [178] 1, pc [179] 1, pc [180] 2, pc [181] 2, pc [182] 1, pc [183] 1, pc [184] 2, pc [185] 3, pc [186] 2, pc [187] 4, pc [188] 1, pc [189] 4, pc [190] 1, pc [191] 2, pc [192] 2, pc [193] 2, pc [194] 2, pc [195] 1, pc [196] 1, pc [197] 2, pc [198] 1, pc [199] 2, pc [200] 1, pc [201] 5, pc [202] 3, pc [203] 1, pc [203, 2] 3, pc [203, 3] 3, pc [204] 1, pc [205] 3, pc [206] 1, pc [207] 2, pc [208] 1, pc [209] 3, pc [210] 1, pc [211] 1, pc [212] 2, pc [213] 1, pc [214] 4, pc [215] 4, pc [215, 2] 4, pc [215, 3] 1, pc [215, 4] 1, pc [216] 1, pc [217] 1, pc [218] 3, pc [219] 1, pc [220] 1, pc [221] 2, pc [222] 2, pc [223] 7, pc [224] 3, pc [225] 2, pc [226] 1, pc [227] 2, pc [228] 5, pc [229] 6, pc [230] 3, pc [231] 1, pc [231, 2] 2, pc [231, 3] 2, pc [232] 3, pc [232, 2] 1, pc [233] 1, pc [234] 1, pc [235] 3, pc [236] 1, pc [237] 1, pc [238] 1, pc [239] 1, pc [240] 1, pc [241] 1, pc [242] 1, pc [243] 3, pc [244] 1, pc [245] 1, pc [246] 1, pc [247] 1, pc [248] 1, pc [249] 3, pc [250] 1, pc [251] 2, pc [252] 2, pc [253] 2, pc [254] 2, pc [255] 2, pc [256] 3, pc [257] 3, pc [258] 4, pc [259] 6, pc [260] 3, pc [261] 6, pc [262] 2, pc [263] 1, pc [264] 2, pc [265] 5, pc [266] 2, pc [267] 2, pc [267, 2] 3, pc [268] 1, pc [269] 2, pc [269, 2] 2, pc [270] 1, pc [271] 1, pc [272] 1, pc [273] 1, pc [274] 2, pc [275] 4, pc [275, 2] 5, pc [276] 3, pc [277] 1, pc [277, 2] 1, pc [278] 2, pc [279] 5, pc [280] 1, pc [281] 2, pc [282] 1, pc [283] 1, pc [284] 1, pc [285] 1, pc [286] 2, pc [287] 2, pc [288] 1, pc [289] 2, pc [290] 1, pc [291] 2, pc [292] 2, pc [293] 3, pc [294] 1, pc [295] 1, pc [296] 2, pc [297] 1, pc [298] 2, pc [299] 2, pc [300] 3, pc [301] 2, pc [302] 2, pc [303] 5, pc [304] 1, pc [305] 1, pc [306] 1, pc [307] 1, pc [308] 2, pc [309] 1, pc [310] 1, pc [310, 2] 1, pc [311] 2, pc [312] 3, pc [313] 1, pc [314] 2, pc [315] 2, pc [316] 2, pc [317] 2, pc [318] 5, pc [319] 1, pc [320] 1, pc [321] 2, pc [322] 1, pc [323] 1, pc [324] 1, pc [325] 4, pc [326] 1, pc [327] 2, pc [328] 2, pc [329] 3, pc [330] 1, pc [331] 1, pc [332] 1, pc [333] 1, pc [334] 2, pc [335] 1, pc [336] 3, pc [337] 6, pc [338] 3, pc [339] 1, pc [340] 2, pc [341] 1, pc [342] 3, pc [343] 1, pc [344] 1, pc [345] 3, pc [346] 2, pc [347] 1, pc [348] 3, pc [349] 2, pc [350] 2, pc [351] 1, pc [352] 5, pc [353] 4, pc [354] 1, pc [355] 2, pc [356] 1, pc [357] 1, pc [358] 1, pc [359] 1, pc [360] 3, pc [361] 1, pc [362] 2, pc [363] 2, pc [364] 1, pc [365] 1, pc [366] 2, pc [367] 2, pc [368] 3, pc [369] 1, pc [370] 2, pc [371] 1, pc [372] 3, pc [373] 5, pc [374] 2, pc [375] 3, pc [376] 2, pc [377] 1, pc [378] 2, pc [379] 2, pc [380] 2, pc [381] 3, pc [381, 2] 4, pc [381, 3] 6, pc [381, 4] 3, pc [381, 5] 1, pc [381, 6] 1, pc [381, 7] 2, pc [381, 8] 4, pc [382] 1, pc [383] 2, pc [384] 1, pc [385] 4, pc [386] 2, pc [387] 2, pc [388] 3, pc [389] 2, pc [390] 1, pc [391] 5, pc [392] 1, pc [393] 1, pc [394] 2, pc [395] 1, pc [396] 1, pc [397] 1, pc [398] 3, pc [399] 1, pc [403] 2, pc [404] 2, pc [405] 2]

def itemCounts : List ItemCount := [ic [3, 7] 5 2, ic [3, 7] 6 2, ic [6] 1 2, ic [6, 2] 1 2, ic [23] 1 6, ic [32] 2 3, ic [45] 5 3, ic [46] 1 4, ic [55] 2 5, ic [58] 1 4, ic [83] 1 3, ic [92] 1 2, ic [92, 8] 1 4, ic [94] 1 2, ic [104] 3 3, ic [107] 1 3, ic [109, 3] 1 3, ic [110] 1 4, ic [111] 1 2, ic [115] 1 4, ic [118] 1 4, ic [124] 1 6, ic [124] 5 2, ic [132, 2] 1 3, ic [132, 4] 1 4, ic [132, 5] 1 4, ic [132, 11] 1 3, ic [132, 12] 1 3, ic [132, 13] 1 4, ic [133, 4] 4 2, ic [134] 2 2, ic [146] 1 2, ic [147, 3] 2 3, ic [151] 1 6, ic [161] 2 2, ic [161] 3 3, ic [163] 1 6, ic [195] 1 4, ic [196] 1 2, ic [197] 1 3, ic [204] 1 3, ic [220] 1 4, ic [221] 1 5, ic [223] 4 2, ic [252] 1 6, ic [254] 1 2, ic [255] 2 2, ic [256] 3 2, ic [276] 3 3, ic [286] 2 2, ic [312] 2 7, ic [316] 1 2, ic [326] 1 2, ic [338] 1 10, ic [343] 1 3, ic [373] 3 4, ic [381, 2] 1 2, ic [381, 4] 1 2, ic [383] 2 2, ic [387] 1 3, ic [403] 1 6]

def refs : List Ref := [
  mkRef [3, 6] 1 [38] 0 0,
  mkRef [3, 10] 1 [3, 2] 0 0,
  mkRef [3, 10] 1 [3, 3] 0 0,
  mkRef [3, 10] 1 [3, 4] 0 0,
  mkRef [3, 10] 1 [3, 6] 0 0,
  mkRef [6] 3 [20, 2] 1 0,
  mkRef [6, 2] 1 [4] 0 0,
  mkRef [6, 2] 1 [5] 0 0,
  mkRef [7] 1 [4] 0 0,
  mkRef [7] 1 [6] 3 0,
  mkRef [7] 1 [38] 0 0,
  mkRef [13] 1 [4] 1 0,
  mkRef [13] 1 [5] 0 0,
  mkRef [13] 1 [6] 2 0,
  mkRef [13] 1 [6, 2] 0 0,
  mkRef [13] 1 [7] 0 0,
  mkRef [13] 2 [7] 0 0,
  mkRef [13] 2 [6] 1 0,
  mkRef [13] 2 [7] 0 0,
  mkRef [16] 2 [11] 0 0,
  mkRef [20] 1 [11] 0 0,
  mkRef [20] 2 [17] 0 0,
  mkRef [20] 2 [6] 1 0,
  mkRef [20] 2 [17] 0 0,
  mkRef [20, 2] 1 [6] 1 0,
  mkRef [20, 2] 1 [4] 0 0,
  mkRef [20, 2] 1 [5] 0 0,
  mkRef [20, 2] 1 [11] 0 0,
  mkRef [20, 2] 1 [19] 1 0,
  mkRef [20, 2] 2 [6] 3 0,
  mkRef [32] 1 [40] 4 0,
  mkRef [32] 2 [48] 0 0,
  mkRef [32] 2 [50] 3 0,
  mkRef [32] 2 [51] 0 0,
  mkRef [32] 2 [318] 1 0,
  mkRef [32] 2 [360] 0 0,
  mkRef [32] 2 [367] 2 0,
  mkRef [32] 2 [378] 2 0,
  mkRef [32] 2 [381, 7] 2 0,
  mkRef [40] 4 [32] 1 0,
  mkRef [45] 5 [91] 1 0,
  mkRef [45] 5 [92] 1 0,
  mkRef [45] 5 [91, 2] 1 0,
  mkRef [45] 5 [92] 1 0,
  mkRef [45] 5 [91, 3] 0 0,
  mkRef [47] 4 [40] 1 0,
  mkRef [47] 4 [43] 0 0,
  mkRef [49] 1 [47] 1 0,
  mkRef [50] 3 [41] 1 0,
  mkRef [51] 1 [47] 0 0,
  mkRef [51] 1 [48] 0 0,
  mkRef [51] 1 [49] 0 0,
  mkRef [52] 2 [43] 0 0,
  mkRef [52] 2 [47] 2 0,
  mkRef [53] 4 [46] 0 0,
  mkRef [55] 2 [48] 0 0,
  mkRef [55] 2 [50] 3 0,
  mkRef [55] 2 [51] 0 0,
  mkRef [55] 2 [318] 1 0,
  mkRef [55] 2 [360] 0 0,
  mkRef [55] 2 [367] 2 0,
  mkRef [55] 2 [378] 2 0,
  mkRef [55] 2 [381, 7] 2 0,
  mkRef [59] 1 [34] 1 0,
  mkRef [59] 1 [36] 1 0,
  mkRef [66] 1 [61] 0 0,
  mkRef [72] 1 [275] 0 0,
  mkRef [73] 2 [61] 0 0,
  mkRef [73] 2 [62] 0 0,
  mkRef [73] 2 [63] 0 0,
  mkRef [73] 2 [64] 0 0,
  mkRef [73] 2 [65] 0 0,
  mkRef [73] 2 [66] 0 0,
  mkRef [73] 2 [71] 8 0,
  mkRef [74] 1 [71] 1 0,
  mkRef [74] 1 [72] 0 0,
  mkRef [74] 2 [71] 4 0,
  mkRef [81] 1 [75] 4 0,
  mkRef [81] 1 [76] 0 0,
  mkRef [84] 1 [82] 1 0,
  mkRef [85] 1 [71] 1 0,
  mkRef [85] 1 [72] 0 0,
  mkRef [85] 1 [73] 1 0,
  mkRef [89] 4 [148] 0 0,
  mkRef [89] 4 [150] 0 0,
  mkRef [89] 4 [154] 0 0,
  mkRef [89] 4 [155] 0 0,
  mkRef [89] 5 [148] 0 0,
  mkRef [89] 5 [154] 0 0,
  mkRef [89] 5 [155] 0 0,
  mkRef [91] 2 [264] 0 0,
  mkRef [91] 2 [265] 1 0,
  mkRef [91] 2 [267] 1 0,
  mkRef [91, 2] 1 [109, 3] 1 2,
  mkRef [91, 2] 1 [132, 7] 0 0,
  mkRef [91, 2] 1 [133, 2] 5 0,
  mkRef [92] 1 [133] 3 0,
  mkRef [92] 7 [133, 2] 2 0,
  mkRef [92, 5] 2 [92, 2] 0 0,
  mkRef [92, 6] 1 [23] 0 0,
  mkRef [92, 6] 1 [24] 0 0,
  mkRef [92, 6] 1 [25] 0 0,
  mkRef [92, 7] 1 [92, 2] 1 0,
  mkRef [92, 7] 1 [92, 4] 0 0,
  mkRef [92, 7] 1 [92, 5] 2 0,
  mkRef [92, 7] 1 [92, 2] 3 0,
  mkRef [92, 9] 1 [23] 0 0,
  mkRef [92, 9] 1 [24] 0 0,
  mkRef [92, 9] 1 [25] 0 0,
  mkRef [94] 1 [256] 3 0,
  mkRef [104] 3 [106] 1 0,
  mkRef [104] 3 [107] 1 1,
  mkRef [106] 2 [104] 1 0,
  mkRef [106] 2 [103] 2 0,
  mkRef [107] 1 [109, 2] 0 0,
  mkRef [107] 1 [103] 0 0,
  mkRef [107] 1 [104] 2 0,
  mkRef [107] 1 [104] 3 0,
  mkRef [109, 4] 1 [109, 2] 1 0,
  mkRef [109, 4] 1 [132, 11] 1 0,
  mkRef [109, 4] 1 [109, 2] 1 0,
  mkRef [110] 1 [109, 2] 0 0,
  mkRef [110] 1 [107] 1 0,
  mkRef [110] 1 [108] 0 0,
  mkRef [110] 1 [108] 0 0,
  mkRef [111] 1 [109] 0 0,
  mkRef [111] 1 [109, 2] 1 0,
  mkRef [112] 1 [110] 3 0,
  mkRef [113] 1 [111] 0 0,
  mkRef [116] 1 [327] 1 0,
  mkRef [116] 1 [380] 2 0,
  mkRef [116] 1 [318] 1 0,
  mkRef [116] 1 [357] 0 0,
  mkRef [116] 1 [367] 2 0,
  mkRef [116] 1 [378] 1 0,
  mkRef [116] 1 [381, 7] 1 0,
  mkRef [128] 2 [255] 0 0,
  mkRef [128] 2 [374] 2 0,
  mkRef [128] 2 [255] 1 0,
  mkRef [132, 2] 1 [163] 1 0,
  mkRef [132, 4] 1 [231] 0 0,
  mkRef [132, 5] 2 [16] 1 0,
  mkRef [132, 5] 2 [21] 0 0,
  mkRef [132, 5] 2 [22] 0 0,
  mkRef [132, 6] 1 [132, 4] 1 1,
  mkRef [132, 6] 1 [132, 4] 1 3,
  mkRef [132, 6] 2 [132, 4] 1 2,
  mkRef [132, 6] 3 [132, 4] 1 2,
  mkRef [132, 6] 3 [132, 4] 1 3,
  mkRef [132, 6] 4 [132, 4] 1 0,
  mkRef [132, 6] 4 [132, 13] 0 0,
  mkRef [132, 6] 6 [180] 1 0,
  mkRef [132, 6] 6 [132, 4] 1 0,
  mkRef [132, 6] 6 [184] 1 0,
  mkRef [132, 6] 6 [132, 4] 1 1,
  mkRef [132, 6] 6 [132, 4] 1 3,
  mkRef [132, 6] 6 [213] 0 0,
  mkRef [132, 6] 6 [231, 3] 2 0,
  mkRef [132, 6] 6 [132, 4] 1 1,
  mkRef [132, 7] 1 [91] 0 0,
  mkRef [132, 7] 1 [132, 4] 1 0,
  mkRef [132, 7] 1 [133] 3 0,
  mkRef [132, 7] 1 [91, 2] 0 0,
  mkRef [132, 7] 1 [132, 4] 1 0,
  mkRef [132, 7] 1 [133] 3 0,
  mkRef [132, 7] 1 [91, 3] 0 0,
  mkRef [132, 7] 1 [132, 4] 1 0,
  mkRef [132, 7] 1 [91] 1 0,
  mkRef [132, 7] 1 [91, 2] 1 0,
  mkRef [132, 7] 1 [91] 3 0,
  mkRef [132, 7] 1 [91, 2] 2 0,
  mkRef [132, 7] 1 [91, 3] 0 0,
  mkRef [132, 7] 1 [91] 4 0,
  mkRef [132, 8] 1 [132, 4] 1 0,
  mkRef [132, 9] 1 [132, 4] 1 0,
  mkRef [132, 11] 1 [54] 1 0,
  mkRef [132, 11] 2 [109, 2] 1 0,
  mkRef [132, 12] 1 [92] 1 0,
  mkRef [132, 12] 1 [133] 2 0,
  mkRef [132, 12] 1 [133, 2] 2 0,
  mkRef [132, 13] 1 [92] 1 0,
  mkRef [132, 13] 1 [133, 2] 2 0,
  mkRef [132, 13] 1 [133, 3] 1 0,
  mkRef [133] 3 [132, 4] 1 0,
  mkRef [133, 2] 5 [132, 4] 1 0,
  mkRef [133, 3] 1 [100] 0 0,
  mkRef [133, 4] 1 [133, 2] 2 0,
  mkRef [133, 4] 2 [133, 2] 1 0,
  mkRef [133, 4] 4 [133, 2] 2 0,
  mkRef [137] 1 [134] 2 0,
  mkRef [138] 2 [137] 0 0,
  mkRef [144] 1 [30] 3 0,
  mkRef [144] 2 [30] 3 0,
  mkRef [145] 1 [11] 0 0,
  mkRef [145] 2 [6] 1 0,
  mkRef [145] 4 [143] 2 0,
  mkRef [146] 1 [11] 0 0,
  mkRef [146] 2 [6] 1 0,
  mkRef [147] 1 [143] 2 0,
  mkRef [147] 1 [144] 3 0,
  mkRef [147] 1 [145] 4 0,
  mkRef [151] 3 [132, 13] 0 0,
  mkRef [156, 2] 1 [147, 3] 1 0,
  mkRef [157, 2] 1 [147, 3] 3 0,
  mkRef [157, 2] 1 [156, 2] 0 0,
  mkRef [157, 2] 1 [170] 5 0,
  mkRef [160, 2] 3 [71] 4 0,
  mkRef [161] 3 [91, 2] 1 0,
  mkRef [163] 1 [196] 0 0,
  mkRef [163] 1 [197] 0 0,
  mkRef [166] 1 [162] 1 0,
  mkRef [170] 2 [231] 0 0,
  mkRef [170] 2 [231, 2] 1 0,
  mkRef [170] 2 [186] 2 0,
  mkRef [170] 2 [205] 3 0,
  mkRef [170] 2 [278] 2 0,
  mkRef [170] 2 [215] 4 0,
  mkRef [170] 2 [278] 2 0,
  mkRef [170] 2 [218] 3 0,
  mkRef [170] 5 [148] 0 0,
  mkRef [170] 5 [149] 0 0,
  mkRef [170] 5 [150] 0 0,
  mkRef [170] 5 [151] 0 0,
  mkRef [170] 5 [152] 1 0,
  mkRef [170] 5 [153] 0 0,
  mkRef [170] 5 [154] 0 0,
  mkRef [170] 5 [155] 0 0,
  mkRef [170] 5 [156] 0 0,
  mkRef [170] 5 [156, 2] 0 0,
  mkRef [170] 5 [157] 0 0,
  mkRef [170] 5 [157, 2] 0 0,
  mkRef [170] 5 [158] 0 0,
  mkRef [170] 5 [159] 0 0,
  mkRef [170] 5 [162] 0 0,
  mkRef [170] 5 [165] 0 0,
  mkRef [170] 5 [166] 0 0,
  mkRef [171] 2 [150] 0 0,
  mkRef [171] 2 [157, 2] 0 0,
  mkRef [171] 3 [186] 1 0,
  mkRef [171] 3 [231] 0 0,
  mkRef [171] 3 [229] 2 0,
  mkRef [171] 3 [231] 0 0,
  mkRef [174] 1 [167] 0 0,
  mkRef [176] 1 [162] 1 0,
  mkRef [176] 3 [149] 0 0,
  mkRef [176] 3 [150] 0 0,
  mkRef [176] 3 [165] 2 0,
  mkRef [176, 2] 2 [150] 0 0,
  mkRef [178] 1 [176] 3 0,
  mkRef [178] 1 [165] 2 0,
  mkRef [197] 1 [191] 1 0,
  mkRef [199] 1 [197] 1 1,
  mkRef [200] 1 [192] 0 0,
  mkRef [200] 1 [193] 0 0,
  mkRef [201] 3 [196] 0 0,
  mkRef [201] 4 [196] 0 0,
  mkRef [201] 5 [198] 0 0,
  mkRef [201] 5 [199] 0 0,
  mkRef [201] 5 [192] 0 0,
  mkRef [201] 5 [193] 0 0,
  mkRef [206] 1 [202] 3 0,
  mkRef [210] 1 [195] 0 0,
  mkRef [210] 1 [201] 2 0,
  mkRef [210] 1 [202] 0 0,
  mkRef [210] 1 [203] 0 0,
  mkRef [210] 1 [203, 2] 0 0,
  mkRef [210] 1 [203, 3] 0 0,
  mkRef [210] 1 [204] 0 0,
  mkRef [210] 1 [206] 0 0,
  mkRef [212] 2 [196] 0 0,
  mkRef [212] 2 [201] 4 0,
  mkRef [215, 4] 1 [215, 2] 4 0,
  mkRef [216] 1 [191] 0 0,
  mkRef [216] 1 [197] 0 0,
  mkRef [216] 1 [198] 0 0,
  mkRef [216] 1 [199] 0 0,
  mkRef [216] 1 [201] 1 0,
  mkRef [216] 1 [192] 0 0,
  mkRef [216] 1 [193] 0 0,
  mkRef [220] 1 [196] 0 0,
  mkRef [220] 1 [197] 1 2,
  mkRef [223] 3 [220] 0 4,
  mkRef [223] 4 [220] 0 4,
  mkRef [223] 5 [220] 0 4,
  mkRef [223] 6 [220] 0 4,
  mkRef [226] 1 [219] 0 0,
  mkRef [227] 2 [132, 13] 0 0,
  mkRef [229] 2 [219] 0 0,
  mkRef [229] 2 [223] 0 0,
  mkRef [229] 2 [224] 1 0,
  mkRef [229] 2 [226] 0 0,
  mkRef [229] 2 [227] 1 0,
  mkRef [229] 5 [223] 1 0,
  mkRef [231, 3] 1 [220] 0 0,
  mkRef [231, 3] 1 [221] 0 0,
  mkRef [231, 3] 1 [222] 0 0,
  mkRef [231, 3] 1 [223] 0 0,
  mkRef [231, 3] 1 [224] 0 0,
  mkRef [231, 3] 1 [225] 0 0,
  mkRef [231, 3] 1 [226] 0 0,
  mkRef [231, 3] 1 [227] 0 0,
  mkRef [231, 3] 1 [228] 0 0,
  mkRef [231, 3] 1 [230] 0 0,
  mkRef [231, 3] 1 [220] 0 0,
  mkRef [231, 3] 1 [221] 1 3,
  mkRef [231, 3] 1 [222] 0 0,
  mkRef [231, 3] 1 [223] 1 0,
  mkRef [231, 3] 1 [226] 0 0,
  mkRef [231, 3] 1 [220] 0 1,
  mkRef [231, 3] 1 [221] 0 0,
  mkRef [231, 3] 1 [222] 0 0,
  mkRef [231, 3] 1 [223] 0 0,
  mkRef [231, 3] 1 [224] 0 0,
  mkRef [231, 3] 1 [225] 0 0,
  mkRef [231, 3] 1 [224] 1 0,
  mkRef [231, 3] 1 [226] 0 0,
  mkRef [231, 3] 1 [219] 0 0,
  mkRef [231, 3] 1 [231, 2] 1 0,
  mkRef [231, 3] 1 [227] 0 0,
  mkRef [231, 3] 1 [228] 2 0,
  mkRef [231, 3] 2 [223] 1 0,
  mkRef [231, 3] 2 [226] 0 0,
  mkRef [232] 1 [219] 0 0,
  mkRef [232] 1 [223] 0 0,
  mkRef [232] 1 [224] 0 0,
  mkRef [232] 1 [226] 0 0,
  mkRef [232] 1 [227] 1 0,
  mkRef [232] 2 [223] 1 0,
  mkRef [239] 1 [235] 1 0,
  mkRef [255] 1 [253] 2 0,
  mkRef [255] 1 [285] 0 0,
  mkRef [255] 1 [355] 2 0,
  mkRef [255] 1 [357] 0 0,
  mkRef [255] 1 [378] 1 0,
  mkRef [255] 1 [381, 7] 1 0,
  mkRef [255] 1 [160] 2 0,
  mkRef [255] 1 [261] 5 0,
  mkRef [255] 1 [285] 0 0,
  mkRef [255] 1 [357] 0 0,
  mkRef [255] 1 [378] 1 0,
  mkRef [255] 2 [109, 2] 0 0,
  mkRef [256] 3 [94] 2 0,
  mkRef [256] 3 [109] 0 0,
  mkRef [256] 3 [109, 2] 0 0,
  mkRef [258] 2 [61] 0 0,
  mkRef [258] 2 [62] 0 0,
  mkRef [258] 2 [63] 0 0,
  mkRef [258] 2 [64] 0 0,
  mkRef [258] 2 [65] 0 0,
  mkRef [258] 2 [66] 0 0,
  mkRef [259] 6 [76] 0 0,
  mkRef [259] 6 [77] 0 0,
  mkRef [259] 6 [79] 0 0,
  mkRef [259] 6 [80] 0 0,
  mkRef [267] 2 [255] 2 0,
  mkRef [269, 2] 1 [6] 1 0,
  mkRef [269, 2] 1 [20, 2] 1 0,
  mkRef [274] 1 [22] 0 0,
  mkRef [275] 4 [264] 0 0,
  mkRef [275] 4 [265] 0 0,
  mkRef [276] 3 [91, 2] 1 0,
  mkRef [277] 1 [158] 0 0,
  mkRef [278] 2 [205] 2 0,
  mkRef [278] 2 [215] 2 0,
  mkRef [280] 1 [252] 1 0,
  mkRef [281] 2 [11] 2 0,
  mkRef [285] 1 [254] 2 0,
  mkRef [288] 1 [137] 0 0,
  mkRef [288] 1 [286] 2 0,
  mkRef [288] 1 [137, 2] 0 0,
  mkRef [289] 2 [137] 0 0,
  mkRef [292] 2 [261] 3 0,
  mkRef [292] 2 [262] 1 0,
  mkRef [292] 2 [263] 0 0,
  mkRef [297] 1 [269] 0 0,
  mkRef [298] 2 [167] 0 0,
  mkRef [298] 2 [178] 0 0,
  mkRef [299] 1 [11] 0 0,
  mkRef [299] 2 [6] 1 0,
  mkRef [303] 5 [189] 0 0,
  mkRef [310] 1 [259] 2 0,
  mkRef [310, 2] 1 [6] 1 0,
  mkRef [310, 2] 1 [20, 2] 1 0,
  mkRef [311] 2 [281] 1 0,
  mkRef [312] 2 [34] 2 0,
  mkRef [312] 2 [59] 0 0,
  mkRef [312] 2 [6] 1 0,
  mkRef [314] 2 [288] 0 0,
  mkRef [314] 2 [289] 2 0,
  mkRef [317] 2 [312] 1 0,
  mkRef [318] 2 [312] 1 0,
  mkRef [318] 4 [320] 0 0,
  mkRef [318] 5 [313] 0 0,
  mkRef [318] 5 [314] 0 0,
  mkRef [318] 5 [315] 0 0,
  mkRef [318] 5 [316] 1 0,
  mkRef [321] 2 [311] 2 0,
  mkRef [325] 1 [312] 1 0,
  mkRef [325] 2 [312] 1 0,
  mkRef [327] 2 [321] 1 0,
  mkRef [327] 2 [311] 2 0,
  mkRef [336] 3 [327] 1 0,
  mkRef [336] 3 [334] 2 0,
  mkRef [337] 1 [330] 0 0,
  mkRef [337] 6 [313] 0 0,
  mkRef [337] 6 [315] 0 0,
  mkRef [337] 6 [318] 3 0,
  mkRef [342] 3 [338] 1 3,
  mkRef [347] 1 [345] 1 0,
  mkRef [349] 2 [338] 0 0,
  mkRef [352] 2 [231, 3] 1 0,
  mkRef [352] 2 [223] 0 0,
  mkRef [352] 2 [226] 0 0,
  mkRef [352] 4 [186] 1 0,
  mkRef [355] 2 [147] 0 0,
  mkRef [357] 1 [254] 2 0,
  mkRef [360] 3 [261] 3 0,
  mkRef [360] 3 [262] 1 0,
  mkRef [360] 3 [263] 0 0,
  mkRef [363] 2 [258] 4 0,
  mkRef [365] 1 [275] 2 0,
  mkRef [366] 1 [395] 0 0,
  mkRef [366] 1 [398] 1 0,
  mkRef [366] 2 [391] 1 0,
  mkRef [367] 2 [350] 2 0,
  mkRef [367] 2 [351] 0 0,
  mkRef [373] 3 [368] 1 0,
  mkRef [373] 3 [368] 3 0,
  mkRef [374] 2 [254] 2 0,
  mkRef [374] 2 [255] 0 0,
  mkRef [376] 2 [76] 0 0,
  mkRef [376] 2 [77] 0 0,
  mkRef [376] 2 [79] 0 0,
  mkRef [376] 2 [80] 0 0,
  mkRef [378] 1 [254] 2 0,
  mkRef [378] 1 [374] 2 0,
  mkRef [378] 2 [358] 0 0,
  mkRef [378] 2 [359] 0 0,
  mkRef [378] 2 [360] 0 0,
  mkRef [379] 2 [362] 0 0,
  mkRef [379] 2 [363] 0 0,
  mkRef [379] 2 [369] 0 0,
  mkRef [379] 2 [372] 2 0,
  mkRef [379] 2 [375] 0 0,
  mkRef [380] 1 [378] 2 0,
  mkRef [380] 1 [359] 0 0,
  mkRef [380] 2 [327] 0 0,
  mkRef [381] 1 [368] 3 0,
  mkRef [381] 3 [189] 0 0,
  mkRef [381, 3] 6 [93] 3 0,
  mkRef [381, 5] 1 [381, 3] 4 0,
  mkRef [381, 7] 2 [358] 0 0,
  mkRef [381, 7] 2 [359] 0 0,
  mkRef [381, 7] 2 [360] 0 0,
  mkRef [381, 7] 2 [364] 0 0,
  mkRef [381, 8] 4 [362] 0 0,
  mkRef [381, 8] 4 [363] 0 0,
  mkRef [385] 1 [382] 0 0,
  mkRef [385] 1 [383] 0 0,
  mkRef [387] 1 [382] 0 0,
  mkRef [389] 1 [74] 1 0,
  mkRef [389] 2 [74] 1 0,
  mkRef [391] 3 [385] 2 0,
  mkRef [391] 5 [260] 0 0,
  mkRef [391] 5 [388] 2 0,
  mkRef [397] 1 [399] 0 0,
  mkRef [397] 1 [383] 0 0,
  mkRef [398] 1 [383] 0 0,
  mkRef [398] 2 [383] 1 0,
  mkRef [399] 1 [109, 3] 0 0,
  mkRef [399] 1 [109, 2] 1 0,
  mkRef [403] 1 [327] 1 0,
  mkRef [403] 1 [380] 2 0,
  mkRef [403] 1 [117] 1 0,
  mkRef [404] 1 [327] 1 0,
  mkRef [405] 2 [76] 0 0,
  mkRef [405] 2 [77] 0 0,
  mkRef [405] 2 [79] 0 0,
  mkRef [405] 2 [80] 0 0,
]

def danglingRefs : List Ref := [
]

def refOk (r : Ref) : Bool := refOkIn articles paraCounts itemCounts r

def allRefsOk : Bool := refs.all refOk

theorem all_refs_ok : allRefsOk = true := by native_decide
theorem dangling_refs_not_ok : danglingRefs.all (fun r => !(refOk r)) = true := by native_decide
theorem refs_count : refs.length = 479 := by native_decide
theorem dangling_refs_count : danglingRefs.length = 0 := by native_decide
theorem articles_count : articles.length = 474 := by native_decide

def relativeRefs : List Ref := [
  mkRef [3, 2] 2 [3, 2] 1 0,
  mkRef [3, 4] 3 [3, 3] 0 0,
  mkRef [3, 7] 2 [3, 7] 1 0,
  mkRef [3, 7] 3 [3, 7] 2 0,
  mkRef [3, 10] 1 [3, 9] 0 0,
  mkRef [4] 3 [4] 2 0,
  mkRef [4] 5 [4] 4 0,
  mkRef [6] 2 [6] 1 0,
  mkRef [6, 2] 1 [6] 1 1,
  mkRef [6, 2] 1 [6] 1 2,
  mkRef [7] 1 [6, 2] 0 0,
  mkRef [8] 2 [8] 1 0,
  mkRef [11] 2 [11] 1 0,
  mkRef [11] 3 [11] 2 0,
  mkRef [13] 2 [13] 1 0,
  mkRef [16] 2 [16] 1 0,
  mkRef [20] 2 [19] 1 0,
  mkRef [20] 2 [20] 1 0,
  mkRef [20] 2 [19] 1 0,
  mkRef [20, 2] 1 [6] 1 0,
  mkRef [23] 2 [23] 1 0,
  mkRef [25] 2 [25] 1 0,
  mkRef [30] 1 [29] 0 0,
  mkRef [30] 2 [30] 1 0,
  mkRef [30] 4 [30] 3 0,
  mkRef [36] 2 [36] 1 0,
  mkRef [40] 2 [40] 1 0,
  mkRef [41] 2 [41] 1 0,
  mkRef [44] 2 [44] 1 0,
  mkRef [45] 5 [44] 1 0,
  mkRef [45] 5 [44] 2 0,
  mkRef [46] 1 [45] 1 0,
  mkRef [46] 1 [45] 2 0,
  mkRef [47] 2 [47] 1 0,
  mkRef [47] 3 [47] 2 0,
  mkRef [47] 4 [47] 1 0,
  mkRef [47] 4 [47] 1 0,
  mkRef [48] 1 [47] 1 0,
  mkRef [49] 2 [49] 1 0,
  mkRef [50] 2 [50] 1 0,
  mkRef [51] 1 [50] 0 0,
  mkRef [52] 2 [52] 1 0,
  mkRef [54] 2 [54] 1 0,
  mkRef [56] 2 [56] 1 0,
  mkRef [58] 3 [58] 2 0,
  mkRef [60] 2 [60] 1 0,
  mkRef [65] 2 [65] 1 0,
  mkRef [66] 1 [65] 0 0,
  mkRef [69] 2 [69] 1 0,
  mkRef [69] 3 [69] 2 0,
  mkRef [70] 1 [69] 2 0,
  mkRef [71] 2 [71] 1 0,
  mkRef [71] 5 [71] 4 0,
  mkRef [71] 6 [71] 5 0,
  mkRef [72] 1 [71] 2 0,
  mkRef [73] 2 [73] 1 0,
  mkRef [73] 2 [71] 2 0,
  mkRef [73] 2 [73] 1 0,
  mkRef [73] 2 [71] 3 0,
  mkRef [73] 2 [73] 1 0,
  mkRef [73] 2 [71] 5 0,
  mkRef [73] 2 [71] 2 0,
  mkRef [74] 1 [73] 1 0,
  mkRef [74] 2 [74] 1 0,
  mkRef [74] 3 [74] 2 0,
  mkRef [75] 2 [75] 1 0,
  mkRef [76] 1 [77] 0 0,
  mkRef [77] 1 [76] 0 0,
  mkRef [79] 2 [79] 1 0,
  mkRef [81] 1 [80] 0 0,
  mkRef [87] 2 [87] 1 0,
  mkRef [89] 3 [89] 2 0,
  mkRef [89] 3 [89] 2 0,
  mkRef [89] 5 [89] 4 0,
  mkRef [91] 1 [91, 2] 1 0,
  mkRef [91] 2 [91] 1 0,
  mkRef [91] 4 [91] 3 0,
  mkRef [91, 2] 1 [91, 3] 0 0,
  mkRef [91, 2] 4 [91] 2 0,
  mkRef [92] 2 [92] 1 0,
  mkRef [92] 3 [92] 1 0,
  mkRef [92] 4 [92] 3 0,
  mkRef [92] 6 [92] 1 1,
  mkRef [92] 7 [92] 6 0,
  mkRef [92] 7 [92] 6 0,
  mkRef [92] 8 [92] 1 0,
  mkRef [92] 9 [92] 1 2,
  mkRef [92] 10 [92] 9 0,
  mkRef [92, 2] 2 [92, 2] 1 0,
  mkRef [92, 3] 1 [92, 2] 1 0,
  mkRef [92, 3] 1 [92, 2] 1 0,
  mkRef [92, 3] 1 [92, 2] 1 0,
  mkRef [92, 6] 1 [25] 2 0,
  mkRef [92, 7] 1 [92, 2] 0 0,
  mkRef [92, 9] 1 [92, 8] 0 0,
  mkRef [92, 9] 2 [92, 8] 0 0,
  mkRef [93] 4 [93] 3 0,
  mkRef [97] 2 [97] 1 0,
  mkRef [97] 2 [96] 1 0,
  mkRef [100] 2 [100] 1 0,
  mkRef [100] 2 [100] 1 0,
  mkRef [100] 2 [100] 1 0,
  mkRef [103] 2 [103] 1 0,
  mkRef [103] 2 [104] 1 0,
  mkRef [104] 2 [104] 1 0,
  mkRef [104] 2 [103] 0 0,
  mkRef [104] 3 [103] 0 0,
  mkRef [104] 3 [103] 0 0,
  mkRef [104] 3 [105] 0 0,
  mkRef [104] 3 [106] 1 0,
  mkRef [105] 1 [104] 1 0,
  mkRef [105] 1 [104] 1 0,
  mkRef [107] 1 [106] 0 0,
  mkRef [107] 1 [103] 1 0,
  mkRef [107] 1 [104] 2 0,
  mkRef [107] 1 [104] 3 0,
  mkRef [107] 2 [107] 1 2,
  mkRef [107] 2 [107] 1 2,
  mkRef [109, 2] 1 [109] 0 0,
  mkRef [109, 2] 1 [109, 3] 1 1,
  mkRef [109, 2] 1 [109, 3] 1 2,
  mkRef [109, 2] 2 [109, 2] 1 0,
  mkRef [109, 2] 2 [109, 2] 1 0,
  mkRef [109, 2] 3 [109, 2] 2 0,
  mkRef [109, 3] 1 [109, 2] 1 0,
  mkRef [109, 3] 1 [109, 2] 1 0,
  mkRef [109, 3] 2 [109, 3] 1 1,
  mkRef [109, 3] 2 [109, 3] 1 2,
  mkRef [109, 3] 2 [109, 3] 1 3,
  mkRef [109, 4] 1 [109, 2] 1 0,
  mkRef [109, 4] 1 [109, 2] 1 0,
  mkRef [109, 4] 2 [109, 4] 1 0,
  mkRef [109, 4] 2 [109, 3] 0 0,
  mkRef [109, 4] 2 [109, 3] 1 3,
  mkRef [110] 2 [110] 1 0,
  mkRef [111] 1 [109, 2] 1 0,
  mkRef [112] 1 [111] 0 0,
  mkRef [112] 1 [111] 0 0,
  mkRef [112] 2 [112] 1 0,
  mkRef [115] 2 [115] 1 0,
  mkRef [116] 2 [116] 1 0,
  mkRef [116] 2 [116] 1 0,
  mkRef [116] 2 [116] 1 0,
  mkRef [117] 2 [117] 1 0,
  mkRef [124] 2 [124] 1 0,
  mkRef [125] 3 [125] 2 0,
  mkRef [131] 2 [131] 1 0,
  mkRef [132, 2] 2 [132, 2] 1 2,
  mkRef [132, 2] 2 [132, 2] 1 3,
  mkRef [132, 2] 4 [132, 2] 1 0,
  mkRef [132, 2] 6 [132, 2] 1 0,
  mkRef [132, 2] 6 [132, 2] 1 0,
  mkRef [132, 3] 1 [132, 2] 3 0,
  mkRef [132, 3] 2 [132, 2] 1 0,
  mkRef [132, 3] 2 [132, 3] 1 0,
  mkRef [132, 3] 2 [132, 2] 4 0,
  mkRef [132, 4] 1 [132, 3] 1 0,
  mkRef [132, 4] 1 [132, 5] 1 2,
  mkRef [132, 4] 2 [132, 4] 1 0,
  mkRef [132, 4] 4 [132, 4] 1 0,
  mkRef [132, 5] 1 [132, 4] 1 1,
  mkRef [132, 5] 1 [132, 4] 1 2,
  mkRef [132, 5] 1 [132, 4] 1 3,
  mkRef [132, 5] 1 [132, 4] 1 4,
  mkRef [132, 5] 2 [132, 4] 1 0,
  mkRef [132, 6] 2 [132, 4] 1 4,
  mkRef [132, 6] 2 [132, 4] 1 3,
  mkRef [132, 6] 3 [132, 4] 1 4,
  mkRef [132, 6] 3 [132, 6] 2 0,
  mkRef [132, 6] 3 [132, 6] 2 0,
  mkRef [132, 6] 5 [132, 7] 0 0,
  mkRef [132, 6] 5 [132, 6] 4 0,
  mkRef [132, 10] 2 [132, 10] 1 0,
  mkRef [132, 10] 6 [132, 10] 5 0,
  mkRef [132, 11] 1 [132, 10] 1 0,
  mkRef [132, 11] 2 [132, 11] 1 0,
  mkRef [132, 11] 3 [132, 11] 1 0,
  mkRef [132, 12] 1 [132, 11] 1 0,
  mkRef [132, 12] 1 [92] 1 2,
  mkRef [132, 12] 1 [92] 1 0,
  mkRef [132, 12] 1 [92] 1 0,
  mkRef [132, 12] 1 [133, 2] 2 0,
  mkRef [132, 12] 1 [133, 2] 2 0,
  mkRef [132, 12] 1 [133, 2] 2 0,
  mkRef [132, 12] 2 [132, 12] 1 0,
  mkRef [132, 12] 2 [132, 12] 1 0,
  mkRef [132, 12] 3 [132, 12] 2 0,
  mkRef [132, 13] 1 [132, 12] 1 0,
  mkRef [132, 13] 1 [92] 1 2,
  mkRef [132, 13] 1 [133] 2 0,
  mkRef [132, 13] 1 [133, 2] 2 0,
  mkRef [133] 2 [133] 1 0,
  mkRef [133] 2 [133] 1 0,
  mkRef [133] 2 [133, 2] 2 0,
  mkRef [133] 3 [133] 2 0,
  mkRef [133] 3 [133, 2] 0 0,
  mkRef [133, 2] 2 [133, 2] 1 0,
  mkRef [133, 2] 3 [133, 2] 2 0,
  mkRef [133, 2] 6 [133, 2] 5 0,
  mkRef [133, 3] 2 [133, 2] 5 0,
  mkRef [133, 3] 2 [133, 3] 1 0,
  mkRef [133, 4] 1 [133, 3] 1 0,
  mkRef [133, 4] 2 [133, 3] 1 0,
  mkRef [133, 4] 3 [133, 4] 2 0,
  mkRef [133, 4] 4 [133, 3] 0 0,
  mkRef [137] 2 [137] 1 0,
  mkRef [137] 3 [137] 2 0,
  mkRef [137, 2] 2 [137, 2] 1 0,
  mkRef [137, 2] 4 [137, 2] 3 0,
  mkRef [137, 2] 6 [137, 2] 5 0,
  mkRef [137, 2] 7 [137, 2] 6 0,
  mkRef [137, 2] 8 [137, 2] 7 0,
  mkRef [137, 2] 9 [137, 2] 8 0,
  mkRef [141] 2 [141] 1 0,
  mkRef [143] 3 [143] 2 0,
  mkRef [144] 3 [143] 1 0,
  mkRef [145] 2 [145] 1 0,
  mkRef [145] 2 [145] 1 0,
  mkRef [145] 2 [6] 1 0,
  mkRef [145] 2 [145] 1 0,
  mkRef [145] 3 [145] 1 0,
  mkRef [146] 2 [6] 1 0,
  mkRef [146] 2 [146] 1 1,
  mkRef [147, 3] 2 [147, 3] 1 0,
  mkRef [147, 3] 3 [147, 3] 2 0,
  mkRef [149] 2 [149] 1 0,
  mkRef [150] 1 [149] 1 0,
  mkRef [151] 2 [151] 1 0,
  mkRef [151] 3 [151] 2 0,
  mkRef [155] 2 [155] 1 0,
  mkRef [157] 2 [157] 1 0,
  mkRef [160] 2 [160] 1 0,
  mkRef [160] 3 [160] 2 0,
  mkRef [160, 2] 1 [160] 2 0,
  mkRef [160, 2] 2 [160, 2] 1 0,
  mkRef [160, 2] 3 [160, 2] 1 0,
  mkRef [161] 3 [91, 2] 2 0,
  mkRef [162] 2 [162] 1 0,
  mkRef [163] 2 [163] 1 0,
  mkRef [163] 3 [163] 1 0,
  mkRef [170] 4 [170] 3 0,
  mkRef [170] 4 [170] 3 0,
  mkRef [171] 2 [170] 2 0,
  mkRef [171] 2 [170] 5 0,
  mkRef [171] 2 [170] 5 0,
  mkRef [176, 2] 2 [176] 0 0,
  mkRef [176, 2] 2 [176] 3 0,
  mkRef [178] 1 [177] 0 0,
  mkRef [185] 2 [185] 1 0,
  mkRef [186] 2 [186] 1 0,
  mkRef [187] 2 [187] 1 0,
  mkRef [187] 4 [187] 3 0,
  mkRef [191] 2 [191] 1 0,
  mkRef [192] 2 [192] 1 0,
  mkRef [193] 2 [193] 1 0,
  mkRef [194] 2 [194] 1 0,
  mkRef [197] 2 [197] 1 0,
  mkRef [199] 2 [199] 1 0,
  mkRef [202] 2 [202] 1 0,
  mkRef [202] 3 [202] 2 0,
  mkRef [203, 2] 2 [203, 2] 1 0,
  mkRef [203, 3] 1 [204] 0 2,
  mkRef [203, 3] 1 [204] 0 0,
  mkRef [203, 3] 3 [203, 2] 3 0,
  mkRef [205] 2 [205] 1 0,
  mkRef [205] 2 [205] 1 0,
  mkRef [205] 3 [205] 2 0,
  mkRef [205] 3 [205] 2 0,
  mkRef [209] 2 [209] 1 0,
  mkRef [209] 3 [209] 1 0,
  mkRef [212] 2 [201] 2 0,
  mkRef [215] 2 [215] 1 0,
  mkRef [215] 2 [215] 1 0,
  mkRef [215] 2 [215] 1 0,
  mkRef [215] 4 [215] 2 0,
  mkRef [215, 2] 2 [215, 2] 1 0,
  mkRef [215, 2] 3 [215, 2] 2 0,
  mkRef [215, 2] 4 [215, 2] 3 0,
  mkRef [218] 2 [218] 1 0,
  mkRef [218] 3 [218] 1 0,
  mkRef [220] 1 [196] 0 0,
  mkRef [220] 1 [197] 1 3,
  mkRef [221] 2 [220] 0 4,
  mkRef [222] 1 [221] 1 1,
  mkRef [222] 1 [221] 1 1,
  mkRef [222] 2 [222] 1 0,
  mkRef [222] 2 [222] 1 0,
  mkRef [223] 4 [223] 3 0,
  mkRef [224] 2 [224] 1 0,
  mkRef [225] 2 [225] 1 0,
  mkRef [229] 4 [229] 3 0,
  mkRef [229] 6 [229] 5 0,
  mkRef [230] 2 [230] 1 0,
  mkRef [230] 3 [230] 1 0,
  mkRef [231, 2] 2 [231, 2] 1 0,
  mkRef [231, 3] 1 [228] 4 0,
  mkRef [231, 3] 1 [231, 2] 1 0,
  mkRef [231, 3] 1 [220] 0 2,
  mkRef [231, 3] 1 [220] 0 4,
  mkRef [231, 3] 1 [223] 1 0,
  mkRef [231, 3] 1 [224] 1 0,
  mkRef [231, 3] 1 [225] 1 0,
  mkRef [231, 3] 1 [226] 0 0,
  mkRef [231, 3] 1 [228] 3 0,
  mkRef [231, 3] 2 [231, 3] 1 0,
  mkRef [231, 3] 2 [231, 3] 1 0,
  mkRef [232] 2 [232] 1 0,
  mkRef [232] 3 [232] 2 0,
  mkRef [235] 3 [235] 2 0,
  mkRef [243] 3 [243] 2 0,
  mkRef [252] 2 [252] 1 0,
  mkRef [253] 1 [252] 1 0,
  mkRef [253] 2 [253] 1 0,
  mkRef [254] 1 [253] 0 0,
  mkRef [254] 2 [254] 1 0,
  mkRef [255] 1 [254] 2 0,
  mkRef [255] 2 [255] 1 0,
  mkRef [256] 3 [256] 2 0,
  mkRef [256] 3 [109] 0 0,
  mkRef [256] 3 [109, 2] 1 0,
  mkRef [257] 2 [257] 1 0,
  mkRef [258] 3 [258] 2 0,
  mkRef [259] 4 [259] 3 0,
  mkRef [260] 3 [260] 2 0,
  mkRef [261] 4 [261] 3 0,
  mkRef [261] 5 [261] 4 0,
  mkRef [261] 6 [261] 5 0,
  mkRef [265] 2 [265] 1 0,
  mkRef [265] 2 [265] 1 0,
  mkRef [265] 4 [265] 3 0,
  mkRef [267] 2 [267] 1 0,
  mkRef [267, 2] 1 [267] 1 0,
  mkRef [267, 2] 2 [267, 2] 1 0,
  mkRef [269] 1 [268] 0 0,
  mkRef [269] 2 [269] 1 0,
  mkRef [269, 2] 2 [269] 2 0,
  mkRef [269, 2] 2 [269, 2] 1 0,
  mkRef [274] 2 [274] 1 0,
  mkRef [275] 2 [275] 1 0,
  mkRef [275, 2] 2 [275, 2] 1 0,
  mkRef [275, 2] 4 [275, 2] 3 0,
  mkRef [276] 2 [276] 1 0,
  mkRef [276] 3 [276] 2 0,
  mkRef [276] 3 [276] 2 0,
  mkRef [276] 3 [91, 2] 2 0,
  mkRef [278] 2 [278] 1 0,
  mkRef [278] 2 [278] 1 0,
  mkRef [279] 4 [279] 3 0,
  mkRef [279] 4 [279] 3 0,
  mkRef [280] 1 [252] 1 2,
  mkRef [280] 1 [252] 1 3,
  mkRef [281] 2 [281] 1 0,
  mkRef [287] 2 [287] 1 0,
  mkRef [291] 2 [291] 1 0,
  mkRef [295] 1 [294] 0 0,
  mkRef [298] 2 [178] 0 0,
  mkRef [299] 2 [299] 1 0,
  mkRef [299] 2 [6] 1 0,
  mkRef [299] 2 [299] 1 0,
  mkRef [301] 2 [301] 1 0,
  mkRef [301] 2 [301] 1 0,
  mkRef [303] 1 [302] 1 0,
  mkRef [303] 2 [303] 1 0,
  mkRef [308] 1 [307] 0 0,
  mkRef [312] 2 [6] 1 0,
  mkRef [314] 2 [313] 0 0,
  mkRef [316] 1 [315] 1 0,
  mkRef [316] 1 [315] 2 0,
  mkRef [316] 2 [316] 1 0,
  mkRef [317] 1 [316] 1 0,
  mkRef [318] 2 [318] 1 0,
  mkRef [318] 4 [318] 3 0,
  mkRef [325] 1 [326] 0 0,
  mkRef [325] 2 [326] 0 0,
  mkRef [325] 4 [325] 3 0,
  mkRef [327] 2 [327] 1 0,
  mkRef [329] 2 [329] 1 0,
  mkRef [329] 3 [329] 1 0,
  mkRef [331] 1 [330] 0 0,
  mkRef [336] 2 [336] 1 0,
  mkRef [337] 1 [336] 1 0,
  mkRef [337] 2 [337] 1 0,
  mkRef [337] 2 [337] 1 0,
  mkRef [337] 3 [337] 2 0,
  mkRef [337] 3 [336] 1 0,
  mkRef [337] 6 [336] 2 0,
  mkRef [337] 6 [318] 4 0,
  mkRef [337] 6 [336] 3 0,
  mkRef [338] 2 [338] 1 4,
  mkRef [339] 1 [338] 1 0,
  mkRef [339] 1 [338] 1 4,
  mkRef [339] 1 [338] 2 0,
  mkRef [342] 3 [338] 1 10,
  mkRef [345] 3 [345] 2 0,
  mkRef [346] 2 [346] 1 0,
  mkRef [347] 1 [346] 1 0,
  mkRef [348] 2 [348] 1 0,
  mkRef [348] 3 [348] 2 0,
  mkRef [349] 2 [348] 0 0,
  mkRef [349] 2 [349] 1 0,
  mkRef [352] 2 [231, 3] 1 0,
  mkRef [353] 2 [353] 1 0,
  mkRef [353] 3 [353] 2 0,
  mkRef [354] 1 [353] 3 0,
  mkRef [355] 2 [355] 1 0,
  mkRef [355] 2 [355] 1 0,
  mkRef [356] 1 [355] 1 0,
  mkRef [362] 1 [361] 0 0,
  mkRef [362] 2 [362] 1 0,
  mkRef [362] 2 [361] 0 0,
  mkRef [365] 1 [275] 2 0,
  mkRef [366] 2 [366] 1 0,
  mkRef [367] 2 [366] 0 0,
  mkRef [368] 3 [368] 2 0,
  mkRef [370] 2 [370] 1 0,
  mkRef [373] 2 [373] 1 0,
  mkRef [373] 4 [373] 3 0,
  mkRef [374] 2 [374] 1 0,
  mkRef [375] 2 [375] 1 0,
  mkRef [376] 2 [376] 1 0,
  mkRef [378] 2 [378] 1 0,
  mkRef [379] 2 [379] 1 0,
  mkRef [380] 1 [379] 1 0,
  mkRef [380] 2 [380] 1 0,
  mkRef [381] 2 [381] 1 0,
  mkRef [381, 2] 2 [381, 2] 1 0,
  mkRef [381, 2] 2 [381, 2] 1 0,
  mkRef [381, 2] 3 [381, 2] 2 0,
  mkRef [381, 3] 1 [381, 2] 2 0,
  mkRef [381, 3] 2 [381, 3] 1 0,
  mkRef [381, 3] 3 [381, 2] 2 0,
  mkRef [381, 3] 4 [381, 3] 3 0,
  mkRef [381, 4] 2 [381, 4] 1 0,
  mkRef [381, 7] 2 [381, 7] 1 0,
  mkRef [381, 8] 2 [381, 8] 1 0,
  mkRef [385] 2 [385] 1 0,
  mkRef [385] 3 [385] 2 0,
  mkRef [385] 4 [385] 3 0,
  mkRef [387] 2 [387] 1 0,
  mkRef [388] 1 [387] 2 0,
  mkRef [389] 2 [389] 1 0,
  mkRef [391] 4 [391] 3 0,
  mkRef [394] 2 [394] 1 0,
  mkRef [397] 1 [398] 1 0,
  mkRef [397] 1 [383] 0 0,
  mkRef [398] 1 [397] 0 0,
  mkRef [398] 2 [398] 1 0,
  mkRef [398] 2 [398] 1 0,
  mkRef [398] 2 [383] 2 1,
  mkRef [398] 3 [398] 2 0,
  mkRef [399] 1 [109, 2] 1 0,
  mkRef [403] 1 [404] 0 0,
  mkRef [403] 2 [403] 1 0,
  mkRef [404] 1 [403] 1 0,
  mkRef [404] 2 [404] 1 0,
  mkRef [405] 2 [405] 1 0,
]

def relativeDanglingRefs : List Ref := [
]

theorem relative_refs_ok : relativeRefs.all refOk = true := by native_decide
theorem relative_dangling_refs_not_ok : relativeDanglingRefs.all (fun r => !(refOk r)) = true := by native_decide
theorem relative_refs_count : relativeRefs.length = 456 := by native_decide
theorem relative_dangling_refs_count : relativeDanglingRefs.length = 0 := by native_decide

-- 外部参照: 刑事訴訟法 (昭和二十三年法律第百三十一号)
def keisoArticles : List ArticleId := [aid [1], aid [2], aid [3], aid [4], aid [5], aid [6], aid [7], aid [8], aid [9], aid [10], aid [11], aid [12], aid [13], aid [14], aid [15], aid [16], aid [17], aid [18], aid [19], aid [20], aid [21], aid [22], aid [23], aid [24], aid [25], aid [26], aid [27], aid [28], aid [29], aid [30], aid [31], aid [31, 2], aid [32], aid [33], aid [34], aid [35], aid [36], aid [36, 2], aid [36, 3], aid [37], aid [37, 2], aid [37, 3], aid [37, 4], aid [37, 5], aid [38], aid [38, 2], aid [38, 3], aid [38, 4], aid [39], aid [40], aid [41], aid [42], aid [43], aid [44], aid [45], aid [46], aid [47], aid [48], aid [49], aid [50], aid [51], aid [52], aid [53], aid [53, 2], aid [54], aid [55], aid [56], aid [57], aid [58], aid [59], aid [60], aid [61], aid [62], aid [63], aid [64], aid [65], aid [66], aid [67], aid [68], aid [69], aid [70], aid [71], aid [72], aid [73], aid [74], aid [75], aid [76], aid [77], aid [78], aid [79], aid [80], aid [81], aid [82], aid [83], aid [84], aid [85], aid [86], aid [87], aid [88], aid [89], aid [90], aid [91], aid [92], aid [93], aid [94], aid [95], aid [95, 2], aid [95, 3], aid [95, 4], aid [96], aid [97], aid [98], aid [98, 2], aid [98, 3], aid [98, 4], aid [98, 5], aid [98, 6], aid [98, 7], aid [98, 8], aid [98, 9], aid [98, 10], aid [98, 11], aid [99], aid [100], aid [101], aid [102], aid [102, 2], aid [103], aid [104], aid [105], aid [105, 2], aid [106], aid [107], aid [108], aid [109], aid [110], aid [110, 2], aid [111], aid [111, 2], aid [112], aid [113], aid [114], aid [115], aid [116], aid [117], aid [118], aid [119], aid [120], aid [121], aid [122], aid [123], aid [123, 2], aid [124], aid [124, 2], aid [125], aid [126], aid [127], aid [128], aid [129], aid [130], aid [131], aid [132], aid [133], aid [134], aid [135], aid [136], aid [137], aid [138], aid [139], aid [140], aid [141], aid [142], aid [143], aid [143, 2], aid [144], aid [145], aid [146], aid [147], aid [148], aid [149], aid [150], aid [151], aid [152], aid [153], aid [153, 2], aid [154], aid [155], aid [156], aid [157], aid [157, 2], aid [157, 3], aid [157, 4], aid [157, 5], aid [157, 6], aid [158], aid [159], aid [160], aid [161], aid [162], aid [163], aid [164], aid [165], aid [166], aid [167], aid [167, 2], aid [168], aid [169], aid [170], aid [171], aid [172], aid [173], aid [174], aid [175], aid [176], aid [177], aid [178], aid [179], aid [180], aid [181], aid [182], aid [183], aid [184], aid [185], aid [186], aid [187], aid [187, 2], aid [188], aid [188, 2], aid [188, 3], aid [188, 4], aid [188, 5], aid [188, 6], aid [188, 7], aid [189], aid [190], aid [191], aid [192], aid [193], aid [194], aid [195], aid [196], aid [197], aid [198], aid [199], aid [200], aid [201], aid [201, 2], aid [202], aid [203], aid [204], aid [205], aid [206], aid [207], aid [207, 2], aid [207, 3], aid [208], aid [208, 2], aid [208, 3], aid [208, 4], aid [208, 5], aid [209], aid [210], aid [211], aid [212], aid [213], aid [214], aid [215], aid [216], aid [217], aid [218], aid [219], aid [220], aid [221], aid [222], aid [222, 2], aid [222, 3], aid [223], aid [224], aid [224, 2], aid [225], aid [226], aid [227], aid [228], aid [229], aid [230], aid [231], aid [232], aid [233], aid [234], aid [235], aid [236], aid [237], aid [238], aid [239], aid [240], aid [241], aid [242], aid [243], aid [244], aid [245], aid [246], aid [247], aid [248], aid [249], aid [250], aid [251], aid [252], aid [253], aid [254], aid [255], aid [256], aid [256, 2], aid [257], aid [258], aid [259], aid [260], aid [261], aid [262], aid [263], aid [264], aid [265], aid [266], aid [267], aid [267, 2], aid [268], aid [269], aid [270], aid [271], aid [271, 2], aid [271, 3], aid [271, 4], aid [271, 5], aid [271, 6], aid [271, 7], aid [271, 8], aid [272], aid [273], aid [274], aid [275], aid [276], aid [277], aid [278], aid [278, 2], aid [278, 3], aid [279], aid [280], aid [281], aid [281, 2], aid [281, 3], aid [281, 4], aid [281, 5], aid [281, 6], aid [282], aid [283], aid [284], aid [285], aid [286], aid [286, 2], aid [287], aid [288], aid [289], aid [290], aid [290, 2], aid [290, 3], aid [291], aid [291, 2], aid [291, 3], aid [292], aid [292, 2], aid [293], aid [294], aid [295], aid [296], aid [297], aid [298], aid [299], aid [299, 2], aid [299, 3], aid [299, 4], aid [299, 5], aid [299, 6], aid [299, 7], aid [300], aid [301], aid [301, 2], aid [302], aid [303], aid [304], aid [304, 2], aid [305], aid [306], aid [307], aid [307, 2], aid [307, 3], aid [308], aid [309], aid [310], aid [311], aid [312], aid [312, 2], aid [313], aid [313, 2], aid [314], aid [315], aid [315, 2], aid [316], aid [316, 2], aid [316, 3], aid [316, 4], aid [316, 5], aid [316, 6], aid [316, 7], aid [316, 8], aid [316, 9], aid [316, 10], aid [316, 11], aid [316, 12], aid [316, 13], aid [316, 14], aid [316, 15], aid [316, 16], aid [316, 17], aid [316, 18], aid [316, 19], aid [316, 20], aid [316, 21], aid [316, 22], aid [316, 23], aid [316, 24], aid [316, 25], aid [316, 26], aid [316, 27], aid [316, 28], aid [316, 29], aid [316, 30], aid [316, 31], aid [316, 32], aid [316, 33], aid [316, 34], aid [316, 35], aid [316, 36], aid [316, 37], aid [316, 38], aid [316, 39], aid [317], aid [318], aid [319], aid [320], aid [321], aid [321, 2], aid [321, 3], aid [322], aid [323], aid [324], aid [325], aid [326], aid [327], aid [328], aid [329], aid [330], aid [331], aid [332], aid [333], aid [334], aid [335], aid [336], aid [337], aid [338], aid [339], aid [340], aid [341], aid [342], aid [342, 2], aid [342, 3], aid [342, 4], aid [342, 5], aid [342, 6], aid [342, 7], aid [342, 8], aid [343], aid [343, 2], aid [343, 3], aid [344], aid [345], aid [345, 2], aid [345, 3], aid [345, 4], aid [346], aid [346, 2], aid [347], aid [348], aid [349], aid [349, 2], aid [350], aid [350, 2], aid [350, 3], aid [350, 4], aid [350, 5], aid [350, 6], aid [350, 7], aid [350, 8], aid [350, 9], aid [350, 10], aid [350, 11], aid [350, 12], aid [350, 13], aid [350, 14], aid [350, 15], aid [350, 16], aid [350, 17], aid [350, 18], aid [350, 19], aid [350, 20], aid [350, 21], aid [350, 22], aid [350, 23], aid [350, 24], aid [350, 25], aid [350, 26], aid [350, 27], aid [350, 28], aid [350, 29], aid [351], aid [352], aid [353], aid [354], aid [355], aid [356], aid [357], aid [358], aid [359], aid [360], aid [360, 2], aid [360, 3], aid [361], aid [362], aid [363], aid [364], aid [365], aid [366], aid [367], aid [372], aid [373], aid [374], aid [375], aid [376], aid [377], aid [378], aid [379], aid [380], aid [381], aid [382], aid [382, 2], aid [383], aid [384], aid [385], aid [386], aid [387], aid [388], aid [389], aid [390], aid [390, 2], aid [391], aid [392], aid [393], aid [394], aid [395], aid [396], aid [397], aid [398], aid [399], aid [400], aid [401], aid [402], aid [402, 2], aid [403], aid [403, 2], aid [403, 3], aid [403, 4], aid [404], aid [405], aid [406], aid [407], aid [408], aid [409], aid [410], aid [411], aid [412], aid [413], aid [413, 2], aid [414], aid [415], aid [416], aid [417], aid [418], aid [419], aid [420], aid [421], aid [422], aid [423], aid [424], aid [425], aid [426], aid [427], aid [428], aid [429], aid [430], aid [431], aid [432], aid [433], aid [434], aid [435], aid [436], aid [437], aid [438], aid [439], aid [440], aid [441], aid [442], aid [443], aid [444], aid [445], aid [446], aid [447], aid [448], aid [449], aid [450], aid [450, 2], aid [450, 3], aid [451], aid [452], aid [453], aid [454], aid [455], aid [456], aid [457], aid [458], aid [459], aid [460], aid [461], aid [461, 2], aid [462], aid [462, 2], aid [463], aid [463, 2], aid [464], aid [465], aid [466], aid [467], aid [468], aid [469], aid [470], aid [471], aid [472], aid [473], aid [474], aid [475], aid [476], aid [477], aid [478], aid [479], aid [479, 2], aid [480], aid [481], aid [482], aid [483], aid [483, 2], aid [484], aid [484, 2], aid [485], aid [485, 2], aid [486], aid [487], aid [488], aid [489], aid [490], aid [491], aid [492], aid [492, 2], aid [493], aid [494], aid [494, 2], aid [494, 3], aid [494, 4], aid [494, 5], aid [494, 6], aid [494, 7], aid [494, 8], aid [494, 9], aid [494, 10], aid [494, 11], aid [494, 12], aid [494, 13], aid [494, 14], aid [495], aid [496], aid [497], aid [498], aid [498, 2], aid [499], aid [499, 2], aid [500], aid [500, 2], aid [500, 3], aid [500, 4], aid [501], aid [502], aid [503], aid [504], aid [505], aid [506], aid [507], aid [508], aid [509], aid [510], aid [511], aid [511, 2], aid [512], aid [513], aid [513, 2], aid [514], aid [515], aid [516]]

def keisoParaCounts : List ParaCount := [pc [1] 1, pc [2] 3, pc [3] 2, pc [4] 1, pc [5] 2, pc [6] 1, pc [7] 1, pc [8] 2, pc [9] 2, pc [10] 2, pc [11] 2, pc [12] 2, pc [13] 1, pc [14] 2, pc [15] 1, pc [16] 1, pc [17] 2, pc [18] 1, pc [19] 3, pc [20] 1, pc [21] 2, pc [22] 1, pc [23] 4, pc [24] 2, pc [25] 1, pc [26] 2, pc [27] 2, pc [28] 1, pc [29] 3, pc [30] 2, pc [31] 2, pc [31, 2] 3, pc [32] 2, pc [33] 1, pc [34] 1, pc [35] 1, pc [36] 1, pc [36, 2] 1, pc [36, 3] 2, pc [37] 1, pc [37, 2] 2, pc [37, 3] 3, pc [37, 4] 1, pc [37, 5] 1, pc [38] 2, pc [38, 2] 1, pc [38, 3] 4, pc [38, 4] 1, pc [39] 3, pc [40] 2, pc [41] 1, pc [42] 3, pc [43] 4, pc [44] 2, pc [45] 1, pc [46] 1, pc [47] 1, pc [48] 3, pc [49] 1, pc [50] 2, pc [51] 2, pc [52] 1, pc [53] 4, pc [53, 2] 4, pc [54] 1, pc [55] 3, pc [56] 2, pc [57] 1, pc [58] 1, pc [59] 1, pc [60] 3, pc [61] 1, pc [62] 1, pc [63] 1, pc [64] 3, pc [65] 3, pc [66] 5, pc [67] 3, pc [68] 1, pc [69] 1, pc [70] 2, pc [71] 1, pc [72] 2, pc [73] 3, pc [74] 1, pc [75] 1, pc [76] 4, pc [77] 4, pc [78] 2, pc [79] 1, pc [80] 1, pc [81] 1, pc [82] 3, pc [83] 3, pc [84] 2, pc [85] 1, pc [86] 1, pc [87] 2, pc [88] 2, pc [89] 1, pc [90] 1, pc [91] 2, pc [92] 2, pc [93] 8, pc [94] 3, pc [95] 6, pc [95, 2] 1, pc [95, 3] 2, pc [95, 4] 3, pc [96] 7, pc [97] 3, pc [98] 3, pc [98, 2] 1, pc [98, 3] 1, pc [98, 4] 4, pc [98, 5] 2, pc [98, 6] 3, pc [98, 7] 2, pc [98, 8] 2, pc [98, 9] 9, pc [98, 10] 3, pc [98, 11] 1, pc [99] 3, pc [100] 3, pc [101] 1, pc [102] 2, pc [102, 2] 2, pc [103] 1, pc [104] 2, pc [105] 1, pc [105, 2] 1, pc [106] 1, pc [107] 3, pc [108] 4, pc [109] 1, pc [110] 1, pc [110, 2] 1, pc [111] 3, pc [111, 2] 1, pc [112] 2, pc [113] 3, pc [114] 2, pc [115] 1, pc [116] 2, pc [117] 1, pc [118] 1, pc [119] 1, pc [120] 3, pc [121] 3, pc [122] 1, pc [123] 4, pc [123, 2] 2, pc [124] 2, pc [124, 2] 2, pc [125] 4, pc [126] 1, pc [127] 1, pc [128] 1, pc [129] 1, pc [130] 3, pc [131] 2, pc [132] 1, pc [133] 2, pc [134] 2, pc [135] 1, pc [136] 1, pc [137] 2, pc [138] 2, pc [139] 1, pc [140] 1, pc [141] 1, pc [142] 1, pc [143] 1, pc [143, 2] 1, pc [144] 1, pc [145] 2, pc [146] 1, pc [147] 1, pc [148] 1, pc [149] 1, pc [150] 2, pc [151] 1, pc [152] 1, pc [153] 1, pc [153, 2] 1, pc [154] 1, pc [155] 2, pc [156] 2, pc [157] 3, pc [157, 2] 2, pc [157, 3] 2, pc [157, 4] 2, pc [157, 5] 2, pc [157, 6] 5, pc [158] 3, pc [159] 3, pc [160] 2, pc [161] 1, pc [162] 1, pc [163] 5, pc [164] 2, pc [165] 1, pc [166] 1, pc [167] 6, pc [167, 2] 2, pc [168] 6, pc [169] 1, pc [170] 1, pc [171] 1, pc [172] 2, pc [173] 2, pc [174] 1, pc [175] 1, pc [176] 1, pc [177] 1, pc [178] 1, pc [179] 2, pc [180] 3, pc [181] 4, pc [182] 1, pc [183] 2, pc [184] 1, pc [185] 1, pc [186] 1, pc [187] 1, pc [187, 2] 1, pc [188] 1, pc [188, 2] 4, pc [188, 3] 3, pc [188, 4] 1, pc [188, 5] 3, pc [188, 6] 2, pc [188, 7] 1, pc [189] 2, pc [190] 1, pc [191] 2, pc [192] 1, pc [193] 4, pc [194] 2, pc [195] 1, pc [196] 1, pc [197] 5, pc [198] 5, pc [199] 3, pc [200] 2, pc [201] 2, pc [201, 2] 4, pc [202] 1, pc [203] 5, pc [204] 5, pc [205] 4, pc [206] 2, pc [207] 5, pc [207, 2] 2, pc [207, 3] 5, pc [208] 2, pc [208, 2] 1, pc [208, 3] 1, pc [208, 4] 2, pc [208, 5] 1, pc [209] 1, pc [210] 2, pc [211] 1, pc [212] 2, pc [213] 1, pc [214] 1, pc [215] 2, pc [216] 1, pc [217] 1, pc [218] 9, pc [219] 4, pc [220] 4, pc [221] 1, pc [222] 12, pc [222, 2] 2, pc [222, 3] 1, pc [223] 2, pc [224] 3, pc [224, 2] 1, pc [225] 4, pc [226] 1, pc [227] 2, pc [228] 2, pc [229] 2, pc [230] 1, pc [231] 2, pc [232] 1, pc [233] 2, pc [234] 1, pc [235] 1, pc [236] 1, pc [237] 3, pc [238] 2, pc [239] 2, pc [240] 1, pc [241] 2, pc [242] 1, pc [243] 1, pc [244] 1, pc [245] 1, pc [246] 1, pc [247] 1, pc [248] 1, pc [249] 1, pc [250] 4, pc [251] 1, pc [252] 1, pc [253] 2, pc [254] 2, pc [255] 2, pc [256] 6, pc [256, 2] 1, pc [257] 1, pc [258] 1, pc [259] 1, pc [260] 1, pc [261] 1, pc [262] 2, pc [263] 2, pc [264] 1, pc [265] 2, pc [266] 1, pc [267] 1, pc [267, 2] 1, pc [268] 5, pc [269] 1, pc [270] 2, pc [271] 2, pc [271, 2] 4, pc [271, 3] 4, pc [271, 4] 5, pc [271, 5] 5, pc [271, 6] 6, pc [271, 7] 2, pc [271, 8] 6, pc [272] 2, pc [273] 3, pc [274] 1, pc [275] 1, pc [276] 3, pc [277] 1, pc [278] 1, pc [278, 2] 1, pc [278, 3] 6, pc [279] 1, pc [280] 3, pc [281] 1, pc [281, 2] 1, pc [281, 3] 1, pc [281, 4] 2, pc [281, 5] 2, pc [281, 6] 2, pc [282] 2, pc [283] 1, pc [284] 1, pc [285] 2, pc [286] 1, pc [286, 2] 1, pc [287] 2, pc [288] 2, pc [289] 3, pc [290] 1, pc [290, 2] 4, pc [290, 3] 2, pc [291] 5, pc [291, 2] 1, pc [291, 3] 1, pc [292] 1, pc [292, 2] 9, pc [293] 2, pc [294] 1, pc [295] 6, pc [296] 1, pc [297] 3, pc [298] 2, pc [299] 2, pc [299, 2] 1, pc [299, 3] 1, pc [299, 4] 11, pc [299, 5] 6, pc [299, 6] 6, pc [299, 7] 3, pc [300] 1, pc [301] 1, pc [301, 2] 4, pc [302] 1, pc [303] 1, pc [304] 3, pc [304, 2] 1, pc [305] 6, pc [306] 2, pc [307] 1, pc [307, 2] 3, pc [307, 3] 1, pc [308] 1, pc [309] 3, pc [310] 1, pc [311] 3, pc [312] 7, pc [312, 2] 4, pc [313] 2, pc [313, 2] 2, pc [314] 4, pc [315] 1, pc [315, 2] 1, pc [316] 1, pc [316, 2] 3, pc [316, 3] 2, pc [316, 4] 2, pc [316, 5] 1, pc [316, 6] 3, pc [316, 7] 1, pc [316, 8] 2, pc [316, 9] 3, pc [316, 10] 1, pc [316, 11] 1, pc [316, 12] 2, pc [316, 13] 4, pc [316, 14] 5, pc [316, 15] 3, pc [316, 16] 2, pc [316, 17] 3, pc [316, 18] 1, pc [316, 19] 2, pc [316, 20] 2, pc [316, 21] 4, pc [316, 22] 5, pc [316, 23] 3, pc [316, 24] 1, pc [316, 25] 3, pc [316, 26] 3, pc [316, 27] 3, pc [316, 28] 2, pc [316, 29] 1, pc [316, 30] 1, pc [316, 31] 2, pc [316, 32] 2, pc [316, 33] 3, pc [316, 34] 5, pc [316, 35] 1, pc [316, 36] 3, pc [316, 37] 3, pc [316, 38] 4, pc [316, 39] 5, pc [317] 1, pc [318] 1, pc [319] 3, pc [320] 2, pc [321] 4, pc [321, 2] 3, pc [321, 3] 2, pc [322] 2, pc [323] 1, pc [324] 2, pc [325] 1, pc [326] 2, pc [327] 1, pc [328] 1, pc [329] 1, pc [330] 1, pc [331] 2, pc [332] 1, pc [333] 2, pc [334] 1, pc [335] 2, pc [336] 1, pc [337] 1, pc [338] 1, pc [339] 2, pc [340] 1, pc [341] 1, pc [342] 1, pc [342, 2] 1, pc [342, 3] 1, pc [342, 4] 5, pc [342, 5] 3, pc [342, 6] 2, pc [342, 7] 4, pc [342, 8] 2, pc [343] 2, pc [343, 2] 1, pc [343, 3] 1, pc [344] 2, pc [345] 1, pc [345, 2] 2, pc [345, 3] 1, pc [345, 4] 2, pc [346] 1, pc [346, 2] 1, pc [347] 4, pc [348] 3, pc [349] 3, pc [349, 2] 5, pc [350] 1, pc [350, 2] 3, pc [350, 3] 2, pc [350, 4] 1, pc [350, 5] 3, pc [350, 6] 2, pc [350, 7] 3, pc [350, 8] 1, pc [350, 9] 1, pc [350, 10] 2, pc [350, 11] 1, pc [350, 12] 2, pc [350, 13] 2, pc [350, 14] 2, pc [350, 15] 2, pc [350, 16] 6, pc [350, 17] 2, pc [350, 18] 1, pc [350, 19] 1, pc [350, 20] 2, pc [350, 21] 1, pc [350, 22] 1, pc [350, 23] 1, pc [350, 24] 2, pc [350, 25] 2, pc [350, 26] 1, pc [350, 27] 1, pc [350, 28] 1, pc [350, 29] 1, pc [351] 2, pc [352] 1, pc [353] 1, pc [354] 1, pc [355] 1, pc [356] 1, pc [357] 1, pc [358] 1, pc [359] 1, pc [360] 1, pc [360, 2] 1, pc [360, 3] 1, pc [361] 1, pc [362] 1, pc [363] 2, pc [364] 1, pc [365] 1, pc [366] 2, pc [367] 1, pc [372] 1, pc [373] 1, pc [374] 1, pc [375] 1, pc [376] 2, pc [377] 1, pc [378] 1, pc [379] 1, pc [380] 1, pc [381] 1, pc [382] 1, pc [382, 2] 3, pc [383] 1, pc [384] 1, pc [385] 2, pc [386] 2, pc [387] 1, pc [388] 1, pc [389] 1, pc [390] 1, pc [390, 2] 1, pc [391] 1, pc [392] 2, pc [393] 4, pc [394] 1, pc [395] 1, pc [396] 1, pc [397] 2, pc [398] 1, pc [399] 1, pc [400] 1, pc [401] 1, pc [402] 1, pc [402, 2] 2, pc [403] 2, pc [403, 2] 2, pc [403, 3] 3, pc [403, 4] 2, pc [404] 1, pc [405] 1, pc [406] 1, pc [407] 1, pc [408] 1, pc [409] 1, pc [410] 2, pc [411] 1, pc [412] 1, pc [413] 1, pc [413, 2] 1, pc [414] 1, pc [415] 3, pc [416] 1, pc [417] 2, pc [418] 1, pc [419] 1, pc [420] 3, pc [421] 1, pc [422] 1, pc [423] 2, pc [424] 2, pc [425] 1, pc [426] 2, pc [427] 1, pc [428] 3, pc [429] 6, pc [430] 3, pc [431] 1, pc [432] 1, pc [433] 2, pc [434] 1, pc [435] 1, pc [436] 3, pc [437] 1, pc [438] 1, pc [439] 2, pc [440] 2, pc [441] 1, pc [442] 2, pc [443] 2, pc [444] 1, pc [445] 1, pc [446] 1, pc [447] 2, pc [448] 3, pc [449] 2, pc [450] 1, pc [450, 2] 3, pc [450, 3] 2, pc [451] 4, pc [452] 1, pc [453] 1, pc [454] 1, pc [455] 1, pc [456] 1, pc [457] 1, pc [458] 1, pc [459] 1, pc [460] 2, pc [461] 1, pc [461, 2] 2, pc [462] 2, pc [462, 2] 2, pc [463] 6, pc [463, 2] 3, pc [464] 1, pc [465] 2, pc [466] 1, pc [467] 1, pc [468] 6, pc [469] 2, pc [470] 1, pc [471] 1, pc [472] 2, pc [473] 1, pc [474] 1, pc [475] 2, pc [476] 1, pc [477] 2, pc [478] 1, pc [479] 4, pc [479, 2] 1, pc [480] 1, pc [481] 2, pc [482] 1, pc [483] 1, pc [483, 2] 1, pc [484] 1, pc [484, 2] 1, pc [485] 1, pc [485, 2] 1, pc [486] 2, pc [487] 1, pc [488] 1, pc [489] 1, pc [490] 2, pc [491] 1, pc [492] 1, pc [492, 2] 1, pc [493] 2, pc [494] 2, pc [494, 2] 1, pc [494, 3] 1, pc [494, 4] 1, pc [494, 5] 1, pc [494, 6] 1, pc [494, 7] 2, pc [494, 8] 2, pc [494, 9] 1, pc [494, 10] 2, pc [494, 11] 1, pc [494, 12] 3, pc [494, 13] 1, pc [494, 14] 1, pc [495] 4, pc [496] 1, pc [497] 2, pc [498] 2, pc [498, 2] 3, pc [499] 4, pc [499, 2] 2, pc [500] 2, pc [500, 2] 1, pc [500, 3] 2, pc [500, 4] 1, pc [501] 1, pc [502] 1, pc [503] 2, pc [504] 1, pc [505] 1, pc [506] 1, pc [507] 1, pc [508] 2, pc [509] 5, pc [510] 3, pc [511] 3, pc [511, 2] 2, pc [512] 1, pc [513] 13, pc [513, 2] 2, pc [514] 1, pc [515] 4, pc [516] 1]

def keisoItemCounts : List ItemCount := [ic [9] 1 3, ic [15] 1 2, ic [17] 1 2, ic [20] 1 7, ic [37] 1 5, ic [38, 3] 1 5, ic [58] 1 2, ic [60] 1 3, ic [89] 1 6, ic [95, 4] 1 2, ic [96] 1 6, ic [98, 4] 4 2, ic [98, 8] 1 3, ic [98, 9] 2 2, ic [102, 2] 1 2, ic [104] 1 2, ic [110, 2] 1 2, ic [117] 1 2, ic [123] 3 2, ic [145] 1 2, ic [147] 1 3, ic [157, 2] 1 2, ic [157, 6] 1 3, ic [157, 6] 2 8, ic [188, 3] 1 2, ic [188, 6] 1 2, ic [201, 2] 1 2, ic [207, 3] 1 2, ic [212] 2 4, ic [220] 1 2, ic [222] 11 3, ic [250] 1 3, ic [250] 2 7, ic [250] 3 3, ic [256] 2 3, ic [266] 1 2, ic [271, 2] 1 2, ic [271, 5] 1 2, ic [271, 5] 2 2, ic [271, 8] 1 5, ic [281, 4] 1 2, ic [290, 2] 1 3, ic [290, 3] 1 2, ic [299, 5] 1 3, ic [299, 5] 2 5, ic [301, 2] 1 3, ic [301, 2] 4 4, ic [316, 5] 1 13, ic [316, 14] 1 2, ic [316, 14] 3 3, ic [316, 14] 4 3, ic [316, 15] 1 9, ic [316, 15] 3 2, ic [316, 18] 1 2, ic [316, 20] 2 2, ic [316, 33] 1 5, ic [321] 1 3, ic [321, 3] 1 2, ic [323] 1 3, ic [337] 1 4, ic [338] 1 4, ic [339] 1 5, ic [342, 7] 2 2, ic [342, 8] 1 3, ic [350, 2] 1 2, ic [350, 2] 2 5, ic [350, 10] 1 3, ic [350, 12] 2 3, ic [350, 22] 1 4, ic [350, 25] 1 4, ic [377] 1 3, ic [378] 1 4, ic [383] 1 2, ic [386] 1 3, ic [402, 2] 1 3, ic [402, 2] 2 2, ic [403, 3] 1 2, ic [403, 4] 1 2, ic [405] 1 3, ic [411] 1 5, ic [429] 1 5, ic [435] 1 7, ic [436] 1 2, ic [439] 1 4, ic [450, 2] 3 2, ic [451] 2 2, ic [458] 1 2, ic [482] 1 8, ic [485, 2] 1 3, ic [494, 5] 1 4, ic [494, 14] 1 4, ic [495] 2 2, ic [500, 4] 1 3]

def keisoRefs : List Ref := [
  mkRef [189] 3 [511] 0 0,
  mkRef [189] 3 [511, 2] 0 0,
  mkRef [189] 3 [513] 7 0,
  mkRef [189] 3 [513] 1 0,
]

def keisoDanglingRefs : List Ref := [
]

def keisoRefsOk : Bool := keisoRefs.all (refOkIn keisoArticles keisoParaCounts keisoItemCounts)

theorem keiso_refs_ok : keisoRefsOk = true := by native_decide
theorem keiso_dangling_refs_not_ok : keisoDanglingRefs.all (fun r => !(refOkIn keisoArticles keisoParaCounts keisoItemCounts r)) = true := by native_decide
theorem keiso_refs_count : keisoRefs.length = 4 := by native_decide

-- 外部参照: 地方自治法 (昭和二十二年法律第六十七号)
def law_322ac0000000067Articles : List ArticleId := [aid [1], aid [1, 2], aid [1, 3], aid [2], aid [3], aid [4], aid [4, 2], aid [5], aid [6], aid [6, 2], aid [7], aid [7, 2], aid [8], aid [8, 2], aid [9], aid [9, 2], aid [9, 3], aid [9, 4], aid [9, 5], aid [10], aid [11], aid [12], aid [13], aid [13, 2], aid [14], aid [15], aid [16], aid [17], aid [18], aid [19], aid [74], aid [74, 2], aid [74, 3], aid [74, 4], aid [75], aid [76], aid [77], aid [78], aid [79], aid [80], aid [81], aid [82], aid [83], aid [84], aid [85], aid [86], aid [87], aid [88], aid [89], aid [90], aid [91], aid [92], aid [92, 2], aid [93], aid [94], aid [95], aid [96], aid [97], aid [98], aid [99], aid [100], aid [100, 2], aid [101], aid [102], aid [102, 2], aid [103], aid [104], aid [105], aid [105, 2], aid [106], aid [107], aid [108], aid [109], aid [112], aid [113], aid [114], aid [115], aid [115, 2], aid [115, 3], aid [116], aid [117], aid [118], aid [119], aid [120], aid [121], aid [122], aid [123], aid [124], aid [125], aid [126], aid [127], aid [128], aid [129], aid [130], aid [131], aid [132], aid [133], aid [134], aid [135], aid [136], aid [137], aid [138], aid [138, 2], aid [138, 2, 2], aid [138, 3], aid [138, 4], aid [139], aid [140], aid [141], aid [142], aid [143], aid [144], aid [145], aid [147], aid [148], aid [149], aid [150], aid [152], aid [153], aid [154], aid [154, 2], aid [155], aid [156], aid [157], aid [158], aid [159], aid [160], aid [161], aid [162], aid [163], aid [164], aid [165], aid [166], aid [167], aid [168], aid [169], aid [170], aid [171], aid [172], aid [174], aid [175], aid [176], aid [177], aid [178], aid [179], aid [180], aid [180, 2], aid [180, 3], aid [180, 4], aid [180, 5], aid [180, 6], aid [180, 7], aid [180, 8], aid [180, 9], aid [181], aid [182], aid [183], aid [184], aid [184, 2], aid [185], aid [185, 2], aid [186], aid [187], aid [188], aid [189], aid [190], aid [191], aid [192], aid [193], aid [194], aid [195], aid [196], aid [197], aid [197, 2], aid [198], aid [198, 2], aid [198, 3], aid [198, 4], aid [199], aid [199, 2], aid [199, 3], aid [200], aid [200, 2], aid [201], aid [202], aid [202, 2], aid [202, 3], aid [202, 4], aid [202, 5], aid [202, 6], aid [202, 7], aid [202, 8], aid [202, 9], aid [203], aid [203, 2], aid [204], aid [204, 2], aid [205], aid [206], aid [207], aid [208], aid [209], aid [210], aid [211], aid [212], aid [213], aid [214], aid [215], aid [216], aid [217], aid [218], aid [219], aid [220], aid [221], aid [222], aid [223], aid [224], aid [225], aid [226], aid [227], aid [228], aid [229], aid [230], aid [231], aid [231, 2], aid [231, 2, 2], aid [231, 2, 3], aid [231, 2, 4], aid [231, 2, 5], aid [231, 2, 6], aid [231, 2, 7], aid [231, 3], aid [231, 4], aid [232], aid [232, 2], aid [232, 3], aid [232, 4], aid [232, 5], aid [232, 6], aid [233], aid [233, 2], aid [234], aid [234, 2], aid [234, 3], aid [235], aid [235, 2], aid [235, 3], aid [235, 4], aid [235, 5], aid [236], aid [237], aid [238], aid [238, 2], aid [238, 3], aid [238, 4], aid [238, 5], aid [238, 6], aid [238, 7], aid [239], aid [240], aid [241], aid [242], aid [242, 2], aid [242, 3], aid [243], aid [243, 2], aid [243, 2, 2], aid [243, 2, 3], aid [243, 2, 4], aid [243, 2, 5], aid [243, 2, 6], aid [243, 2, 7], aid [243, 2, 8], aid [243, 2, 9], aid [243, 3], aid [243, 4], aid [243, 5], aid [244], aid [244, 2], aid [244, 3], aid [244, 4], aid [244, 5], aid [244, 6], aid [245], aid [245, 2], aid [245, 3], aid [245, 4], aid [245, 5], aid [245, 6], aid [245, 7], aid [245, 8], aid [245, 9], aid [246], aid [247], aid [248], aid [249], aid [250], aid [250, 2], aid [250, 3], aid [250, 4], aid [250, 5], aid [250, 6], aid [250, 7], aid [250, 8], aid [250, 9], aid [250, 10], aid [250, 11], aid [250, 12], aid [250, 13], aid [250, 14], aid [250, 15], aid [250, 16], aid [250, 17], aid [250, 18], aid [250, 19], aid [250, 20], aid [251], aid [251, 2], aid [251, 3], aid [251, 3, 2], aid [251, 4], aid [251, 5], aid [251, 6], aid [251, 7], aid [252], aid [252, 2], aid [252, 2, 2], aid [252, 3], aid [252, 4], aid [252, 5], aid [252, 6], aid [252, 6, 2], aid [252, 7], aid [252, 7, 2], aid [252, 8], aid [252, 9], aid [252, 10], aid [252, 11], aid [252, 12], aid [252, 13], aid [252, 14], aid [252, 15], aid [252, 16], aid [252, 16, 2], aid [252, 16, 3], aid [252, 16, 4], aid [252, 17], aid [252, 17, 2], aid [252, 17, 3], aid [252, 17, 4], aid [252, 17, 5], aid [252, 17, 6], aid [252, 17, 7], aid [252, 17, 8], aid [252, 17, 9], aid [252, 17, 10], aid [252, 18], aid [252, 18, 2], aid [252, 19], aid [252, 20], aid [252, 20, 2], aid [252, 21], aid [252, 21, 2], aid [252, 21, 3], aid [252, 21, 4], aid [252, 21, 5], aid [252, 22], aid [252, 24], aid [252, 25], aid [252, 26], aid [252, 26, 2], aid [252, 26, 3], aid [252, 26, 4], aid [252, 26, 5], aid [252, 26, 6], aid [252, 26, 7], aid [252, 26, 8], aid [252, 26, 9], aid [252, 26, 10], aid [252, 27], aid [252, 28], aid [252, 29], aid [252, 30], aid [252, 31], aid [252, 32], aid [252, 33], aid [252, 34], aid [252, 35], aid [252, 36], aid [252, 37], aid [252, 38], aid [252, 39], aid [252, 40], aid [252, 41], aid [252, 42], aid [252, 43], aid [252, 44], aid [252, 45], aid [252, 46], aid [253], aid [254], aid [255], aid [255, 2], aid [255, 3], aid [255, 4], aid [255, 5], aid [256], aid [257], aid [258], aid [259], aid [260], aid [260, 2], aid [260, 3], aid [260, 4], aid [260, 5], aid [260, 6], aid [260, 7], aid [260, 8], aid [260, 9], aid [260, 10], aid [260, 11], aid [260, 12], aid [260, 13], aid [260, 14], aid [260, 15], aid [260, 16], aid [260, 17], aid [260, 18], aid [260, 19], aid [260, 19, 2], aid [260, 20], aid [260, 21], aid [260, 22], aid [260, 23], aid [260, 24], aid [260, 25], aid [260, 26], aid [260, 27], aid [260, 28], aid [260, 29], aid [260, 30], aid [260, 31], aid [260, 32], aid [260, 33], aid [260, 34], aid [260, 35], aid [260, 36], aid [260, 37], aid [260, 38], aid [260, 39], aid [260, 40], aid [260, 41], aid [260, 42], aid [260, 43], aid [260, 44], aid [260, 45], aid [260, 46], aid [260, 47], aid [260, 48], aid [260, 49], aid [261], aid [262], aid [263], aid [263, 2], aid [263, 3], aid [281], aid [281, 2], aid [281, 3], aid [281, 4], aid [281, 5], aid [281, 6], aid [282], aid [282, 2], aid [283], aid [284], aid [285], aid [285, 2], aid [286], aid [286, 2], aid [287], aid [287, 2], aid [287, 3], aid [287, 4], aid [288], aid [289], aid [290], aid [291], aid [291, 2], aid [291, 3], aid [291, 4], aid [291, 5], aid [291, 6], aid [291, 7], aid [291, 8], aid [291, 9], aid [291, 10], aid [291, 11], aid [291, 12], aid [291, 13], aid [292], aid [293], aid [293, 2], aid [294], aid [295], aid [296], aid [296, 2], aid [296, 3], aid [296, 4], aid [296, 5], aid [296, 6], aid [297], aid [298], aid [299]]

def law_322ac0000000067ParaCounts : List ParaCount := [pc [1] 1, pc [1, 2] 2, pc [1, 3] 3, pc [2] 17, pc [3] 7, pc [4] 3, pc [4, 2] 4, pc [5] 2, pc [6] 4, pc [6, 2] 5, pc [7] 8, pc [7, 2] 3, pc [8] 3, pc [8, 2] 6, pc [9] 11, pc [9, 2] 6, pc [9, 3] 6, pc [9, 4] 1, pc [9, 5] 2, pc [10] 2, pc [11] 1, pc [12] 2, pc [13] 3, pc [13, 2] 1, pc [14] 3, pc [15] 2, pc [16] 5, pc [17] 1, pc [18] 1, pc [19] 3, pc [74] 9, pc [74, 2] 13, pc [74, 3] 4, pc [74, 4] 6, pc [75] 6, pc [76] 4, pc [77] 1, pc [78] 1, pc [79] 1, pc [80] 4, pc [81] 2, pc [82] 2, pc [83] 1, pc [84] 1, pc [85] 2, pc [86] 4, pc [87] 2, pc [88] 2, pc [89] 3, pc [90] 7, pc [91] 8, pc [92] 2, pc [92, 2] 1, pc [93] 2, pc [94] 1, pc [95] 1, pc [96] 2, pc [97] 2, pc [98] 2, pc [99] 1, pc [100] 20, pc [100, 2] 1, pc [101] 8, pc [102] 7, pc [102, 2] 8, pc [103] 2, pc [104] 1, pc [105] 1, pc [105, 2] 1, pc [106] 3, pc [107] 1, pc [108] 1, pc [109] 9, pc [112] 3, pc [113] 1, pc [114] 2, pc [115] 2, pc [115, 2] 2, pc [115, 3] 1, pc [116] 2, pc [117] 1, pc [118] 6, pc [119] 1, pc [120] 1, pc [121] 2, pc [122] 1, pc [123] 4, pc [124] 1, pc [125] 1, pc [126] 1, pc [127] 3, pc [128] 1, pc [129] 2, pc [130] 3, pc [131] 1, pc [132] 1, pc [133] 1, pc [134] 2, pc [135] 3, pc [136] 1, pc [137] 1, pc [138] 8, pc [138, 2] 4, pc [138, 2, 2] 1, pc [138, 3] 3, pc [138, 4] 3, pc [139] 2, pc [140] 2, pc [141] 2, pc [142] 1, pc [143] 4, pc [144] 1, pc [145] 1, pc [147] 1, pc [148] 1, pc [149] 1, pc [150] 9, pc [152] 3, pc [153] 2, pc [154] 1, pc [154, 2] 1, pc [155] 3, pc [156] 5, pc [157] 4, pc [158] 2, pc [159] 2, pc [160] 1, pc [161] 2, pc [162] 1, pc [163] 1, pc [164] 2, pc [165] 2, pc [166] 3, pc [167] 3, pc [168] 2, pc [169] 2, pc [170] 3, pc [171] 5, pc [172] 4, pc [174] 4, pc [175] 2, pc [176] 8, pc [177] 3, pc [178] 3, pc [179] 4, pc [180] 2, pc [180, 2] 1, pc [180, 3] 1, pc [180, 4] 2, pc [180, 5] 8, pc [180, 6] 1, pc [180, 7] 1, pc [180, 8] 1, pc [180, 9] 2, pc [181] 2, pc [182] 8, pc [183] 4, pc [184] 2, pc [184, 2] 2, pc [185] 2, pc [185, 2] 1, pc [186] 1, pc [187] 3, pc [188] 1, pc [189] 3, pc [190] 1, pc [191] 3, pc [192] 1, pc [193] 1, pc [194] 1, pc [195] 2, pc [196] 6, pc [197] 1, pc [197, 2] 2, pc [198] 1, pc [198, 2] 2, pc [198, 3] 2, pc [198, 4] 5, pc [199] 15, pc [199, 2] 1, pc [199, 3] 4, pc [200] 7, pc [200, 2] 4, pc [201] 1, pc [202] 1, pc [202, 2] 5, pc [202, 3] 3, pc [202, 4] 4, pc [202, 5] 5, pc [202, 6] 5, pc [202, 7] 3, pc [202, 8] 1, pc [202, 9] 1, pc [203] 4, pc [203, 2] 5, pc [204] 3, pc [204, 2] 1, pc [205] 1, pc [206] 4, pc [207] 1, pc [208] 2, pc [209] 2, pc [210] 1, pc [211] 2, pc [212] 2, pc [213] 2, pc [214] 1, pc [215] 1, pc [216] 1, pc [217] 2, pc [218] 4, pc [219] 2, pc [220] 3, pc [221] 3, pc [222] 2, pc [223] 1, pc [224] 1, pc [225] 1, pc [226] 1, pc [227] 1, pc [228] 3, pc [229] 5, pc [230] 2, pc [231] 1, pc [231, 2] 5, pc [231, 2, 2] 1, pc [231, 2, 3] 4, pc [231, 2, 4] 1, pc [231, 2, 5] 3, pc [231, 2, 6] 5, pc [231, 2, 7] 2, pc [231, 3] 12, pc [231, 4] 9, pc [232] 2, pc [232, 2] 1, pc [232, 3] 1, pc [232, 4] 2, pc [232, 5] 2, pc [232, 6] 2, pc [233] 7, pc [233, 2] 1, pc [234] 6, pc [234, 2] 2, pc [234, 3] 1, pc [235] 2, pc [235, 2] 3, pc [235, 3] 3, pc [235, 4] 3, pc [235, 5] 1, pc [236] 4, pc [237] 3, pc [238] 4, pc [238, 2] 3, pc [238, 3] 2, pc [238, 4] 9, pc [238, 5] 9, pc [238, 6] 2, pc [238, 7] 4, pc [239] 5, pc [240] 4, pc [241] 8, pc [242] 11, pc [242, 2] 12, pc [242, 3] 5, pc [243] 1, pc [243, 2] 10, pc [243, 2, 2] 5, pc [243, 2, 3] 2, pc [243, 2, 4] 4, pc [243, 2, 5] 3, pc [243, 2, 6] 3, pc [243, 2, 7] 9, pc [243, 2, 8] 3, pc [243, 2, 9] 14, pc [243, 3] 3, pc [243, 4] 1, pc [243, 5] 1, pc [244] 3, pc [244, 2] 11, pc [244, 3] 3, pc [244, 4] 4, pc [244, 5] 2, pc [244, 6] 4, pc [245] 1, pc [245, 2] 1, pc [245, 3] 6, pc [245, 4] 3, pc [245, 5] 5, pc [245, 6] 1, pc [245, 7] 4, pc [245, 8] 15, pc [245, 9] 5, pc [246] 1, pc [247] 3, pc [248] 1, pc [249] 2, pc [250] 2, pc [250, 2] 3, pc [250, 3] 2, pc [250, 4] 1, pc [250, 5] 1, pc [250, 6] 2, pc [250, 7] 2, pc [250, 8] 2, pc [250, 9] 17, pc [250, 10] 3, pc [250, 11] 4, pc [250, 12] 1, pc [250, 13] 7, pc [250, 14] 5, pc [250, 15] 2, pc [250, 16] 2, pc [250, 17] 2, pc [250, 18] 2, pc [250, 19] 2, pc [250, 20] 1, pc [251] 6, pc [251, 2] 10, pc [251, 3] 15, pc [251, 3, 2] 6, pc [251, 4] 1, pc [251, 5] 10, pc [251, 6] 6, pc [251, 7] 5, pc [252] 8, pc [252, 2] 7, pc [252, 2, 2] 6, pc [252, 3] 3, pc [252, 4] 2, pc [252, 5] 1, pc [252, 6] 1, pc [252, 6, 2] 5, pc [252, 7] 3, pc [252, 7, 2] 6, pc [252, 8] 1, pc [252, 9] 5, pc [252, 10] 1, pc [252, 11] 5, pc [252, 12] 1, pc [252, 13] 1, pc [252, 14] 3, pc [252, 15] 1, pc [252, 16] 1, pc [252, 16, 2] 3, pc [252, 16, 3] 1, pc [252, 16, 4] 1, pc [252, 17] 4, pc [252, 17, 2] 4, pc [252, 17, 3] 3, pc [252, 17, 4] 7, pc [252, 17, 5] 3, pc [252, 17, 6] 4, pc [252, 17, 7] 1, pc [252, 17, 8] 3, pc [252, 17, 9] 1, pc [252, 17, 10] 1, pc [252, 18] 4, pc [252, 18, 2] 1, pc [252, 19] 2, pc [252, 20] 11, pc [252, 20, 2] 14, pc [252, 21] 1, pc [252, 21, 2] 7, pc [252, 21, 3] 8, pc [252, 21, 4] 6, pc [252, 21, 5] 1, pc [252, 22] 2, pc [252, 24] 3, pc [252, 25] 1, pc [252, 26] 1, pc [252, 26, 2] 1, pc [252, 26, 3] 3, pc [252, 26, 4] 2, pc [252, 26, 5] 4, pc [252, 26, 6] 2, pc [252, 26, 7] 3, pc [252, 26, 8] 7, pc [252, 26, 9] 3, pc [252, 26, 10] 1, pc [252, 27] 3, pc [252, 28] 3, pc [252, 29] 1, pc [252, 30] 2, pc [252, 31] 5, pc [252, 32] 10, pc [252, 33] 2, pc [252, 34] 2, pc [252, 35] 6, pc [252, 36] 8, pc [252, 37] 5, pc [252, 38] 6, pc [252, 39] 15, pc [252, 40] 6, pc [252, 41] 6, pc [252, 42] 6, pc [252, 43] 9, pc [252, 44] 1, pc [252, 45] 1, pc [252, 46] 1, pc [253] 2, pc [254] 1, pc [255] 1, pc [255, 2] 2, pc [255, 3] 1, pc [255, 4] 1, pc [255, 5] 4, pc [256] 1, pc [257] 2, pc [258] 2, pc [259] 5, pc [260] 3, pc [260, 2] 17, pc [260, 3] 2, pc [260, 4] 2, pc [260, 5] 1, pc [260, 6] 1, pc [260, 7] 1, pc [260, 8] 1, pc [260, 9] 1, pc [260, 10] 1, pc [260, 11] 1, pc [260, 12] 1, pc [260, 13] 1, pc [260, 14] 2, pc [260, 15] 1, pc [260, 16] 1, pc [260, 17] 1, pc [260, 18] 4, pc [260, 19] 1, pc [260, 19, 2] 4, pc [260, 20] 1, pc [260, 21] 1, pc [260, 22] 2, pc [260, 23] 1, pc [260, 24] 1, pc [260, 25] 1, pc [260, 26] 1, pc [260, 27] 2, pc [260, 28] 4, pc [260, 29] 1, pc [260, 30] 4, pc [260, 31] 3, pc [260, 32] 2, pc [260, 33] 1, pc [260, 34] 1, pc [260, 35] 1, pc [260, 36] 1, pc [260, 37] 2, pc [260, 38] 1, pc [260, 39] 4, pc [260, 40] 2, pc [260, 41] 3, pc [260, 42] 1, pc [260, 43] 1, pc [260, 44] 5, pc [260, 45] 4, pc [260, 46] 5, pc [260, 47] 2, pc [260, 48] 1, pc [260, 49] 12, pc [261] 5, pc [262] 2, pc [263] 1, pc [263, 2] 3, pc [263, 3] 5, pc [281] 2, pc [281, 2] 3, pc [281, 3] 1, pc [281, 4] 12, pc [281, 5] 1, pc [281, 6] 1, pc [282] 4, pc [282, 2] 3, pc [283] 3, pc [284] 4, pc [285] 1, pc [285, 2] 3, pc [286] 2, pc [286, 2] 4, pc [287] 2, pc [287, 2] 11, pc [287, 3] 3, pc [287, 4] 1, pc [288] 1, pc [289] 1, pc [290] 1, pc [291] 3, pc [291, 2] 5, pc [291, 3] 8, pc [291, 4] 4, pc [291, 5] 2, pc [291, 6] 8, pc [291, 7] 6, pc [291, 8] 3, pc [291, 9] 2, pc [291, 10] 4, pc [291, 11] 1, pc [291, 12] 4, pc [291, 13] 1, pc [292] 1, pc [293] 1, pc [293, 2] 1, pc [294] 3, pc [295] 4, pc [296] 3, pc [296, 2] 4, pc [296, 3] 3, pc [296, 4] 2, pc [296, 5] 3, pc [296, 6] 3, pc [297] 1, pc [298] 3, pc [299] 1]

def law_322ac0000000067ItemCounts : List ItemCount := [ic [2] 9 2, ic [4, 2] 2 3, ic [8] 1 4, ic [74] 6 3, ic [74, 3] 1 2, ic [74, 4] 1 3, ic [74, 4] 5 2, ic [96] 1 15, ic [109] 3 3, ic [135] 1 4, ic [149] 1 9, ic [150] 1 2, ic [150] 2 2, ic [170] 2 7, ic [177] 1 2, ic [180, 5] 1 4, ic [180, 5] 2 5, ic [180, 5] 3 2, ic [180, 6] 1 4, ic [202, 7] 1 3, ic [215] 1 7, ic [231, 2, 2] 1 2, ic [231, 2, 7] 1 4, ic [238] 1 8, ic [238] 2 6, ic [238, 4] 2 6, ic [239] 1 3, ic [240] 4 8, ic [242, 2] 1 4, ic [242, 2] 2 4, ic [243, 2, 3] 1 4, ic [243, 2, 5] 1 2, ic [243, 2, 7] 2 2, ic [243, 2, 9] 1 4, ic [245] 1 3, ic [245, 5] 2 3, ic [245, 6] 1 3, ic [245, 7] 2 3, ic [245, 9] 2 3, ic [247] 2 2, ic [250, 9] 9 2, ic [250, 13] 1 4, ic [250, 16] 1 4, ic [251] 4 9, ic [251, 3] 1 2, ic [251, 3] 4 3, ic [251, 3] 15 7, ic [251, 5] 1 4, ic [251, 5] 2 4, ic [251, 6] 1 4, ic [251, 6] 2 4, ic [251, 7] 1 2, ic [251, 7] 2 3, ic [252] 1 2, ic [252] 3 2, ic [252] 5 3, ic [252, 4] 1 5, ic [252, 4] 2 5, ic [252, 8] 1 5, ic [252, 9] 1 2, ic [252, 9] 2 2, ic [252, 9] 3 2, ic [252, 15] 1 4, ic [252, 16, 3] 1 4, ic [252, 19] 1 20, ic [252, 20, 2] 8 4, ic [252, 21, 2] 2 2, ic [252, 21, 2] 3 7, ic [252, 26, 4] 1 3, ic [252, 27] 3 5, ic [252, 28] 1 3, ic [252, 28] 3 12, ic [252, 36] 1 2, ic [252, 36] 5 3, ic [252, 39] 8 4, ic [255, 2] 1 4, ic [260, 2] 2 4, ic [260, 2] 3 8, ic [260, 12] 1 4, ic [260, 20] 1 6, ic [260, 27] 1 3, ic [260, 34] 1 3, ic [260, 45] 1 2, ic [260, 46] 1 4, ic [260, 48] 1 4, ic [260, 49] 2 4, ic [287] 1 7, ic [291, 4] 1 9]

def law_322ac0000000067Refs : List Ref := [
  mkRef [132, 11] 1 [153] 1 0,
]

def law_322ac0000000067DanglingRefs : List Ref := [
]

def law_322ac0000000067RefsOk : Bool := law_322ac0000000067Refs.all (refOkIn law_322ac0000000067Articles law_322ac0000000067ParaCounts law_322ac0000000067ItemCounts)

theorem law_322ac0000000067_refs_ok : law_322ac0000000067RefsOk = true := by native_decide
theorem law_322ac0000000067_dangling_refs_not_ok : law_322ac0000000067DanglingRefs.all (fun r => !(refOkIn law_322ac0000000067Articles law_322ac0000000067ParaCounts law_322ac0000000067ItemCounts r)) = true := by native_decide
theorem law_322ac0000000067_refs_count : law_322ac0000000067Refs.length = 1 := by native_decide

-- 外部参照: 国の利害に関係のある訴訟についての法務大臣の権限等に関する法律 (昭和二十二年法律第百九十四号)
def law_322ac0000000194Articles : List ArticleId := [aid [1], aid [2], aid [3], aid [4], aid [5], aid [6], aid [6, 2], aid [6, 3], aid [7], aid [8], aid [9], aid [10]]

def law_322ac0000000194ParaCounts : List ParaCount := [pc [1] 1, pc [2] 4, pc [3] 1, pc [4] 1, pc [5] 3, pc [6] 2, pc [6, 2] 5, pc [6, 3] 5, pc [7] 4, pc [8] 1, pc [9] 1, pc [10] 1]

def law_322ac0000000194ItemCounts : List ItemCount := []

def law_322ac0000000194Refs : List Ref := [
  mkRef [132, 11] 1 [2] 0 0,
  mkRef [132, 11] 1 [5] 1 0,
  mkRef [132, 11] 1 [6] 2 0,
  mkRef [132, 11] 1 [6, 2] 4 0,
  mkRef [132, 11] 1 [6, 3] 4 0,
  mkRef [132, 11] 1 [7] 3 0,
]

def law_322ac0000000194DanglingRefs : List Ref := [
]

def law_322ac0000000194RefsOk : Bool := law_322ac0000000194Refs.all (refOkIn law_322ac0000000194Articles law_322ac0000000194ParaCounts law_322ac0000000194ItemCounts)

theorem law_322ac0000000194_refs_ok : law_322ac0000000194RefsOk = true := by native_decide
theorem law_322ac0000000194_dangling_refs_not_ok : law_322ac0000000194DanglingRefs.all (fun r => !(refOkIn law_322ac0000000194Articles law_322ac0000000194ParaCounts law_322ac0000000194ItemCounts r)) = true := by native_decide
theorem law_322ac0000000194_refs_count : law_322ac0000000194Refs.length = 6 := by native_decide

-- 外部参照: 不正競争防止法 (平成五年法律第四十七号)
def law_405ac0000000047Articles : List ArticleId := [aid [1], aid [2], aid [3], aid [4], aid [5], aid [5, 2], aid [6], aid [7], aid [8], aid [9], aid [10], aid [11], aid [12], aid [13], aid [14], aid [15], aid [16], aid [17], aid [18], aid [19], aid [19, 2], aid [19, 3], aid [19, 4], aid [20], aid [21], aid [22], aid [23], aid [24], aid [25], aid [26], aid [27], aid [28], aid [29], aid [30], aid [31], aid [32], aid [33], aid [33, 2], aid [34], aid [35], aid [36], aid [37], aid [38], aid [39], aid [40]]

def law_405ac0000000047ParaCounts : List ParaCount := [pc [1] 1, pc [2] 11, pc [3] 2, pc [4] 1, pc [5] 5, pc [5, 2] 4, pc [6] 1, pc [7] 5, pc [8] 1, pc [9] 1, pc [10] 5, pc [11] 5, pc [12] 3, pc [13] 5, pc [14] 1, pc [15] 2, pc [16] 3, pc [17] 1, pc [18] 2, pc [19] 2, pc [19, 2] 2, pc [19, 3] 1, pc [19, 4] 2, pc [20] 1, pc [21] 15, pc [22] 3, pc [23] 5, pc [24] 2, pc [25] 2, pc [26] 2, pc [27] 1, pc [28] 1, pc [29] 1, pc [30] 2, pc [31] 1, pc [32] 4, pc [33] 1, pc [33, 2] 2, pc [34] 1, pc [35] 4, pc [36] 3, pc [37] 2, pc [38] 2, pc [39] 1, pc [40] 1]

def law_405ac0000000047ItemCounts : List ItemCount := [ic [2] 1 22, ic [5] 1 2, ic [5] 3 6, ic [5, 2] 3 3, ic [10] 1 2, ic [10] 2 3, ic [15] 1 2, ic [18] 2 5, ic [19] 1 10, ic [19] 2 3, ic [21] 1 5, ic [21] 2 5, ic [21] 3 7, ic [21] 4 4, ic [21] 5 3, ic [21] 13 2, ic [22] 1 3, ic [29] 1 2, ic [37] 1 6]

def law_405ac0000000047Refs : List Ref := [
  mkRef [6, 2] 1 [2] 1 0,
  mkRef [92] 1 [2] 6 0,
]

def law_405ac0000000047DanglingRefs : List Ref := [
]

def law_405ac0000000047RefsOk : Bool := law_405ac0000000047Refs.all (refOkIn law_405ac0000000047Articles law_405ac0000000047ParaCounts law_405ac0000000047ItemCounts)

theorem law_405ac0000000047_refs_ok : law_405ac0000000047RefsOk = true := by native_decide
theorem law_405ac0000000047_dangling_refs_not_ok : law_405ac0000000047DanglingRefs.all (fun r => !(refOkIn law_405ac0000000047Articles law_405ac0000000047ParaCounts law_405ac0000000047ItemCounts r)) = true := by native_decide
theorem law_405ac0000000047_refs_count : law_405ac0000000047Refs.length = 2 := by native_decide

-- 外部参照: 社債、株式等の振替に関する法律 (平成十三年法律第七十五号)
def law_413ac0000000075Articles : List ArticleId := [aid [1], aid [2], aid [3], aid [4], aid [5], aid [6], aid [6, 2], aid [7], aid [8], aid [9], aid [10], aid [11], aid [12], aid [13], aid [14], aid [15], aid [16], aid [17], aid [18], aid [19], aid [20], aid [21], aid [22], aid [23], aid [24], aid [25], aid [26], aid [27], aid [28], aid [29], aid [30], aid [31], aid [32], aid [33], aid [34], aid [35], aid [36], aid [37], aid [38], aid [39], aid [40], aid [41], aid [42], aid [43], aid [44], aid [45], aid [46], aid [47], aid [48], aid [49], aid [50], aid [51], aid [52], aid [53], aid [54], aid [55], aid [56], aid [57], aid [58], aid [59], aid [60], aid [61], aid [61, 2], aid [62], aid [63], aid [64], aid [65], aid [65, 2], aid [66], aid [67], aid [68], aid [69], aid [69, 2], aid [70], aid [70, 2], aid [70, 3], aid [71], aid [72], aid [73], aid [74], aid [75], aid [76], aid [77], aid [78], aid [79], aid [80], aid [81], aid [82], aid [83], aid [84], aid [85], aid [86], aid [86, 2], aid [86, 3], aid [86, 4], aid [87], aid [88], aid [89], aid [90], aid [91], aid [92], aid [93], aid [94], aid [95], aid [96], aid [97], aid [98], aid [99], aid [100], aid [101], aid [102], aid [103], aid [104], aid [105], aid [106], aid [107], aid [108], aid [109], aid [110], aid [111], aid [112], aid [113], aid [114], aid [115], aid [116], aid [116, 2], aid [117], aid [117, 2], aid [118], aid [119], aid [120], aid [121], aid [121, 2], aid [121, 3], aid [121, 4], aid [121, 5], aid [122], aid [122, 2], aid [123], aid [123, 2], aid [124], aid [124, 2], aid [125], aid [126], aid [127], aid [127, 2], aid [127, 3], aid [127, 4], aid [127, 5], aid [127, 6], aid [127, 7], aid [127, 8], aid [127, 8, 2], aid [127, 9], aid [127, 10], aid [127, 11], aid [127, 12], aid [127, 13], aid [127, 14], aid [127, 15], aid [127, 16], aid [127, 17], aid [127, 18], aid [127, 19], aid [127, 20], aid [127, 21], aid [127, 22], aid [127, 23], aid [127, 24], aid [127, 25], aid [127, 26], aid [127, 27], aid [127, 28], aid [127, 29], aid [127, 30], aid [127, 31], aid [127, 32], aid [128], aid [129], aid [130], aid [131], aid [132], aid [133], aid [133, 2], aid [134], aid [135], aid [136], aid [137], aid [138], aid [139], aid [140], aid [141], aid [142], aid [143], aid [144], aid [145], aid [146], aid [147], aid [148], aid [149], aid [150], aid [151], aid [152], aid [153], aid [154], aid [155], aid [156], aid [157], aid [158], aid [159], aid [159, 2], aid [160], aid [160, 2], aid [161], aid [162], aid [163], aid [164], aid [165], aid [166], aid [167], aid [168], aid [169], aid [169, 2], aid [170], aid [171], aid [172], aid [173], aid [174], aid [175], aid [176], aid [177], aid [178], aid [179], aid [180], aid [181], aid [182], aid [183], aid [184], aid [185], aid [186], aid [187], aid [188], aid [189], aid [189, 2], aid [190], aid [191], aid [192], aid [193], aid [194], aid [195], aid [196], aid [197], aid [198], aid [198, 2], aid [199], aid [200], aid [201], aid [202], aid [203], aid [204], aid [205], aid [206], aid [207], aid [208], aid [209], aid [210], aid [211], aid [212], aid [213], aid [214], aid [215], aid [216], aid [217], aid [218], aid [219], aid [220], aid [221], aid [222], aid [223], aid [223, 2], aid [224], aid [225], aid [226], aid [227], aid [228], aid [229], aid [230], aid [231], aid [232], aid [233], aid [234], aid [235], aid [236], aid [237], aid [238], aid [239], aid [240], aid [241], aid [242], aid [243], aid [244], aid [245], aid [246], aid [247], aid [247, 2], aid [247, 2, 2], aid [247, 2, 3], aid [247, 2, 4], aid [247, 2, 5], aid [247, 2, 6], aid [247, 2, 7], aid [247, 2, 8], aid [247, 3], aid [247, 4], aid [248], aid [249], aid [250], aid [251], aid [252], aid [253], aid [254], aid [255], aid [256], aid [257], aid [258], aid [259], aid [260], aid [261], aid [262], aid [263], aid [264], aid [265], aid [266], aid [267], aid [268], aid [269], aid [269, 2], aid [270], aid [271], aid [272], aid [273], aid [274], aid [275], aid [276], aid [277], aid [278], aid [279], aid [280], aid [281], aid [282], aid [283], aid [284], aid [285], aid [286], aid [287], aid [288], aid [289], aid [290], aid [291], aid [292], aid [293], aid [294], aid [295], aid [296], aid [297]]

def law_413ac0000000075ParaCounts : List ParaCount := [pc [1] 1, pc [2] 11, pc [3] 2, pc [4] 3, pc [5] 3, pc [6] 2, pc [6, 2] 1, pc [7] 1, pc [8] 1, pc [9] 2, pc [10] 2, pc [11] 2, pc [12] 3, pc [13] 3, pc [14] 1, pc [15] 1, pc [16] 2, pc [17] 1, pc [18] 2, pc [19] 1, pc [20] 3, pc [21] 1, pc [22] 2, pc [23] 1, pc [24] 5, pc [25] 6, pc [26] 1, pc [27] 6, pc [28] 1, pc [29] 6, pc [30] 1, pc [31] 7, pc [32] 1, pc [33] 1, pc [34] 4, pc [35] 1, pc [36] 4, pc [37] 1, pc [38] 3, pc [39] 1, pc [40] 1, pc [41] 3, pc [42] 1, pc [43] 3, pc [44] 2, pc [45] 2, pc [46] 1, pc [47] 3, pc [48] 1, pc [49] 1, pc [50] 1, pc [51] 3, pc [52] 1, pc [53] 1, pc [54] 1, pc [55] 2, pc [56] 1, pc [57] 1, pc [58] 1, pc [59] 4, pc [60] 6, pc [61] 1, pc [61, 2] 2, pc [62] 2, pc [63] 2, pc [64] 2, pc [65] 1, pc [65, 2] 1, pc [66] 1, pc [67] 3, pc [68] 6, pc [69] 3, pc [69, 2] 5, pc [70] 8, pc [70, 2] 3, pc [70, 3] 4, pc [71] 8, pc [72] 1, pc [73] 1, pc [74] 1, pc [75] 2, pc [76] 1, pc [77] 1, pc [78] 5, pc [79] 5, pc [80] 2, pc [81] 2, pc [82] 3, pc [83] 3, pc [84] 4, pc [85] 2, pc [86] 4, pc [86, 2] 4, pc [86, 3] 3, pc [86, 4] 1, pc [87] 2, pc [88] 1, pc [89] 2, pc [90] 3, pc [91] 6, pc [92] 3, pc [93] 7, pc [94] 7, pc [95] 8, pc [96] 7, pc [97] 1, pc [98] 1, pc [99] 1, pc [100] 2, pc [101] 1, pc [102] 1, pc [103] 5, pc [104] 5, pc [105] 2, pc [106] 2, pc [107] 6, pc [108] 5, pc [109] 3, pc [110] 3, pc [111] 3, pc [112] 1, pc [113] 1, pc [114] 2, pc [115] 1, pc [116] 1, pc [116, 2] 1, pc [117] 1, pc [117, 2] 1, pc [118] 1, pc [119] 1, pc [120] 1, pc [121] 1, pc [121, 2] 6, pc [121, 3] 6, pc [121, 4] 4, pc [121, 5] 1, pc [122] 1, pc [122, 2] 6, pc [123] 1, pc [123, 2] 1, pc [124] 1, pc [124, 2] 6, pc [125] 1, pc [126] 2, pc [127] 1, pc [127, 2] 2, pc [127, 3] 3, pc [127, 4] 6, pc [127, 5] 3, pc [127, 6] 5, pc [127, 7] 8, pc [127, 8] 3, pc [127, 8, 2] 4, pc [127, 9] 8, pc [127, 10] 4, pc [127, 11] 5, pc [127, 12] 5, pc [127, 13] 5, pc [127, 14] 5, pc [127, 15] 1, pc [127, 16] 1, pc [127, 17] 1, pc [127, 18] 2, pc [127, 19] 1, pc [127, 20] 1, pc [127, 21] 5, pc [127, 22] 5, pc [127, 23] 2, pc [127, 24] 2, pc [127, 25] 3, pc [127, 26] 1, pc [127, 27] 4, pc [127, 28] 1, pc [127, 29] 2, pc [127, 30] 1, pc [127, 31] 1, pc [127, 32] 2, pc [128] 2, pc [129] 6, pc [130] 3, pc [131] 5, pc [132] 8, pc [133] 3, pc [133, 2] 4, pc [134] 6, pc [135] 4, pc [136] 5, pc [137] 5, pc [138] 6, pc [139] 1, pc [140] 1, pc [141] 1, pc [142] 2, pc [143] 1, pc [144] 1, pc [145] 6, pc [146] 6, pc [147] 4, pc [148] 4, pc [149] 3, pc [150] 6, pc [151] 8, pc [152] 3, pc [153] 1, pc [154] 5, pc [155] 8, pc [156] 3, pc [157] 4, pc [158] 2, pc [159] 3, pc [159, 2] 2, pc [160] 5, pc [160, 2] 4, pc [161] 3, pc [162] 2, pc [163] 1, pc [164] 3, pc [165] 6, pc [166] 3, pc [167] 5, pc [168] 8, pc [169] 3, pc [169, 2] 4, pc [170] 6, pc [171] 4, pc [172] 1, pc [173] 1, pc [174] 1, pc [175] 1, pc [176] 2, pc [177] 1, pc [178] 1, pc [179] 5, pc [180] 5, pc [181] 2, pc [182] 2, pc [183] 8, pc [184] 4, pc [185] 4, pc [186] 5, pc [187] 2, pc [188] 1, pc [189] 5, pc [189, 2] 3, pc [190] 1, pc [191] 2, pc [192] 2, pc [193] 3, pc [194] 6, pc [195] 3, pc [196] 5, pc [197] 8, pc [198] 3, pc [198, 2] 4, pc [199] 8, pc [200] 4, pc [201] 1, pc [202] 6, pc [203] 6, pc [204] 1, pc [205] 1, pc [206] 1, pc [207] 2, pc [208] 1, pc [209] 1, pc [210] 6, pc [211] 5, pc [212] 2, pc [213] 2, pc [214] 3, pc [215] 8, pc [216] 5, pc [217] 4, pc [218] 5, pc [219] 2, pc [220] 1, pc [221] 2, pc [222] 6, pc [223] 5, pc [223, 2] 3, pc [224] 1, pc [225] 2, pc [226] 3, pc [227] 4, pc [228] 2, pc [229] 1, pc [230] 7, pc [231] 1, pc [232] 2, pc [233] 3, pc [234] 2, pc [235] 2, pc [236] 3, pc [237] 2, pc [238] 4, pc [239] 2, pc [240] 6, pc [241] 4, pc [242] 5, pc [243] 3, pc [244] 1, pc [245] 4, pc [246] 2, pc [247] 2, pc [247, 2] 2, pc [247, 2, 2] 4, pc [247, 2, 3] 2, pc [247, 2, 4] 6, pc [247, 2, 5] 3, pc [247, 2, 6] 1, pc [247, 2, 7] 7, pc [247, 2, 8] 1, pc [247, 3] 2, pc [247, 4] 1, pc [248] 2, pc [249] 2, pc [250] 1, pc [251] 2, pc [252] 1, pc [253] 1, pc [254] 2, pc [255] 1, pc [256] 4, pc [257] 8, pc [258] 6, pc [259] 8, pc [260] 7, pc [261] 1, pc [262] 4, pc [263] 1, pc [264] 4, pc [265] 4, pc [266] 8, pc [267] 7, pc [268] 1, pc [269] 1, pc [269, 2] 1, pc [270] 1, pc [271] 4, pc [272] 3, pc [273] 8, pc [274] 7, pc [275] 1, pc [276] 1, pc [277] 1, pc [278] 5, pc [279] 1, pc [280] 1, pc [281] 1, pc [282] 2, pc [283] 1, pc [284] 1, pc [285] 7, pc [286] 3, pc [287] 1, pc [288] 3, pc [289] 1, pc [290] 1, pc [291] 1, pc [292] 1, pc [293] 1, pc [294] 1, pc [295] 1, pc [296] 1, pc [297] 1]

def law_413ac0000000075ItemCounts : List ItemCount := [ic [2] 1 24, ic [2] 7 3, ic [2] 9 3, ic [3] 1 7, ic [4] 1 6, ic [4] 2 7, ic [11] 1 7, ic [22] 1 4, ic [23] 1 4, ic [25] 4 2, ic [27] 2 2, ic [27] 4 2, ic [29] 2 2, ic [29] 4 2, ic [31] 2 2, ic [31] 4 2, ic [40] 1 2, ic [41] 1 2, ic [44] 1 13, ic [47] 1 4, ic [56] 1 8, ic [58] 1 44, ic [66] 1 2, ic [68] 2 2, ic [68] 3 6, ic [68] 4 3, ic [68] 5 3, ic [69] 1 7, ic [69] 2 2, ic [69, 2] 1 4, ic [70] 3 4, ic [70] 4 4, ic [70] 5 4, ic [70] 7 2, ic [70, 2] 2 2, ic [71] 3 2, ic [71] 4 2, ic [71] 5 2, ic [78] 1 2, ic [79] 1 2, ic [79] 2 2, ic [79] 4 2, ic [79] 5 2, ic [80] 1 2, ic [80] 2 2, ic [81] 1 2, ic [81] 2 2, ic [86] 1 4, ic [91] 2 2, ic [91] 3 6, ic [91] 4 3, ic [91] 5 3, ic [92] 1 5, ic [92] 2 2, ic [93] 5 2, ic [93] 6 2, ic [94] 5 2, ic [94] 6 2, ic [95] 3 4, ic [95] 4 4, ic [95] 5 4, ic [95] 7 2, ic [96] 3 2, ic [96] 4 2, ic [96] 5 2, ic [103] 1 2, ic [104] 1 2, ic [104] 2 2, ic [104] 4 2, ic [104] 5 2, ic [105] 1 2, ic [105] 2 2, ic [106] 1 2, ic [106] 2 2, ic [107] 1 2, ic [108] 1 2, ic [108] 2 2, ic [108] 4 2, ic [108] 5 2, ic [109] 1 2, ic [109] 2 2, ic [109] 3 3, ic [110] 1 2, ic [110] 2 2, ic [110] 3 3, ic [121, 2] 1 4, ic [121, 2] 4 2, ic [121, 2] 5 2, ic [121, 3] 1 5, ic [121, 3] 4 3, ic [121, 3] 5 3, ic [121, 4] 1 2, ic [122, 2] 1 4, ic [122, 2] 4 2, ic [122, 2] 5 2, ic [124, 2] 1 4, ic [124, 2] 4 2, ic [124, 2] 5 2, ic [127, 4] 2 2, ic [127, 4] 3 7, ic [127, 4] 4 3, ic [127, 4] 5 3, ic [127, 5] 1 8, ic [127, 5] 2 2, ic [127, 6] 1 4, ic [127, 7] 3 4, ic [127, 7] 4 4, ic [127, 7] 5 4, ic [127, 7] 7 2, ic [127, 8] 2 2, ic [127, 9] 3 2, ic [127, 9] 4 2, ic [127, 9] 5 2, ic [127, 10] 1 2, ic [127, 11] 1 4, ic [127, 12] 1 4, ic [127, 13] 1 7, ic [127, 13] 3 2, ic [127, 14] 1 7, ic [127, 21] 1 2, ic [127, 22] 1 2, ic [127, 22] 2 2, ic [127, 22] 4 2, ic [127, 22] 5 2, ic [127, 23] 1 2, ic [127, 23] 2 2, ic [127, 24] 1 2, ic [127, 24] 2 2, ic [129] 2 2, ic [129] 3 7, ic [129] 4 3, ic [129] 5 3, ic [130] 1 9, ic [130] 2 2, ic [131] 1 4, ic [132] 3 6, ic [132] 4 5, ic [132] 5 5, ic [132] 7 3, ic [133] 2 2, ic [134] 4 2, ic [134] 5 2, ic [135] 1 2, ic [136] 1 4, ic [137] 1 4, ic [138] 1 7, ic [138] 3 2, ic [145] 1 2, ic [146] 1 2, ic [146] 2 2, ic [146] 4 2, ic [146] 5 2, ic [147] 1 2, ic [147] 3 4, ic [148] 1 2, ic [151] 1 7, ic [151] 2 3, ic [152] 3 2, ic [154] 3 4, ic [159] 3 2, ic [159, 2] 2 4, ic [162] 1 2, ic [165] 2 2, ic [165] 3 6, ic [165] 4 3, ic [165] 5 3, ic [166] 1 9, ic [166] 2 2, ic [167] 1 4, ic [168] 3 6, ic [168] 4 5, ic [168] 5 5, ic [168] 7 3, ic [169] 2 2, ic [170] 4 2, ic [170] 5 2, ic [171] 1 2, ic [179] 1 2, ic [180] 1 2, ic [180] 2 2, ic [180] 4 2, ic [180] 5 2, ic [181] 1 2, ic [182] 1 2, ic [186] 2 3, ic [194] 2 2, ic [194] 3 6, ic [194] 4 3, ic [194] 5 3, ic [195] 1 9, ic [195] 2 2, ic [196] 1 4, ic [197] 3 6, ic [197] 4 5, ic [197] 5 5, ic [197] 7 3, ic [198] 2 2, ic [199] 3 2, ic [199] 4 2, ic [199] 5 2, ic [200] 1 2, ic [202] 3 3, ic [202] 4 2, ic [202] 5 2, ic [203] 3 4, ic [203] 4 2, ic [203] 5 2, ic [210] 1 2, ic [210] 2 3, ic [211] 1 2, ic [211] 2 2, ic [211] 4 2, ic [211] 5 2, ic [212] 1 2, ic [212] 2 2, ic [213] 1 2, ic [213] 2 2, ic [218] 2 3, ic [222] 1 4, ic [222] 5 2, ic [225] 1 3, ic [230] 3 3, ic [230] 4 2, ic [230] 5 2, ic [240] 3 4, ic [240] 4 2, ic [240] 5 2, ic [241] 1 2, ic [242] 1 4, ic [247, 2, 4] 3 4, ic [247, 2, 4] 4 2, ic [247, 2, 4] 5 2, ic [247, 2, 7] 3 3, ic [247, 2, 7] 4 2, ic [247, 2, 7] 5 2, ic [276] 1 4, ic [282] 1 2, ic [289] 1 8, ic [290] 1 2, ic [291] 1 5, ic [293] 1 5, ic [294] 1 3, ic [295] 1 15, ic [296] 1 6, ic [297] 1 2]

def law_413ac0000000075Refs : List Ref := [
  mkRef [76] 1 [278] 1 0,
]

def law_413ac0000000075DanglingRefs : List Ref := [
]

def law_413ac0000000075RefsOk : Bool := law_413ac0000000075Refs.all (refOkIn law_413ac0000000075Articles law_413ac0000000075ParaCounts law_413ac0000000075ItemCounts)

theorem law_413ac0000000075_refs_ok : law_413ac0000000075RefsOk = true := by native_decide
theorem law_413ac0000000075_dangling_refs_not_ok : law_413ac0000000075DanglingRefs.all (fun r => !(refOkIn law_413ac0000000075Articles law_413ac0000000075ParaCounts law_413ac0000000075ItemCounts r)) = true := by native_decide
theorem law_413ac0000000075_refs_count : law_413ac0000000075Refs.length = 1 := by native_decide

-- 外部参照: 民間事業者による信書の送達に関する法律 (平成十四年法律第九十九号)
def law_414ac0000000099Articles : List ArticleId := [aid [1], aid [2], aid [3], aid [4], aid [5], aid [6], aid [7], aid [8], aid [9], aid [10], aid [11], aid [12], aid [13], aid [14], aid [15], aid [16], aid [17], aid [18], aid [19], aid [20], aid [21], aid [22], aid [23], aid [24], aid [25], aid [26], aid [27], aid [28], aid [29], aid [30], aid [31], aid [32], aid [33], aid [34], aid [35], aid [36], aid [37], aid [38], aid [39], aid [40], aid [41], aid [42], aid [43], aid [44], aid [45], aid [46], aid [47], aid [48], aid [49], aid [50], aid [51], aid [52]]

def law_414ac0000000099ParaCounts : List ParaCount := [pc [1] 1, pc [2] 9, pc [3] 1, pc [4] 1, pc [5] 2, pc [6] 1, pc [7] 2, pc [8] 1, pc [9] 1, pc [10] 1, pc [11] 1, pc [12] 3, pc [13] 4, pc [14] 4, pc [15] 3, pc [16] 4, pc [17] 2, pc [18] 1, pc [19] 3, pc [20] 1, pc [21] 2, pc [22] 3, pc [23] 2, pc [24] 2, pc [25] 1, pc [26] 1, pc [27] 1, pc [28] 1, pc [29] 1, pc [30] 2, pc [31] 1, pc [32] 1, pc [33] 3, pc [34] 1, pc [35] 2, pc [36] 1, pc [37] 4, pc [38] 1, pc [39] 3, pc [40] 3, pc [41] 1, pc [42] 1, pc [43] 1, pc [44] 2, pc [45] 3, pc [46] 1, pc [47] 1, pc [48] 2, pc [49] 1, pc [50] 1, pc [51] 1, pc [52] 1]

def law_414ac0000000099ItemCounts : List ItemCount := [ic [2] 4 2, ic [2] 7 3, ic [3] 1 4, ic [7] 1 3, ic [8] 1 3, ic [9] 1 4, ic [16] 2 4, ic [17] 2 2, ic [23] 2 2, ic [24] 2 2, ic [27] 1 4, ic [28] 1 2, ic [30] 1 3, ic [31] 1 3, ic [33] 2 2, ic [36] 1 3, ic [38] 1 4, ic [47] 1 10, ic [48] 1 4, ic [52] 1 2]

def law_414ac0000000099Refs : List Ref := [
  mkRef [107] 1 [2] 6 0,
  mkRef [107] 1 [2] 9 0,
  mkRef [107] 1 [2] 2 0,
]

def law_414ac0000000099DanglingRefs : List Ref := [
]

def law_414ac0000000099RefsOk : Bool := law_414ac0000000099Refs.all (refOkIn law_414ac0000000099Articles law_414ac0000000099ParaCounts law_414ac0000000099ItemCounts)

theorem law_414ac0000000099_refs_ok : law_414ac0000000099RefsOk = true := by native_decide
theorem law_414ac0000000099_dangling_refs_not_ok : law_414ac0000000099DanglingRefs.all (fun r => !(refOkIn law_414ac0000000099Articles law_414ac0000000099ParaCounts law_414ac0000000099ItemCounts r)) = true := by native_decide
theorem law_414ac0000000099_refs_count : law_414ac0000000099Refs.length = 3 := by native_decide

-- 外部参照: 知的財産基本法 (平成十四年法律第百二十二号)
def law_414ac0000000122Articles : List ArticleId := [aid [1], aid [2], aid [3], aid [4], aid [5], aid [6], aid [7], aid [8], aid [9], aid [10], aid [11], aid [12], aid [13], aid [14], aid [15], aid [16], aid [17], aid [18], aid [19], aid [20], aid [21], aid [22], aid [23], aid [24], aid [25], aid [26], aid [27], aid [28], aid [29], aid [30], aid [31], aid [32], aid [33]]

def law_414ac0000000122ParaCounts : List ParaCount := [pc [1] 1, pc [2] 3, pc [3] 1, pc [4] 1, pc [5] 1, pc [6] 1, pc [7] 3, pc [8] 2, pc [9] 1, pc [10] 1, pc [11] 1, pc [12] 1, pc [13] 1, pc [14] 2, pc [15] 1, pc [16] 2, pc [17] 1, pc [18] 2, pc [19] 2, pc [20] 1, pc [21] 1, pc [22] 1, pc [23] 7, pc [24] 1, pc [25] 1, pc [26] 1, pc [27] 2, pc [28] 2, pc [29] 2, pc [30] 2, pc [31] 1, pc [32] 1, pc [33] 1]

def law_414ac0000000122ItemCounts : List ItemCount := [ic [23] 2 4, ic [25] 1 2, ic [29] 2 2]

def law_414ac0000000122Refs : List Ref := [
  mkRef [3, 5] 3 [2] 2 0,
]

def law_414ac0000000122DanglingRefs : List Ref := [
]

def law_414ac0000000122RefsOk : Bool := law_414ac0000000122Refs.all (refOkIn law_414ac0000000122Articles law_414ac0000000122ParaCounts law_414ac0000000122ItemCounts)

theorem law_414ac0000000122_refs_ok : law_414ac0000000122RefsOk = true := by native_decide
theorem law_414ac0000000122_dangling_refs_not_ok : law_414ac0000000122DanglingRefs.all (fun r => !(refOkIn law_414ac0000000122Articles law_414ac0000000122ParaCounts law_414ac0000000122ItemCounts r)) = true := by native_decide
theorem law_414ac0000000122_refs_count : law_414ac0000000122Refs.length = 1 := by native_decide

-- 外部参照: 会社法 (平成十七年法律第八十六号)
def law_417ac0000000086Articles : List ArticleId := [aid [1], aid [2], aid [3], aid [4], aid [5], aid [6], aid [7], aid [8], aid [9], aid [10], aid [11], aid [12], aid [13], aid [14], aid [15], aid [16], aid [17], aid [18], aid [19], aid [20], aid [21], aid [22], aid [23], aid [23, 2], aid [24], aid [25], aid [26], aid [27], aid [28], aid [29], aid [30], aid [31], aid [32], aid [33], aid [34], aid [35], aid [36], aid [37], aid [38], aid [39], aid [40], aid [41], aid [42], aid [43], aid [44], aid [45], aid [46], aid [47], aid [48], aid [49], aid [50], aid [51], aid [52], aid [52, 2], aid [53], aid [54], aid [55], aid [56], aid [57], aid [58], aid [59], aid [60], aid [61], aid [62], aid [63], aid [64], aid [65], aid [66], aid [67], aid [68], aid [69], aid [70], aid [71], aid [72], aid [73], aid [74], aid [75], aid [76], aid [77], aid [78], aid [79], aid [80], aid [81], aid [82], aid [83], aid [84], aid [85], aid [86], aid [87], aid [88], aid [89], aid [90], aid [91], aid [92], aid [93], aid [94], aid [95], aid [96], aid [97], aid [98], aid [99], aid [100], aid [101], aid [102], aid [102, 2], aid [103], aid [104], aid [105], aid [106], aid [107], aid [108], aid [109], aid [110], aid [111], aid [112], aid [113], aid [114], aid [115], aid [116], aid [117], aid [118], aid [119], aid [120], aid [121], aid [122], aid [123], aid [124], aid [125], aid [126], aid [127], aid [128], aid [129], aid [130], aid [131], aid [132], aid [133], aid [134], aid [135], aid [136], aid [137], aid [138], aid [139], aid [140], aid [141], aid [142], aid [143], aid [144], aid [145], aid [146], aid [147], aid [148], aid [149], aid [150], aid [151], aid [152], aid [153], aid [154], aid [154, 2], aid [155], aid [156], aid [157], aid [158], aid [159], aid [160], aid [161], aid [162], aid [163], aid [164], aid [165], aid [166], aid [167], aid [168], aid [169], aid [170], aid [171], aid [171, 2], aid [171, 3], aid [172], aid [173], aid [173, 2], aid [174], aid [175], aid [176], aid [177], aid [178], aid [179], aid [179, 2], aid [179, 3], aid [179, 4], aid [179, 5], aid [179, 6], aid [179, 7], aid [179, 8], aid [179, 9], aid [179, 10], aid [180], aid [181], aid [182], aid [182, 2], aid [182, 3], aid [182, 4], aid [182, 5], aid [182, 6], aid [183], aid [184], aid [185], aid [186], aid [187], aid [188], aid [189], aid [190], aid [191], aid [192], aid [193], aid [194], aid [195], aid [196], aid [197], aid [198], aid [199], aid [200], aid [201], aid [202], aid [202, 2], aid [203], aid [204], aid [205], aid [206], aid [206, 2], aid [207], aid [208], aid [209], aid [210], aid [211], aid [212], aid [213], aid [213, 2], aid [213, 3], aid [214], aid [215], aid [216], aid [217], aid [218], aid [219], aid [220], aid [221], aid [222], aid [223], aid [224], aid [225], aid [226], aid [227], aid [228], aid [229], aid [230], aid [231], aid [232], aid [233], aid [234], aid [235], aid [236], aid [237], aid [238], aid [239], aid [240], aid [241], aid [242], aid [243], aid [244], aid [244, 2], aid [245], aid [246], aid [247], aid [248], aid [249], aid [250], aid [251], aid [252], aid [253], aid [254], aid [255], aid [256], aid [257], aid [258], aid [259], aid [260], aid [261], aid [262], aid [263], aid [264], aid [265], aid [266], aid [267], aid [268], aid [269], aid [270], aid [271], aid [272], aid [272, 2], aid [273], aid [274], aid [275], aid [276], aid [277], aid [278], aid [279], aid [280], aid [281], aid [282], aid [283], aid [284], aid [285], aid [286], aid [286, 2], aid [286, 3], aid [287], aid [288], aid [289], aid [290], aid [291], aid [292], aid [293], aid [294], aid [295], aid [296], aid [297], aid [298], aid [299], aid [300], aid [301], aid [302], aid [303], aid [304], aid [305], aid [306], aid [307], aid [308], aid [309], aid [310], aid [311], aid [312], aid [313], aid [314], aid [315], aid [316], aid [317], aid [318], aid [319], aid [320], aid [321], aid [322], aid [323], aid [324], aid [325], aid [325, 2], aid [325, 3], aid [325, 4], aid [325, 5], aid [325, 6], aid [325, 7], aid [326], aid [327], aid [327, 2], aid [328], aid [329], aid [330], aid [331], aid [331, 2], aid [332], aid [333], aid [334], aid [335], aid [336], aid [337], aid [338], aid [339], aid [340], aid [341], aid [342], aid [342, 2], aid [343], aid [344], aid [344, 2], aid [345], aid [346], aid [347], aid [348], aid [348, 2], aid [349], aid [350], aid [351], aid [352], aid [353], aid [354], aid [355], aid [356], aid [357], aid [358], aid [359], aid [360], aid [361], aid [362], aid [363], aid [364], aid [365], aid [366], aid [367], aid [368], aid [369], aid [370], aid [371], aid [372], aid [373], aid [374], aid [375], aid [376], aid [377], aid [378], aid [379], aid [380], aid [381], aid [382], aid [383], aid [384], aid [385], aid [386], aid [387], aid [388], aid [389], aid [390], aid [391], aid [392], aid [393], aid [394], aid [395], aid [396], aid [397], aid [398], aid [399], aid [399, 2], aid [399, 3], aid [399, 4], aid [399, 5], aid [399, 6], aid [399, 7], aid [399, 8], aid [399, 9], aid [399, 10], aid [399, 11], aid [399, 12], aid [399, 13], aid [399, 14], aid [400], aid [401], aid [402], aid [403], aid [404], aid [405], aid [406], aid [407], aid [408], aid [409], aid [410], aid [411], aid [412], aid [413], aid [414], aid [415], aid [416], aid [417], aid [418], aid [419], aid [420], aid [421], aid [422], aid [423], aid [424], aid [425], aid [426], aid [427], aid [428], aid [429], aid [430], aid [430, 2], aid [430, 3], aid [431], aid [432], aid [433], aid [434], aid [435], aid [436], aid [437], aid [438], aid [439], aid [440], aid [441], aid [442], aid [443], aid [444], aid [445], aid [446], aid [447], aid [448], aid [449], aid [450], aid [451], aid [452], aid [453], aid [454], aid [455], aid [456], aid [457], aid [458], aid [459], aid [460], aid [461], aid [462], aid [463], aid [464], aid [465], aid [466], aid [467], aid [468], aid [469], aid [470], aid [471], aid [472], aid [473], aid [474], aid [475], aid [476], aid [477], aid [478], aid [479], aid [480], aid [481], aid [482], aid [483], aid [484], aid [485], aid [486], aid [487], aid [488], aid [489], aid [490], aid [491], aid [492], aid [493], aid [494], aid [495], aid [496], aid [497], aid [498], aid [499], aid [500], aid [501], aid [502], aid [503], aid [504], aid [505], aid [506], aid [507], aid [508], aid [509], aid [510], aid [511], aid [512], aid [513], aid [514], aid [515], aid [516], aid [517], aid [518], aid [518, 2], aid [519], aid [520], aid [521], aid [522], aid [523], aid [524], aid [525], aid [526], aid [527], aid [528], aid [529], aid [530], aid [531], aid [532], aid [533], aid [534], aid [535], aid [536], aid [537], aid [538], aid [539], aid [540], aid [541], aid [542], aid [543], aid [544], aid [545], aid [546], aid [547], aid [548], aid [549], aid [550], aid [551], aid [552], aid [553], aid [554], aid [555], aid [556], aid [557], aid [558], aid [559], aid [560], aid [561], aid [562], aid [563], aid [564], aid [565], aid [566], aid [567], aid [568], aid [569], aid [570], aid [571], aid [572], aid [573], aid [574], aid [575], aid [576], aid [577], aid [578], aid [579], aid [580], aid [581], aid [582], aid [583], aid [584], aid [585], aid [586], aid [587], aid [588], aid [589], aid [590], aid [591], aid [592], aid [593], aid [594], aid [595], aid [596], aid [597], aid [598], aid [599], aid [600], aid [601], aid [602], aid [603], aid [604], aid [605], aid [606], aid [607], aid [608], aid [609], aid [610], aid [611], aid [612], aid [613], aid [614], aid [615], aid [616], aid [617], aid [618], aid [619], aid [620], aid [621], aid [622], aid [623], aid [624], aid [625], aid [626], aid [627], aid [628], aid [629], aid [630], aid [631], aid [632], aid [633], aid [634], aid [635], aid [636], aid [637], aid [638], aid [639], aid [640], aid [641], aid [642], aid [643], aid [644], aid [645], aid [646], aid [647], aid [648], aid [649], aid [650], aid [651], aid [652], aid [653], aid [654], aid [655], aid [656], aid [657], aid [658], aid [659], aid [660], aid [661], aid [662], aid [663], aid [664], aid [665], aid [666], aid [667], aid [668], aid [669], aid [670], aid [671], aid [672], aid [673], aid [674], aid [675], aid [676], aid [677], aid [678], aid [679], aid [680], aid [681], aid [682], aid [683], aid [684], aid [685], aid [686], aid [687], aid [688], aid [689], aid [690], aid [691], aid [692], aid [693], aid [694], aid [695], aid [695, 2], aid [696], aid [697], aid [698], aid [699], aid [700], aid [701], aid [702], aid [703], aid [704], aid [705], aid [706], aid [707], aid [708], aid [709], aid [710], aid [711], aid [712], aid [713], aid [714], aid [714, 2], aid [714, 3], aid [714, 4], aid [714, 5], aid [714, 6], aid [714, 7], aid [715], aid [716], aid [717], aid [718], aid [719], aid [720], aid [721], aid [722], aid [723], aid [724], aid [725], aid [726], aid [727], aid [728], aid [729], aid [730], aid [731], aid [732], aid [733], aid [734], aid [735], aid [735, 2], aid [736], aid [737], aid [738], aid [739], aid [740], aid [741], aid [742], aid [743], aid [744], aid [745], aid [746], aid [747], aid [748], aid [749], aid [750], aid [751], aid [752], aid [753], aid [754], aid [755], aid [756], aid [757], aid [758], aid [759], aid [760], aid [761], aid [762], aid [763], aid [764], aid [765], aid [766], aid [767], aid [768], aid [769], aid [770], aid [771], aid [772], aid [773], aid [774], aid [774, 2], aid [774, 3], aid [774, 4], aid [774, 5], aid [774, 6], aid [774, 7], aid [774, 8], aid [774, 9], aid [774, 10], aid [774, 11], aid [775], aid [776], aid [777], aid [778], aid [779], aid [780], aid [781], aid [782], aid [783], aid [784], aid [784, 2], aid [785], aid [786], aid [787], aid [788], aid [789], aid [790], aid [791], aid [792], aid [793], aid [794], aid [795], aid [796], aid [796, 2], aid [797], aid [798], aid [799], aid [800], aid [801], aid [802], aid [803], aid [804], aid [805], aid [805, 2], aid [806], aid [807], aid [808], aid [809], aid [810], aid [811], aid [812], aid [813], aid [814], aid [815], aid [816], aid [816, 2], aid [816, 3], aid [816, 4], aid [816, 5], aid [816, 6], aid [816, 7], aid [816, 8], aid [816, 9], aid [816, 10], aid [817], aid [818], aid [819], aid [820], aid [821], aid [822], aid [823], aid [824], aid [825], aid [826], aid [827], aid [828], aid [829], aid [830], aid [831], aid [832], aid [833], aid [834], aid [835], aid [836], aid [837], aid [838], aid [839], aid [840], aid [841], aid [842], aid [843], aid [844], aid [844, 2], aid [845], aid [846], aid [846, 2], aid [846, 3], aid [846, 4], aid [846, 5], aid [846, 6], aid [846, 7], aid [846, 8], aid [846, 9], aid [847], aid [847, 2], aid [847, 3], aid [847, 4], aid [848], aid [849], aid [849, 2], aid [850], aid [851], aid [852], aid [853], aid [854], aid [855], aid [856], aid [857], aid [858], aid [859], aid [860], aid [861], aid [862], aid [863], aid [864], aid [865], aid [866], aid [867], aid [868], aid [869], aid [870], aid [870, 2], aid [871], aid [872], aid [872, 2], aid [873], aid [874], aid [875], aid [876], aid [877], aid [878], aid [879], aid [880], aid [881], aid [882], aid [883], aid [884], aid [885], aid [886], aid [887], aid [888], aid [889], aid [890], aid [891], aid [892], aid [893], aid [894], aid [895], aid [896], aid [897], aid [898], aid [899], aid [900], aid [901], aid [902], aid [903], aid [904], aid [905], aid [906], aid [907], aid [908], aid [909], aid [910], aid [911], aid [912], aid [913], aid [914], aid [915], aid [916], aid [917], aid [918], aid [919], aid [920], aid [921], aid [922], aid [923], aid [924], aid [925], aid [926], aid [927], aid [928], aid [929], aid [933], aid [934], aid [935], aid [936], aid [937], aid [938], aid [939], aid [940], aid [941], aid [942], aid [943], aid [944], aid [945], aid [946], aid [947], aid [948], aid [949], aid [950], aid [951], aid [952], aid [953], aid [954], aid [955], aid [956], aid [957], aid [958], aid [959], aid [960], aid [961], aid [962], aid [963], aid [964], aid [965], aid [966], aid [967], aid [968], aid [969], aid [970], aid [971], aid [972], aid [973], aid [974], aid [975], aid [976], aid [977], aid [978], aid [979]]

def law_417ac0000000086ParaCounts : List ParaCount := [pc [1] 1, pc [2] 1, pc [3] 1, pc [4] 1, pc [5] 1, pc [6] 3, pc [7] 1, pc [8] 2, pc [9] 1, pc [10] 1, pc [11] 3, pc [12] 2, pc [13] 1, pc [14] 2, pc [15] 1, pc [16] 1, pc [17] 2, pc [18] 1, pc [19] 2, pc [20] 1, pc [21] 3, pc [22] 4, pc [23] 2, pc [23, 2] 3, pc [24] 2, pc [25] 2, pc [26] 2, pc [27] 1, pc [28] 1, pc [29] 1, pc [30] 2, pc [31] 4, pc [32] 2, pc [33] 11, pc [34] 2, pc [35] 1, pc [36] 3, pc [37] 3, pc [38] 4, pc [39] 5, pc [40] 5, pc [41] 3, pc [42] 1, pc [43] 5, pc [44] 5, pc [45] 2, pc [46] 3, pc [47] 3, pc [48] 3, pc [49] 1, pc [50] 2, pc [51] 2, pc [52] 3, pc [52, 2] 5, pc [53] 2, pc [54] 1, pc [55] 1, pc [56] 1, pc [57] 2, pc [58] 3, pc [59] 7, pc [60] 2, pc [61] 1, pc [62] 1, pc [63] 3, pc [64] 2, pc [65] 2, pc [66] 1, pc [67] 2, pc [68] 7, pc [69] 1, pc [70] 2, pc [71] 4, pc [72] 3, pc [73] 4, pc [74] 7, pc [75] 4, pc [76] 5, pc [77] 2, pc [78] 1, pc [79] 2, pc [80] 1, pc [81] 4, pc [82] 4, pc [83] 1, pc [84] 1, pc [85] 3, pc [86] 1, pc [87] 2, pc [88] 2, pc [89] 5, pc [90] 2, pc [91] 1, pc [92] 4, pc [93] 3, pc [94] 2, pc [95] 1, pc [96] 1, pc [97] 1, pc [98] 1, pc [99] 1, pc [100] 2, pc [101] 2, pc [102] 6, pc [102, 2] 2, pc [103] 4, pc [104] 1, pc [105] 2, pc [106] 1, pc [107] 2, pc [108] 3, pc [109] 3, pc [110] 1, pc [111] 2, pc [112] 2, pc [113] 4, pc [114] 2, pc [115] 1, pc [116] 9, pc [117] 7, pc [118] 10, pc [119] 8, pc [120] 5, pc [121] 1, pc [122] 4, pc [123] 1, pc [124] 5, pc [125] 5, pc [126] 5, pc [127] 1, pc [128] 2, pc [129] 2, pc [130] 2, pc [131] 2, pc [132] 3, pc [133] 2, pc [134] 1, pc [135] 3, pc [136] 1, pc [137] 2, pc [138] 1, pc [139] 2, pc [140] 5, pc [141] 4, pc [142] 4, pc [143] 2, pc [144] 7, pc [145] 1, pc [146] 2, pc [147] 3, pc [148] 1, pc [149] 4, pc [150] 2, pc [151] 2, pc [152] 3, pc [153] 3, pc [154] 3, pc [154, 2] 4, pc [155] 1, pc [156] 2, pc [157] 3, pc [158] 2, pc [159] 2, pc [160] 5, pc [161] 1, pc [162] 1, pc [163] 1, pc [164] 2, pc [165] 3, pc [166] 3, pc [167] 4, pc [168] 3, pc [169] 4, pc [170] 5, pc [171] 3, pc [171, 2] 2, pc [171, 3] 1, pc [172] 5, pc [173] 2, pc [173, 2] 3, pc [174] 1, pc [175] 2, pc [176] 3, pc [177] 5, pc [178] 2, pc [179] 3, pc [179, 2] 3, pc [179, 3] 4, pc [179, 4] 4, pc [179, 5] 2, pc [179, 6] 8, pc [179, 7] 2, pc [179, 8] 3, pc [179, 9] 2, pc [179, 10] 3, pc [180] 4, pc [181] 2, pc [182] 2, pc [182, 2] 2, pc [182, 3] 1, pc [182, 4] 7, pc [182, 5] 7, pc [182, 6] 3, pc [183] 2, pc [184] 2, pc [185] 1, pc [186] 3, pc [187] 2, pc [188] 3, pc [189] 3, pc [190] 1, pc [191] 1, pc [192] 3, pc [193] 7, pc [194] 4, pc [195] 3, pc [196] 3, pc [197] 5, pc [198] 5, pc [199] 5, pc [200] 4, pc [201] 5, pc [202] 5, pc [202, 2] 3, pc [203] 7, pc [204] 4, pc [205] 5, pc [206] 1, pc [206, 2] 5, pc [207] 10, pc [208] 5, pc [209] 4, pc [210] 1, pc [211] 2, pc [212] 2, pc [213] 4, pc [213, 2] 2, pc [213, 3] 2, pc [214] 1, pc [215] 4, pc [216] 1, pc [217] 6, pc [218] 5, pc [219] 4, pc [220] 3, pc [221] 1, pc [222] 1, pc [223] 1, pc [224] 2, pc [225] 4, pc [226] 2, pc [227] 1, pc [228] 2, pc [229] 2, pc [230] 4, pc [231] 2, pc [232] 2, pc [233] 1, pc [234] 6, pc [235] 2, pc [236] 4, pc [237] 1, pc [238] 5, pc [239] 4, pc [240] 4, pc [241] 5, pc [242] 8, pc [243] 4, pc [244] 3, pc [244, 2] 6, pc [245] 2, pc [246] 3, pc [247] 1, pc [248] 1, pc [249] 1, pc [250] 4, pc [251] 1, pc [252] 5, pc [253] 4, pc [254] 3, pc [255] 2, pc [256] 4, pc [257] 3, pc [258] 4, pc [259] 2, pc [260] 3, pc [261] 1, pc [262] 1, pc [263] 2, pc [264] 1, pc [265] 2, pc [266] 1, pc [267] 5, pc [268] 3, pc [269] 2, pc [270] 4, pc [271] 2, pc [272] 5, pc [272, 2] 4, pc [273] 3, pc [274] 4, pc [275] 5, pc [276] 2, pc [277] 1, pc [278] 3, pc [279] 3, pc [280] 6, pc [281] 3, pc [282] 3, pc [283] 1, pc [284] 10, pc [285] 2, pc [286] 4, pc [286, 2] 2, pc [286, 3] 2, pc [287] 1, pc [288] 2, pc [289] 1, pc [290] 1, pc [291] 2, pc [292] 2, pc [293] 5, pc [294] 6, pc [295] 3, pc [296] 3, pc [297] 4, pc [298] 4, pc [299] 4, pc [300] 1, pc [301] 2, pc [302] 4, pc [303] 4, pc [304] 1, pc [305] 6, pc [306] 7, pc [307] 3, pc [308] 2, pc [309] 5, pc [310] 8, pc [311] 5, pc [312] 6, pc [313] 3, pc [314] 1, pc [315] 2, pc [316] 2, pc [317] 1, pc [318] 5, pc [319] 5, pc [320] 1, pc [321] 1, pc [322] 4, pc [323] 1, pc [324] 3, pc [325] 1, pc [325, 2] 1, pc [325, 3] 3, pc [325, 4] 4, pc [325, 5] 5, pc [325, 6] 1, pc [325, 7] 1, pc [326] 2, pc [327] 6, pc [327, 2] 1, pc [328] 2, pc [329] 3, pc [330] 1, pc [331] 6, pc [331, 2] 4, pc [332] 7, pc [333] 3, pc [334] 2, pc [335] 3, pc [336] 4, pc [337] 3, pc [338] 3, pc [339] 2, pc [340] 6, pc [341] 1, pc [342] 6, pc [342, 2] 4, pc [343] 4, pc [344] 3, pc [344, 2] 3, pc [345] 5, pc [346] 8, pc [347] 2, pc [348] 4, pc [348, 2] 3, pc [349] 5, pc [350] 1, pc [351] 3, pc [352] 2, pc [353] 1, pc [354] 1, pc [355] 1, pc [356] 2, pc [357] 3, pc [358] 7, pc [359] 3, pc [360] 3, pc [361] 7, pc [362] 5, pc [363] 2, pc [364] 1, pc [365] 2, pc [366] 3, pc [367] 4, pc [368] 2, pc [369] 5, pc [370] 1, pc [371] 6, pc [372] 3, pc [373] 4, pc [374] 6, pc [375] 4, pc [376] 3, pc [377] 2, pc [378] 3, pc [379] 3, pc [380] 1, pc [381] 4, pc [382] 1, pc [383] 4, pc [384] 1, pc [385] 2, pc [386] 2, pc [387] 3, pc [388] 1, pc [389] 7, pc [390] 4, pc [391] 1, pc [392] 2, pc [393] 4, pc [394] 4, pc [395] 1, pc [396] 6, pc [397] 5, pc [398] 5, pc [399] 4, pc [399, 2] 4, pc [399, 3] 4, pc [399, 4] 1, pc [399, 5] 1, pc [399, 6] 2, pc [399, 7] 5, pc [399, 8] 1, pc [399, 9] 3, pc [399, 10] 5, pc [399, 11] 4, pc [399, 12] 1, pc [399, 13] 6, pc [399, 14] 1, pc [400] 4, pc [401] 4, pc [402] 8, pc [403] 3, pc [404] 4, pc [405] 4, pc [406] 1, pc [407] 2, pc [408] 5, pc [409] 3, pc [410] 1, pc [411] 3, pc [412] 5, pc [413] 5, pc [414] 1, pc [415] 1, pc [416] 4, pc [417] 5, pc [418] 1, pc [419] 3, pc [420] 3, pc [421] 1, pc [422] 2, pc [423] 4, pc [424] 1, pc [425] 5, pc [426] 8, pc [427] 5, pc [428] 2, pc [429] 2, pc [430] 1, pc [430, 2] 7, pc [430, 3] 3, pc [431] 1, pc [432] 2, pc [433] 4, pc [434] 1, pc [435] 4, pc [436] 3, pc [437] 1, pc [438] 3, pc [439] 1, pc [440] 4, pc [441] 4, pc [442] 4, pc [443] 1, pc [444] 7, pc [445] 6, pc [446] 1, pc [447] 3, pc [448] 3, pc [449] 7, pc [450] 3, pc [451] 3, pc [452] 1, pc [453] 1, pc [454] 5, pc [455] 2, pc [456] 1, pc [457] 3, pc [458] 1, pc [459] 3, pc [460] 2, pc [461] 2, pc [462] 3, pc [463] 2, pc [464] 2, pc [465] 2, pc [466] 1, pc [467] 2, pc [468] 3, pc [469] 9, pc [470] 7, pc [471] 1, pc [472] 2, pc [473] 1, pc [474] 1, pc [475] 1, pc [476] 1, pc [477] 7, pc [478] 8, pc [479] 4, pc [480] 2, pc [481] 1, pc [482] 4, pc [483] 6, pc [484] 3, pc [485] 1, pc [486] 4, pc [487] 2, pc [488] 2, pc [489] 8, pc [490] 6, pc [491] 1, pc [492] 4, pc [493] 1, pc [494] 3, pc [495] 2, pc [496] 3, pc [497] 3, pc [498] 1, pc [499] 2, pc [500] 2, pc [501] 3, pc [502] 1, pc [503] 3, pc [504] 3, pc [505] 3, pc [506] 1, pc [507] 4, pc [508] 4, pc [509] 3, pc [510] 1, pc [511] 2, pc [512] 2, pc [513] 1, pc [514] 1, pc [515] 3, pc [516] 1, pc [517] 2, pc [518] 2, pc [518, 2] 1, pc [519] 3, pc [520] 1, pc [521] 1, pc [522] 3, pc [523] 1, pc [524] 3, pc [525] 2, pc [526] 2, pc [527] 2, pc [528] 2, pc [529] 1, pc [530] 2, pc [531] 2, pc [532] 3, pc [533] 1, pc [534] 1, pc [535] 3, pc [536] 3, pc [537] 2, pc [538] 4, pc [539] 2, pc [540] 3, pc [541] 2, pc [542] 2, pc [543] 1, pc [544] 3, pc [545] 4, pc [546] 2, pc [547] 3, pc [548] 5, pc [549] 4, pc [550] 2, pc [551] 2, pc [552] 2, pc [553] 1, pc [554] 3, pc [555] 4, pc [556] 3, pc [557] 3, pc [558] 2, pc [559] 1, pc [560] 1, pc [561] 1, pc [562] 1, pc [563] 1, pc [564] 2, pc [565] 1, pc [566] 1, pc [567] 2, pc [568] 1, pc [569] 2, pc [570] 1, pc [571] 4, pc [572] 1, pc [573] 1, pc [574] 4, pc [575] 2, pc [576] 4, pc [577] 1, pc [578] 1, pc [579] 1, pc [580] 2, pc [581] 2, pc [582] 2, pc [583] 4, pc [584] 1, pc [585] 4, pc [586] 2, pc [587] 2, pc [588] 2, pc [589] 2, pc [590] 3, pc [591] 6, pc [592] 2, pc [593] 5, pc [594] 2, pc [595] 2, pc [596] 1, pc [597] 1, pc [598] 2, pc [599] 5, pc [600] 1, pc [601] 1, pc [602] 1, pc [603] 2, pc [604] 3, pc [605] 1, pc [606] 3, pc [607] 2, pc [608] 5, pc [609] 3, pc [610] 1, pc [611] 7, pc [612] 2, pc [613] 1, pc [614] 1, pc [615] 2, pc [616] 1, pc [617] 4, pc [618] 2, pc [619] 1, pc [620] 2, pc [621] 3, pc [622] 2, pc [623] 2, pc [624] 3, pc [625] 1, pc [626] 4, pc [627] 6, pc [628] 1, pc [629] 2, pc [630] 3, pc [631] 2, pc [632] 2, pc [633] 2, pc [634] 2, pc [635] 5, pc [636] 2, pc [637] 1, pc [638] 3, pc [639] 2, pc [640] 2, pc [641] 1, pc [642] 2, pc [643] 1, pc [644] 1, pc [645] 1, pc [646] 1, pc [647] 4, pc [648] 3, pc [649] 1, pc [650] 3, pc [651] 2, pc [652] 1, pc [653] 1, pc [654] 2, pc [655] 6, pc [656] 3, pc [657] 1, pc [658] 3, pc [659] 1, pc [660] 2, pc [661] 2, pc [662] 3, pc [663] 1, pc [664] 1, pc [665] 3, pc [666] 1, pc [667] 2, pc [668] 2, pc [669] 2, pc [670] 5, pc [671] 2, pc [672] 5, pc [673] 2, pc [674] 1, pc [675] 1, pc [676] 1, pc [677] 7, pc [678] 2, pc [679] 1, pc [680] 1, pc [681] 1, pc [682] 4, pc [683] 1, pc [684] 5, pc [685] 5, pc [686] 1, pc [687] 1, pc [688] 3, pc [689] 2, pc [690] 2, pc [691] 3, pc [692] 1, pc [693] 2, pc [694] 2, pc [695] 3, pc [695, 2] 4, pc [696] 1, pc [697] 2, pc [698] 1, pc [699] 2, pc [700] 2, pc [701] 2, pc [702] 1, pc [703] 1, pc [704] 2, pc [705] 4, pc [706] 4, pc [707] 1, pc [708] 1, pc [709] 2, pc [710] 2, pc [711] 3, pc [712] 1, pc [713] 1, pc [714] 4, pc [714, 2] 1, pc [714, 3] 1, pc [714, 4] 5, pc [714, 5] 2, pc [714, 6] 1, pc [714, 7] 1, pc [715] 1, pc [716] 1, pc [717] 3, pc [718] 4, pc [719] 1, pc [720] 5, pc [721] 4, pc [722] 2, pc [723] 3, pc [724] 3, pc [725] 4, pc [726] 3, pc [727] 3, pc [728] 2, pc [729] 2, pc [730] 1, pc [731] 3, pc [732] 1, pc [733] 1, pc [734] 2, pc [735] 1, pc [735, 2] 4, pc [736] 3, pc [737] 2, pc [738] 1, pc [739] 3, pc [740] 3, pc [741] 3, pc [742] 2, pc [743] 1, pc [744] 4, pc [745] 6, pc [746] 2, pc [747] 5, pc [748] 1, pc [749] 3, pc [750] 6, pc [751] 3, pc [752] 6, pc [753] 5, pc [754] 5, pc [755] 4, pc [756] 4, pc [757] 1, pc [758] 1, pc [759] 10, pc [760] 1, pc [761] 10, pc [762] 2, pc [763] 2, pc [764] 11, pc [765] 4, pc [766] 10, pc [767] 1, pc [768] 3, pc [769] 6, pc [770] 3, pc [771] 5, pc [772] 2, pc [773] 5, pc [774] 5, pc [774, 2] 1, pc [774, 3] 5, pc [774, 4] 7, pc [774, 5] 2, pc [774, 6] 1, pc [774, 7] 2, pc [774, 8] 2, pc [774, 9] 1, pc [774, 10] 1, pc [774, 11] 6, pc [775] 3, pc [776] 3, pc [777] 10, pc [778] 8, pc [779] 5, pc [780] 3, pc [781] 2, pc [782] 3, pc [783] 6, pc [784] 2, pc [784, 2] 1, pc [785] 9, pc [786] 7, pc [787] 10, pc [788] 8, pc [789] 5, pc [790] 3, pc [791] 4, pc [792] 1, pc [793] 2, pc [794] 3, pc [795] 4, pc [796] 3, pc [796, 2] 1, pc [797] 9, pc [798] 7, pc [799] 5, pc [800] 2, pc [801] 6, pc [802] 2, pc [803] 3, pc [804] 5, pc [805] 1, pc [805, 2] 1, pc [806] 9, pc [807] 7, pc [808] 10, pc [809] 8, pc [810] 5, pc [811] 4, pc [812] 1, pc [813] 2, pc [814] 2, pc [815] 6, pc [816] 2, pc [816, 2] 3, pc [816, 3] 3, pc [816, 4] 2, pc [816, 5] 1, pc [816, 6] 9, pc [816, 7] 7, pc [816, 8] 5, pc [816, 9] 6, pc [816, 10] 3, pc [817] 4, pc [818] 2, pc [819] 4, pc [820] 3, pc [821] 2, pc [822] 4, pc [823] 1, pc [824] 4, pc [825] 7, pc [826] 1, pc [827] 2, pc [828] 2, pc [829] 1, pc [830] 2, pc [831] 2, pc [832] 1, pc [833] 2, pc [834] 1, pc [835] 3, pc [836] 3, pc [837] 1, pc [838] 1, pc [839] 1, pc [840] 6, pc [841] 2, pc [842] 2, pc [843] 4, pc [844] 5, pc [844, 2] 2, pc [845] 1, pc [846] 1, pc [846, 2] 2, pc [846, 3] 1, pc [846, 4] 1, pc [846, 5] 2, pc [846, 6] 1, pc [846, 7] 1, pc [846, 8] 1, pc [846, 9] 1, pc [847] 5, pc [847, 2] 9, pc [847, 3] 10, pc [847, 4] 3, pc [848] 1, pc [849] 11, pc [849, 2] 1, pc [850] 4, pc [851] 3, pc [852] 3, pc [853] 2, pc [854] 4, pc [855] 1, pc [856] 1, pc [857] 1, pc [858] 6, pc [859] 1, pc [860] 1, pc [861] 1, pc [862] 1, pc [863] 2, pc [864] 1, pc [865] 4, pc [866] 1, pc [867] 1, pc [868] 6, pc [869] 1, pc [870] 2, pc [870, 2] 8, pc [871] 1, pc [872] 1, pc [872, 2] 2, pc [873] 1, pc [874] 1, pc [875] 1, pc [876] 1, pc [877] 1, pc [878] 2, pc [879] 4, pc [880] 2, pc [881] 1, pc [882] 2, pc [883] 2, pc [884] 2, pc [885] 2, pc [886] 5, pc [887] 5, pc [888] 4, pc [889] 4, pc [890] 6, pc [891] 5, pc [892] 4, pc [893] 4, pc [894] 2, pc [895] 1, pc [896] 2, pc [897] 2, pc [898] 5, pc [899] 5, pc [900] 1, pc [901] 5, pc [902] 4, pc [903] 1, pc [904] 4, pc [905] 2, pc [906] 5, pc [907] 1, pc [908] 2, pc [909] 1, pc [910] 1, pc [911] 3, pc [912] 1, pc [913] 1, pc [914] 1, pc [915] 3, pc [916] 1, pc [917] 1, pc [918] 1, pc [919] 1, pc [920] 1, pc [921] 1, pc [922] 2, pc [923] 1, pc [924] 2, pc [925] 1, pc [926] 1, pc [927] 1, pc [928] 4, pc [929] 1, pc [933] 5, pc [934] 2, pc [935] 2, pc [936] 2, pc [937] 3, pc [938] 6, pc [939] 4, pc [940] 3, pc [941] 1, pc [942] 2, pc [943] 1, pc [944] 2, pc [945] 2, pc [946] 4, pc [947] 1, pc [948] 1, pc [949] 2, pc [950] 1, pc [951] 2, pc [952] 1, pc [953] 1, pc [954] 1, pc [955] 2, pc [956] 2, pc [957] 3, pc [958] 3, pc [959] 1, pc [960] 2, pc [961] 1, pc [962] 1, pc [963] 5, pc [964] 2, pc [965] 1, pc [966] 1, pc [967] 2, pc [968] 2, pc [969] 1, pc [970] 6, pc [971] 2, pc [972] 1, pc [973] 1, pc [974] 1, pc [975] 1, pc [976] 1, pc [977] 1, pc [978] 1, pc [979] 2]

def law_417ac0000000086ItemCounts : List ItemCount := [ic [2] 1 38, ic [12] 1 4, ic [17] 1 2, ic [25] 1 2, ic [27] 1 5, ic [28] 1 4, ic [31] 2 4, ic [32] 1 3, ic [33] 10 3, ic [33] 11 5, ic [38] 3 3, ic [45] 1 5, ic [46] 1 4, ic [48] 1 3, ic [52] 2 2, ic [52, 2] 1 2, ic [58] 1 4, ic [59] 1 5, ic [59] 3 2, ic [62] 1 2, ic [67] 1 5, ic [68] 2 2, ic [74] 7 2, ic [81] 3 2, ic [82] 3 2, ic [87] 2 2, ic [93] 1 4, ic [99] 1 2, ic [100] 1 3, ic [101] 1 3, ic [105] 1 3, ic [107] 1 3, ic [107] 2 3, ic [108] 1 9, ic [108] 2 9, ic [111] 2 3, ic [113] 3 2, ic [114] 2 3, ic [116] 1 3, ic [116] 2 2, ic [118] 1 2, ic [121] 1 4, ic [125] 2 2, ic [125] 3 4, ic [132] 1 3, ic [134] 1 4, ic [135] 2 5, ic [138] 1 2, ic [140] 1 2, ic [142] 1 2, ic [145] 1 3, ic [148] 1 2, ic [151] 1 14, ic [154] 2 5, ic [155] 1 13, ic [156] 1 3, ic [157] 1 4, ic [162] 1 2, ic [167] 2 4, ic [167] 3 2, ic [170] 1 2, ic [170] 2 4, ic [171] 1 3, ic [171, 2] 1 2, ic [171, 2] 2 4, ic [172] 1 2, ic [173] 2 4, ic [173, 2] 3 4, ic [175] 1 2, ic [179, 2] 1 6, ic [179, 4] 1 2, ic [179, 5] 1 4, ic [179, 5] 2 4, ic [179, 7] 1 3, ic [179, 7] 2 3, ic [179, 10] 3 4, ic [180] 2 4, ic [182, 2] 1 2, ic [182, 2] 2 4, ic [182, 4] 2 2, ic [182, 6] 3 4, ic [183] 2 3, ic [186] 1 3, ic [189] 2 6, ic [191] 1 2, ic [193] 1 2, ic [197] 1 2, ic [197] 3 2, ic [197] 5 2, ic [199] 1 5, ic [202] 1 2, ic [202] 3 4, ic [202] 4 3, ic [202, 2] 1 2, ic [203] 1 4, ic [203] 2 2, ic [206] 1 2, ic [206, 2] 1 2, ic [207] 9 5, ic [207] 10 4, ic [209] 1 2, ic [210] 1 2, ic [212] 1 2, ic [213] 1 3, ic [213] 2 2, ic [213] 4 2, ic [213, 2] 1 2, ic [216] 1 4, ic [218] 1 3, ic [219] 1 9, ic [219] 2 6, ic [221] 1 4, ic [230] 1 2, ic [231] 2 2, ic [234] 1 9, ic [234] 4 2, ic [236] 1 11, ic [236] 3 2, ic [238] 1 7, ic [238] 3 2, ic [239] 1 3, ic [239] 2 2, ic [241] 1 2, ic [241] 3 4, ic [241] 4 3, ic [242] 1 4, ic [242] 2 2, ic [243] 2 2, ic [244] 3 2, ic [244, 2] 1 2, ic [245] 1 2, ic [247] 1 2, ic [249] 1 3, ic [252] 2 2, ic [252] 3 4, ic [259] 1 2, ic [261] 1 3, ic [264] 1 2, ic [269] 1 2, ic [272] 1 7, ic [272] 3 3, ic [275] 1 2, ic [275] 3 4, ic [278] 1 4, ic [280] 1 2, ic [283] 1 2, ic [284] 9 5, ic [284] 10 4, ic [285] 1 3, ic [286] 1 3, ic [286] 2 2, ic [286] 4 2, ic [286, 2] 1 3, ic [289] 1 2, ic [293] 1 8, ic [293] 2 8, ic [297] 4 2, ic [298] 1 5, ic [299] 2 2, ic [305] 4 4, ic [307] 1 2, ic [309] 2 12, ic [309] 3 3, ic [310] 7 2, ic [310] 8 4, ic [311] 5 4, ic [312] 6 4, ic [318] 4 2, ic [319] 3 2, ic [322] 1 15, ic [324] 2 7, ic [324] 3 2, ic [325, 2] 1 4, ic [325, 3] 1 7, ic [325, 4] 2 3, ic [325, 6] 1 4, ic [327] 1 4, ic [331] 1 4, ic [332] 7 3, ic [333] 3 3, ic [336] 4 4, ic [337] 3 3, ic [340] 1 3, ic [348] 3 5, ic [356] 1 3, ic [358] 1 2, ic [359] 1 2, ic [361] 1 6, ic [361] 7 2, ic [362] 2 3, ic [362] 4 7, ic [363] 1 2, ic [371] 2 2, ic [373] 1 2, ic [374] 2 2, ic [378] 1 2, ic [378] 2 4, ic [380] 1 3, ic [386] 1 3, ic [386] 2 4, ic [388] 1 3, ic [389] 4 2, ic [390] 2 3, ic [394] 2 2, ic [396] 2 2, ic [396] 5 3, ic [399, 2] 3 3, ic [399, 2] 4 3, ic [399, 7] 1 2, ic [399, 7] 3 2, ic [399, 7] 4 2, ic [399, 7] 5 4, ic [399, 11] 2 2, ic [399, 13] 1 3, ic [399, 13] 4 6, ic [399, 13] 5 22, ic [404] 2 2, ic [404] 4 3, ic [408] 1 2, ic [408] 3 2, ic [408] 4 2, ic [408] 5 4, ic [409] 3 6, ic [413] 2 2, ic [416] 1 2, ic [416] 4 24, ic [418] 1 2, ic [423] 3 3, ic [425] 1 2, ic [425] 2 3, ic [425] 3 3, ic [427] 4 3, ic [429] 2 4, ic [430, 2] 1 2, ic [430, 2] 2 3, ic [433] 1 2, ic [433] 2 5, ic [436] 2 2, ic [438] 1 4, ic [441] 1 2, ic [441] 4 3, ic [442] 1 2, ic [442] 2 2, ic [442] 3 4, ic [444] 7 2, ic [446] 1 7, ic [447] 1 3, ic [448] 1 3, ic [449] 1 2, ic [449] 2 3, ic [449] 6 2, ic [450] 1 2, ic [451] 1 2, ic [454] 1 3, ic [454] 2 2, ic [454] 4 2, ic [455] 2 2, ic [459] 1 4, ic [461] 1 8, ic [461] 2 6, ic [462] 1 6, ic [465] 1 10, ic [467] 1 6, ic [468] 2 2, ic [469] 1 2, ic [469] 2 2, ic [469] 4 2, ic [471] 1 6, ic [474] 1 2, ic [475] 1 3, ic [478] 1 3, ic [478] 7 3, ic [479] 2 2, ic [480] 1 2, ic [481] 1 3, ic [482] 3 4, ic [486] 3 3, ic [487] 2 4, ic [489] 2 3, ic [489] 6 6, ic [489] 7 2, ic [496] 2 4, ic [497] 1 3, ic [504] 1 2, ic [504] 2 2, ic [505] 1 2, ic [505] 3 2, ic [509] 1 3, ic [510] 1 2, ic [512] 1 3, ic [514] 1 4, ic [517] 1 4, ic [517] 2 3, ic [518] 1 4, ic [518] 2 4, ic [522] 1 6, ic [535] 1 6, ic [535] 2 2, ic [536] 1 3, ic [547] 3 2, ic [548] 1 4, ic [554] 1 2, ic [559] 1 2, ic [566] 1 2, ic [567] 1 2, ic [569] 2 4, ic [573] 1 2, ic [574] 1 3, ic [574] 2 2, ic [574] 3 2, ic [576] 1 6, ic [580] 1 2, ic [594] 1 2, ic [595] 1 2, ic [607] 1 8, ic [618] 1 2, ic [626] 4 4, ic [627] 2 2, ic [635] 2 2, ic [638] 1 3, ic [638] 2 2, ic [638] 3 3, ic [641] 1 7, ic [643] 1 2, ic [644] 1 3, ic [647] 1 3, ic [649] 1 3, ic [670] 2 2, ic [674] 1 4, ic [676] 1 14, ic [677] 1 3, ic [677] 2 3, ic [680] 1 2, ic [681] 1 7, ic [684] 2 2, ic [684] 3 3, ic [690] 1 2, ic [694] 1 2, ic [697] 1 3, ic [703] 1 3, ic [706] 1 2, ic [710] 2 4, ic [714] 1 4, ic [714, 4] 1 3, ic [714, 4] 2 4, ic [714, 4] 3 2, ic [717] 3 2, ic [718] 3 2, ic [719] 1 4, ic [724] 2 2, ic [731] 3 2, ic [733] 1 4, ic [735, 2] 3 2, ic [737] 1 3, ic [744] 1 9, ic [746] 1 9, ic [747] 4 3, ic [749] 1 6, ic [749] 2 2, ic [750] 3 4, ic [751] 1 7, ic [751] 2 2, ic [753] 1 11, ic [753] 3 2, ic [754] 3 3, ic [755] 1 9, ic [758] 1 8, ic [759] 8 4, ic [760] 1 7, ic [763] 1 12, ic [764] 9 3, ic [765] 1 8, ic [768] 1 6, ic [768] 2 2, ic [769] 3 4, ic [770] 1 5, ic [770] 2 2, ic [773] 1 10, ic [773] 3 2, ic [774] 3 3, ic [774, 3] 1 11, ic [774, 3] 3 2, ic [774, 4] 1 3, ic [774, 4] 2 2, ic [774, 7] 1 2, ic [774, 11] 3 3, ic [774, 11] 4 4, ic [774, 11] 5 4, ic [775] 2 3, ic [775] 3 4, ic [779] 2 3, ic [782] 1 3, ic [782] 2 5, ic [782] 3 4, ic [784, 2] 1 2, ic [785] 1 2, ic [785] 2 2, ic [785] 4 2, ic [787] 1 3, ic [787] 3 3, ic [789] 1 3, ic [789] 2 4, ic [791] 1 2, ic [791] 3 4, ic [792] 1 2, ic [793] 1 2, ic [794] 2 3, ic [794] 3 4, ic [795] 2 3, ic [795] 4 3, ic [796] 2 2, ic [796, 2] 1 2, ic [797] 2 2, ic [797] 4 2, ic [799] 1 3, ic [799] 2 4, ic [801] 3 3, ic [801] 4 4, ic [802] 1 3, ic [803] 1 3, ic [803] 2 5, ic [803] 3 4, ic [806] 1 2, ic [806] 2 2, ic [808] 1 3, ic [808] 3 3, ic [810] 1 3, ic [810] 2 4, ic [811] 1 2, ic [811] 3 4, ic [812] 1 2, ic [813] 1 2, ic [815] 3 3, ic [815] 4 4, ic [816, 2] 2 3, ic [816, 2] 3 4, ic [816, 3] 3 2, ic [816, 4] 1 2, ic [816, 6] 2 2, ic [816, 6] 4 2, ic [816, 8] 2 4, ic [816, 10] 3 4, ic [822] 1 2, ic [824] 1 3, ic [827] 1 4, ic [828] 1 13, ic [828] 2 13, ic [829] 1 3, ic [831] 1 3, ic [832] 1 2, ic [833] 1 2, ic [834] 1 22, ic [843] 1 4, ic [846, 2] 2 2, ic [847, 2] 1 2, ic [847, 2] 3 2, ic [847, 3] 1 2, ic [847, 3] 2 2, ic [849] 2 2, ic [849] 3 3, ic [849] 10 2, ic [849, 2] 1 3, ic [851] 1 2, ic [853] 1 3, ic [854] 1 2, ic [859] 1 5, ic [860] 1 2, ic [861] 1 2, ic [863] 1 2, ic [868] 2 2, ic [870] 1 11, ic [870] 2 6, ic [871] 1 2, ic [872] 1 5, ic [874] 1 4, ic [886] 4 2, ic [887] 1 2, ic [898] 1 4, ic [911] 1 2, ic [911] 2 5, ic [911] 3 30, ic [912] 1 10, ic [913] 1 12, ic [914] 1 11, ic [915] 3 2, ic [916] 1 4, ic [917] 1 4, ic [922] 1 3, ic [922] 2 3, ic [924] 1 3, ic [924] 2 3, ic [925] 1 6, ic [928] 1 3, ic [928] 2 3, ic [929] 1 3, ic [933] 1 2, ic [933] 2 7, ic [937] 1 3, ic [937] 2 2, ic [937] 3 8, ic [938] 1 3, ic [938] 2 5, ic [938] 3 2, ic [939] 1 3, ic [940] 1 4, ic [940] 3 3, ic [943] 1 3, ic [944] 1 2, ic [944] 2 3, ic [947] 1 4, ic [951] 2 4, ic [954] 1 5, ic [955] 2 2, ic [959] 1 5, ic [960] 1 8, ic [960] 2 6, ic [963] 5 3, ic [964] 1 4, ic [966] 1 5, ic [967] 1 3, ic [968] 1 5, ic [974] 1 3, ic [976] 1 38, ic [977] 1 3, ic [978] 1 3]

def law_417ac0000000086Refs : List Ref := [
  mkRef [3, 3] 1 [2] 0 2,
]

def law_417ac0000000086DanglingRefs : List Ref := [
]

def law_417ac0000000086RefsOk : Bool := law_417ac0000000086Refs.all (refOkIn law_417ac0000000086Articles law_417ac0000000086ParaCounts law_417ac0000000086ItemCounts)

theorem law_417ac0000000086_refs_ok : law_417ac0000000086RefsOk = true := by native_decide
theorem law_417ac0000000086_dangling_refs_not_ok : law_417ac0000000086DanglingRefs.all (fun r => !(refOkIn law_417ac0000000086Articles law_417ac0000000086ParaCounts law_417ac0000000086ItemCounts r)) = true := by native_decide
theorem law_417ac0000000086_refs_count : law_417ac0000000086Refs.length = 1 := by native_decide

-- 外部参照: 家畜遺伝資源に係る不正競争の防止に関する法律 (令和二年法律第二十二号)
def law_502ac0000000022Articles : List ArticleId := [aid [1], aid [2], aid [3], aid [4], aid [5], aid [6], aid [7], aid [8], aid [9], aid [10], aid [11], aid [12], aid [13], aid [14], aid [15], aid [16], aid [17], aid [18], aid [19]]

def law_502ac0000000022ParaCounts : List ParaCount := [pc [1] 1, pc [2] 3, pc [3] 2, pc [4] 1, pc [5] 2, pc [6] 1, pc [7] 1, pc [8] 5, pc [9] 1, pc [10] 1, pc [11] 5, pc [12] 5, pc [13] 3, pc [14] 5, pc [15] 1, pc [16] 1, pc [17] 1, pc [18] 5, pc [19] 3]

def law_502ac0000000022ItemCounts : List ItemCount := [ic [2] 3 13, ic [11] 1 2, ic [11] 2 3, ic [16] 1 2, ic [18] 1 11]

def law_502ac0000000022Refs : List Ref := [
  mkRef [6, 2] 1 [2] 3 0,
]

def law_502ac0000000022DanglingRefs : List Ref := [
]

def law_502ac0000000022RefsOk : Bool := law_502ac0000000022Refs.all (refOkIn law_502ac0000000022Articles law_502ac0000000022ParaCounts law_502ac0000000022ItemCounts)

theorem law_502ac0000000022_refs_ok : law_502ac0000000022RefsOk = true := by native_decide
theorem law_502ac0000000022_dangling_refs_not_ok : law_502ac0000000022DanglingRefs.all (fun r => !(refOkIn law_502ac0000000022Articles law_502ac0000000022ParaCounts law_502ac0000000022ItemCounts r)) = true := by native_decide
theorem law_502ac0000000022_refs_count : law_502ac0000000022Refs.length = 1 := by native_decide

-- 外部参照: 民法 (明治二十九年法律第八十九号)
def minpoArticles : List ArticleId := [aid [1], aid [2], aid [3], aid [3, 2], aid [4], aid [5], aid [6], aid [7], aid [8], aid [9], aid [10], aid [11], aid [12], aid [13], aid [14], aid [15], aid [16], aid [17], aid [18], aid [19], aid [20], aid [21], aid [22], aid [23], aid [24], aid [25], aid [26], aid [27], aid [28], aid [29], aid [30], aid [31], aid [32], aid [32, 2], aid [33], aid [34], aid [35], aid [36], aid [37], aid [85], aid [86], aid [87], aid [88], aid [89], aid [90], aid [91], aid [92], aid [93], aid [94], aid [95], aid [96], aid [97], aid [98], aid [98, 2], aid [99], aid [100], aid [101], aid [102], aid [103], aid [104], aid [105], aid [106], aid [107], aid [108], aid [109], aid [110], aid [111], aid [112], aid [113], aid [114], aid [115], aid [116], aid [117], aid [118], aid [119], aid [120], aid [121], aid [121, 2], aid [122], aid [123], aid [124], aid [125], aid [126], aid [127], aid [128], aid [129], aid [130], aid [131], aid [132], aid [133], aid [134], aid [135], aid [136], aid [137], aid [138], aid [139], aid [140], aid [141], aid [142], aid [143], aid [144], aid [145], aid [146], aid [147], aid [148], aid [149], aid [150], aid [151], aid [152], aid [153], aid [154], aid [158], aid [159], aid [160], aid [161], aid [162], aid [163], aid [164], aid [165], aid [166], aid [167], aid [168], aid [169], aid [175], aid [176], aid [177], aid [178], aid [179], aid [180], aid [181], aid [182], aid [183], aid [184], aid [185], aid [186], aid [187], aid [188], aid [189], aid [190], aid [191], aid [192], aid [193], aid [194], aid [195], aid [196], aid [197], aid [198], aid [199], aid [200], aid [201], aid [202], aid [203], aid [204], aid [205], aid [206], aid [207], aid [209], aid [210], aid [211], aid [212], aid [213], aid [213, 2], aid [213, 3], aid [214], aid [215], aid [216], aid [217], aid [218], aid [219], aid [220], aid [221], aid [222], aid [223], aid [224], aid [225], aid [226], aid [227], aid [228], aid [229], aid [230], aid [231], aid [232], aid [233], aid [234], aid [235], aid [236], aid [237], aid [238], aid [239], aid [240], aid [241], aid [242], aid [243], aid [244], aid [245], aid [246], aid [247], aid [248], aid [249], aid [250], aid [251], aid [252], aid [252, 2], aid [253], aid [254], aid [255], aid [256], aid [257], aid [258], aid [258, 2], aid [259], aid [260], aid [261], aid [262], aid [262, 2], aid [262, 3], aid [263], aid [264], aid [264, 2], aid [264, 3], aid [264, 4], aid [264, 5], aid [264, 6], aid [264, 7], aid [264, 8], aid [264, 9], aid [264, 10], aid [264, 11], aid [264, 12], aid [264, 13], aid [264, 14], aid [265], aid [266], aid [267], aid [268], aid [269], aid [269, 2], aid [270], aid [271], aid [272], aid [273], aid [274], aid [275], aid [276], aid [277], aid [278], aid [279], aid [280], aid [281], aid [282], aid [283], aid [284], aid [285], aid [286], aid [287], aid [288], aid [289], aid [290], aid [291], aid [292], aid [293], aid [294], aid [295], aid [296], aid [297], aid [298], aid [299], aid [300], aid [301], aid [302], aid [303], aid [304], aid [305], aid [306], aid [307], aid [308], aid [308, 2], aid [309], aid [310], aid [311], aid [312], aid [313], aid [314], aid [315], aid [316], aid [317], aid [318], aid [319], aid [320], aid [321], aid [322], aid [323], aid [324], aid [325], aid [326], aid [327], aid [328], aid [329], aid [330], aid [331], aid [332], aid [333], aid [334], aid [335], aid [336], aid [337], aid [338], aid [339], aid [340], aid [341], aid [342], aid [343], aid [344], aid [345], aid [346], aid [347], aid [348], aid [349], aid [350], aid [351], aid [352], aid [353], aid [354], aid [355], aid [356], aid [357], aid [358], aid [359], aid [360], aid [361], aid [362], aid [364], aid [366], aid [369], aid [370], aid [371], aid [372], aid [373], aid [374], aid [375], aid [376], aid [377], aid [378], aid [379], aid [380], aid [381], aid [382], aid [383], aid [384], aid [385], aid [386], aid [387], aid [388], aid [389], aid [390], aid [391], aid [392], aid [393], aid [394], aid [395], aid [396], aid [397], aid [398], aid [398, 2], aid [398, 3], aid [398, 4], aid [398, 5], aid [398, 6], aid [398, 7], aid [398, 8], aid [398, 9], aid [398, 10], aid [398, 11], aid [398, 12], aid [398, 13], aid [398, 14], aid [398, 15], aid [398, 16], aid [398, 17], aid [398, 18], aid [398, 19], aid [398, 20], aid [398, 21], aid [398, 22], aid [399], aid [400], aid [401], aid [402], aid [403], aid [404], aid [405], aid [406], aid [407], aid [408], aid [409], aid [410], aid [411], aid [412], aid [412, 2], aid [413], aid [413, 2], aid [414], aid [415], aid [416], aid [417], aid [417, 2], aid [418], aid [419], aid [420], aid [421], aid [422], aid [422, 2], aid [423], aid [423, 2], aid [423, 3], aid [423, 4], aid [423, 5], aid [423, 6], aid [423, 7], aid [424], aid [424, 2], aid [424, 3], aid [424, 4], aid [424, 5], aid [424, 6], aid [424, 7], aid [424, 8], aid [424, 9], aid [425], aid [425, 2], aid [425, 3], aid [425, 4], aid [426], aid [427], aid [428], aid [429], aid [430], aid [431], aid [432], aid [433], aid [434], aid [435], aid [435, 2], aid [436], aid [437], aid [438], aid [439], aid [440], aid [441], aid [442], aid [443], aid [444], aid [445], aid [446], aid [447], aid [448], aid [449], aid [450], aid [451], aid [452], aid [453], aid [454], aid [455], aid [456], aid [457], aid [458], aid [458, 2], aid [458, 3], aid [459], aid [459, 2], aid [460], aid [461], aid [462], aid [463], aid [464], aid [465], aid [465, 2], aid [465, 3], aid [465, 4], aid [465, 5], aid [465, 6], aid [465, 7], aid [465, 8], aid [465, 9], aid [465, 10], aid [466], aid [466, 2], aid [466, 3], aid [466, 4], aid [466, 5], aid [466, 6], aid [467], aid [468], aid [469], aid [470], aid [471], aid [472], aid [472, 2], aid [472, 3], aid [472, 4], aid [473], aid [474], aid [475], aid [476], aid [477], aid [478], aid [479], aid [481], aid [482], aid [483], aid [484], aid [485], aid [486], aid [487], aid [488], aid [489], aid [490], aid [491], aid [492], aid [493], aid [494], aid [495], aid [496], aid [497], aid [498], aid [499], aid [500], aid [501], aid [502], aid [503], aid [504], aid [505], aid [506], aid [507], aid [508], aid [509], aid [510], aid [511], aid [512], aid [512, 2], aid [513], aid [514], aid [515], aid [518], aid [519], aid [520], aid [520, 2], aid [520, 3], aid [520, 4], aid [520, 5], aid [520, 6], aid [520, 7], aid [520, 8], aid [520, 9], aid [520, 10], aid [520, 11], aid [520, 12], aid [520, 13], aid [520, 14], aid [520, 15], aid [520, 16], aid [520, 17], aid [520, 18], aid [520, 19], aid [520, 20], aid [521], aid [522], aid [523], aid [524], aid [525], aid [526], aid [527], aid [528], aid [529], aid [529, 2], aid [529, 3], aid [530], aid [531], aid [532], aid [533], aid [536], aid [537], aid [538], aid [539], aid [539, 2], aid [540], aid [541], aid [542], aid [543], aid [544], aid [545], aid [546], aid [547], aid [548], aid [548, 2], aid [548, 3], aid [548, 4], aid [549], aid [550], aid [551], aid [552], aid [553], aid [554], aid [555], aid [556], aid [557], aid [558], aid [559], aid [560], aid [561], aid [562], aid [563], aid [564], aid [565], aid [566], aid [567], aid [568], aid [569], aid [570], aid [572], aid [573], aid [574], aid [575], aid [576], aid [577], aid [578], aid [579], aid [580], aid [581], aid [582], aid [583], aid [584], aid [585], aid [586], aid [587], aid [587, 2], aid [588], aid [589], aid [590], aid [591], aid [592], aid [593], aid [593, 2], aid [594], aid [595], aid [596], aid [597], aid [598], aid [599], aid [600], aid [601], aid [602], aid [603], aid [604], aid [605], aid [605, 2], aid [605, 3], aid [605, 4], aid [606], aid [607], aid [607, 2], aid [608], aid [609], aid [610], aid [611], aid [612], aid [613], aid [614], aid [615], aid [616], aid [616, 2], aid [617], aid [618], aid [619], aid [620], aid [621], aid [622], aid [622, 2], aid [623], aid [624], aid [624, 2], aid [625], aid [626], aid [627], aid [628], aid [629], aid [630], aid [631], aid [632], aid [633], aid [634], aid [636], aid [637], aid [641], aid [642], aid [643], aid [644], aid [644, 2], aid [645], aid [646], aid [647], aid [648], aid [648, 2], aid [649], aid [650], aid [651], aid [652], aid [653], aid [654], aid [655], aid [656], aid [657], aid [657, 2], aid [658], aid [659], aid [660], aid [661], aid [662], aid [663], aid [664], aid [664, 2], aid [665], aid [665, 2], aid [666], aid [667], aid [667, 2], aid [667, 3], aid [668], aid [669], aid [670], aid [670, 2], aid [671], aid [672], aid [673], aid [674], aid [675], aid [676], aid [677], aid [677, 2], aid [678], aid [679], aid [680], aid [680, 2], aid [681], aid [682], aid [683], aid [684], aid [685], aid [686], aid [687], aid [688], aid [689], aid [690], aid [691], aid [692], aid [693], aid [694], aid [695], aid [696], aid [697], aid [698], aid [699], aid [700], aid [701], aid [702], aid [703], aid [704], aid [705], aid [706], aid [707], aid [708], aid [709], aid [710], aid [711], aid [712], aid [713], aid [714], aid [715], aid [716], aid [717], aid [718], aid [719], aid [720], aid [721], aid [722], aid [723], aid [724], aid [724, 2], aid [725], aid [726], aid [727], aid [728], aid [729], aid [730], aid [731], aid [732], aid [734], aid [735], aid [736], aid [738], aid [739], aid [740], aid [741], aid [742], aid [743], aid [744], aid [745], aid [747], aid [748], aid [749], aid [750], aid [751], aid [752], aid [755], aid [756], aid [758], aid [759], aid [760], aid [761], aid [762], aid [763], aid [764], aid [765], aid [766], aid [766, 2], aid [766, 3], aid [767], aid [768], aid [769], aid [770], aid [771], aid [772], aid [773], aid [774], aid [775], aid [776], aid [777], aid [778], aid [778, 2], aid [778, 3], aid [778, 4], aid [779], aid [780], aid [781], aid [782], aid [783], aid [784], aid [785], aid [786], aid [787], aid [788], aid [789], aid [790], aid [791], aid [792], aid [793], aid [794], aid [795], aid [796], aid [797], aid [798], aid [799], aid [800], aid [801], aid [802], aid [803], aid [804], aid [805], aid [806], aid [806, 2], aid [806, 3], aid [807], aid [808], aid [809], aid [810], aid [811], aid [811, 2], aid [812], aid [813], aid [814], aid [815], aid [816], aid [817], aid [817, 2], aid [817, 3], aid [817, 4], aid [817, 5], aid [817, 6], aid [817, 7], aid [817, 8], aid [817, 9], aid [817, 10], aid [817, 11], aid [817, 12], aid [817, 13], aid [818], aid [819], aid [820], aid [821], aid [822], aid [823], aid [824], aid [824, 2], aid [824, 3], aid [825], aid [826], aid [827], aid [828], aid [829], aid [830], aid [831], aid [832], aid [833], aid [834], aid [834, 2], aid [835], aid [836], aid [837], aid [838], aid [839], aid [840], aid [841], aid [843], aid [844], aid [845], aid [846], aid [847], aid [848], aid [849], aid [850], aid [851], aid [852], aid [853], aid [854], aid [855], aid [856], aid [857], aid [857, 2], aid [858], aid [859], aid [859, 2], aid [859, 3], aid [860], aid [860, 2], aid [860, 3], aid [861], aid [862], aid [863], aid [864], aid [865], aid [866], aid [867], aid [868], aid [869], aid [870], aid [871], aid [872], aid [873], aid [873, 2], aid [874], aid [875], aid [876], aid [876, 2], aid [876, 3], aid [876, 4], aid [876, 5], aid [876, 6], aid [876, 7], aid [876, 8], aid [876, 9], aid [876, 10], aid [877], aid [878], aid [879], aid [880], aid [881], aid [882], aid [883], aid [884], aid [885], aid [886], aid [887], aid [889], aid [890], aid [891], aid [892], aid [893], aid [894], aid [895], aid [896], aid [897], aid [897, 2], aid [898], aid [899], aid [899, 2], aid [900], aid [901], aid [902], aid [902, 2], aid [903], aid [904], aid [904, 2], aid [904, 3], aid [905], aid [906], aid [906, 2], aid [907], aid [908], aid [909], aid [909, 2], aid [910], aid [911], aid [912], aid [913], aid [914], aid [915], aid [916], aid [917], aid [918], aid [919], aid [920], aid [921], aid [922], aid [923], aid [924], aid [925], aid [926], aid [927], aid [928], aid [929], aid [930], aid [931], aid [932], aid [933], aid [934], aid [935], aid [936], aid [937], aid [938], aid [939], aid [940], aid [941], aid [942], aid [943], aid [944], aid [945], aid [946], aid [947], aid [948], aid [949], aid [950], aid [951], aid [952], aid [953], aid [954], aid [955], aid [956], aid [957], aid [958], aid [958, 2], aid [959], aid [960], aid [961], aid [962], aid [963], aid [964], aid [965], aid [966], aid [967], aid [968], aid [969], aid [969, 2], aid [970], aid [971], aid [972], aid [973], aid [974], aid [975], aid [976], aid [977], aid [978], aid [979], aid [980], aid [981], aid [982], aid [983], aid [984], aid [985], aid [986], aid [987], aid [988], aid [989], aid [990], aid [991], aid [992], aid [993], aid [994], aid [995], aid [996], aid [997], aid [998], aid [999], aid [1001], aid [1002], aid [1003], aid [1004], aid [1005], aid [1006], aid [1007], aid [1008], aid [1009], aid [1010], aid [1011], aid [1012], aid [1013], aid [1014], aid [1015], aid [1016], aid [1017], aid [1018], aid [1019], aid [1020], aid [1021], aid [1022], aid [1023], aid [1024], aid [1025], aid [1026], aid [1027], aid [1028], aid [1029], aid [1030], aid [1031], aid [1032], aid [1033], aid [1034], aid [1035], aid [1036], aid [1037], aid [1038], aid [1039], aid [1040], aid [1041], aid [1042], aid [1043], aid [1044], aid [1045], aid [1046], aid [1047], aid [1048], aid [1049], aid [1050]]

def minpoParaCounts : List ParaCount := [pc [1] 3, pc [2] 1, pc [3] 2, pc [3, 2] 1, pc [4] 1, pc [5] 3, pc [6] 2, pc [7] 1, pc [8] 1, pc [9] 1, pc [10] 1, pc [11] 1, pc [12] 1, pc [13] 4, pc [14] 2, pc [15] 3, pc [16] 1, pc [17] 4, pc [18] 3, pc [19] 2, pc [20] 4, pc [21] 1, pc [22] 1, pc [23] 2, pc [24] 1, pc [25] 2, pc [26] 1, pc [27] 3, pc [28] 1, pc [29] 2, pc [30] 2, pc [31] 1, pc [32] 2, pc [32, 2] 1, pc [33] 2, pc [34] 1, pc [35] 2, pc [36] 1, pc [37] 8, pc [85] 1, pc [86] 2, pc [87] 2, pc [88] 2, pc [89] 2, pc [90] 1, pc [91] 1, pc [92] 1, pc [93] 2, pc [94] 2, pc [95] 4, pc [96] 3, pc [97] 3, pc [98] 5, pc [98, 2] 1, pc [99] 2, pc [100] 1, pc [101] 3, pc [102] 1, pc [103] 1, pc [104] 1, pc [105] 1, pc [106] 2, pc [107] 1, pc [108] 2, pc [109] 2, pc [110] 1, pc [111] 2, pc [112] 2, pc [113] 2, pc [114] 1, pc [115] 1, pc [116] 1, pc [117] 2, pc [118] 1, pc [119] 1, pc [120] 2, pc [121] 1, pc [121, 2] 3, pc [122] 1, pc [123] 1, pc [124] 2, pc [125] 1, pc [126] 1, pc [127] 3, pc [128] 1, pc [129] 1, pc [130] 2, pc [131] 3, pc [132] 1, pc [133] 2, pc [134] 1, pc [135] 2, pc [136] 2, pc [137] 1, pc [138] 1, pc [139] 1, pc [140] 1, pc [141] 1, pc [142] 1, pc [143] 2, pc [144] 1, pc [145] 1, pc [146] 1, pc [147] 2, pc [148] 2, pc [149] 1, pc [150] 2, pc [151] 5, pc [152] 2, pc [153] 3, pc [154] 1, pc [158] 2, pc [159] 1, pc [160] 1, pc [161] 1, pc [162] 2, pc [163] 1, pc [164] 1, pc [165] 1, pc [166] 3, pc [167] 1, pc [168] 2, pc [169] 2, pc [175] 1, pc [176] 1, pc [177] 1, pc [178] 1, pc [179] 3, pc [180] 1, pc [181] 1, pc [182] 2, pc [183] 1, pc [184] 1, pc [185] 1, pc [186] 2, pc [187] 2, pc [188] 1, pc [189] 2, pc [190] 2, pc [191] 1, pc [192] 1, pc [193] 1, pc [194] 1, pc [195] 1, pc [196] 2, pc [197] 1, pc [198] 1, pc [199] 1, pc [200] 2, pc [201] 3, pc [202] 2, pc [203] 1, pc [204] 2, pc [205] 1, pc [206] 1, pc [207] 1, pc [209] 4, pc [210] 2, pc [211] 2, pc [212] 1, pc [213] 2, pc [213, 2] 7, pc [213, 3] 2, pc [214] 1, pc [215] 1, pc [216] 1, pc [217] 1, pc [218] 1, pc [219] 3, pc [220] 1, pc [221] 2, pc [222] 3, pc [223] 1, pc [224] 1, pc [225] 2, pc [226] 1, pc [227] 1, pc [228] 1, pc [229] 1, pc [230] 2, pc [231] 2, pc [232] 1, pc [233] 4, pc [234] 2, pc [235] 2, pc [236] 1, pc [237] 2, pc [238] 1, pc [239] 2, pc [240] 1, pc [241] 1, pc [242] 1, pc [243] 1, pc [244] 1, pc [245] 1, pc [246] 2, pc [247] 2, pc [248] 1, pc [249] 3, pc [250] 1, pc [251] 2, pc [252] 5, pc [252, 2] 4, pc [253] 2, pc [254] 1, pc [255] 1, pc [256] 2, pc [257] 1, pc [258] 4, pc [258, 2] 3, pc [259] 2, pc [260] 2, pc [261] 1, pc [262] 4, pc [262, 2] 5, pc [262, 3] 4, pc [263] 1, pc [264] 1, pc [264, 2] 4, pc [264, 3] 2, pc [264, 4] 1, pc [264, 5] 2, pc [264, 6] 2, pc [264, 7] 2, pc [264, 8] 5, pc [264, 9] 3, pc [264, 10] 3, pc [264, 11] 2, pc [264, 12] 2, pc [264, 13] 2, pc [264, 14] 4, pc [265] 1, pc [266] 2, pc [267] 1, pc [268] 2, pc [269] 2, pc [269, 2] 2, pc [270] 1, pc [271] 1, pc [272] 1, pc [273] 1, pc [274] 1, pc [275] 1, pc [276] 1, pc [277] 1, pc [278] 3, pc [279] 1, pc [280] 1, pc [281] 2, pc [282] 2, pc [283] 1, pc [284] 3, pc [285] 2, pc [286] 1, pc [287] 1, pc [288] 2, pc [289] 1, pc [290] 1, pc [291] 1, pc [292] 1, pc [293] 1, pc [294] 1, pc [295] 2, pc [296] 1, pc [297] 2, pc [298] 3, pc [299] 2, pc [300] 1, pc [301] 1, pc [302] 1, pc [303] 1, pc [304] 2, pc [305] 1, pc [306] 1, pc [307] 2, pc [308] 1, pc [308, 2] 1, pc [309] 2, pc [310] 1, pc [311] 1, pc [312] 1, pc [313] 2, pc [314] 1, pc [315] 1, pc [316] 1, pc [317] 1, pc [318] 1, pc [319] 1, pc [320] 1, pc [321] 1, pc [322] 1, pc [323] 1, pc [324] 1, pc [325] 1, pc [326] 1, pc [327] 2, pc [328] 1, pc [329] 2, pc [330] 3, pc [331] 2, pc [332] 1, pc [333] 1, pc [334] 1, pc [335] 4, pc [336] 1, pc [337] 1, pc [338] 2, pc [339] 1, pc [340] 1, pc [341] 1, pc [342] 1, pc [343] 1, pc [344] 1, pc [345] 1, pc [346] 1, pc [347] 1, pc [348] 1, pc [349] 1, pc [350] 1, pc [351] 1, pc [352] 1, pc [353] 1, pc [354] 1, pc [355] 1, pc [356] 1, pc [357] 1, pc [358] 1, pc [359] 1, pc [360] 2, pc [361] 1, pc [362] 2, pc [364] 1, pc [366] 4, pc [369] 2, pc [370] 1, pc [371] 1, pc [372] 1, pc [373] 1, pc [374] 2, pc [375] 2, pc [376] 2, pc [377] 2, pc [378] 1, pc [379] 1, pc [380] 1, pc [381] 1, pc [382] 1, pc [383] 1, pc [384] 1, pc [385] 1, pc [386] 1, pc [387] 2, pc [388] 1, pc [389] 2, pc [390] 1, pc [391] 1, pc [392] 2, pc [393] 1, pc [394] 2, pc [395] 2, pc [396] 1, pc [397] 1, pc [398] 1, pc [398, 2] 3, pc [398, 3] 2, pc [398, 4] 3, pc [398, 5] 1, pc [398, 6] 4, pc [398, 7] 4, pc [398, 8] 4, pc [398, 9] 5, pc [398, 10] 3, pc [398, 11] 2, pc [398, 12] 3, pc [398, 13] 1, pc [398, 14] 2, pc [398, 15] 1, pc [398, 16] 1, pc [398, 17] 2, pc [398, 18] 1, pc [398, 19] 3, pc [398, 20] 2, pc [398, 21] 2, pc [398, 22] 3, pc [399] 1, pc [400] 1, pc [401] 2, pc [402] 3, pc [403] 1, pc [404] 5, pc [405] 1, pc [406] 1, pc [407] 2, pc [408] 1, pc [409] 2, pc [410] 1, pc [411] 1, pc [412] 3, pc [412, 2] 2, pc [413] 2, pc [413, 2] 2, pc [414] 2, pc [415] 2, pc [416] 2, pc [417] 1, pc [417, 2] 2, pc [418] 1, pc [419] 3, pc [420] 3, pc [421] 1, pc [422] 1, pc [422, 2] 1, pc [423] 3, pc [423, 2] 1, pc [423, 3] 1, pc [423, 4] 1, pc [423, 5] 1, pc [423, 6] 1, pc [423, 7] 1, pc [424] 4, pc [424, 2] 1, pc [424, 3] 2, pc [424, 4] 1, pc [424, 5] 1, pc [424, 6] 2, pc [424, 7] 2, pc [424, 8] 2, pc [424, 9] 2, pc [425] 1, pc [425, 2] 1, pc [425, 3] 1, pc [425, 4] 1, pc [426] 1, pc [427] 1, pc [428] 1, pc [429] 1, pc [430] 1, pc [431] 1, pc [432] 1, pc [433] 1, pc [434] 1, pc [435] 1, pc [435, 2] 1, pc [436] 1, pc [437] 1, pc [438] 1, pc [439] 2, pc [440] 1, pc [441] 1, pc [442] 2, pc [443] 2, pc [444] 3, pc [445] 1, pc [446] 3, pc [447] 2, pc [448] 2, pc [449] 1, pc [450] 3, pc [451] 1, pc [452] 1, pc [453] 1, pc [454] 1, pc [455] 1, pc [456] 1, pc [457] 3, pc [458] 1, pc [458, 2] 1, pc [458, 3] 3, pc [459] 2, pc [459, 2] 3, pc [460] 1, pc [461] 2, pc [462] 3, pc [463] 3, pc [464] 1, pc [465] 2, pc [465, 2] 3, pc [465, 3] 4, pc [465, 4] 2, pc [465, 5] 3, pc [465, 6] 3, pc [465, 7] 3, pc [465, 8] 2, pc [465, 9] 1, pc [465, 10] 3, pc [466] 4, pc [466, 2] 3, pc [466, 3] 1, pc [466, 4] 2, pc [466, 5] 2, pc [466, 6] 3, pc [467] 2, pc [468] 2, pc [469] 3, pc [470] 4, pc [471] 2, pc [472] 3, pc [472, 2] 2, pc [472, 3] 1, pc [472, 4] 5, pc [473] 1, pc [474] 4, pc [475] 1, pc [476] 1, pc [477] 1, pc [478] 1, pc [479] 1, pc [481] 2, pc [482] 1, pc [483] 1, pc [484] 2, pc [485] 1, pc [486] 2, pc [487] 1, pc [488] 4, pc [489] 2, pc [490] 1, pc [491] 1, pc [492] 1, pc [493] 1, pc [494] 2, pc [495] 3, pc [496] 2, pc [497] 1, pc [498] 2, pc [499] 1, pc [500] 1, pc [501] 3, pc [502] 4, pc [503] 2, pc [504] 2, pc [505] 2, pc [506] 2, pc [507] 1, pc [508] 1, pc [509] 1, pc [510] 1, pc [511] 2, pc [512] 3, pc [512, 2] 1, pc [513] 1, pc [514] 2, pc [515] 2, pc [518] 2, pc [519] 1, pc [520] 1, pc [520, 2] 1, pc [520, 3] 1, pc [520, 4] 1, pc [520, 5] 1, pc [520, 6] 1, pc [520, 7] 1, pc [520, 8] 1, pc [520, 9] 1, pc [520, 10] 1, pc [520, 11] 1, pc [520, 12] 1, pc [520, 13] 1, pc [520, 14] 1, pc [520, 15] 1, pc [520, 16] 1, pc [520, 17] 1, pc [520, 18] 1, pc [520, 19] 2, pc [520, 20] 1, pc [521] 2, pc [522] 2, pc [523] 2, pc [524] 1, pc [525] 3, pc [526] 1, pc [527] 1, pc [528] 1, pc [529] 1, pc [529, 2] 2, pc [529, 3] 1, pc [530] 2, pc [531] 3, pc [532] 4, pc [533] 1, pc [536] 2, pc [537] 3, pc [538] 2, pc [539] 1, pc [539, 2] 1, pc [540] 2, pc [541] 1, pc [542] 2, pc [543] 1, pc [544] 2, pc [545] 4, pc [546] 1, pc [547] 1, pc [548] 1, pc [548, 2] 2, pc [548, 3] 2, pc [548, 4] 4, pc [549] 1, pc [550] 1, pc [551] 2, pc [552] 1, pc [553] 1, pc [554] 1, pc [555] 1, pc [556] 2, pc [557] 2, pc [558] 1, pc [559] 1, pc [560] 1, pc [561] 1, pc [562] 2, pc [563] 3, pc [564] 1, pc [565] 1, pc [566] 1, pc [567] 2, pc [568] 4, pc [569] 2, pc [570] 1, pc [572] 1, pc [573] 1, pc [574] 1, pc [575] 2, pc [576] 1, pc [577] 2, pc [578] 1, pc [579] 1, pc [580] 3, pc [581] 2, pc [582] 1, pc [583] 2, pc [584] 1, pc [585] 2, pc [586] 2, pc [587] 1, pc [587, 2] 4, pc [588] 1, pc [589] 2, pc [590] 2, pc [591] 3, pc [592] 1, pc [593] 1, pc [593, 2] 1, pc [594] 3, pc [595] 2, pc [596] 1, pc [597] 3, pc [598] 3, pc [599] 3, pc [600] 2, pc [601] 1, pc [602] 1, pc [603] 1, pc [604] 2, pc [605] 1, pc [605, 2] 4, pc [605, 3] 1, pc [605, 4] 1, pc [606] 2, pc [607] 1, pc [607, 2] 1, pc [608] 2, pc [609] 1, pc [610] 1, pc [611] 2, pc [612] 2, pc [613] 3, pc [614] 1, pc [615] 1, pc [616] 1, pc [616, 2] 1, pc [617] 2, pc [618] 1, pc [619] 2, pc [620] 1, pc [621] 1, pc [622] 1, pc [622, 2] 2, pc [623] 1, pc [624] 2, pc [624, 2] 1, pc [625] 3, pc [626] 2, pc [627] 3, pc [628] 1, pc [629] 2, pc [630] 1, pc [631] 1, pc [632] 1, pc [633] 1, pc [634] 1, pc [636] 1, pc [637] 2, pc [641] 1, pc [642] 3, pc [643] 1, pc [644] 1, pc [644, 2] 2, pc [645] 1, pc [646] 2, pc [647] 1, pc [648] 3, pc [648, 2] 2, pc [649] 1, pc [650] 3, pc [651] 2, pc [652] 1, pc [653] 1, pc [654] 1, pc [655] 1, pc [656] 1, pc [657] 1, pc [657, 2] 3, pc [658] 3, pc [659] 1, pc [660] 3, pc [661] 1, pc [662] 2, pc [663] 2, pc [664] 1, pc [664, 2] 2, pc [665] 1, pc [665, 2] 3, pc [666] 3, pc [667] 2, pc [667, 2] 2, pc [667, 3] 1, pc [668] 1, pc [669] 1, pc [670] 5, pc [670, 2] 3, pc [671] 1, pc [672] 2, pc [673] 1, pc [674] 2, pc [675] 2, pc [676] 3, pc [677] 1, pc [677, 2] 2, pc [678] 2, pc [679] 1, pc [680] 1, pc [680, 2] 2, pc [681] 3, pc [682] 1, pc [683] 1, pc [684] 1, pc [685] 2, pc [686] 1, pc [687] 1, pc [688] 3, pc [689] 1, pc [690] 1, pc [691] 2, pc [692] 1, pc [693] 2, pc [694] 1, pc [695] 1, pc [696] 1, pc [697] 2, pc [698] 1, pc [699] 1, pc [700] 1, pc [701] 1, pc [702] 3, pc [703] 1, pc [704] 1, pc [705] 1, pc [706] 1, pc [707] 2, pc [708] 1, pc [709] 1, pc [710] 1, pc [711] 1, pc [712] 1, pc [713] 1, pc [714] 2, pc [715] 3, pc [716] 1, pc [717] 3, pc [718] 2, pc [719] 2, pc [720] 2, pc [721] 1, pc [722] 2, pc [723] 1, pc [724] 1, pc [724, 2] 1, pc [725] 1, pc [726] 2, pc [727] 1, pc [728] 2, pc [729] 1, pc [730] 1, pc [731] 1, pc [732] 1, pc [734] 2, pc [735] 1, pc [736] 1, pc [738] 1, pc [739] 2, pc [740] 1, pc [741] 1, pc [742] 1, pc [743] 1, pc [744] 2, pc [745] 2, pc [747] 2, pc [748] 3, pc [749] 1, pc [750] 1, pc [751] 2, pc [752] 1, pc [755] 1, pc [756] 1, pc [758] 3, pc [759] 1, pc [760] 1, pc [761] 1, pc [762] 2, pc [763] 1, pc [764] 1, pc [765] 2, pc [766] 4, pc [766, 2] 2, pc [766, 3] 3, pc [767] 2, pc [768] 3, pc [769] 2, pc [770] 2, pc [771] 1, pc [772] 4, pc [773] 1, pc [774] 5, pc [775] 2, pc [776] 1, pc [777] 1, pc [778] 1, pc [778, 2] 4, pc [778, 3] 1, pc [778, 4] 1, pc [779] 1, pc [780] 1, pc [781] 2, pc [782] 1, pc [783] 3, pc [784] 1, pc [785] 1, pc [786] 4, pc [787] 1, pc [788] 1, pc [789] 3, pc [790] 2, pc [791] 4, pc [792] 1, pc [793] 1, pc [794] 1, pc [795] 1, pc [796] 1, pc [797] 4, pc [798] 1, pc [799] 1, pc [800] 1, pc [801] 1, pc [802] 1, pc [803] 1, pc [804] 1, pc [805] 1, pc [806] 3, pc [806, 2] 2, pc [806, 3] 2, pc [807] 1, pc [808] 2, pc [809] 1, pc [810] 1, pc [811] 6, pc [811, 2] 1, pc [812] 1, pc [813] 2, pc [814] 2, pc [815] 1, pc [816] 2, pc [817] 1, pc [817, 2] 2, pc [817, 3] 2, pc [817, 4] 1, pc [817, 5] 3, pc [817, 6] 1, pc [817, 7] 1, pc [817, 8] 2, pc [817, 9] 1, pc [817, 10] 2, pc [817, 11] 1, pc [817, 12] 2, pc [817, 13] 5, pc [818] 3, pc [819] 8, pc [820] 1, pc [821] 1, pc [822] 1, pc [823] 2, pc [824] 1, pc [824, 2] 3, pc [824, 3] 2, pc [825] 1, pc [826] 2, pc [827] 1, pc [828] 1, pc [829] 1, pc [830] 4, pc [831] 1, pc [832] 2, pc [833] 1, pc [834] 1, pc [834, 2] 2, pc [835] 1, pc [836] 1, pc [837] 2, pc [838] 1, pc [839] 2, pc [840] 3, pc [841] 1, pc [843] 4, pc [844] 1, pc [845] 1, pc [846] 1, pc [847] 1, pc [848] 1, pc [849] 1, pc [850] 1, pc [851] 1, pc [852] 1, pc [853] 2, pc [854] 1, pc [855] 2, pc [856] 1, pc [857] 1, pc [857, 2] 5, pc [858] 1, pc [859] 2, pc [859, 2] 3, pc [859, 3] 1, pc [860] 1, pc [860, 2] 4, pc [860, 3] 3, pc [861] 2, pc [862] 1, pc [863] 2, pc [864] 1, pc [865] 2, pc [866] 2, pc [867] 2, pc [868] 1, pc [869] 1, pc [870] 1, pc [871] 1, pc [872] 2, pc [873] 2, pc [873, 2] 1, pc [874] 1, pc [875] 2, pc [876] 1, pc [876, 2] 3, pc [876, 3] 2, pc [876, 4] 3, pc [876, 5] 3, pc [876, 6] 1, pc [876, 7] 3, pc [876, 8] 2, pc [876, 9] 2, pc [876, 10] 2, pc [877] 3, pc [878] 1, pc [879] 1, pc [880] 1, pc [881] 1, pc [882] 1, pc [883] 1, pc [884] 1, pc [885] 1, pc [886] 2, pc [887] 3, pc [889] 2, pc [890] 1, pc [891] 1, pc [892] 1, pc [893] 1, pc [894] 2, pc [895] 2, pc [896] 1, pc [897] 2, pc [897, 2] 2, pc [898] 2, pc [899] 1, pc [899, 2] 2, pc [900] 1, pc [901] 2, pc [902] 2, pc [902, 2] 1, pc [903] 4, pc [904] 1, pc [904, 2] 4, pc [904, 3] 1, pc [905] 2, pc [906] 1, pc [906, 2] 2, pc [907] 2, pc [908] 5, pc [909] 1, pc [909, 2] 1, pc [910] 1, pc [911] 1, pc [912] 2, pc [913] 1, pc [914] 1, pc [915] 2, pc [916] 1, pc [917] 1, pc [918] 1, pc [919] 4, pc [920] 1, pc [921] 1, pc [922] 1, pc [923] 1, pc [924] 1, pc [925] 1, pc [926] 2, pc [927] 4, pc [928] 1, pc [929] 1, pc [930] 2, pc [931] 1, pc [932] 1, pc [933] 1, pc [934] 3, pc [935] 1, pc [936] 3, pc [937] 1, pc [938] 1, pc [939] 1, pc [940] 2, pc [941] 3, pc [942] 1, pc [943] 2, pc [944] 2, pc [945] 1, pc [946] 1, pc [947] 3, pc [948] 1, pc [949] 1, pc [950] 2, pc [951] 1, pc [952] 2, pc [953] 1, pc [954] 1, pc [955] 1, pc [956] 2, pc [957] 2, pc [958] 1, pc [958, 2] 2, pc [959] 1, pc [960] 1, pc [961] 1, pc [962] 1, pc [963] 1, pc [964] 1, pc [965] 1, pc [966] 2, pc [967] 1, pc [968] 3, pc [969] 3, pc [969, 2] 2, pc [970] 2, pc [971] 1, pc [972] 3, pc [973] 2, pc [974] 1, pc [975] 1, pc [976] 5, pc [977] 1, pc [978] 1, pc [979] 4, pc [980] 1, pc [981] 1, pc [982] 1, pc [983] 1, pc [984] 1, pc [985] 2, pc [986] 2, pc [987] 1, pc [988] 1, pc [989] 2, pc [990] 1, pc [991] 1, pc [992] 1, pc [993] 2, pc [994] 2, pc [995] 1, pc [996] 1, pc [997] 2, pc [998] 1, pc [999] 2, pc [1001] 2, pc [1002] 2, pc [1003] 1, pc [1004] 3, pc [1005] 1, pc [1006] 3, pc [1007] 2, pc [1008] 1, pc [1009] 1, pc [1010] 1, pc [1011] 2, pc [1012] 3, pc [1013] 3, pc [1014] 4, pc [1015] 1, pc [1016] 2, pc [1017] 2, pc [1018] 2, pc [1019] 2, pc [1020] 1, pc [1021] 1, pc [1022] 1, pc [1023] 2, pc [1024] 1, pc [1025] 1, pc [1026] 1, pc [1027] 1, pc [1028] 3, pc [1029] 1, pc [1030] 1, pc [1031] 2, pc [1032] 4, pc [1033] 3, pc [1034] 2, pc [1035] 2, pc [1036] 1, pc [1037] 3, pc [1038] 3, pc [1039] 1, pc [1040] 2, pc [1041] 1, pc [1042] 2, pc [1043] 2, pc [1044] 3, pc [1045] 2, pc [1046] 2, pc [1047] 5, pc [1048] 1, pc [1049] 2, pc [1050] 5]

def minpoItemCounts : List ItemCount := [ic [13] 1 10, ic [37] 1 6, ic [95] 1 2, ic [95] 3 2, ic [98, 2] 1 2, ic [103] 1 2, ic [111] 1 2, ic [117] 2 3, ic [124] 2 2, ic [125] 1 6, ic [137] 1 3, ic [147] 1 4, ic [148] 1 4, ic [149] 1 2, ic [151] 1 3, ic [166] 1 2, ic [168] 1 2, ic [204] 1 3, ic [209] 1 3, ic [233] 3 3, ic [252] 2 2, ic [252] 4 4, ic [258] 2 2, ic [264, 3] 2 2, ic [264, 10] 2 2, ic [306] 1 5, ic [308, 2] 1 4, ic [311] 1 8, ic [325] 1 3, ic [330] 1 3, ic [383] 1 3, ic [384] 1 4, ic [395] 1 2, ic [398, 3] 2 3, ic [398, 20] 1 4, ic [415] 2 3, ic [424, 2] 1 3, ic [424, 3] 1 2, ic [424, 3] 2 2, ic [424, 5] 1 2, ic [424, 7] 1 2, ic [425, 4] 1 2, ic [450] 1 2, ic [460] 1 3, ic [465, 4] 1 3, ic [465, 4] 2 2, ic [465, 6] 2 4, ic [465, 9] 1 3, ic [465, 10] 1 3, ic [469] 2 2, ic [488] 4 4, ic [494] 1 2, ic [497] 1 4, ic [501] 3 5, ic [509] 1 2, ic [512] 2 2, ic [513] 1 3, ic [542] 1 5, ic [542] 2 2, ic [548, 2] 1 2, ic [548, 4] 1 2, ic [563] 2 4, ic [602] 1 4, ic [605, 4] 1 2, ic [607, 2] 1 2, ic [617] 1 3, ic [622, 2] 1 2, ic [624, 2] 1 2, ic [634] 1 2, ic [648] 3 2, ic [651] 2 2, ic [653] 1 3, ic [679] 1 4, ic [682] 1 4, ic [688] 1 3, ic [724] 1 2, ic [725] 1 3, ic [742] 1 2, ic [765] 1 2, ic [766, 2] 2 2, ic [766, 3] 1 3, ic [770] 1 4, ic [775] 1 4, ic [777] 1 4, ic [778] 1 4, ic [786] 1 3, ic [802] 1 2, ic [814] 1 3, ic [817, 10] 1 2, ic [818] 3 2, ic [819] 7 2, ic [824, 2] 1 3, ic [838] 1 2, ic [847] 1 5, ic [851] 1 4, ic [873, 2] 1 3, ic [889] 1 2, ic [891] 1 5, ic [900] 1 4, ic [904, 3] 1 2, ic [921] 1 3, ic [969] 1 2, ic [970] 1 4, ic [974] 1 3, ic [1028] 1 2, ic [1029] 1 2, ic [1037] 1 2, ic [1042] 1 2, ic [1046] 2 3, ic [1047] 1 3]

def minpoRefs : List Ref := [
  mkRef [113] 1 [98] 3 0,
  mkRef [125] 1 [264, 2] 1 0,
  mkRef [125] 1 [264, 2] 4 0,
  mkRef [125] 1 [264, 2] 4 0,
  mkRef [125] 3 [264, 8] 1 0,
]

def minpoDanglingRefs : List Ref := [
]

def minpoRefsOk : Bool := minpoRefs.all (refOkIn minpoArticles minpoParaCounts minpoItemCounts)

theorem minpo_refs_ok : minpoRefsOk = true := by native_decide
theorem minpo_dangling_refs_not_ok : minpoDanglingRefs.all (fun r => !(refOkIn minpoArticles minpoParaCounts minpoItemCounts r)) = true := by native_decide
theorem minpo_refs_count : minpoRefs.length = 5 := by native_decide

