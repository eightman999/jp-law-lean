set_option maxRecDepth 10000
-- 電子署名及び認証業務に関する法律 本則の参照構造 - 自動生成
-- law_id: 412AC0000000102
-- revision: 412AC0000000102_20250601_504AC0000000068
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

def articles : List ArticleId := [aid 1 0, aid 2 0, aid 3 0, aid 4 0, aid 5 0, aid 6 0, aid 7 0, aid 8 0, aid 9 0, aid 10 0, aid 11 0, aid 12 0, aid 13 0, aid 14 0, aid 15 0, aid 16 0, aid 17 0, aid 18 0, aid 19 0, aid 20 0, aid 21 0, aid 22 0, aid 23 0, aid 24 0, aid 25 0, aid 26 0, aid 27 0, aid 28 0, aid 29 0, aid 30 0, aid 31 0, aid 32 0, aid 33 0, aid 34 0, aid 35 0, aid 36 0, aid 37 0, aid 38 0, aid 39 0, aid 40 0, aid 41 0, aid 42 0, aid 43 0, aid 44 0, aid 45 0, aid 46 0, aid 47 0]

def paraCounts : List ParaCount := [pc 1 0 1, pc 2 0 3, pc 3 0 1, pc 4 0 3, pc 5 0 1, pc 6 0 2, pc 7 0 2, pc 8 0 1, pc 9 0 4, pc 10 0 2, pc 11 0 1, pc 12 0 1, pc 13 0 2, pc 14 0 2, pc 15 0 4, pc 16 0 2, pc 17 0 4, pc 18 0 1, pc 19 0 1, pc 20 0 1, pc 21 0 3, pc 22 0 2, pc 23 0 2, pc 24 0 1, pc 25 0 3, pc 26 0 1, pc 27 0 1, pc 28 0 2, pc 29 0 2, pc 30 0 3, pc 31 0 6, pc 32 0 2, pc 33 0 1, pc 34 0 1, pc 35 0 5, pc 36 0 2, pc 37 0 1, pc 38 0 1, pc 39 0 1, pc 40 0 2, pc 41 0 3, pc 42 0 1, pc 43 0 1, pc 44 0 1, pc 45 0 1, pc 46 0 1, pc 47 0 1]

def itemCounts : List ItemCount := [ic 2 0 1 2, ic 4 0 2 3, ic 5 0 1 3, ic 6 0 1 3, ic 14 0 1 4, ic 16 0 1 6, ic 19 0 1 3, ic 20 0 1 4, ic 29 0 1 5, ic 32 0 1 8, ic 36 0 1 4, ic 42 0 1 2, ic 44 0 1 3, ic 45 0 1 3]

def refs : List Ref := [
  mkRef 5 0 1 14 0 1 0,
  mkRef 5 0 1 16 0 1 0,
  mkRef 6 0 1 4 0 1 0,
  mkRef 6 0 2 4 0 1 0,
  mkRef 7 0 1 4 0 1 0,
  mkRef 7 0 2 4 0 2 0,
  mkRef 8 0 1 4 0 1 0,
  mkRef 8 0 1 5 0 0 0,
  mkRef 9 0 1 4 0 2 2,
  mkRef 9 0 3 4 0 3 0,
  mkRef 9 0 3 6 0 0 0,
  mkRef 9 0 4 4 0 2 1,
  mkRef 14 0 1 5 0 0 1,
  mkRef 14 0 1 6 0 1 0,
  mkRef 14 0 1 9 0 1 0,
  mkRef 14 0 1 11 0 0 0,
  mkRef 14 0 1 12 0 0 0,
  mkRef 14 0 1 4 0 1 0,
  mkRef 14 0 1 9 0 1 0,
  mkRef 15 0 2 4 0 2 0,
  mkRef 15 0 2 5 0 0 0,
  mkRef 15 0 2 6 0 0 0,
  mkRef 15 0 2 7 0 0 0,
  mkRef 15 0 2 8 0 0 0,
  mkRef 15 0 2 9 0 0 0,
  mkRef 15 0 2 10 0 0 0,
  mkRef 15 0 2 11 0 0 0,
  mkRef 15 0 2 12 0 0 0,
  mkRef 15 0 2 13 0 0 0,
  mkRef 15 0 3 9 0 1 0,
  mkRef 15 0 3 4 0 1 0,
  mkRef 15 0 3 6 0 2 0,
  mkRef 15 0 3 7 0 2 0,
  mkRef 15 0 3 9 0 3 0,
  mkRef 15 0 4 9 0 1 0,
  mkRef 16 0 1 5 0 0 1,
  mkRef 16 0 1 6 0 1 0,
  mkRef 16 0 1 9 0 1 0,
  mkRef 16 0 1 11 0 0 0,
  mkRef 16 0 1 12 0 0 0,
  mkRef 16 0 1 13 0 2 0,
  mkRef 16 0 1 9 0 1 0,
  mkRef 16 0 1 35 0 3 0,
  mkRef 16 0 1 35 0 3 0,
  mkRef 17 0 1 6 0 2 0,
  mkRef 17 0 1 7 0 2 0,
  mkRef 17 0 1 15 0 2 0,
  mkRef 17 0 1 9 0 3 0,
  mkRef 17 0 1 15 0 2 0,
  mkRef 17 0 1 15 0 2 0,
  mkRef 17 0 2 4 0 1 0,
  mkRef 17 0 2 9 0 1 0,
  mkRef 17 0 2 15 0 2 0,
  mkRef 17 0 2 15 0 1 0,
  mkRef 17 0 3 4 0 1 0,
  mkRef 17 0 3 9 0 1 0,
  mkRef 17 0 3 15 0 2 0,
  mkRef 17 0 3 15 0 1 0,
  mkRef 17 0 3 4 0 2 0,
  mkRef 17 0 3 7 0 2 0,
  mkRef 17 0 3 15 0 2 0,
  mkRef 17 0 3 15 0 2 0,
  mkRef 17 0 3 9 0 2 0,
  mkRef 17 0 3 15 0 2 0,
  mkRef 19 0 1 29 0 1 0,
  mkRef 19 0 1 32 0 1 0,
  mkRef 22 0 2 18 0 0 0,
  mkRef 22 0 2 19 0 0 0,
  mkRef 22 0 2 20 0 0 0,
  mkRef 23 0 1 43 0 0 0,
  mkRef 23 0 1 45 0 0 0,
  mkRef 27 0 1 20 0 0 1,
  mkRef 29 0 1 19 0 0 1,
  mkRef 29 0 1 25 0 1 0,
  mkRef 29 0 1 25 0 3 0,
  mkRef 29 0 1 27 0 0 0,
  mkRef 30 0 1 28 0 1 0,
  mkRef 30 0 1 17 0 2 0,
  mkRef 30 0 3 28 0 1 0,
  mkRef 31 0 1 15 0 2 0,
  mkRef 31 0 1 6 0 2 0,
  mkRef 31 0 1 15 0 2 0,
  mkRef 31 0 1 7 0 2 0,
  mkRef 31 0 1 9 0 3 0,
  mkRef 31 0 2 15 0 1 0,
  mkRef 31 0 2 9 0 1 0,
  mkRef 31 0 2 15 0 2 0,
  mkRef 31 0 2 4 0 2 0,
  mkRef 31 0 2 15 0 2 0,
  mkRef 31 0 2 7 0 2 0,
  mkRef 31 0 2 15 0 2 0,
  mkRef 31 0 2 9 0 2 0,
  mkRef 31 0 2 17 0 3 0,
  mkRef 31 0 2 15 0 1 0,
  mkRef 31 0 2 9 0 1 0,
  mkRef 31 0 6 19 0 0 0,
  mkRef 31 0 6 20 0 0 0,
  mkRef 31 0 6 21 0 0 0,
  mkRef 31 0 6 22 0 0 0,
  mkRef 31 0 6 24 0 0 0,
  mkRef 31 0 6 25 0 0 0,
  mkRef 31 0 6 26 0 0 0,
  mkRef 31 0 6 27 0 0 0,
  mkRef 31 0 6 25 0 3 0,
  mkRef 31 0 6 27 0 0 0,
  mkRef 32 0 1 21 0 2 0,
  mkRef 32 0 1 24 0 0 0,
  mkRef 32 0 1 25 0 1 0,
  mkRef 32 0 1 26 0 0 0,
  mkRef 32 0 1 19 0 0 1,
  mkRef 32 0 1 25 0 1 0,
  mkRef 32 0 1 25 0 3 0,
  mkRef 32 0 1 27 0 0 0,
  mkRef 32 0 1 35 0 3 0,
  mkRef 32 0 1 35 0 3 0,
  mkRef 36 0 1 4 0 1 0,
  mkRef 36 0 1 17 0 1 0,
  mkRef 36 0 1 7 0 1 0,
  mkRef 36 0 1 15 0 2 0,
  mkRef 36 0 1 9 0 1 0,
  mkRef 36 0 1 15 0 2 0,
  mkRef 36 0 1 15 0 1 0,
  mkRef 36 0 1 17 0 1 0,
  mkRef 40 0 1 33 0 0 0,
  mkRef 42 0 1 13 0 2 0,
  mkRef 42 0 1 23 0 1 0,
  mkRef 43 0 1 29 0 1 0,
  mkRef 44 0 1 9 0 1 0,
  mkRef 44 0 1 4 0 2 2,
  mkRef 44 0 1 11 0 0 0,
  mkRef 44 0 1 35 0 1 0,
  mkRef 45 0 1 26 0 0 0,
  mkRef 45 0 1 28 0 1 0,
  mkRef 45 0 1 35 0 2 0,
  mkRef 46 0 1 42 0 0 1,
  mkRef 46 0 1 44 0 0 0,
  mkRef 47 0 1 9 0 4 0,
  mkRef 47 0 1 10 0 1 0,
]

def danglingRefs : List Ref := [
]

def refOk (r : Ref) : Bool := refOkIn articles paraCounts itemCounts r

def allRefsOk : Bool := refs.all refOk

theorem all_refs_ok : allRefsOk = true := by native_decide
theorem dangling_refs_not_ok : danglingRefs.all (fun r => !(refOk r)) = true := by native_decide
theorem refs_count : refs.length = 138 := by native_decide
theorem dangling_refs_count : danglingRefs.length = 0 := by native_decide
theorem articles_count : articles.length = 47 := by native_decide

def relativeRefs : List Ref := [
  mkRef 4 0 2 4 0 1 0,
  mkRef 5 0 1 4 0 1 0,
  mkRef 7 0 2 7 0 1 0,
  mkRef 9 0 2 9 0 1 0,
  mkRef 10 0 2 10 0 1 0,
  mkRef 13 0 2 13 0 1 0,
  mkRef 13 0 2 13 0 1 0,
  mkRef 14 0 1 13 0 2 0,
  mkRef 14 0 2 14 0 1 0,
  mkRef 15 0 2 15 0 1 0,
  mkRef 15 0 2 15 0 1 0,
  mkRef 15 0 2 13 0 2 0,
  mkRef 15 0 3 15 0 2 0,
  mkRef 15 0 3 15 0 2 0,
  mkRef 15 0 3 15 0 2 0,
  mkRef 15 0 4 15 0 3 0,
  mkRef 16 0 1 15 0 2 0,
  mkRef 16 0 1 15 0 2 0,
  mkRef 16 0 1 15 0 2 0,
  mkRef 16 0 1 15 0 1 0,
  mkRef 16 0 1 15 0 2 0,
  mkRef 16 0 1 35 0 1 0,
  mkRef 16 0 1 35 0 1 0,
  mkRef 16 0 1 35 0 1 0,
  mkRef 16 0 2 16 0 1 0,
  mkRef 17 0 2 17 0 1 0,
  mkRef 17 0 4 17 0 3 0,
  mkRef 18 0 1 17 0 1 0,
  mkRef 21 0 3 21 0 2 0,
  mkRef 22 0 2 22 0 1 0,
  mkRef 28 0 2 28 0 1 0,
  mkRef 29 0 2 29 0 1 0,
  mkRef 30 0 1 29 0 1 0,
  mkRef 30 0 2 30 0 1 0,
  mkRef 30 0 2 30 0 1 0,
  mkRef 30 0 3 29 0 1 0,
  mkRef 31 0 2 31 0 1 0,
  mkRef 31 0 2 15 0 2 0,
  mkRef 31 0 2 31 0 1 0,
  mkRef 31 0 2 15 0 2 0,
  mkRef 31 0 3 31 0 2 0,
  mkRef 31 0 5 31 0 4 0,
  mkRef 32 0 1 31 0 3 0,
  mkRef 32 0 1 31 0 6 0,
  mkRef 32 0 1 31 0 6 0,
  mkRef 32 0 1 31 0 6 0,
  mkRef 32 0 1 31 0 6 0,
  mkRef 32 0 1 31 0 1 0,
  mkRef 32 0 1 35 0 2 0,
  mkRef 32 0 1 35 0 2 0,
  mkRef 32 0 1 35 0 2 0,
  mkRef 32 0 2 32 0 1 0,
  mkRef 35 0 3 35 0 2 0,
  mkRef 35 0 4 35 0 3 0,
  mkRef 41 0 2 41 0 1 0,
  mkRef 44 0 1 35 0 1 0,
  mkRef 44 0 1 35 0 1 0,
  mkRef 45 0 1 35 0 2 0,
  mkRef 45 0 1 35 0 2 0,
]

def relativeDanglingRefs : List Ref := [
]

theorem relative_refs_ok : relativeRefs.all refOk = true := by native_decide
theorem relative_dangling_refs_not_ok : relativeDanglingRefs.all (fun r => !(refOk r)) = true := by native_decide
theorem relative_refs_count : relativeRefs.length = 59 := by native_decide
theorem relative_dangling_refs_count : relativeDanglingRefs.length = 0 := by native_decide

-- 外部参照: 行政不服審査法 (平成二十六年法律第六十八号)
def gyofukuArticles : List ArticleId := [aid 1 0, aid 2 0, aid 3 0, aid 4 0, aid 5 0, aid 6 0, aid 7 0, aid 8 0, aid 9 0, aid 10 0, aid 11 0, aid 12 0, aid 13 0, aid 14 0, aid 15 0, aid 16 0, aid 17 0, aid 18 0, aid 19 0, aid 20 0, aid 21 0, aid 22 0, aid 23 0, aid 24 0, aid 25 0, aid 26 0, aid 27 0, aid 28 0, aid 29 0, aid 30 0, aid 31 0, aid 32 0, aid 33 0, aid 34 0, aid 35 0, aid 36 0, aid 37 0, aid 38 0, aid 39 0, aid 40 0, aid 41 0, aid 42 0, aid 43 0, aid 44 0, aid 45 0, aid 46 0, aid 47 0, aid 48 0, aid 49 0, aid 50 0, aid 51 0, aid 52 0, aid 53 0, aid 54 0, aid 55 0, aid 56 0, aid 57 0, aid 58 0, aid 59 0, aid 60 0, aid 61 0, aid 62 0, aid 63 0, aid 64 0, aid 65 0, aid 66 0, aid 67 0, aid 68 0, aid 69 0, aid 70 0, aid 71 0, aid 72 0, aid 73 0, aid 74 0, aid 75 0, aid 76 0, aid 77 0, aid 78 0, aid 79 0, aid 80 0, aid 81 0, aid 82 0, aid 83 0, aid 84 0, aid 85 0, aid 86 0, aid 87 0]

def gyofukuParaCounts : List ParaCount := [pc 1 0 2, pc 2 0 1, pc 3 0 1, pc 4 0 1, pc 5 0 2, pc 6 0 2, pc 7 0 2, pc 8 0 1, pc 9 0 4, pc 10 0 1, pc 11 0 6, pc 12 0 2, pc 13 0 4, pc 14 0 1, pc 15 0 6, pc 16 0 1, pc 17 0 1, pc 18 0 3, pc 19 0 5, pc 20 0 1, pc 21 0 3, pc 22 0 5, pc 23 0 1, pc 24 0 2, pc 25 0 7, pc 26 0 1, pc 27 0 2, pc 28 0 1, pc 29 0 5, pc 30 0 3, pc 31 0 5, pc 32 0 3, pc 33 0 1, pc 34 0 1, pc 35 0 2, pc 36 0 1, pc 37 0 3, pc 38 0 6, pc 39 0 1, pc 40 0 1, pc 41 0 3, pc 42 0 2, pc 43 0 3, pc 44 0 1, pc 45 0 3, pc 46 0 4, pc 47 0 1, pc 48 0 1, pc 49 0 5, pc 50 0 3, pc 51 0 4, pc 52 0 4, pc 53 0 1, pc 54 0 2, pc 55 0 3, pc 56 0 1, pc 57 0 1, pc 58 0 2, pc 59 0 3, pc 60 0 2, pc 61 0 1, pc 62 0 2, pc 63 0 1, pc 64 0 4, pc 65 0 2, pc 66 0 2, pc 67 0 2, pc 68 0 2, pc 69 0 11, pc 70 0 3, pc 71 0 4, pc 72 0 2, pc 73 0 3, pc 74 0 1, pc 75 0 2, pc 76 0 1, pc 77 0 1, pc 78 0 5, pc 79 0 1, pc 80 0 1, pc 81 0 4, pc 82 0 3, pc 83 0 5, pc 84 0 1, pc 85 0 1, pc 86 0 1, pc 87 0 1]

def gyofukuItemCounts : List ItemCount := [ic 4 0 1 4, ic 5 0 2 2, ic 7 0 1 12, ic 9 0 1 3, ic 9 0 2 7, ic 19 0 2 6, ic 19 0 3 3, ic 19 0 5 3, ic 29 0 3 2, ic 29 0 4 2, ic 41 0 2 2, ic 43 0 1 8, ic 46 0 2 2, ic 47 0 1 2, ic 49 0 3 2, ic 50 0 1 4]

def gyofukuRefs : List Ref := [
  mkRef 38 0 1 25 0 2 0,
  mkRef 38 0 1 46 0 2 0,
  mkRef 38 0 1 49 0 3 0,
]

def gyofukuDanglingRefs : List Ref := [
]

def gyofukuRefsOk : Bool := gyofukuRefs.all (refOkIn gyofukuArticles gyofukuParaCounts gyofukuItemCounts)

theorem gyofuku_refs_ok : gyofukuRefsOk = true := by native_decide
theorem gyofuku_dangling_refs_not_ok : gyofukuDanglingRefs.all (fun r => !(refOkIn gyofukuArticles gyofukuParaCounts gyofukuItemCounts r)) = true := by native_decide
theorem gyofuku_refs_count : gyofukuRefs.length = 3 := by native_decide

-- 外部参照: 刑法 (明治四十年法律第四十五号)
def keihoArticles : List ArticleId := [aid 1 0, aid 2 0, aid 3 0, aid 3 2, aid 4 0, aid 4 2, aid 5 0, aid 6 0, aid 7 0, aid 7 2, aid 8 0, aid 9 0, aid 10 0, aid 11 0, aid 12 0, aid 13 0, aid 14 0, aid 15 0, aid 16 0, aid 17 0, aid 18 0, aid 19 0, aid 19 2, aid 20 0, aid 21 0, aid 22 0, aid 23 0, aid 24 0, aid 25 0, aid 25 2, aid 26 0, aid 26 2, aid 26 3, aid 27 0, aid 27 2, aid 27 3, aid 27 4, aid 27 5, aid 27 6, aid 27 7, aid 28 0, aid 29 0, aid 30 0, aid 31 0, aid 32 0, aid 33 0, aid 34 0, aid 34 2, aid 35 0, aid 36 0, aid 37 0, aid 38 0, aid 39 0, aid 40 0, aid 41 0, aid 42 0, aid 43 0, aid 44 0, aid 45 0, aid 46 0, aid 47 0, aid 48 0, aid 49 0, aid 50 0, aid 51 0, aid 52 0, aid 53 0, aid 54 0, aid 55 0, aid 56 0, aid 57 0, aid 58 0, aid 59 0, aid 60 0, aid 61 0, aid 62 0, aid 63 0, aid 64 0, aid 65 0, aid 66 0, aid 67 0, aid 68 0, aid 69 0, aid 70 0, aid 71 0, aid 72 0, aid 73 0, aid 77 0, aid 78 0, aid 79 0, aid 80 0, aid 81 0, aid 82 0, aid 83 0, aid 87 0, aid 88 0, aid 89 0, aid 90 0, aid 92 0, aid 93 0, aid 94 0, aid 95 0, aid 95 2, aid 96 0, aid 96 2, aid 96 3, aid 96 4, aid 96 5, aid 96 6, aid 97 0, aid 98 0, aid 99 0, aid 100 0, aid 101 0, aid 102 0, aid 103 0, aid 104 0, aid 105 0, aid 105 2, aid 106 0, aid 107 0, aid 108 0, aid 109 0, aid 110 0, aid 111 0, aid 112 0, aid 113 0, aid 114 0, aid 115 0, aid 116 0, aid 117 0, aid 117 2, aid 118 0, aid 119 0, aid 120 0, aid 121 0, aid 122 0, aid 123 0, aid 124 0, aid 125 0, aid 126 0, aid 127 0, aid 128 0, aid 129 0, aid 130 0, aid 131 0, aid 132 0, aid 133 0, aid 134 0, aid 135 0, aid 136 0, aid 137 0, aid 138 0, aid 139 0, aid 140 0, aid 141 0, aid 142 0, aid 143 0, aid 144 0, aid 145 0, aid 146 0, aid 147 0, aid 148 0, aid 149 0, aid 150 0, aid 151 0, aid 152 0, aid 153 0, aid 154 0, aid 155 0, aid 156 0, aid 157 0, aid 158 0, aid 159 0, aid 160 0, aid 161 0, aid 161 2, aid 162 0, aid 163 0, aid 163 2, aid 163 3, aid 163 4, aid 163 5, aid 164 0, aid 165 0, aid 166 0, aid 167 0, aid 168 0, aid 168 2, aid 168 3, aid 169 0, aid 170 0, aid 171 0, aid 172 0, aid 173 0, aid 174 0, aid 175 0, aid 176 0, aid 177 0, aid 178 0, aid 179 0, aid 180 0, aid 181 0, aid 182 0, aid 183 0, aid 184 0, aid 185 0, aid 186 0, aid 187 0, aid 188 0, aid 189 0, aid 190 0, aid 191 0, aid 192 0, aid 193 0, aid 194 0, aid 195 0, aid 196 0, aid 197 0, aid 197 2, aid 197 3, aid 197 4, aid 197 5, aid 198 0, aid 199 0, aid 200 0, aid 201 0, aid 202 0, aid 203 0, aid 204 0, aid 205 0, aid 206 0, aid 207 0, aid 208 0, aid 208 2, aid 209 0, aid 210 0, aid 211 0, aid 212 0, aid 213 0, aid 214 0, aid 215 0, aid 216 0, aid 217 0, aid 218 0, aid 219 0, aid 220 0, aid 221 0, aid 222 0, aid 223 0, aid 224 0, aid 225 0, aid 225 2, aid 226 0, aid 226 2, aid 226 3, aid 227 0, aid 228 0, aid 228 2, aid 228 3, aid 229 0, aid 230 0, aid 230 2, aid 231 0, aid 232 0, aid 233 0, aid 234 0, aid 234 2, aid 235 0, aid 235 2, aid 236 0, aid 237 0, aid 238 0, aid 239 0, aid 240 0, aid 241 0, aid 242 0, aid 243 0, aid 244 0, aid 245 0, aid 246 0, aid 246 2, aid 247 0, aid 248 0, aid 249 0, aid 250 0, aid 251 0, aid 252 0, aid 253 0, aid 254 0, aid 255 0, aid 256 0, aid 257 0, aid 258 0, aid 259 0, aid 260 0, aid 261 0, aid 262 0, aid 262 2, aid 263 0, aid 264 0]

def keihoParaCounts : List ParaCount := [pc 1 0 2, pc 2 0 1, pc 3 0 1, pc 3 2 1, pc 4 0 1, pc 4 2 1, pc 5 0 1, pc 6 0 1, pc 7 0 2, pc 7 2 1, pc 8 0 1, pc 9 0 1, pc 10 0 3, pc 11 0 2, pc 12 0 3, pc 13 0 1, pc 14 0 2, pc 15 0 1, pc 16 0 2, pc 17 0 1, pc 18 0 6, pc 19 0 2, pc 19 2 1, pc 20 0 1, pc 21 0 1, pc 22 0 1, pc 23 0 2, pc 24 0 2, pc 25 0 2, pc 25 2 3, pc 26 0 1, pc 26 2 1, pc 26 3 1, pc 27 0 6, pc 27 2 3, pc 27 3 3, pc 27 4 1, pc 27 5 1, pc 27 6 1, pc 27 7 6, pc 28 0 1, pc 29 0 3, pc 30 0 2, pc 31 0 1, pc 32 0 1, pc 33 0 2, pc 34 0 2, pc 34 2 2, pc 35 0 1, pc 36 0 2, pc 37 0 2, pc 38 0 3, pc 39 0 2, pc 40 0 1, pc 41 0 1, pc 42 0 2, pc 43 0 1, pc 44 0 1, pc 45 0 1, pc 46 0 2, pc 47 0 1, pc 48 0 2, pc 49 0 2, pc 50 0 1, pc 51 0 2, pc 52 0 1, pc 53 0 2, pc 54 0 2, pc 55 0 1, pc 56 0 2, pc 57 0 1, pc 58 0 1, pc 59 0 1, pc 60 0 1, pc 61 0 2, pc 62 0 2, pc 63 0 1, pc 64 0 1, pc 65 0 2, pc 66 0 1, pc 67 0 1, pc 68 0 1, pc 69 0 1, pc 70 0 1, pc 71 0 1, pc 72 0 1, pc 73 0 1, pc 77 0 2, pc 78 0 1, pc 79 0 1, pc 80 0 1, pc 81 0 1, pc 82 0 1, pc 83 0 1, pc 87 0 1, pc 88 0 1, pc 89 0 1, pc 90 0 1, pc 92 0 2, pc 93 0 1, pc 94 0 1, pc 95 0 2, pc 95 2 1, pc 96 0 1, pc 96 2 1, pc 96 3 2, pc 96 4 1, pc 96 5 1, pc 96 6 2, pc 97 0 1, pc 98 0 1, pc 99 0 1, pc 100 0 2, pc 101 0 1, pc 102 0 1, pc 103 0 1, pc 104 0 1, pc 105 0 1, pc 105 2 1, pc 106 0 1, pc 107 0 1, pc 108 0 1, pc 109 0 2, pc 110 0 2, pc 111 0 2, pc 112 0 1, pc 113 0 1, pc 114 0 1, pc 115 0 1, pc 116 0 2, pc 117 0 2, pc 117 2 1, pc 118 0 2, pc 119 0 1, pc 120 0 2, pc 121 0 1, pc 122 0 1, pc 123 0 1, pc 124 0 2, pc 125 0 2, pc 126 0 3, pc 127 0 1, pc 128 0 1, pc 129 0 2, pc 130 0 1, pc 131 0 1, pc 132 0 1, pc 133 0 1, pc 134 0 2, pc 135 0 1, pc 136 0 1, pc 137 0 1, pc 138 0 1, pc 139 0 2, pc 140 0 1, pc 141 0 1, pc 142 0 1, pc 143 0 1, pc 144 0 1, pc 145 0 1, pc 146 0 1, pc 147 0 1, pc 148 0 2, pc 149 0 2, pc 150 0 1, pc 151 0 1, pc 152 0 1, pc 153 0 1, pc 154 0 2, pc 155 0 3, pc 156 0 1, pc 157 0 3, pc 158 0 2, pc 159 0 3, pc 160 0 1, pc 161 0 2, pc 161 2 4, pc 162 0 2, pc 163 0 2, pc 163 2 3, pc 163 3 1, pc 163 4 3, pc 163 5 1, pc 164 0 2, pc 165 0 2, pc 166 0 2, pc 167 0 2, pc 168 0 1, pc 168 2 3, pc 168 3 1, pc 169 0 1, pc 170 0 1, pc 171 0 1, pc 172 0 1, pc 173 0 1, pc 174 0 1, pc 175 0 2, pc 176 0 3, pc 177 0 3, pc 178 0 1, pc 179 0 2, pc 180 0 1, pc 181 0 2, pc 182 0 3, pc 183 0 1, pc 184 0 1, pc 185 0 1, pc 186 0 2, pc 187 0 3, pc 188 0 2, pc 189 0 1, pc 190 0 1, pc 191 0 1, pc 192 0 1, pc 193 0 1, pc 194 0 1, pc 195 0 2, pc 196 0 1, pc 197 0 2, pc 197 2 1, pc 197 3 3, pc 197 4 1, pc 197 5 1, pc 198 0 1, pc 199 0 1, pc 200 0 1, pc 201 0 1, pc 202 0 1, pc 203 0 1, pc 204 0 1, pc 205 0 1, pc 206 0 1, pc 207 0 1, pc 208 0 1, pc 208 2 2, pc 209 0 2, pc 210 0 1, pc 211 0 1, pc 212 0 1, pc 213 0 1, pc 214 0 1, pc 215 0 2, pc 216 0 1, pc 217 0 1, pc 218 0 1, pc 219 0 1, pc 220 0 1, pc 221 0 1, pc 222 0 2, pc 223 0 3, pc 224 0 1, pc 225 0 1, pc 225 2 2, pc 226 0 1, pc 226 2 5, pc 226 3 1, pc 227 0 4, pc 228 0 1, pc 228 2 1, pc 228 3 1, pc 229 0 1, pc 230 0 2, pc 230 2 3, pc 231 0 1, pc 232 0 2, pc 233 0 1, pc 234 0 1, pc 234 2 2, pc 235 0 1, pc 235 2 1, pc 236 0 2, pc 237 0 1, pc 238 0 1, pc 239 0 1, pc 240 0 1, pc 241 0 3, pc 242 0 1, pc 243 0 1, pc 244 0 3, pc 245 0 1, pc 246 0 2, pc 246 2 1, pc 247 0 1, pc 248 0 1, pc 249 0 2, pc 250 0 1, pc 251 0 1, pc 252 0 2, pc 253 0 1, pc 254 0 1, pc 255 0 1, pc 256 0 2, pc 257 0 2, pc 258 0 1, pc 259 0 1, pc 260 0 1, pc 261 0 1, pc 262 0 1, pc 262 2 1, pc 263 0 1, pc 264 0 1]

def keihoItemCounts : List ItemCount := [ic 2 0 1 8, ic 3 0 1 17, ic 3 2 1 6, ic 4 0 1 3, ic 19 0 1 4, ic 25 0 1 2, ic 26 0 1 3, ic 26 2 1 3, ic 27 0 3 2, ic 27 2 1 3, ic 27 4 1 3, ic 27 5 1 2, ic 27 7 3 2, ic 29 0 1 4, ic 32 0 1 6, ic 68 0 1 6, ic 72 0 1 4, ic 77 0 1 3, ic 96 2 1 3, ic 106 0 1 3, ic 155 0 1 2, ic 159 0 1 2, ic 168 2 1 2, ic 176 0 1 8, ic 182 0 1 3, ic 182 0 3 2]

def keihoRefs : List Ref := [
  mkRef 41 0 3 2 0 0 0,
]

def keihoDanglingRefs : List Ref := [
]

def keihoRefsOk : Bool := keihoRefs.all (refOkIn keihoArticles keihoParaCounts keihoItemCounts)

theorem keiho_refs_ok : keihoRefsOk = true := by native_decide
theorem keiho_dangling_refs_not_ok : keihoDanglingRefs.all (fun r => !(refOkIn keihoArticles keihoParaCounts keihoItemCounts r)) = true := by native_decide
theorem keiho_refs_count : keihoRefs.length = 1 := by native_decide

