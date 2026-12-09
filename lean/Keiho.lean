set_option maxRecDepth 10000
-- 刑法 本則の参照構造 - 自動生成
-- law_id: 140AC0000000045
-- revision: 140AC0000000045_20260521_507AC0000000039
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

def articles : List ArticleId := [aid [1], aid [2], aid [3], aid [3, 2], aid [4], aid [4, 2], aid [5], aid [6], aid [7], aid [7, 2], aid [8], aid [9], aid [10], aid [11], aid [12], aid [14], aid [15], aid [16], aid [17], aid [18], aid [19], aid [19, 2], aid [20], aid [21], aid [22], aid [23], aid [24], aid [25], aid [25, 2], aid [26], aid [26, 2], aid [26, 3], aid [27], aid [27, 2], aid [27, 3], aid [27, 4], aid [27, 5], aid [27, 6], aid [27, 7], aid [28], aid [29], aid [30], aid [31], aid [32], aid [33], aid [34], aid [34, 2], aid [35], aid [36], aid [37], aid [38], aid [39], aid [41], aid [42], aid [43], aid [44], aid [45], aid [46], aid [47], aid [48], aid [49], aid [50], aid [51], aid [52], aid [53], aid [54], aid [56], aid [57], aid [59], aid [60], aid [61], aid [62], aid [63], aid [64], aid [65], aid [66], aid [67], aid [68], aid [69], aid [70], aid [71], aid [72], aid [77], aid [78], aid [79], aid [80], aid [81], aid [82], aid [87], aid [88], aid [92], aid [93], aid [94], aid [95], aid [95, 2], aid [96], aid [96, 2], aid [96, 3], aid [96, 4], aid [96, 5], aid [96, 6], aid [97], aid [98], aid [99], aid [100], aid [101], aid [102], aid [103], aid [104], aid [105], aid [105, 2], aid [106], aid [107], aid [108], aid [109], aid [110], aid [111], aid [112], aid [113], aid [114], aid [115], aid [116], aid [117], aid [117, 2], aid [118], aid [119], aid [120], aid [121], aid [122], aid [123], aid [124], aid [125], aid [126], aid [127], aid [128], aid [129], aid [130], aid [132], aid [133], aid [134], aid [135], aid [136], aid [137], aid [138], aid [139], aid [140], aid [141], aid [142], aid [143], aid [144], aid [145], aid [146], aid [147], aid [148], aid [149], aid [150], aid [151], aid [152], aid [153], aid [154], aid [155], aid [156], aid [157], aid [158], aid [159], aid [160], aid [161], aid [161, 2], aid [162], aid [163], aid [163, 2], aid [163, 3], aid [163, 4], aid [163, 5], aid [164], aid [165], aid [166], aid [167], aid [168], aid [168, 2], aid [168, 3], aid [169], aid [170], aid [171], aid [172], aid [173], aid [174], aid [175], aid [176], aid [177], aid [179], aid [180], aid [181], aid [182], aid [183], aid [184], aid [185], aid [186], aid [187], aid [188], aid [189], aid [190], aid [191], aid [192], aid [193], aid [194], aid [195], aid [196], aid [197], aid [197, 2], aid [197, 3], aid [197, 4], aid [197, 5], aid [198], aid [199], aid [201], aid [202], aid [203], aid [204], aid [205], aid [206], aid [207], aid [208], aid [208, 2], aid [209], aid [210], aid [211], aid [212], aid [213], aid [214], aid [215], aid [216], aid [217], aid [218], aid [219], aid [220], aid [221], aid [222], aid [223], aid [224], aid [225], aid [225, 2], aid [226], aid [226, 2], aid [226, 3], aid [227], aid [228], aid [228, 2], aid [228, 3], aid [229], aid [230], aid [230, 2], aid [231], aid [232], aid [233], aid [234], aid [234, 2], aid [235], aid [235, 2], aid [236], aid [237], aid [238], aid [239], aid [240], aid [241], aid [242], aid [243], aid [244], aid [245], aid [246], aid [246, 2], aid [247], aid [248], aid [249], aid [250], aid [251], aid [252], aid [253], aid [254], aid [255], aid [256], aid [257], aid [258], aid [259], aid [260], aid [261], aid [262], aid [262, 2], aid [263], aid [264]]

def paraCounts : List ParaCount := [pc [1] 2, pc [2] 1, pc [3] 1, pc [3, 2] 1, pc [4] 1, pc [4, 2] 1, pc [5] 1, pc [6] 1, pc [7] 2, pc [7, 2] 1, pc [8] 1, pc [9] 1, pc [10] 3, pc [11] 2, pc [12] 3, pc [14] 2, pc [15] 1, pc [16] 2, pc [17] 1, pc [18] 6, pc [19] 2, pc [19, 2] 1, pc [20] 1, pc [21] 1, pc [22] 1, pc [23] 2, pc [24] 2, pc [25] 2, pc [25, 2] 3, pc [26] 1, pc [26, 2] 1, pc [26, 3] 1, pc [27] 6, pc [27, 2] 3, pc [27, 3] 3, pc [27, 4] 1, pc [27, 5] 1, pc [27, 6] 1, pc [27, 7] 6, pc [28] 1, pc [29] 3, pc [30] 2, pc [31] 1, pc [32] 1, pc [33] 2, pc [34] 2, pc [34, 2] 2, pc [35] 1, pc [36] 2, pc [37] 2, pc [38] 3, pc [39] 2, pc [41] 1, pc [42] 2, pc [43] 1, pc [44] 1, pc [45] 1, pc [46] 2, pc [47] 1, pc [48] 2, pc [49] 2, pc [50] 1, pc [51] 2, pc [52] 1, pc [53] 2, pc [54] 2, pc [56] 2, pc [57] 1, pc [59] 1, pc [60] 1, pc [61] 2, pc [62] 2, pc [63] 1, pc [64] 1, pc [65] 2, pc [66] 1, pc [67] 1, pc [68] 1, pc [69] 1, pc [70] 1, pc [71] 1, pc [72] 1, pc [77] 2, pc [78] 1, pc [79] 1, pc [80] 1, pc [81] 1, pc [82] 1, pc [87] 1, pc [88] 1, pc [92] 2, pc [93] 1, pc [94] 1, pc [95] 2, pc [95, 2] 1, pc [96] 1, pc [96, 2] 1, pc [96, 3] 2, pc [96, 4] 1, pc [96, 5] 1, pc [96, 6] 2, pc [97] 1, pc [98] 1, pc [99] 1, pc [100] 2, pc [101] 1, pc [102] 1, pc [103] 1, pc [104] 1, pc [105] 1, pc [105, 2] 1, pc [106] 1, pc [107] 1, pc [108] 1, pc [109] 2, pc [110] 2, pc [111] 2, pc [112] 1, pc [113] 1, pc [114] 1, pc [115] 1, pc [116] 2, pc [117] 2, pc [117, 2] 1, pc [118] 2, pc [119] 1, pc [120] 2, pc [121] 1, pc [122] 1, pc [123] 1, pc [124] 2, pc [125] 2, pc [126] 3, pc [127] 1, pc [128] 1, pc [129] 2, pc [130] 1, pc [132] 1, pc [133] 1, pc [134] 2, pc [135] 1, pc [136] 1, pc [137] 1, pc [138] 1, pc [139] 2, pc [140] 1, pc [141] 1, pc [142] 1, pc [143] 1, pc [144] 1, pc [145] 1, pc [146] 1, pc [147] 1, pc [148] 2, pc [149] 2, pc [150] 1, pc [151] 1, pc [152] 1, pc [153] 1, pc [154] 2, pc [155] 3, pc [156] 1, pc [157] 3, pc [158] 2, pc [159] 3, pc [160] 1, pc [161] 2, pc [161, 2] 4, pc [162] 2, pc [163] 2, pc [163, 2] 3, pc [163, 3] 1, pc [163, 4] 3, pc [163, 5] 1, pc [164] 2, pc [165] 2, pc [166] 2, pc [167] 2, pc [168] 1, pc [168, 2] 3, pc [168, 3] 1, pc [169] 1, pc [170] 1, pc [171] 1, pc [172] 1, pc [173] 1, pc [174] 1, pc [175] 2, pc [176] 3, pc [177] 3, pc [179] 2, pc [180] 1, pc [181] 2, pc [182] 3, pc [183] 1, pc [184] 1, pc [185] 1, pc [186] 2, pc [187] 3, pc [188] 2, pc [189] 1, pc [190] 1, pc [191] 1, pc [192] 1, pc [193] 1, pc [194] 1, pc [195] 2, pc [196] 1, pc [197] 2, pc [197, 2] 1, pc [197, 3] 3, pc [197, 4] 1, pc [197, 5] 1, pc [198] 1, pc [199] 1, pc [201] 1, pc [202] 1, pc [203] 1, pc [204] 1, pc [205] 1, pc [206] 1, pc [207] 1, pc [208] 1, pc [208, 2] 2, pc [209] 2, pc [210] 1, pc [211] 1, pc [212] 1, pc [213] 1, pc [214] 1, pc [215] 2, pc [216] 1, pc [217] 1, pc [218] 1, pc [219] 1, pc [220] 1, pc [221] 1, pc [222] 2, pc [223] 3, pc [224] 1, pc [225] 1, pc [225, 2] 2, pc [226] 1, pc [226, 2] 5, pc [226, 3] 1, pc [227] 4, pc [228] 1, pc [228, 2] 1, pc [228, 3] 1, pc [229] 1, pc [230] 2, pc [230, 2] 3, pc [231] 1, pc [232] 2, pc [233] 1, pc [234] 1, pc [234, 2] 2, pc [235] 1, pc [235, 2] 1, pc [236] 2, pc [237] 1, pc [238] 1, pc [239] 1, pc [240] 1, pc [241] 3, pc [242] 1, pc [243] 1, pc [244] 3, pc [245] 1, pc [246] 2, pc [246, 2] 1, pc [247] 1, pc [248] 1, pc [249] 2, pc [250] 1, pc [251] 1, pc [252] 2, pc [253] 1, pc [254] 1, pc [255] 1, pc [256] 2, pc [257] 2, pc [258] 1, pc [259] 1, pc [260] 1, pc [261] 1, pc [262] 1, pc [262, 2] 1, pc [263] 1, pc [264] 1]

def itemCounts : List ItemCount := [ic [2] 1 8, ic [3] 1 17, ic [3, 2] 1 6, ic [4] 1 3, ic [19] 1 4, ic [25] 1 2, ic [26] 1 3, ic [26, 2] 1 3, ic [27] 3 2, ic [27, 2] 1 3, ic [27, 4] 1 3, ic [27, 5] 1 2, ic [27, 7] 3 2, ic [29] 1 4, ic [32] 1 6, ic [68] 1 6, ic [72] 1 4, ic [77] 1 3, ic [96, 2] 1 3, ic [106] 1 3, ic [155] 1 2, ic [159] 1 2, ic [168, 2] 1 2, ic [176] 1 8, ic [182] 1 3, ic [182] 3 2]

def refs : List Ref := [
  mkRef [2] 1 [77] 0 0,
  mkRef [2] 1 [78] 0 0,
  mkRef [2] 1 [79] 0 0,
  mkRef [2] 1 [81] 0 0,
  mkRef [2] 1 [82] 0 0,
  mkRef [2] 1 [87] 0 0,
  mkRef [2] 1 [88] 0 0,
  mkRef [2] 1 [148] 0 0,
  mkRef [2] 1 [154] 0 0,
  mkRef [2] 1 [155] 0 0,
  mkRef [2] 1 [157] 0 0,
  mkRef [2] 1 [158] 0 0,
  mkRef [2] 1 [161, 2] 0 0,
  mkRef [2] 1 [162] 0 0,
  mkRef [2] 1 [163] 0 0,
  mkRef [2] 1 [163, 2] 0 0,
  mkRef [2] 1 [163, 3] 0 0,
  mkRef [2] 1 [163, 4] 0 0,
  mkRef [2] 1 [163, 5] 0 0,
  mkRef [2] 1 [164] 0 0,
  mkRef [2] 1 [165] 0 0,
  mkRef [2] 1 [166] 0 0,
  mkRef [2] 1 [164] 2 0,
  mkRef [2] 1 [165] 2 0,
  mkRef [2] 1 [166] 2 0,
  mkRef [3] 1 [108] 0 0,
  mkRef [3] 1 [109] 1 0,
  mkRef [3] 1 [119] 0 0,
  mkRef [3] 1 [159] 0 0,
  mkRef [3] 1 [160] 0 0,
  mkRef [3] 1 [161] 0 0,
  mkRef [3] 1 [161, 2] 0 0,
  mkRef [3] 1 [167] 0 0,
  mkRef [3] 1 [176] 0 0,
  mkRef [3] 1 [177] 0 0,
  mkRef [3] 1 [179] 0 0,
  mkRef [3] 1 [180] 0 0,
  mkRef [3] 1 [181] 0 0,
  mkRef [3] 1 [184] 0 0,
  mkRef [3] 1 [198] 0 0,
  mkRef [3] 1 [199] 0 0,
  mkRef [3] 1 [204] 0 0,
  mkRef [3] 1 [205] 0 0,
  mkRef [3] 1 [214] 0 0,
  mkRef [3] 1 [215] 0 0,
  mkRef [3] 1 [216] 0 0,
  mkRef [3] 1 [218] 0 0,
  mkRef [3] 1 [219] 0 0,
  mkRef [3] 1 [220] 0 0,
  mkRef [3] 1 [221] 0 0,
  mkRef [3] 1 [224] 0 0,
  mkRef [3] 1 [225] 0 0,
  mkRef [3] 1 [225, 2] 0 0,
  mkRef [3] 1 [226] 0 0,
  mkRef [3] 1 [226, 2] 0 0,
  mkRef [3] 1 [226, 3] 0 0,
  mkRef [3] 1 [227] 0 0,
  mkRef [3] 1 [228] 0 0,
  mkRef [3] 1 [230] 0 0,
  mkRef [3] 1 [235] 0 0,
  mkRef [3] 1 [235, 2] 0 0,
  mkRef [3] 1 [236] 0 0,
  mkRef [3] 1 [238] 0 0,
  mkRef [3] 1 [239] 0 0,
  mkRef [3] 1 [240] 0 0,
  mkRef [3] 1 [241] 1 0,
  mkRef [3] 1 [243] 0 0,
  mkRef [3] 1 [246] 0 0,
  mkRef [3] 1 [246, 2] 0 0,
  mkRef [3] 1 [247] 0 0,
  mkRef [3] 1 [248] 0 0,
  mkRef [3] 1 [249] 0 0,
  mkRef [3] 1 [250] 0 0,
  mkRef [3] 1 [253] 0 0,
  mkRef [3] 1 [256] 2 0,
  mkRef [3, 2] 1 [176] 0 0,
  mkRef [3, 2] 1 [177] 0 0,
  mkRef [3, 2] 1 [179] 0 0,
  mkRef [3, 2] 1 [180] 0 0,
  mkRef [3, 2] 1 [181] 0 0,
  mkRef [3, 2] 1 [199] 0 0,
  mkRef [3, 2] 1 [204] 0 0,
  mkRef [3, 2] 1 [205] 0 0,
  mkRef [3, 2] 1 [220] 0 0,
  mkRef [3, 2] 1 [221] 0 0,
  mkRef [3, 2] 1 [224] 0 0,
  mkRef [3, 2] 1 [225] 0 0,
  mkRef [3, 2] 1 [225, 2] 0 0,
  mkRef [3, 2] 1 [226] 0 0,
  mkRef [3, 2] 1 [226, 2] 0 0,
  mkRef [3, 2] 1 [226, 3] 0 0,
  mkRef [3, 2] 1 [227] 0 0,
  mkRef [3, 2] 1 [228] 0 0,
  mkRef [3, 2] 1 [236] 0 0,
  mkRef [3, 2] 1 [238] 0 0,
  mkRef [3, 2] 1 [239] 0 0,
  mkRef [3, 2] 1 [240] 0 0,
  mkRef [3, 2] 1 [241] 1 0,
  mkRef [4] 1 [101] 0 0,
  mkRef [4] 1 [156] 0 0,
  mkRef [4] 1 [193] 0 0,
  mkRef [4] 1 [195] 2 0,
  mkRef [4] 1 [197] 0 0,
  mkRef [4] 1 [197, 2] 0 0,
  mkRef [4] 1 [197, 3] 0 0,
  mkRef [4] 1 [197, 4] 0 0,
  mkRef [4] 1 [195] 2 0,
  mkRef [4] 1 [196] 0 0,
  mkRef [4, 2] 1 [2] 0 0,
  mkRef [20] 1 [19] 1 1,
  mkRef [25, 2] 3 [26, 2] 0 2,
  mkRef [26] 1 [25] 1 2,
  mkRef [26, 2] 1 [25, 2] 1 0,
  mkRef [26, 3] 1 [27, 7] 2 0,
  mkRef [26, 3] 1 [27, 6] 0 0,
  mkRef [26, 3] 1 [27, 7] 6 0,
  mkRef [27] 3 [25] 0 0,
  mkRef [27] 3 [26] 0 0,
  mkRef [27] 3 [26, 2] 0 0,
  mkRef [27] 3 [27, 4] 0 0,
  mkRef [27] 3 [34, 2] 0 0,
  mkRef [27, 3] 3 [27, 5] 0 2,
  mkRef [27, 4] 1 [27, 2] 1 3,
  mkRef [27, 5] 1 [27, 3] 1 0,
  mkRef [27, 7] 3 [25] 1 0,
  mkRef [27, 7] 3 [27, 2] 1 0,
  mkRef [27, 7] 3 [27, 4] 0 0,
  mkRef [27, 7] 3 [27, 5] 0 0,
  mkRef [27, 7] 3 [34, 2] 0 0,
  mkRef [27, 7] 3 [56] 1 0,
  mkRef [48] 1 [46] 1 0,
  mkRef [53] 1 [46] 0 0,
  mkRef [54] 2 [49] 2 0,
  mkRef [71] 1 [68] 0 0,
  mkRef [87] 1 [81] 0 0,
  mkRef [87] 1 [82] 0 0,
  mkRef [88] 1 [81] 0 0,
  mkRef [88] 1 [82] 0 0,
  mkRef [96, 5] 1 [96] 0 0,
  mkRef [111] 1 [109] 2 0,
  mkRef [111] 1 [108] 0 0,
  mkRef [111] 1 [109] 1 0,
  mkRef [112] 1 [108] 0 0,
  mkRef [112] 1 [109] 1 0,
  mkRef [113] 1 [108] 0 0,
  mkRef [113] 1 [109] 1 0,
  mkRef [115] 1 [109] 1 0,
  mkRef [115] 1 [110] 1 0,
  mkRef [116] 1 [108] 0 0,
  mkRef [116] 1 [109] 0 0,
  mkRef [116] 2 [109] 0 0,
  mkRef [116] 2 [110] 0 0,
  mkRef [117] 1 [108] 0 0,
  mkRef [117] 1 [109] 0 0,
  mkRef [117] 1 [109] 0 0,
  mkRef [117] 1 [110] 0 0,
  mkRef [117, 2] 1 [116] 0 0,
  mkRef [122] 1 [119] 0 0,
  mkRef [122] 1 [120] 0 0,
  mkRef [127] 1 [125] 0 0,
  mkRef [128] 1 [124] 1 0,
  mkRef [128] 1 [125] 0 0,
  mkRef [128] 1 [126] 1 0,
  mkRef [132] 1 [130] 0 0,
  mkRef [155] 1 [165] 0 0,
  mkRef [155] 1 [167] 0 0,
  mkRef [155] 1 [165] 0 0,
  mkRef [155] 1 [167] 0 0,
  mkRef [158] 1 [154] 0 0,
  mkRef [163, 4] 1 [163, 2] 1 0,
  mkRef [163, 4] 2 [163, 2] 1 0,
  mkRef [163, 5] 1 [163, 2] 0 0,
  mkRef [168] 1 [164] 2 0,
  mkRef [168] 1 [165] 2 0,
  mkRef [168] 1 [166] 2 0,
  mkRef [177] 1 [179] 2 0,
  mkRef [179] 1 [176] 1 0,
  mkRef [179] 2 [177] 1 0,
  mkRef [180] 1 [176] 0 0,
  mkRef [180] 1 [177] 0 0,
  mkRef [181] 1 [176] 0 0,
  mkRef [181] 1 [179] 1 0,
  mkRef [181] 2 [177] 0 0,
  mkRef [181] 2 [179] 2 0,
  mkRef [191] 1 [189] 0 0,
  mkRef [198] 1 [197] 0 0,
  mkRef [198] 1 [197, 2] 0 0,
  mkRef [198] 1 [197, 3] 0 0,
  mkRef [198] 1 [197, 4] 0 0,
  mkRef [201] 1 [199] 0 0,
  mkRef [203] 1 [199] 0 0,
  mkRef [227] 1 [224] 0 0,
  mkRef [227] 1 [225] 0 0,
  mkRef [227] 2 [225, 2] 1 0,
  mkRef [227] 4 [225, 2] 1 0,
  mkRef [228] 1 [224] 0 0,
  mkRef [228] 1 [225] 0 0,
  mkRef [228] 1 [225, 2] 1 0,
  mkRef [228] 1 [226] 0 0,
  mkRef [228] 1 [226, 2] 0 0,
  mkRef [228] 1 [226, 3] 0 0,
  mkRef [228, 2] 1 [225, 2] 0 0,
  mkRef [228, 2] 1 [227] 2 0,
  mkRef [228, 3] 1 [225, 2] 1 0,
  mkRef [229] 1 [224] 0 0,
  mkRef [229] 1 [227] 1 0,
  mkRef [241] 1 [177] 0 0,
  mkRef [243] 1 [235] 0 0,
  mkRef [243] 1 [235, 2] 0 0,
  mkRef [243] 1 [236] 0 0,
  mkRef [243] 1 [238] 0 0,
  mkRef [243] 1 [239] 0 0,
  mkRef [243] 1 [240] 0 0,
  mkRef [243] 1 [241] 3 0,
  mkRef [244] 1 [235] 0 0,
  mkRef [244] 1 [235, 2] 0 0,
  mkRef [251] 1 [242] 0 0,
  mkRef [251] 1 [244] 0 0,
  mkRef [251] 1 [245] 0 0,
  mkRef [255] 1 [244] 0 0,
  mkRef [264] 1 [259] 0 0,
  mkRef [264] 1 [261] 0 0,
]

def danglingRefs : List Ref := [
]

def refOk (r : Ref) : Bool := refOkIn articles paraCounts itemCounts r

def allRefsOk : Bool := refs.all refOk

theorem all_refs_ok : allRefsOk = true := by native_decide
theorem dangling_refs_not_ok : danglingRefs.all (fun r => !(refOk r)) = true := by native_decide
theorem refs_count : refs.length = 222 := by native_decide
theorem dangling_refs_count : danglingRefs.length = 0 := by native_decide
theorem articles_count : articles.length = 290 := by native_decide

def relativeRefs : List Ref := [
  mkRef [1] 2 [1] 1 0,
  mkRef [3] 1 [2] 0 5,
  mkRef [3] 1 [167] 2 0,
  mkRef [3] 1 [218] 0 0,
  mkRef [3, 2] 1 [241] 1 0,
  mkRef [4, 2] 1 [4] 0 0,
  mkRef [10] 1 [9] 0 0,
  mkRef [19, 2] 1 [19] 1 3,
  mkRef [25] 2 [25] 1 0,
  mkRef [25] 2 [25, 2] 1 0,
  mkRef [25, 2] 1 [25] 1 0,
  mkRef [25, 2] 1 [25] 2 0,
  mkRef [25, 2] 2 [25, 2] 1 0,
  mkRef [25, 2] 3 [25, 2] 2 0,
  mkRef [25, 2] 3 [25] 2 0,
  mkRef [26] 1 [26, 2] 0 3,
  mkRef [26, 3] 1 [27] 2 0,
  mkRef [26, 3] 1 [27] 6 0,
  mkRef [27] 2 [27] 1 0,
  mkRef [27] 2 [27] 1 0,
  mkRef [27] 3 [27] 2 0,
  mkRef [27] 3 [27] 2 0,
  mkRef [27] 3 [27, 2] 1 0,
  mkRef [27] 4 [27] 2 0,
  mkRef [27] 4 [27] 2 0,
  mkRef [27] 5 [27] 2 0,
  mkRef [27, 2] 2 [27, 2] 1 0,
  mkRef [27, 2] 3 [27, 2] 2 0,
  mkRef [27, 3] 1 [27, 2] 1 0,
  mkRef [27, 3] 2 [27, 3] 1 0,
  mkRef [27, 3] 3 [27, 3] 2 0,
  mkRef [27, 7] 2 [27, 7] 1 0,
  mkRef [27, 7] 2 [27, 7] 1 0,
  mkRef [27, 7] 2 [27, 7] 1 0,
  mkRef [27, 7] 3 [27, 7] 2 0,
  mkRef [27, 7] 3 [27, 7] 2 0,
  mkRef [27, 7] 3 [27, 7] 1 0,
  mkRef [27, 7] 4 [27, 7] 2 0,
  mkRef [27, 7] 4 [27, 7] 2 0,
  mkRef [27, 7] 5 [27, 7] 2 0,
  mkRef [29] 3 [29] 2 0,
  mkRef [30] 2 [30] 1 0,
  mkRef [37] 2 [37] 1 0,
  mkRef [42] 2 [42] 1 0,
  mkRef [51] 2 [51] 1 0,
  mkRef [54] 2 [54] 1 0,
  mkRef [56] 2 [56] 1 0,
  mkRef [61] 2 [61] 1 0,
  mkRef [71] 1 [70] 0 0,
  mkRef [77] 2 [77] 1 0,
  mkRef [77] 2 [77] 1 3,
  mkRef [92] 2 [92] 1 0,
  mkRef [95] 2 [95] 1 0,
  mkRef [96, 3] 2 [96, 3] 1 0,
  mkRef [96, 5] 1 [96, 4] 0 0,
  mkRef [96, 6] 2 [96, 6] 1 0,
  mkRef [98] 1 [97] 0 0,
  mkRef [100] 2 [100] 1 0,
  mkRef [109] 2 [109] 1 0,
  mkRef [110] 2 [110] 1 0,
  mkRef [111] 1 [110] 2 0,
  mkRef [111] 2 [110] 2 0,
  mkRef [111] 2 [110] 1 0,
  mkRef [116] 2 [116] 1 0,
  mkRef [117] 2 [117] 1 0,
  mkRef [117, 2] 1 [117] 1 0,
  mkRef [120] 1 [119] 0 0,
  mkRef [120] 2 [120] 1 0,
  mkRef [124] 2 [124] 1 0,
  mkRef [125] 2 [125] 1 0,
  mkRef [126] 2 [126] 1 0,
  mkRef [127] 1 [126] 0 0,
  mkRef [129] 2 [129] 1 0,
  mkRef [134] 2 [134] 1 0,
  mkRef [148] 2 [148] 1 0,
  mkRef [149] 2 [149] 1 0,
  mkRef [154] 2 [154] 1 0,
  mkRef [155] 2 [155] 1 0,
  mkRef [158] 1 [157] 0 0,
  mkRef [158] 1 [157] 1 0,
  mkRef [158] 1 [157] 2 0,
  mkRef [158] 2 [158] 1 0,
  mkRef [159] 2 [159] 1 0,
  mkRef [161] 2 [161] 1 0,
  mkRef [161, 2] 2 [161, 2] 1 0,
  mkRef [161, 2] 4 [161, 2] 3 0,
  mkRef [162] 2 [162] 1 0,
  mkRef [163] 2 [163] 1 0,
  mkRef [163, 2] 2 [163, 2] 1 0,
  mkRef [163, 2] 2 [163, 2] 1 0,
  mkRef [163, 2] 2 [163, 2] 1 0,
  mkRef [163, 2] 3 [163, 2] 1 0,
  mkRef [163, 2] 3 [163, 2] 1 0,
  mkRef [163, 3] 1 [163, 2] 1 0,
  mkRef [163, 3] 1 [163, 2] 3 0,
  mkRef [163, 4] 1 [163, 2] 1 0,
  mkRef [163, 4] 2 [163, 4] 1 0,
  mkRef [163, 4] 2 [163, 4] 1 0,
  mkRef [163, 4] 3 [163, 4] 1 0,
  mkRef [163, 5] 1 [163, 4] 1 0,
  mkRef [164] 2 [164] 1 0,
  mkRef [165] 2 [165] 1 0,
  mkRef [166] 2 [166] 1 0,
  mkRef [167] 2 [167] 1 0,
  mkRef [168] 1 [167] 2 0,
  mkRef [168, 2] 2 [168, 2] 1 1,
  mkRef [168, 2] 2 [168, 2] 1 0,
  mkRef [168, 2] 3 [168, 2] 2 0,
  mkRef [168, 3] 1 [168, 2] 1 0,
  mkRef [168, 3] 1 [168, 2] 1 0,
  mkRef [170] 1 [169] 0 0,
  mkRef [173] 1 [172] 0 0,
  mkRef [175] 2 [175] 1 0,
  mkRef [175] 2 [175] 1 0,
  mkRef [175] 2 [175] 1 0,
  mkRef [176] 2 [176] 1 0,
  mkRef [177] 1 [176] 1 0,
  mkRef [177] 2 [177] 1 0,
  mkRef [180] 1 [179] 0 0,
  mkRef [182] 2 [182] 1 0,
  mkRef [195] 2 [195] 1 0,
  mkRef [197, 3] 2 [197, 3] 1 0,
  mkRef [203] 1 [202] 0 0,
  mkRef [208, 2] 2 [208, 2] 1 0,
  mkRef [209] 2 [209] 1 0,
  mkRef [215] 2 [215] 1 0,
  mkRef [216] 1 [215] 0 0,
  mkRef [221] 1 [220] 0 0,
  mkRef [222] 2 [222] 1 0,
  mkRef [223] 2 [223] 1 0,
  mkRef [225, 2] 2 [225, 2] 1 0,
  mkRef [226, 2] 4 [226, 2] 3 0,
  mkRef [228] 1 [227] 1 0,
  mkRef [229] 1 [224] 0 0,
  mkRef [230, 2] 1 [230] 1 0,
  mkRef [230, 2] 2 [230, 2] 1 0,
  mkRef [230, 2] 3 [230] 1 0,
  mkRef [234] 1 [233] 0 0,
  mkRef [234, 2] 2 [234, 2] 1 0,
  mkRef [236] 2 [236] 1 0,
  mkRef [236] 2 [236] 1 0,
  mkRef [241] 1 [177] 0 0,
  mkRef [241] 2 [241] 1 0,
  mkRef [244] 2 [244] 1 0,
  mkRef [244] 2 [244] 1 0,
  mkRef [246] 2 [246] 1 0,
  mkRef [246] 2 [246] 1 0,
  mkRef [246, 2] 1 [246] 0 0,
  mkRef [249] 2 [249] 1 0,
  mkRef [249] 2 [249] 1 0,
  mkRef [252] 2 [252] 1 0,
  mkRef [256] 2 [256] 1 0,
  mkRef [257] 1 [256] 0 0,
  mkRef [257] 2 [257] 1 0,
  mkRef [264] 1 [263] 0 0,
]

def relativeDanglingRefs : List Ref := [
]

theorem relative_refs_ok : relativeRefs.all refOk = true := by native_decide
theorem relative_dangling_refs_not_ok : relativeDanglingRefs.all (fun r => !(refOk r)) = true := by native_decide
theorem relative_refs_count : relativeRefs.length = 155 := by native_decide
theorem relative_dangling_refs_count : relativeDanglingRefs.length = 0 := by native_decide

