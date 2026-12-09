set_option maxRecDepth 10000
-- 日本国憲法 本則の参照構造 - 自動生成
-- law_id: 321CONSTITUTION
-- revision: 321CONSTITUTION_19470503_000000000000000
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

def articles : List ArticleId := [aid [1], aid [2], aid [3], aid [4], aid [5], aid [6], aid [7], aid [8], aid [9], aid [10], aid [11], aid [12], aid [13], aid [14], aid [15], aid [16], aid [17], aid [18], aid [19], aid [20], aid [21], aid [22], aid [23], aid [24], aid [25], aid [26], aid [27], aid [28], aid [29], aid [30], aid [31], aid [32], aid [33], aid [34], aid [35], aid [36], aid [37], aid [38], aid [39], aid [40], aid [41], aid [42], aid [43], aid [44], aid [45], aid [46], aid [47], aid [48], aid [49], aid [50], aid [51], aid [52], aid [53], aid [54], aid [55], aid [56], aid [57], aid [58], aid [59], aid [60], aid [61], aid [62], aid [63], aid [64], aid [65], aid [66], aid [67], aid [68], aid [69], aid [70], aid [71], aid [72], aid [73], aid [74], aid [75], aid [76], aid [77], aid [78], aid [79], aid [80], aid [81], aid [82], aid [83], aid [84], aid [85], aid [86], aid [87], aid [88], aid [89], aid [90], aid [91], aid [92], aid [93], aid [94], aid [95], aid [96], aid [97], aid [98], aid [99], aid [100], aid [101], aid [102], aid [103]]

def paraCounts : List ParaCount := [pc [1] 1, pc [2] 1, pc [3] 1, pc [4] 2, pc [5] 1, pc [6] 2, pc [7] 1, pc [8] 1, pc [9] 2, pc [10] 1, pc [11] 1, pc [12] 1, pc [13] 1, pc [14] 3, pc [15] 4, pc [16] 1, pc [17] 1, pc [18] 1, pc [19] 1, pc [20] 3, pc [21] 2, pc [22] 2, pc [23] 1, pc [24] 2, pc [25] 2, pc [26] 2, pc [27] 3, pc [28] 1, pc [29] 3, pc [30] 1, pc [31] 1, pc [32] 1, pc [33] 1, pc [34] 1, pc [35] 2, pc [36] 1, pc [37] 3, pc [38] 3, pc [39] 1, pc [40] 1, pc [41] 1, pc [42] 1, pc [43] 2, pc [44] 1, pc [45] 1, pc [46] 1, pc [47] 1, pc [48] 1, pc [49] 1, pc [50] 1, pc [51] 1, pc [52] 1, pc [53] 1, pc [54] 3, pc [55] 1, pc [56] 2, pc [57] 3, pc [58] 2, pc [59] 4, pc [60] 2, pc [61] 1, pc [62] 1, pc [63] 1, pc [64] 2, pc [65] 1, pc [66] 3, pc [67] 2, pc [68] 2, pc [69] 1, pc [70] 1, pc [71] 1, pc [72] 1, pc [73] 1, pc [74] 1, pc [75] 1, pc [76] 3, pc [77] 3, pc [78] 1, pc [79] 6, pc [80] 2, pc [81] 1, pc [82] 2, pc [83] 1, pc [84] 1, pc [85] 1, pc [86] 1, pc [87] 2, pc [88] 1, pc [89] 1, pc [90] 2, pc [91] 1, pc [92] 1, pc [93] 2, pc [94] 1, pc [95] 1, pc [96] 2, pc [97] 1, pc [98] 2, pc [99] 1, pc [100] 2, pc [101] 1, pc [102] 1, pc [103] 1]

def itemCounts : List ItemCount := [ic [7] 1 10, ic [73] 1 7]

def refs : List Ref := [
  mkRef [35] 1 [33] 0 0,
]

def danglingRefs : List Ref := [
]

def refOk (r : Ref) : Bool := refOkIn articles paraCounts itemCounts r

def allRefsOk : Bool := refs.all refOk

theorem all_refs_ok : allRefsOk = true := by native_decide
theorem dangling_refs_not_ok : danglingRefs.all (fun r => !(refOk r)) = true := by native_decide
theorem refs_count : refs.length = 1 := by native_decide
theorem dangling_refs_count : danglingRefs.length = 0 := by native_decide
theorem articles_count : articles.length = 103 := by native_decide

def relativeRefs : List Ref := [
  mkRef [5] 1 [4] 1 0,
  mkRef [9] 2 [9] 1 0,
  mkRef [54] 3 [54] 2 0,
  mkRef [59] 3 [59] 2 0,
  mkRef [61] 1 [60] 2 0,
  mkRef [79] 3 [79] 2 0,
  mkRef [96] 2 [96] 1 0,
  mkRef [100] 2 [100] 1 0,
]

def relativeDanglingRefs : List Ref := [
]

theorem relative_refs_ok : relativeRefs.all refOk = true := by native_decide
theorem relative_dangling_refs_not_ok : relativeDanglingRefs.all (fun r => !(refOk r)) = true := by native_decide
theorem relative_refs_count : relativeRefs.length = 8 := by native_decide
theorem relative_dangling_refs_count : relativeDanglingRefs.length = 0 := by native_decide

