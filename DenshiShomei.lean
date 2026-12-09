set_option maxRecDepth 10000
-- 電子署名及び認証業務に関する法律 本則の参照構造 - 自動生成
-- law_id: 412AC0000000102
-- revision: 412AC0000000102_20250601_504AC0000000068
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

def articles : List ArticleId := [aid [1], aid [2], aid [3], aid [4], aid [5], aid [6], aid [7], aid [8], aid [9], aid [10], aid [11], aid [12], aid [13], aid [14], aid [15], aid [16], aid [17], aid [18], aid [19], aid [20], aid [21], aid [22], aid [23], aid [24], aid [25], aid [26], aid [27], aid [28], aid [29], aid [30], aid [31], aid [32], aid [33], aid [34], aid [35], aid [36], aid [37], aid [38], aid [39], aid [40], aid [41], aid [42], aid [43], aid [44], aid [45], aid [46], aid [47]]

def paraCounts : List ParaCount := [pc [1] 1, pc [2] 3, pc [3] 1, pc [4] 3, pc [5] 1, pc [6] 2, pc [7] 2, pc [8] 1, pc [9] 4, pc [10] 2, pc [11] 1, pc [12] 1, pc [13] 2, pc [14] 2, pc [15] 4, pc [16] 2, pc [17] 4, pc [18] 1, pc [19] 1, pc [20] 1, pc [21] 3, pc [22] 2, pc [23] 2, pc [24] 1, pc [25] 3, pc [26] 1, pc [27] 1, pc [28] 2, pc [29] 2, pc [30] 3, pc [31] 6, pc [32] 2, pc [33] 1, pc [34] 1, pc [35] 5, pc [36] 2, pc [37] 1, pc [38] 1, pc [39] 1, pc [40] 2, pc [41] 3, pc [42] 1, pc [43] 1, pc [44] 1, pc [45] 1, pc [46] 1, pc [47] 1]

def itemCounts : List ItemCount := [ic [2] 1 2, ic [4] 2 3, ic [5] 1 3, ic [6] 1 3, ic [14] 1 4, ic [16] 1 6, ic [19] 1 3, ic [20] 1 4, ic [29] 1 5, ic [32] 1 8, ic [36] 1 4, ic [42] 1 2, ic [44] 1 3, ic [45] 1 3]

def refs : List Ref := [
  mkRef [5] 1 [14] 1 0,
  mkRef [5] 1 [16] 1 0,
  mkRef [6] 1 [4] 1 0,
  mkRef [6] 2 [4] 1 0,
  mkRef [7] 1 [4] 1 0,
  mkRef [7] 2 [4] 2 0,
  mkRef [8] 1 [4] 1 0,
  mkRef [8] 1 [5] 0 0,
  mkRef [9] 1 [4] 2 2,
  mkRef [9] 1 [4] 2 3,
  mkRef [9] 3 [4] 3 0,
  mkRef [9] 3 [6] 0 0,
  mkRef [9] 4 [4] 2 1,
  mkRef [14] 1 [5] 0 1,
  mkRef [14] 1 [5] 0 3,
  mkRef [14] 1 [6] 1 0,
  mkRef [14] 1 [9] 1 0,
  mkRef [14] 1 [11] 0 0,
  mkRef [14] 1 [12] 0 0,
  mkRef [14] 1 [4] 1 0,
  mkRef [14] 1 [9] 1 0,
  mkRef [15] 2 [4] 2 0,
  mkRef [15] 2 [5] 0 0,
  mkRef [15] 2 [6] 0 0,
  mkRef [15] 2 [7] 0 0,
  mkRef [15] 2 [8] 0 0,
  mkRef [15] 2 [9] 0 0,
  mkRef [15] 2 [10] 0 0,
  mkRef [15] 2 [11] 0 0,
  mkRef [15] 2 [12] 0 0,
  mkRef [15] 2 [13] 0 0,
  mkRef [15] 3 [9] 1 0,
  mkRef [15] 3 [4] 1 0,
  mkRef [15] 3 [6] 2 0,
  mkRef [15] 3 [7] 2 0,
  mkRef [15] 3 [9] 3 0,
  mkRef [15] 4 [9] 1 0,
  mkRef [16] 1 [5] 0 1,
  mkRef [16] 1 [5] 0 3,
  mkRef [16] 1 [6] 1 0,
  mkRef [16] 1 [9] 1 0,
  mkRef [16] 1 [11] 0 0,
  mkRef [16] 1 [12] 0 0,
  mkRef [16] 1 [13] 2 0,
  mkRef [16] 1 [9] 1 0,
  mkRef [16] 1 [35] 3 0,
  mkRef [16] 1 [35] 3 0,
  mkRef [17] 1 [6] 2 0,
  mkRef [17] 1 [7] 2 0,
  mkRef [17] 1 [15] 2 0,
  mkRef [17] 1 [9] 3 0,
  mkRef [17] 1 [15] 2 0,
  mkRef [17] 1 [15] 2 0,
  mkRef [17] 2 [4] 1 0,
  mkRef [17] 2 [9] 1 0,
  mkRef [17] 2 [15] 2 0,
  mkRef [17] 2 [15] 1 0,
  mkRef [17] 3 [4] 1 0,
  mkRef [17] 3 [9] 1 0,
  mkRef [17] 3 [15] 2 0,
  mkRef [17] 3 [15] 1 0,
  mkRef [17] 3 [4] 2 0,
  mkRef [17] 3 [7] 2 0,
  mkRef [17] 3 [15] 2 0,
  mkRef [17] 3 [15] 2 0,
  mkRef [17] 3 [9] 2 0,
  mkRef [17] 3 [15] 2 0,
  mkRef [19] 1 [29] 1 0,
  mkRef [19] 1 [32] 1 0,
  mkRef [22] 2 [18] 0 0,
  mkRef [22] 2 [19] 0 0,
  mkRef [22] 2 [20] 0 0,
  mkRef [23] 1 [43] 0 0,
  mkRef [23] 1 [45] 0 0,
  mkRef [27] 1 [20] 0 1,
  mkRef [27] 1 [20] 0 3,
  mkRef [29] 1 [19] 0 1,
  mkRef [29] 1 [19] 0 3,
  mkRef [29] 1 [25] 1 0,
  mkRef [29] 1 [25] 3 0,
  mkRef [29] 1 [27] 0 0,
  mkRef [30] 1 [28] 1 0,
  mkRef [30] 1 [17] 2 0,
  mkRef [30] 3 [28] 1 0,
  mkRef [31] 1 [15] 2 0,
  mkRef [31] 1 [6] 2 0,
  mkRef [31] 1 [15] 2 0,
  mkRef [31] 1 [7] 2 0,
  mkRef [31] 1 [9] 3 0,
  mkRef [31] 2 [15] 1 0,
  mkRef [31] 2 [9] 1 0,
  mkRef [31] 2 [15] 2 0,
  mkRef [31] 2 [4] 2 0,
  mkRef [31] 2 [15] 2 0,
  mkRef [31] 2 [7] 2 0,
  mkRef [31] 2 [15] 2 0,
  mkRef [31] 2 [9] 2 0,
  mkRef [31] 2 [17] 3 0,
  mkRef [31] 2 [15] 1 0,
  mkRef [31] 2 [9] 1 0,
  mkRef [31] 6 [19] 0 0,
  mkRef [31] 6 [20] 0 0,
  mkRef [31] 6 [21] 0 0,
  mkRef [31] 6 [22] 0 0,
  mkRef [31] 6 [24] 0 0,
  mkRef [31] 6 [25] 0 0,
  mkRef [31] 6 [26] 0 0,
  mkRef [31] 6 [27] 0 0,
  mkRef [31] 6 [25] 3 0,
  mkRef [31] 6 [27] 0 0,
  mkRef [32] 1 [21] 2 0,
  mkRef [32] 1 [24] 0 0,
  mkRef [32] 1 [25] 1 0,
  mkRef [32] 1 [26] 0 0,
  mkRef [32] 1 [19] 0 1,
  mkRef [32] 1 [19] 0 3,
  mkRef [32] 1 [25] 1 0,
  mkRef [32] 1 [25] 3 0,
  mkRef [32] 1 [27] 0 0,
  mkRef [32] 1 [35] 3 0,
  mkRef [32] 1 [35] 3 0,
  mkRef [36] 1 [4] 1 0,
  mkRef [36] 1 [17] 1 0,
  mkRef [36] 1 [7] 1 0,
  mkRef [36] 1 [15] 2 0,
  mkRef [36] 1 [9] 1 0,
  mkRef [36] 1 [15] 2 0,
  mkRef [36] 1 [15] 1 0,
  mkRef [36] 1 [17] 1 0,
  mkRef [40] 1 [33] 0 0,
  mkRef [42] 1 [13] 2 0,
  mkRef [42] 1 [23] 1 0,
  mkRef [43] 1 [29] 1 0,
  mkRef [44] 1 [9] 1 0,
  mkRef [44] 1 [4] 2 2,
  mkRef [44] 1 [4] 2 3,
  mkRef [44] 1 [11] 0 0,
  mkRef [44] 1 [35] 1 0,
  mkRef [45] 1 [26] 0 0,
  mkRef [45] 1 [28] 1 0,
  mkRef [45] 1 [35] 2 0,
  mkRef [46] 1 [42] 0 1,
  mkRef [46] 1 [44] 0 0,
  mkRef [47] 1 [9] 4 0,
  mkRef [47] 1 [10] 1 0,
]

def danglingRefs : List Ref := [
]

def refOk (r : Ref) : Bool := refOkIn articles paraCounts itemCounts r

def allRefsOk : Bool := refs.all refOk

theorem all_refs_ok : allRefsOk = true := by native_decide
theorem dangling_refs_not_ok : danglingRefs.all (fun r => !(refOk r)) = true := by native_decide
theorem refs_count : refs.length = 145 := by native_decide
theorem dangling_refs_count : danglingRefs.length = 0 := by native_decide
theorem articles_count : articles.length = 47 := by native_decide

def relativeRefs : List Ref := [
  mkRef [4] 2 [4] 1 0,
  mkRef [5] 1 [4] 1 0,
  mkRef [7] 2 [7] 1 0,
  mkRef [9] 2 [9] 1 0,
  mkRef [10] 2 [10] 1 0,
  mkRef [13] 2 [13] 1 0,
  mkRef [13] 2 [13] 1 0,
  mkRef [14] 1 [13] 2 0,
  mkRef [14] 2 [14] 1 0,
  mkRef [15] 2 [15] 1 0,
  mkRef [15] 2 [15] 1 0,
  mkRef [15] 2 [13] 2 0,
  mkRef [15] 3 [15] 2 0,
  mkRef [15] 3 [15] 2 0,
  mkRef [15] 3 [15] 2 0,
  mkRef [15] 4 [15] 3 0,
  mkRef [16] 1 [15] 2 0,
  mkRef [16] 1 [15] 2 0,
  mkRef [16] 1 [15] 2 0,
  mkRef [16] 1 [15] 1 0,
  mkRef [16] 1 [15] 2 0,
  mkRef [16] 1 [35] 1 0,
  mkRef [16] 1 [35] 1 0,
  mkRef [16] 1 [35] 1 0,
  mkRef [16] 2 [16] 1 0,
  mkRef [17] 2 [17] 1 0,
  mkRef [17] 4 [17] 3 0,
  mkRef [18] 1 [17] 1 0,
  mkRef [21] 3 [21] 2 0,
  mkRef [22] 2 [22] 1 0,
  mkRef [28] 2 [28] 1 0,
  mkRef [29] 2 [29] 1 0,
  mkRef [30] 1 [29] 1 0,
  mkRef [30] 2 [30] 1 0,
  mkRef [30] 2 [30] 1 0,
  mkRef [30] 3 [29] 1 0,
  mkRef [31] 2 [31] 1 0,
  mkRef [31] 2 [15] 2 0,
  mkRef [31] 2 [31] 1 0,
  mkRef [31] 2 [15] 2 0,
  mkRef [31] 3 [31] 2 0,
  mkRef [31] 5 [31] 4 0,
  mkRef [32] 1 [31] 3 0,
  mkRef [32] 1 [31] 6 0,
  mkRef [32] 1 [31] 6 0,
  mkRef [32] 1 [31] 6 0,
  mkRef [32] 1 [31] 6 0,
  mkRef [32] 1 [31] 1 0,
  mkRef [32] 1 [35] 2 0,
  mkRef [32] 1 [35] 2 0,
  mkRef [32] 1 [35] 2 0,
  mkRef [32] 2 [32] 1 0,
  mkRef [35] 3 [35] 2 0,
  mkRef [35] 4 [35] 3 0,
  mkRef [41] 2 [41] 1 0,
  mkRef [44] 1 [35] 1 0,
  mkRef [44] 1 [35] 1 0,
  mkRef [45] 1 [35] 2 0,
  mkRef [45] 1 [35] 2 0,
]

def relativeDanglingRefs : List Ref := [
]

theorem relative_refs_ok : relativeRefs.all refOk = true := by native_decide
theorem relative_dangling_refs_not_ok : relativeDanglingRefs.all (fun r => !(refOk r)) = true := by native_decide
theorem relative_refs_count : relativeRefs.length = 59 := by native_decide
theorem relative_dangling_refs_count : relativeDanglingRefs.length = 0 := by native_decide

-- 外部参照: 行政不服審査法 (平成二十六年法律第六十八号)
def gyofukuArticles : List ArticleId := [aid [1], aid [2], aid [3], aid [4], aid [5], aid [6], aid [7], aid [8], aid [9], aid [10], aid [11], aid [12], aid [13], aid [14], aid [15], aid [16], aid [17], aid [18], aid [19], aid [20], aid [21], aid [22], aid [23], aid [24], aid [25], aid [26], aid [27], aid [28], aid [29], aid [30], aid [31], aid [32], aid [33], aid [34], aid [35], aid [36], aid [37], aid [38], aid [39], aid [40], aid [41], aid [42], aid [43], aid [44], aid [45], aid [46], aid [47], aid [48], aid [49], aid [50], aid [51], aid [52], aid [53], aid [54], aid [55], aid [56], aid [57], aid [58], aid [59], aid [60], aid [61], aid [62], aid [63], aid [64], aid [65], aid [66], aid [67], aid [68], aid [69], aid [70], aid [71], aid [72], aid [73], aid [74], aid [75], aid [76], aid [77], aid [78], aid [79], aid [80], aid [81], aid [82], aid [83], aid [84], aid [85], aid [86], aid [87]]

def gyofukuParaCounts : List ParaCount := [pc [1] 2, pc [2] 1, pc [3] 1, pc [4] 1, pc [5] 2, pc [6] 2, pc [7] 2, pc [8] 1, pc [9] 4, pc [10] 1, pc [11] 6, pc [12] 2, pc [13] 4, pc [14] 1, pc [15] 6, pc [16] 1, pc [17] 1, pc [18] 3, pc [19] 5, pc [20] 1, pc [21] 3, pc [22] 5, pc [23] 1, pc [24] 2, pc [25] 7, pc [26] 1, pc [27] 2, pc [28] 1, pc [29] 5, pc [30] 3, pc [31] 5, pc [32] 3, pc [33] 1, pc [34] 1, pc [35] 2, pc [36] 1, pc [37] 3, pc [38] 6, pc [39] 1, pc [40] 1, pc [41] 3, pc [42] 2, pc [43] 3, pc [44] 1, pc [45] 3, pc [46] 4, pc [47] 1, pc [48] 1, pc [49] 5, pc [50] 3, pc [51] 4, pc [52] 4, pc [53] 1, pc [54] 2, pc [55] 3, pc [56] 1, pc [57] 1, pc [58] 2, pc [59] 3, pc [60] 2, pc [61] 1, pc [62] 2, pc [63] 1, pc [64] 4, pc [65] 2, pc [66] 2, pc [67] 2, pc [68] 2, pc [69] 11, pc [70] 3, pc [71] 4, pc [72] 2, pc [73] 3, pc [74] 1, pc [75] 2, pc [76] 1, pc [77] 1, pc [78] 5, pc [79] 1, pc [80] 1, pc [81] 4, pc [82] 3, pc [83] 5, pc [84] 1, pc [85] 1, pc [86] 1, pc [87] 1]

def gyofukuItemCounts : List ItemCount := [ic [4] 1 4, ic [5] 2 2, ic [7] 1 12, ic [9] 1 3, ic [9] 2 7, ic [19] 2 6, ic [19] 3 3, ic [19] 5 3, ic [29] 3 2, ic [29] 4 2, ic [41] 2 2, ic [43] 1 8, ic [46] 2 2, ic [47] 1 2, ic [49] 3 2, ic [50] 1 4]

def gyofukuRefs : List Ref := [
  mkRef [38] 1 [25] 2 0,
  mkRef [38] 1 [46] 2 0,
  mkRef [38] 1 [49] 3 0,
]

def gyofukuDanglingRefs : List Ref := [
]

def gyofukuRefsOk : Bool := gyofukuRefs.all (refOkIn gyofukuArticles gyofukuParaCounts gyofukuItemCounts)

theorem gyofuku_refs_ok : gyofukuRefsOk = true := by native_decide
theorem gyofuku_dangling_refs_not_ok : gyofukuDanglingRefs.all (fun r => !(refOkIn gyofukuArticles gyofukuParaCounts gyofukuItemCounts r)) = true := by native_decide
theorem gyofuku_refs_count : gyofukuRefs.length = 3 := by native_decide

-- 外部参照: 刑法 (明治四十年法律第四十五号)
def keihoArticles : List ArticleId := [aid [1], aid [2], aid [3], aid [3, 2], aid [4], aid [4, 2], aid [5], aid [6], aid [7], aid [7, 2], aid [8], aid [9], aid [10], aid [11], aid [12], aid [14], aid [15], aid [16], aid [17], aid [18], aid [19], aid [19, 2], aid [20], aid [21], aid [22], aid [23], aid [24], aid [25], aid [25, 2], aid [26], aid [26, 2], aid [26, 3], aid [27], aid [27, 2], aid [27, 3], aid [27, 4], aid [27, 5], aid [27, 6], aid [27, 7], aid [28], aid [29], aid [30], aid [31], aid [32], aid [33], aid [34], aid [34, 2], aid [35], aid [36], aid [37], aid [38], aid [39], aid [41], aid [42], aid [43], aid [44], aid [45], aid [46], aid [47], aid [48], aid [49], aid [50], aid [51], aid [52], aid [53], aid [54], aid [56], aid [57], aid [59], aid [60], aid [61], aid [62], aid [63], aid [64], aid [65], aid [66], aid [67], aid [68], aid [69], aid [70], aid [71], aid [72], aid [77], aid [78], aid [79], aid [80], aid [81], aid [82], aid [87], aid [88], aid [92], aid [93], aid [94], aid [95], aid [95, 2], aid [96], aid [96, 2], aid [96, 3], aid [96, 4], aid [96, 5], aid [96, 6], aid [97], aid [98], aid [99], aid [100], aid [101], aid [102], aid [103], aid [104], aid [105], aid [105, 2], aid [106], aid [107], aid [108], aid [109], aid [110], aid [111], aid [112], aid [113], aid [114], aid [115], aid [116], aid [117], aid [117, 2], aid [118], aid [119], aid [120], aid [121], aid [122], aid [123], aid [124], aid [125], aid [126], aid [127], aid [128], aid [129], aid [130], aid [132], aid [133], aid [134], aid [135], aid [136], aid [137], aid [138], aid [139], aid [140], aid [141], aid [142], aid [143], aid [144], aid [145], aid [146], aid [147], aid [148], aid [149], aid [150], aid [151], aid [152], aid [153], aid [154], aid [155], aid [156], aid [157], aid [158], aid [159], aid [160], aid [161], aid [161, 2], aid [162], aid [163], aid [163, 2], aid [163, 3], aid [163, 4], aid [163, 5], aid [164], aid [165], aid [166], aid [167], aid [168], aid [168, 2], aid [168, 3], aid [169], aid [170], aid [171], aid [172], aid [173], aid [174], aid [175], aid [176], aid [177], aid [179], aid [180], aid [181], aid [182], aid [183], aid [184], aid [185], aid [186], aid [187], aid [188], aid [189], aid [190], aid [191], aid [192], aid [193], aid [194], aid [195], aid [196], aid [197], aid [197, 2], aid [197, 3], aid [197, 4], aid [197, 5], aid [198], aid [199], aid [201], aid [202], aid [203], aid [204], aid [205], aid [206], aid [207], aid [208], aid [208, 2], aid [209], aid [210], aid [211], aid [212], aid [213], aid [214], aid [215], aid [216], aid [217], aid [218], aid [219], aid [220], aid [221], aid [222], aid [223], aid [224], aid [225], aid [225, 2], aid [226], aid [226, 2], aid [226, 3], aid [227], aid [228], aid [228, 2], aid [228, 3], aid [229], aid [230], aid [230, 2], aid [231], aid [232], aid [233], aid [234], aid [234, 2], aid [235], aid [235, 2], aid [236], aid [237], aid [238], aid [239], aid [240], aid [241], aid [242], aid [243], aid [244], aid [245], aid [246], aid [246, 2], aid [247], aid [248], aid [249], aid [250], aid [251], aid [252], aid [253], aid [254], aid [255], aid [256], aid [257], aid [258], aid [259], aid [260], aid [261], aid [262], aid [262, 2], aid [263], aid [264]]

def keihoParaCounts : List ParaCount := [pc [1] 2, pc [2] 1, pc [3] 1, pc [3, 2] 1, pc [4] 1, pc [4, 2] 1, pc [5] 1, pc [6] 1, pc [7] 2, pc [7, 2] 1, pc [8] 1, pc [9] 1, pc [10] 3, pc [11] 2, pc [12] 3, pc [14] 2, pc [15] 1, pc [16] 2, pc [17] 1, pc [18] 6, pc [19] 2, pc [19, 2] 1, pc [20] 1, pc [21] 1, pc [22] 1, pc [23] 2, pc [24] 2, pc [25] 2, pc [25, 2] 3, pc [26] 1, pc [26, 2] 1, pc [26, 3] 1, pc [27] 6, pc [27, 2] 3, pc [27, 3] 3, pc [27, 4] 1, pc [27, 5] 1, pc [27, 6] 1, pc [27, 7] 6, pc [28] 1, pc [29] 3, pc [30] 2, pc [31] 1, pc [32] 1, pc [33] 2, pc [34] 2, pc [34, 2] 2, pc [35] 1, pc [36] 2, pc [37] 2, pc [38] 3, pc [39] 2, pc [41] 1, pc [42] 2, pc [43] 1, pc [44] 1, pc [45] 1, pc [46] 2, pc [47] 1, pc [48] 2, pc [49] 2, pc [50] 1, pc [51] 2, pc [52] 1, pc [53] 2, pc [54] 2, pc [56] 2, pc [57] 1, pc [59] 1, pc [60] 1, pc [61] 2, pc [62] 2, pc [63] 1, pc [64] 1, pc [65] 2, pc [66] 1, pc [67] 1, pc [68] 1, pc [69] 1, pc [70] 1, pc [71] 1, pc [72] 1, pc [77] 2, pc [78] 1, pc [79] 1, pc [80] 1, pc [81] 1, pc [82] 1, pc [87] 1, pc [88] 1, pc [92] 2, pc [93] 1, pc [94] 1, pc [95] 2, pc [95, 2] 1, pc [96] 1, pc [96, 2] 1, pc [96, 3] 2, pc [96, 4] 1, pc [96, 5] 1, pc [96, 6] 2, pc [97] 1, pc [98] 1, pc [99] 1, pc [100] 2, pc [101] 1, pc [102] 1, pc [103] 1, pc [104] 1, pc [105] 1, pc [105, 2] 1, pc [106] 1, pc [107] 1, pc [108] 1, pc [109] 2, pc [110] 2, pc [111] 2, pc [112] 1, pc [113] 1, pc [114] 1, pc [115] 1, pc [116] 2, pc [117] 2, pc [117, 2] 1, pc [118] 2, pc [119] 1, pc [120] 2, pc [121] 1, pc [122] 1, pc [123] 1, pc [124] 2, pc [125] 2, pc [126] 3, pc [127] 1, pc [128] 1, pc [129] 2, pc [130] 1, pc [132] 1, pc [133] 1, pc [134] 2, pc [135] 1, pc [136] 1, pc [137] 1, pc [138] 1, pc [139] 2, pc [140] 1, pc [141] 1, pc [142] 1, pc [143] 1, pc [144] 1, pc [145] 1, pc [146] 1, pc [147] 1, pc [148] 2, pc [149] 2, pc [150] 1, pc [151] 1, pc [152] 1, pc [153] 1, pc [154] 2, pc [155] 3, pc [156] 1, pc [157] 3, pc [158] 2, pc [159] 3, pc [160] 1, pc [161] 2, pc [161, 2] 4, pc [162] 2, pc [163] 2, pc [163, 2] 3, pc [163, 3] 1, pc [163, 4] 3, pc [163, 5] 1, pc [164] 2, pc [165] 2, pc [166] 2, pc [167] 2, pc [168] 1, pc [168, 2] 3, pc [168, 3] 1, pc [169] 1, pc [170] 1, pc [171] 1, pc [172] 1, pc [173] 1, pc [174] 1, pc [175] 2, pc [176] 3, pc [177] 3, pc [179] 2, pc [180] 1, pc [181] 2, pc [182] 3, pc [183] 1, pc [184] 1, pc [185] 1, pc [186] 2, pc [187] 3, pc [188] 2, pc [189] 1, pc [190] 1, pc [191] 1, pc [192] 1, pc [193] 1, pc [194] 1, pc [195] 2, pc [196] 1, pc [197] 2, pc [197, 2] 1, pc [197, 3] 3, pc [197, 4] 1, pc [197, 5] 1, pc [198] 1, pc [199] 1, pc [201] 1, pc [202] 1, pc [203] 1, pc [204] 1, pc [205] 1, pc [206] 1, pc [207] 1, pc [208] 1, pc [208, 2] 2, pc [209] 2, pc [210] 1, pc [211] 1, pc [212] 1, pc [213] 1, pc [214] 1, pc [215] 2, pc [216] 1, pc [217] 1, pc [218] 1, pc [219] 1, pc [220] 1, pc [221] 1, pc [222] 2, pc [223] 3, pc [224] 1, pc [225] 1, pc [225, 2] 2, pc [226] 1, pc [226, 2] 5, pc [226, 3] 1, pc [227] 4, pc [228] 1, pc [228, 2] 1, pc [228, 3] 1, pc [229] 1, pc [230] 2, pc [230, 2] 3, pc [231] 1, pc [232] 2, pc [233] 1, pc [234] 1, pc [234, 2] 2, pc [235] 1, pc [235, 2] 1, pc [236] 2, pc [237] 1, pc [238] 1, pc [239] 1, pc [240] 1, pc [241] 3, pc [242] 1, pc [243] 1, pc [244] 3, pc [245] 1, pc [246] 2, pc [246, 2] 1, pc [247] 1, pc [248] 1, pc [249] 2, pc [250] 1, pc [251] 1, pc [252] 2, pc [253] 1, pc [254] 1, pc [255] 1, pc [256] 2, pc [257] 2, pc [258] 1, pc [259] 1, pc [260] 1, pc [261] 1, pc [262] 1, pc [262, 2] 1, pc [263] 1, pc [264] 1]

def keihoItemCounts : List ItemCount := [ic [2] 1 8, ic [3] 1 17, ic [3, 2] 1 6, ic [4] 1 3, ic [19] 1 4, ic [25] 1 2, ic [26] 1 3, ic [26, 2] 1 3, ic [27] 3 2, ic [27, 2] 1 3, ic [27, 4] 1 3, ic [27, 5] 1 2, ic [27, 7] 3 2, ic [29] 1 4, ic [32] 1 6, ic [68] 1 6, ic [72] 1 4, ic [77] 1 3, ic [96, 2] 1 3, ic [106] 1 3, ic [155] 1 2, ic [159] 1 2, ic [168, 2] 1 2, ic [176] 1 8, ic [182] 1 3, ic [182] 3 2]

def keihoRefs : List Ref := [
  mkRef [41] 3 [2] 0 0,
]

def keihoDanglingRefs : List Ref := [
]

def keihoRefsOk : Bool := keihoRefs.all (refOkIn keihoArticles keihoParaCounts keihoItemCounts)

theorem keiho_refs_ok : keihoRefsOk = true := by native_decide
theorem keiho_dangling_refs_not_ok : keihoDanglingRefs.all (fun r => !(refOkIn keihoArticles keihoParaCounts keihoItemCounts r)) = true := by native_decide
theorem keiho_refs_count : keihoRefs.length = 1 := by native_decide

