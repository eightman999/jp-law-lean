set_option maxRecDepth 10000
-- 日本国憲法 本則の参照構造 - 自動生成
-- law_id: 321CONSTITUTION
-- revision: 321CONSTITUTION_19470503_000000000000000
-- 相対参照・附則・準用の意味論は証明対象外

structure ArticleId where
  num : Nat
  branch : Nat  -- 0 = 枝番なし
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

def aid (num branch : Nat) : ArticleId :=
  { num := num, branch := branch }

def pc (num branch count : Nat) : ParaCount :=
  { article := aid num branch, count := count }

def ic (num branch para count : Nat) : ItemCount :=
  { article := aid num branch, para := para, count := count }

def mkRef (srcNum srcBranch srcPara dstNum dstBranch dstPara dstItem : Nat) : Ref :=
  { src := aid srcNum srcBranch,
    srcPara := srcPara,
    dst := aid dstNum dstBranch,
    dstPara := dstPara,
    dstItem := dstItem }

def sameArticle (a b : ArticleId) : Bool :=
  a.num == b.num && a.branch == b.branch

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

def articles : List ArticleId := [aid 1 0, aid 2 0, aid 3 0, aid 4 0, aid 5 0, aid 6 0, aid 7 0, aid 8 0, aid 9 0, aid 10 0, aid 11 0, aid 12 0, aid 13 0, aid 14 0, aid 15 0, aid 16 0, aid 17 0, aid 18 0, aid 19 0, aid 20 0, aid 21 0, aid 22 0, aid 23 0, aid 24 0, aid 25 0, aid 26 0, aid 27 0, aid 28 0, aid 29 0, aid 30 0, aid 31 0, aid 32 0, aid 33 0, aid 34 0, aid 35 0, aid 36 0, aid 37 0, aid 38 0, aid 39 0, aid 40 0, aid 41 0, aid 42 0, aid 43 0, aid 44 0, aid 45 0, aid 46 0, aid 47 0, aid 48 0, aid 49 0, aid 50 0, aid 51 0, aid 52 0, aid 53 0, aid 54 0, aid 55 0, aid 56 0, aid 57 0, aid 58 0, aid 59 0, aid 60 0, aid 61 0, aid 62 0, aid 63 0, aid 64 0, aid 65 0, aid 66 0, aid 67 0, aid 68 0, aid 69 0, aid 70 0, aid 71 0, aid 72 0, aid 73 0, aid 74 0, aid 75 0, aid 76 0, aid 77 0, aid 78 0, aid 79 0, aid 80 0, aid 81 0, aid 82 0, aid 83 0, aid 84 0, aid 85 0, aid 86 0, aid 87 0, aid 88 0, aid 89 0, aid 90 0, aid 91 0, aid 92 0, aid 93 0, aid 94 0, aid 95 0, aid 96 0, aid 97 0, aid 98 0, aid 99 0, aid 100 0, aid 101 0, aid 102 0, aid 103 0]

def paraCounts : List ParaCount := [pc 1 0 1, pc 2 0 1, pc 3 0 1, pc 4 0 2, pc 5 0 1, pc 6 0 2, pc 7 0 1, pc 8 0 1, pc 9 0 2, pc 10 0 1, pc 11 0 1, pc 12 0 1, pc 13 0 1, pc 14 0 3, pc 15 0 4, pc 16 0 1, pc 17 0 1, pc 18 0 1, pc 19 0 1, pc 20 0 3, pc 21 0 2, pc 22 0 2, pc 23 0 1, pc 24 0 2, pc 25 0 2, pc 26 0 2, pc 27 0 3, pc 28 0 1, pc 29 0 3, pc 30 0 1, pc 31 0 1, pc 32 0 1, pc 33 0 1, pc 34 0 1, pc 35 0 2, pc 36 0 1, pc 37 0 3, pc 38 0 3, pc 39 0 1, pc 40 0 1, pc 41 0 1, pc 42 0 1, pc 43 0 2, pc 44 0 1, pc 45 0 1, pc 46 0 1, pc 47 0 1, pc 48 0 1, pc 49 0 1, pc 50 0 1, pc 51 0 1, pc 52 0 1, pc 53 0 1, pc 54 0 3, pc 55 0 1, pc 56 0 2, pc 57 0 3, pc 58 0 2, pc 59 0 4, pc 60 0 2, pc 61 0 1, pc 62 0 1, pc 63 0 1, pc 64 0 2, pc 65 0 1, pc 66 0 3, pc 67 0 2, pc 68 0 2, pc 69 0 1, pc 70 0 1, pc 71 0 1, pc 72 0 1, pc 73 0 1, pc 74 0 1, pc 75 0 1, pc 76 0 3, pc 77 0 3, pc 78 0 1, pc 79 0 6, pc 80 0 2, pc 81 0 1, pc 82 0 2, pc 83 0 1, pc 84 0 1, pc 85 0 1, pc 86 0 1, pc 87 0 2, pc 88 0 1, pc 89 0 1, pc 90 0 2, pc 91 0 1, pc 92 0 1, pc 93 0 2, pc 94 0 1, pc 95 0 1, pc 96 0 2, pc 97 0 1, pc 98 0 2, pc 99 0 1, pc 100 0 2, pc 101 0 1, pc 102 0 1, pc 103 0 1]

def itemCounts : List ItemCount := [ic 7 0 1 10, ic 73 0 1 7]

def refs : List Ref := [
  mkRef 35 0 1 33 0 0 0,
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
  mkRef 5 0 1 4 0 1 0,
  mkRef 9 0 2 9 0 1 0,
  mkRef 54 0 3 54 0 2 0,
  mkRef 59 0 3 59 0 2 0,
  mkRef 61 0 1 60 0 2 0,
  mkRef 79 0 3 79 0 2 0,
  mkRef 96 0 2 96 0 1 0,
  mkRef 100 0 2 100 0 1 0,
]

def relativeDanglingRefs : List Ref := [
]

theorem relative_refs_ok : relativeRefs.all refOk = true := by native_decide
theorem relative_dangling_refs_not_ok : relativeDanglingRefs.all (fun r => !(refOk r)) = true := by native_decide
theorem relative_refs_count : relativeRefs.length = 8 := by native_decide
theorem relative_dangling_refs_count : relativeDanglingRefs.length = 0 := by native_decide

