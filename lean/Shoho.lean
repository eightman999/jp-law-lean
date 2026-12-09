set_option maxRecDepth 10000
-- 商法 本則の参照構造 - 自動生成
-- law_id: 132AC0000000048
-- revision: 132AC0000000048_20261202_508AC0000000090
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

def articles : List ArticleId := [aid [1], aid [2], aid [3], aid [4], aid [5], aid [6], aid [7], aid [8], aid [9], aid [10], aid [11], aid [12], aid [13], aid [14], aid [15], aid [16], aid [17], aid [18], aid [18, 2], aid [19], aid [20], aid [21], aid [22], aid [23], aid [24], aid [25], aid [26], aid [27], aid [28], aid [29], aid [30], aid [31], aid [501], aid [502], aid [503], aid [504], aid [505], aid [506], aid [508], aid [509], aid [510], aid [511], aid [512], aid [513], aid [515], aid [516], aid [521], aid [524], aid [525], aid [526], aid [527], aid [528], aid [529], aid [530], aid [531], aid [532], aid [533], aid [534], aid [535], aid [536], aid [537], aid [538], aid [539], aid [540], aid [541], aid [542], aid [543], aid [544], aid [545], aid [546], aid [547], aid [548], aid [549], aid [550], aid [551], aid [552], aid [553], aid [554], aid [555], aid [556], aid [557], aid [558], aid [559], aid [560], aid [561], aid [562], aid [563], aid [564], aid [569], aid [570], aid [571], aid [572], aid [573], aid [574], aid [575], aid [576], aid [577], aid [578], aid [579], aid [580], aid [581], aid [582], aid [583], aid [584], aid [585], aid [586], aid [587], aid [588], aid [589], aid [590], aid [591], aid [592], aid [593], aid [594], aid [595], aid [596], aid [597], aid [598], aid [599], aid [600], aid [601], aid [602], aid [603], aid [604], aid [605], aid [606], aid [607], aid [608], aid [609], aid [610], aid [611], aid [612], aid [613], aid [614], aid [615], aid [616], aid [617], aid [684], aid [685], aid [686], aid [687], aid [688], aid [689], aid [690], aid [691], aid [692], aid [693], aid [694], aid [695], aid [696], aid [697], aid [698], aid [699], aid [700], aid [701], aid [702], aid [703], aid [704], aid [705], aid [706], aid [707], aid [708], aid [709], aid [710], aid [711], aid [712], aid [713], aid [714], aid [715], aid [737], aid [738], aid [739], aid [740], aid [741], aid [742], aid [743], aid [744], aid [745], aid [746], aid [747], aid [748], aid [749], aid [750], aid [751], aid [752], aid [753], aid [754], aid [755], aid [756], aid [757], aid [758], aid [759], aid [760], aid [761], aid [762], aid [763], aid [764], aid [765], aid [766], aid [767], aid [768], aid [769], aid [770], aid [788], aid [789], aid [790], aid [791], aid [792], aid [793], aid [794], aid [795], aid [796], aid [797], aid [798], aid [799], aid [800], aid [801], aid [802], aid [803], aid [804], aid [805], aid [806], aid [807], aid [808], aid [809], aid [810], aid [811], aid [812], aid [815], aid [816], aid [817], aid [818], aid [819], aid [820], aid [821], aid [822], aid [823], aid [824], aid [825], aid [826], aid [827], aid [828], aid [829], aid [830], aid [842], aid [843], aid [844], aid [845], aid [846], aid [847], aid [848], aid [849], aid [850]]

def paraCounts : List ParaCount := [pc [1] 2, pc [2] 1, pc [3] 2, pc [4] 2, pc [5] 1, pc [6] 2, pc [7] 1, pc [8] 1, pc [9] 2, pc [10] 1, pc [11] 2, pc [12] 2, pc [13] 1, pc [14] 1, pc [15] 2, pc [16] 3, pc [17] 4, pc [18] 2, pc [18, 2] 3, pc [19] 4, pc [20] 1, pc [21] 3, pc [22] 1, pc [23] 2, pc [24] 1, pc [25] 2, pc [26] 1, pc [27] 1, pc [28] 2, pc [29] 1, pc [30] 2, pc [31] 1, pc [501] 1, pc [502] 1, pc [503] 2, pc [504] 1, pc [505] 1, pc [506] 1, pc [508] 2, pc [509] 2, pc [510] 1, pc [511] 2, pc [512] 1, pc [513] 2, pc [515] 1, pc [516] 1, pc [521] 1, pc [524] 3, pc [525] 1, pc [526] 3, pc [527] 4, pc [528] 1, pc [529] 1, pc [530] 1, pc [531] 1, pc [532] 1, pc [533] 2, pc [534] 1, pc [535] 1, pc [536] 4, pc [537] 1, pc [538] 1, pc [539] 3, pc [540] 2, pc [541] 1, pc [542] 1, pc [543] 1, pc [544] 1, pc [545] 1, pc [546] 3, pc [547] 2, pc [548] 1, pc [549] 1, pc [550] 2, pc [551] 1, pc [552] 2, pc [553] 1, pc [554] 1, pc [555] 2, pc [556] 1, pc [557] 1, pc [558] 1, pc [559] 2, pc [560] 1, pc [561] 2, pc [562] 1, pc [563] 2, pc [564] 1, pc [569] 1, pc [570] 1, pc [571] 2, pc [572] 1, pc [573] 2, pc [574] 1, pc [575] 1, pc [576] 3, pc [577] 2, pc [578] 2, pc [579] 4, pc [580] 1, pc [581] 3, pc [582] 5, pc [583] 1, pc [584] 3, pc [585] 3, pc [586] 1, pc [587] 1, pc [588] 2, pc [589] 1, pc [590] 1, pc [591] 2, pc [592] 6, pc [593] 2, pc [594] 1, pc [595] 1, pc [596] 3, pc [597] 1, pc [598] 2, pc [599] 1, pc [600] 1, pc [601] 1, pc [602] 1, pc [603] 2, pc [604] 1, pc [605] 1, pc [606] 1, pc [607] 1, pc [608] 1, pc [609] 1, pc [610] 1, pc [611] 1, pc [612] 1, pc [613] 1, pc [614] 1, pc [615] 1, pc [616] 2, pc [617] 3, pc [684] 1, pc [685] 2, pc [686] 2, pc [687] 1, pc [688] 1, pc [689] 1, pc [690] 1, pc [691] 1, pc [692] 1, pc [693] 1, pc [694] 2, pc [695] 1, pc [696] 2, pc [697] 4, pc [698] 2, pc [699] 2, pc [700] 1, pc [701] 1, pc [702] 1, pc [703] 2, pc [704] 1, pc [705] 1, pc [706] 1, pc [707] 1, pc [708] 2, pc [709] 1, pc [710] 1, pc [711] 2, pc [712] 2, pc [713] 1, pc [714] 1, pc [715] 4, pc [737] 2, pc [738] 1, pc [739] 2, pc [740] 3, pc [741] 2, pc [742] 1, pc [743] 2, pc [744] 1, pc [745] 1, pc [746] 1, pc [747] 1, pc [748] 3, pc [749] 2, pc [750] 2, pc [751] 1, pc [752] 3, pc [753] 3, pc [754] 1, pc [755] 1, pc [756] 2, pc [757] 3, pc [758] 2, pc [759] 3, pc [760] 1, pc [761] 1, pc [762] 1, pc [763] 1, pc [764] 1, pc [765] 2, pc [766] 1, pc [767] 3, pc [768] 1, pc [769] 2, pc [770] 4, pc [788] 1, pc [789] 1, pc [790] 1, pc [791] 1, pc [792] 2, pc [793] 1, pc [794] 1, pc [795] 1, pc [796] 2, pc [797] 5, pc [798] 1, pc [799] 3, pc [800] 2, pc [801] 1, pc [802] 2, pc [803] 4, pc [804] 1, pc [805] 5, pc [806] 1, pc [807] 1, pc [808] 2, pc [809] 3, pc [810] 4, pc [811] 1, pc [812] 1, pc [815] 2, pc [816] 1, pc [817] 2, pc [818] 1, pc [819] 1, pc [820] 1, pc [821] 1, pc [822] 3, pc [823] 1, pc [824] 1, pc [825] 3, pc [826] 1, pc [827] 1, pc [828] 1, pc [829] 1, pc [830] 1, pc [842] 1, pc [843] 2, pc [844] 1, pc [845] 2, pc [846] 1, pc [847] 3, pc [848] 2, pc [849] 1, pc [850] 1]

def itemCounts : List ItemCount := [ic [23] 1 4, ic [28] 1 2, ic [501] 1 4, ic [502] 1 13, ic [539] 1 2, ic [541] 1 3, ic [546] 1 2, ic [569] 1 4, ic [571] 1 5, ic [577] 2 2, ic [591] 2 2, ic [601] 1 7, ic [602] 1 2, ic [694] 1 2, ic [698] 1 5, ic [708] 1 2, ic [739] 1 3, ic [741] 1 2, ic [758] 1 12, ic [770] 2 2, ic [801] 1 2, ic [809] 1 4, ic [809] 3 2, ic [810] 1 4, ic [821] 1 2, ic [823] 1 3, ic [826] 1 5, ic [827] 1 2, ic [828] 1 2, ic [842] 1 5]

def refs : List Ref := [
  mkRef [6] 1 [4] 0 0,
  mkRef [7] 1 [5] 0 0,
  mkRef [7] 1 [11] 2 0,
  mkRef [7] 1 [15] 2 0,
  mkRef [7] 1 [17] 2 0,
  mkRef [7] 1 [22] 0 0,
  mkRef [29] 1 [526] 2 0,
  mkRef [550] 1 [546] 0 0,
  mkRef [556] 1 [524] 0 0,
  mkRef [557] 1 [27] 0 0,
  mkRef [557] 1 [31] 0 0,
  mkRef [559] 2 [551] 0 0,
  mkRef [564] 1 [572] 0 0,
  mkRef [564] 1 [577] 0 0,
  mkRef [564] 1 [579] 0 0,
  mkRef [564] 1 [581] 0 0,
  mkRef [564] 1 [585] 0 0,
  mkRef [564] 1 [586] 0 0,
  mkRef [564] 1 [587] 0 0,
  mkRef [564] 1 [577] 0 0,
  mkRef [564] 1 [585] 0 0,
  mkRef [564] 1 [588] 0 0,
  mkRef [564] 1 [579] 2 0,
  mkRef [564] 1 [585] 1 0,
  mkRef [569] 1 [684] 0 0,
  mkRef [569] 1 [747] 0 0,
  mkRef [587] 1 [576] 0 0,
  mkRef [587] 1 [577] 0 0,
  mkRef [587] 1 [584] 0 0,
  mkRef [587] 1 [585] 0 0,
  mkRef [593] 2 [576] 1 0,
  mkRef [593] 2 [584] 1 0,
  mkRef [593] 2 [585] 1 0,
  mkRef [593] 2 [587] 0 0,
  mkRef [593] 2 [576] 1 0,
  mkRef [593] 2 [584] 1 0,
  mkRef [593] 2 [585] 1 0,
  mkRef [593] 2 [588] 0 0,
  mkRef [593] 2 [576] 1 0,
  mkRef [593] 2 [584] 1 0,
  mkRef [593] 2 [585] 1 0,
  mkRef [594] 1 [586] 0 0,
  mkRef [611] 1 [616] 1 0,
  mkRef [615] 1 [524] 1 0,
  mkRef [684] 1 [747] 0 0,
  mkRef [697] 4 [9] 0 0,
  mkRef [707] 1 [572] 0 0,
  mkRef [707] 1 [739] 1 0,
  mkRef [707] 1 [740] 1 0,
  mkRef [707] 1 [703] 2 0,
  mkRef [707] 1 [739] 1 0,
  mkRef [712] 2 [576] 1 0,
  mkRef [746] 1 [712] 1 0,
  mkRef [754] 1 [745] 0 0,
  mkRef [755] 1 [743] 0 0,
  mkRef [755] 1 [745] 0 0,
  mkRef [755] 1 [753] 3 0,
  mkRef [755] 1 [743] 1 0,
  mkRef [755] 1 [745] 0 0,
  mkRef [756] 1 [738] 0 0,
  mkRef [756] 1 [739] 0 0,
  mkRef [756] 1 [740] 0 0,
  mkRef [756] 1 [741] 0 0,
  mkRef [756] 1 [742] 0 0,
  mkRef [756] 1 [739] 2 0,
  mkRef [756] 1 [744] 0 0,
  mkRef [756] 1 [746] 0 0,
  mkRef [756] 1 [747] 0 0,
  mkRef [756] 1 [741] 1 0,
  mkRef [756] 1 [744] 0 0,
  mkRef [756] 1 [753] 1 0,
  mkRef [756] 1 [755] 0 0,
  mkRef [756] 1 [747] 0 0,
  mkRef [756] 2 [739] 1 0,
  mkRef [767] 1 [765] 1 0,
  mkRef [768] 1 [580] 0 0,
  mkRef [768] 1 [581] 0 0,
  mkRef [768] 1 [582] 2 0,
  mkRef [768] 1 [587] 0 0,
  mkRef [769] 2 [757] 2 0,
  mkRef [769] 2 [758] 0 0,
  mkRef [769] 2 [758] 1 0,
  mkRef [770] 2 [758] 1 0,
  mkRef [796] 1 [793] 0 0,
  mkRef [796] 2 [792] 1 0,
  mkRef [797] 3 [793] 0 0,
  mkRef [800] 1 [798] 0 0,
  mkRef [800] 2 [797] 4 0,
  mkRef [802] 2 [843] 2 0,
  mkRef [802] 2 [844] 0 0,
  mkRef [802] 2 [846] 0 0,
  mkRef [805] 3 [793] 0 0,
  mkRef [809] 3 [577] 2 1,
  mkRef [826] 1 [739] 1 0,
  mkRef [826] 1 [707] 0 0,
  mkRef [826] 1 [756] 1 0,
]

def danglingRefs : List Ref := [
]

def refOk (r : Ref) : Bool := refOkIn articles paraCounts itemCounts r

def allRefsOk : Bool := refs.all refOk

theorem all_refs_ok : allRefsOk = true := by native_decide
theorem dangling_refs_not_ok : danglingRefs.all (fun r => !(refOk r)) = true := by native_decide
theorem refs_count : refs.length = 96 := by native_decide
theorem dangling_refs_count : danglingRefs.length = 0 := by native_decide
theorem articles_count : articles.length = 253 := by native_decide

def relativeRefs : List Ref := [
  mkRef [5] 1 [4] 0 0,
  mkRef [7] 1 [6] 0 0,
  mkRef [12] 2 [12] 1 0,
  mkRef [13] 1 [12] 1 0,
  mkRef [15] 2 [15] 1 0,
  mkRef [17] 2 [17] 1 0,
  mkRef [18] 2 [18] 1 0,
  mkRef [18] 2 [18] 1 0,
  mkRef [18, 2] 2 [18, 2] 1 0,
  mkRef [18, 2] 2 [18, 2] 1 0,
  mkRef [23] 2 [23] 1 0,
  mkRef [23] 2 [23] 1 2,
  mkRef [25] 2 [25] 1 0,
  mkRef [28] 2 [28] 1 0,
  mkRef [28] 2 [28] 1 1,
  mkRef [30] 2 [30] 1 0,
  mkRef [508] 2 [508] 1 0,
  mkRef [509] 2 [509] 1 0,
  mkRef [509] 2 [509] 1 0,
  mkRef [524] 2 [524] 1 0,
  mkRef [526] 2 [526] 1 0,
  mkRef [526] 2 [526] 1 0,
  mkRef [526] 3 [526] 2 0,
  mkRef [527] 1 [526] 1 0,
  mkRef [527] 2 [527] 1 0,
  mkRef [527] 2 [527] 1 0,
  mkRef [528] 1 [527] 0 0,
  mkRef [533] 2 [533] 1 0,
  mkRef [539] 3 [539] 2 0,
  mkRef [541] 1 [540] 0 0,
  mkRef [546] 2 [546] 1 0,
  mkRef [547] 1 [546] 1 0,
  mkRef [547] 2 [547] 1 0,
  mkRef [548] 1 [547] 2 0,
  mkRef [555] 2 [555] 1 0,
  mkRef [571] 2 [571] 1 0,
  mkRef [576] 2 [576] 1 0,
  mkRef [577] 2 [577] 1 0,
  mkRef [578] 2 [578] 1 0,
  mkRef [579] 2 [579] 1 0,
  mkRef [581] 2 [581] 1 0,
  mkRef [582] 2 [582] 1 0,
  mkRef [582] 3 [582] 2 0,
  mkRef [583] 1 [582] 0 0,
  mkRef [583] 1 [582] 2 0,
  mkRef [583] 1 [582] 5 0,
  mkRef [584] 2 [584] 1 0,
  mkRef [584] 3 [584] 1 0,
  mkRef [584] 3 [584] 1 0,
  mkRef [585] 2 [585] 1 0,
  mkRef [585] 3 [585] 1 0,
  mkRef [588] 1 [587] 0 0,
  mkRef [588] 2 [588] 1 0,
  mkRef [591] 2 [591] 1 0,
  mkRef [592] 2 [592] 1 0,
  mkRef [592] 4 [592] 3 0,
  mkRef [593] 2 [593] 1 0,
  mkRef [598] 2 [598] 1 0,
  mkRef [598] 2 [598] 1 0,
  mkRef [602] 1 [601] 0 1,
  mkRef [603] 2 [603] 1 0,
  mkRef [616] 2 [616] 1 0,
  mkRef [617] 2 [617] 1 0,
  mkRef [686] 2 [686] 1 0,
  mkRef [694] 2 [694] 1 0,
  mkRef [694] 2 [694] 1 0,
  mkRef [697] 4 [697] 3 0,
  mkRef [703] 1 [702] 0 0,
  mkRef [703] 2 [703] 1 0,
  mkRef [711] 2 [711] 1 0,
  mkRef [712] 2 [712] 1 0,
  mkRef [712] 2 [576] 1 0,
  mkRef [715] 2 [715] 1 0,
  mkRef [715] 4 [715] 3 0,
  mkRef [739] 2 [739] 1 0,
  mkRef [740] 2 [740] 1 0,
  mkRef [743] 2 [743] 1 0,
  mkRef [744] 1 [743] 0 0,
  mkRef [748] 2 [748] 1 0,
  mkRef [749] 2 [749] 1 0,
  mkRef [750] 2 [750] 1 0,
  mkRef [751] 1 [750] 2 0,
  mkRef [752] 2 [752] 1 0,
  mkRef [753] 2 [753] 1 0,
  mkRef [756] 1 [743] 0 0,
  mkRef [756] 1 [743] 0 0,
  mkRef [756] 2 [756] 1 0,
  mkRef [758] 2 [758] 1 7,
  mkRef [759] 1 [758] 1 1,
  mkRef [759] 2 [759] 1 0,
  mkRef [759] 2 [759] 1 0,
  mkRef [767] 2 [767] 1 0,
  mkRef [769] 2 [768] 0 0,
  mkRef [770] 2 [758] 1 7,
  mkRef [788] 1 [789] 0 0,
  mkRef [794] 1 [793] 0 0,
  mkRef [796] 2 [796] 1 0,
  mkRef [797] 2 [797] 1 0,
  mkRef [797] 4 [796] 0 0,
  mkRef [798] 1 [797] 4 0,
  mkRef [799] 1 [798] 0 0,
  mkRef [799] 2 [799] 1 0,
  mkRef [799] 2 [798] 0 0,
  mkRef [800] 2 [800] 1 0,
  mkRef [802] 2 [802] 1 0,
  mkRef [805] 2 [805] 1 0,
  mkRef [805] 3 [805] 2 0,
  mkRef [808] 2 [808] 1 0,
  mkRef [808] 2 [808] 1 0,
  mkRef [810] 2 [810] 1 1,
  mkRef [810] 3 [810] 1 0,
  mkRef [810] 3 [810] 2 0,
  mkRef [811] 1 [810] 0 0,
  mkRef [811] 1 [810] 1 2,
  mkRef [817] 2 [817] 1 0,
  mkRef [825] 2 [825] 1 0,
  mkRef [825] 3 [825] 2 0,
  mkRef [843] 1 [842] 0 0,
  mkRef [843] 1 [842] 0 0,
  mkRef [843] 1 [842] 0 2,
  mkRef [843] 2 [842] 0 2,
  mkRef [845] 2 [845] 1 0,
  mkRef [845] 2 [845] 1 0,
]

def relativeDanglingRefs : List Ref := [
]

theorem relative_refs_ok : relativeRefs.all refOk = true := by native_decide
theorem relative_dangling_refs_not_ok : relativeDanglingRefs.all (fun r => !(refOk r)) = true := by native_decide
theorem relative_refs_count : relativeRefs.length = 123 := by native_decide
theorem relative_dangling_refs_count : relativeDanglingRefs.length = 0 := by native_decide

-- 外部参照: 地方自治法 (昭和二十二年法律第六十七号)
def law_322ac0000000067Articles : List ArticleId := [aid [1], aid [1, 2], aid [1, 3], aid [2], aid [3], aid [4], aid [4, 2], aid [5], aid [6], aid [6, 2], aid [7], aid [7, 2], aid [8], aid [8, 2], aid [9], aid [9, 2], aid [9, 3], aid [9, 4], aid [9, 5], aid [10], aid [11], aid [12], aid [13], aid [13, 2], aid [14], aid [15], aid [16], aid [17], aid [18], aid [19], aid [74], aid [74, 2], aid [74, 3], aid [74, 4], aid [75], aid [76], aid [77], aid [78], aid [79], aid [80], aid [81], aid [82], aid [83], aid [84], aid [85], aid [86], aid [87], aid [88], aid [89], aid [90], aid [91], aid [92], aid [92, 2], aid [93], aid [94], aid [95], aid [96], aid [97], aid [98], aid [99], aid [100], aid [100, 2], aid [101], aid [102], aid [102, 2], aid [103], aid [104], aid [105], aid [105, 2], aid [106], aid [107], aid [108], aid [109], aid [112], aid [113], aid [114], aid [115], aid [115, 2], aid [115, 3], aid [116], aid [117], aid [118], aid [119], aid [120], aid [121], aid [122], aid [123], aid [124], aid [125], aid [126], aid [127], aid [128], aid [129], aid [130], aid [131], aid [132], aid [133], aid [134], aid [135], aid [136], aid [137], aid [138], aid [138, 2], aid [138, 2, 2], aid [138, 3], aid [138, 4], aid [139], aid [140], aid [141], aid [142], aid [143], aid [144], aid [145], aid [147], aid [148], aid [149], aid [150], aid [152], aid [153], aid [154], aid [154, 2], aid [155], aid [156], aid [157], aid [158], aid [159], aid [160], aid [161], aid [162], aid [163], aid [164], aid [165], aid [166], aid [167], aid [168], aid [169], aid [170], aid [171], aid [172], aid [174], aid [175], aid [176], aid [177], aid [178], aid [179], aid [180], aid [180, 2], aid [180, 3], aid [180, 4], aid [180, 5], aid [180, 6], aid [180, 7], aid [180, 8], aid [180, 9], aid [181], aid [182], aid [183], aid [184], aid [184, 2], aid [185], aid [185, 2], aid [186], aid [187], aid [188], aid [189], aid [190], aid [191], aid [192], aid [193], aid [194], aid [195], aid [196], aid [197], aid [197, 2], aid [198], aid [198, 2], aid [198, 3], aid [198, 4], aid [199], aid [199, 2], aid [199, 3], aid [200], aid [200, 2], aid [201], aid [202], aid [202, 2], aid [202, 3], aid [202, 4], aid [202, 5], aid [202, 6], aid [202, 7], aid [202, 8], aid [202, 9], aid [203], aid [203, 2], aid [204], aid [204, 2], aid [205], aid [206], aid [207], aid [208], aid [209], aid [210], aid [211], aid [212], aid [213], aid [214], aid [215], aid [216], aid [217], aid [218], aid [219], aid [220], aid [221], aid [222], aid [223], aid [224], aid [225], aid [226], aid [227], aid [228], aid [229], aid [230], aid [231], aid [231, 2], aid [231, 2, 2], aid [231, 2, 3], aid [231, 2, 4], aid [231, 2, 5], aid [231, 2, 6], aid [231, 2, 7], aid [231, 3], aid [231, 4], aid [232], aid [232, 2], aid [232, 3], aid [232, 4], aid [232, 5], aid [232, 6], aid [233], aid [233, 2], aid [234], aid [234, 2], aid [234, 3], aid [235], aid [235, 2], aid [235, 3], aid [235, 4], aid [235, 5], aid [236], aid [237], aid [238], aid [238, 2], aid [238, 3], aid [238, 4], aid [238, 5], aid [238, 6], aid [238, 7], aid [239], aid [240], aid [241], aid [242], aid [242, 2], aid [242, 3], aid [243], aid [243, 2], aid [243, 2, 2], aid [243, 2, 3], aid [243, 2, 4], aid [243, 2, 5], aid [243, 2, 6], aid [243, 2, 7], aid [243, 2, 8], aid [243, 2, 9], aid [243, 3], aid [243, 4], aid [243, 5], aid [244], aid [244, 2], aid [244, 3], aid [244, 4], aid [244, 5], aid [244, 6], aid [245], aid [245, 2], aid [245, 3], aid [245, 4], aid [245, 5], aid [245, 6], aid [245, 7], aid [245, 8], aid [245, 9], aid [246], aid [247], aid [248], aid [249], aid [250], aid [250, 2], aid [250, 3], aid [250, 4], aid [250, 5], aid [250, 6], aid [250, 7], aid [250, 8], aid [250, 9], aid [250, 10], aid [250, 11], aid [250, 12], aid [250, 13], aid [250, 14], aid [250, 15], aid [250, 16], aid [250, 17], aid [250, 18], aid [250, 19], aid [250, 20], aid [251], aid [251, 2], aid [251, 3], aid [251, 3, 2], aid [251, 4], aid [251, 5], aid [251, 6], aid [251, 7], aid [252], aid [252, 2], aid [252, 2, 2], aid [252, 3], aid [252, 4], aid [252, 5], aid [252, 6], aid [252, 6, 2], aid [252, 7], aid [252, 7, 2], aid [252, 8], aid [252, 9], aid [252, 10], aid [252, 11], aid [252, 12], aid [252, 13], aid [252, 14], aid [252, 15], aid [252, 16], aid [252, 16, 2], aid [252, 16, 3], aid [252, 16, 4], aid [252, 17], aid [252, 17, 2], aid [252, 17, 3], aid [252, 17, 4], aid [252, 17, 5], aid [252, 17, 6], aid [252, 17, 7], aid [252, 17, 8], aid [252, 17, 9], aid [252, 17, 10], aid [252, 18], aid [252, 18, 2], aid [252, 19], aid [252, 20], aid [252, 20, 2], aid [252, 21], aid [252, 21, 2], aid [252, 21, 3], aid [252, 21, 4], aid [252, 21, 5], aid [252, 22], aid [252, 24], aid [252, 25], aid [252, 26], aid [252, 26, 2], aid [252, 26, 3], aid [252, 26, 4], aid [252, 26, 5], aid [252, 26, 6], aid [252, 26, 7], aid [252, 26, 8], aid [252, 26, 9], aid [252, 26, 10], aid [252, 27], aid [252, 28], aid [252, 29], aid [252, 30], aid [252, 31], aid [252, 32], aid [252, 33], aid [252, 34], aid [252, 35], aid [252, 36], aid [252, 37], aid [252, 38], aid [252, 39], aid [252, 40], aid [252, 41], aid [252, 42], aid [252, 43], aid [252, 44], aid [252, 45], aid [252, 46], aid [253], aid [254], aid [255], aid [255, 2], aid [255, 3], aid [255, 4], aid [255, 5], aid [256], aid [257], aid [258], aid [259], aid [260], aid [260, 2], aid [260, 3], aid [260, 4], aid [260, 5], aid [260, 6], aid [260, 7], aid [260, 8], aid [260, 9], aid [260, 10], aid [260, 11], aid [260, 12], aid [260, 13], aid [260, 14], aid [260, 15], aid [260, 16], aid [260, 17], aid [260, 18], aid [260, 19], aid [260, 19, 2], aid [260, 20], aid [260, 21], aid [260, 22], aid [260, 23], aid [260, 24], aid [260, 25], aid [260, 26], aid [260, 27], aid [260, 28], aid [260, 29], aid [260, 30], aid [260, 31], aid [260, 32], aid [260, 33], aid [260, 34], aid [260, 35], aid [260, 36], aid [260, 37], aid [260, 38], aid [260, 39], aid [260, 40], aid [260, 41], aid [260, 42], aid [260, 43], aid [260, 44], aid [260, 45], aid [260, 46], aid [260, 47], aid [260, 48], aid [260, 49], aid [261], aid [262], aid [263], aid [263, 2], aid [263, 3], aid [281], aid [281, 2], aid [281, 3], aid [281, 4], aid [281, 5], aid [281, 6], aid [282], aid [282, 2], aid [283], aid [284], aid [285], aid [285, 2], aid [286], aid [286, 2], aid [287], aid [287, 2], aid [287, 3], aid [287, 4], aid [288], aid [289], aid [290], aid [291], aid [291, 2], aid [291, 3], aid [291, 4], aid [291, 5], aid [291, 6], aid [291, 7], aid [291, 8], aid [291, 9], aid [291, 10], aid [291, 11], aid [291, 12], aid [291, 13], aid [292], aid [293], aid [293, 2], aid [294], aid [295], aid [296], aid [296, 2], aid [296, 3], aid [296, 4], aid [296, 5], aid [296, 6], aid [297], aid [298], aid [299]]

def law_322ac0000000067ParaCounts : List ParaCount := [pc [1] 1, pc [1, 2] 2, pc [1, 3] 3, pc [2] 17, pc [3] 7, pc [4] 3, pc [4, 2] 4, pc [5] 2, pc [6] 4, pc [6, 2] 5, pc [7] 8, pc [7, 2] 3, pc [8] 3, pc [8, 2] 6, pc [9] 11, pc [9, 2] 6, pc [9, 3] 6, pc [9, 4] 1, pc [9, 5] 2, pc [10] 2, pc [11] 1, pc [12] 2, pc [13] 3, pc [13, 2] 1, pc [14] 3, pc [15] 2, pc [16] 5, pc [17] 1, pc [18] 1, pc [19] 3, pc [74] 9, pc [74, 2] 13, pc [74, 3] 4, pc [74, 4] 6, pc [75] 6, pc [76] 4, pc [77] 1, pc [78] 1, pc [79] 1, pc [80] 4, pc [81] 2, pc [82] 2, pc [83] 1, pc [84] 1, pc [85] 2, pc [86] 4, pc [87] 2, pc [88] 2, pc [89] 3, pc [90] 7, pc [91] 8, pc [92] 2, pc [92, 2] 1, pc [93] 2, pc [94] 1, pc [95] 1, pc [96] 2, pc [97] 2, pc [98] 2, pc [99] 1, pc [100] 20, pc [100, 2] 1, pc [101] 8, pc [102] 7, pc [102, 2] 8, pc [103] 2, pc [104] 1, pc [105] 1, pc [105, 2] 1, pc [106] 3, pc [107] 1, pc [108] 1, pc [109] 9, pc [112] 3, pc [113] 1, pc [114] 2, pc [115] 2, pc [115, 2] 2, pc [115, 3] 1, pc [116] 2, pc [117] 1, pc [118] 6, pc [119] 1, pc [120] 1, pc [121] 2, pc [122] 1, pc [123] 4, pc [124] 1, pc [125] 1, pc [126] 1, pc [127] 3, pc [128] 1, pc [129] 2, pc [130] 3, pc [131] 1, pc [132] 1, pc [133] 1, pc [134] 2, pc [135] 3, pc [136] 1, pc [137] 1, pc [138] 8, pc [138, 2] 4, pc [138, 2, 2] 1, pc [138, 3] 3, pc [138, 4] 3, pc [139] 2, pc [140] 2, pc [141] 2, pc [142] 1, pc [143] 4, pc [144] 1, pc [145] 1, pc [147] 1, pc [148] 1, pc [149] 1, pc [150] 9, pc [152] 3, pc [153] 2, pc [154] 1, pc [154, 2] 1, pc [155] 3, pc [156] 5, pc [157] 4, pc [158] 2, pc [159] 2, pc [160] 1, pc [161] 2, pc [162] 1, pc [163] 1, pc [164] 2, pc [165] 2, pc [166] 3, pc [167] 3, pc [168] 2, pc [169] 2, pc [170] 3, pc [171] 5, pc [172] 4, pc [174] 4, pc [175] 2, pc [176] 8, pc [177] 3, pc [178] 3, pc [179] 4, pc [180] 2, pc [180, 2] 1, pc [180, 3] 1, pc [180, 4] 2, pc [180, 5] 8, pc [180, 6] 1, pc [180, 7] 1, pc [180, 8] 1, pc [180, 9] 2, pc [181] 2, pc [182] 8, pc [183] 4, pc [184] 2, pc [184, 2] 2, pc [185] 2, pc [185, 2] 1, pc [186] 1, pc [187] 3, pc [188] 1, pc [189] 3, pc [190] 1, pc [191] 3, pc [192] 1, pc [193] 1, pc [194] 1, pc [195] 2, pc [196] 6, pc [197] 1, pc [197, 2] 2, pc [198] 1, pc [198, 2] 2, pc [198, 3] 2, pc [198, 4] 5, pc [199] 15, pc [199, 2] 1, pc [199, 3] 4, pc [200] 7, pc [200, 2] 4, pc [201] 1, pc [202] 1, pc [202, 2] 5, pc [202, 3] 3, pc [202, 4] 4, pc [202, 5] 5, pc [202, 6] 5, pc [202, 7] 3, pc [202, 8] 1, pc [202, 9] 1, pc [203] 4, pc [203, 2] 5, pc [204] 3, pc [204, 2] 1, pc [205] 1, pc [206] 4, pc [207] 1, pc [208] 2, pc [209] 2, pc [210] 1, pc [211] 2, pc [212] 2, pc [213] 2, pc [214] 1, pc [215] 1, pc [216] 1, pc [217] 2, pc [218] 4, pc [219] 2, pc [220] 3, pc [221] 3, pc [222] 2, pc [223] 1, pc [224] 1, pc [225] 1, pc [226] 1, pc [227] 1, pc [228] 3, pc [229] 5, pc [230] 2, pc [231] 1, pc [231, 2] 5, pc [231, 2, 2] 1, pc [231, 2, 3] 4, pc [231, 2, 4] 1, pc [231, 2, 5] 3, pc [231, 2, 6] 5, pc [231, 2, 7] 2, pc [231, 3] 12, pc [231, 4] 9, pc [232] 2, pc [232, 2] 1, pc [232, 3] 1, pc [232, 4] 2, pc [232, 5] 2, pc [232, 6] 2, pc [233] 7, pc [233, 2] 1, pc [234] 6, pc [234, 2] 2, pc [234, 3] 1, pc [235] 2, pc [235, 2] 3, pc [235, 3] 3, pc [235, 4] 3, pc [235, 5] 1, pc [236] 4, pc [237] 3, pc [238] 4, pc [238, 2] 3, pc [238, 3] 2, pc [238, 4] 9, pc [238, 5] 9, pc [238, 6] 2, pc [238, 7] 4, pc [239] 5, pc [240] 4, pc [241] 8, pc [242] 11, pc [242, 2] 12, pc [242, 3] 5, pc [243] 1, pc [243, 2] 10, pc [243, 2, 2] 5, pc [243, 2, 3] 2, pc [243, 2, 4] 4, pc [243, 2, 5] 3, pc [243, 2, 6] 3, pc [243, 2, 7] 9, pc [243, 2, 8] 3, pc [243, 2, 9] 14, pc [243, 3] 3, pc [243, 4] 1, pc [243, 5] 1, pc [244] 3, pc [244, 2] 11, pc [244, 3] 3, pc [244, 4] 4, pc [244, 5] 2, pc [244, 6] 4, pc [245] 1, pc [245, 2] 1, pc [245, 3] 6, pc [245, 4] 3, pc [245, 5] 5, pc [245, 6] 1, pc [245, 7] 4, pc [245, 8] 15, pc [245, 9] 5, pc [246] 1, pc [247] 3, pc [248] 1, pc [249] 2, pc [250] 2, pc [250, 2] 3, pc [250, 3] 2, pc [250, 4] 1, pc [250, 5] 1, pc [250, 6] 2, pc [250, 7] 2, pc [250, 8] 2, pc [250, 9] 17, pc [250, 10] 3, pc [250, 11] 4, pc [250, 12] 1, pc [250, 13] 7, pc [250, 14] 5, pc [250, 15] 2, pc [250, 16] 2, pc [250, 17] 2, pc [250, 18] 2, pc [250, 19] 2, pc [250, 20] 1, pc [251] 6, pc [251, 2] 10, pc [251, 3] 15, pc [251, 3, 2] 6, pc [251, 4] 1, pc [251, 5] 10, pc [251, 6] 6, pc [251, 7] 5, pc [252] 8, pc [252, 2] 7, pc [252, 2, 2] 6, pc [252, 3] 3, pc [252, 4] 2, pc [252, 5] 1, pc [252, 6] 1, pc [252, 6, 2] 5, pc [252, 7] 3, pc [252, 7, 2] 6, pc [252, 8] 1, pc [252, 9] 5, pc [252, 10] 1, pc [252, 11] 5, pc [252, 12] 1, pc [252, 13] 1, pc [252, 14] 3, pc [252, 15] 1, pc [252, 16] 1, pc [252, 16, 2] 3, pc [252, 16, 3] 1, pc [252, 16, 4] 1, pc [252, 17] 4, pc [252, 17, 2] 4, pc [252, 17, 3] 3, pc [252, 17, 4] 7, pc [252, 17, 5] 3, pc [252, 17, 6] 4, pc [252, 17, 7] 1, pc [252, 17, 8] 3, pc [252, 17, 9] 1, pc [252, 17, 10] 1, pc [252, 18] 4, pc [252, 18, 2] 1, pc [252, 19] 2, pc [252, 20] 11, pc [252, 20, 2] 14, pc [252, 21] 1, pc [252, 21, 2] 7, pc [252, 21, 3] 8, pc [252, 21, 4] 6, pc [252, 21, 5] 1, pc [252, 22] 2, pc [252, 24] 3, pc [252, 25] 1, pc [252, 26] 1, pc [252, 26, 2] 1, pc [252, 26, 3] 3, pc [252, 26, 4] 2, pc [252, 26, 5] 4, pc [252, 26, 6] 2, pc [252, 26, 7] 3, pc [252, 26, 8] 7, pc [252, 26, 9] 3, pc [252, 26, 10] 1, pc [252, 27] 3, pc [252, 28] 3, pc [252, 29] 1, pc [252, 30] 2, pc [252, 31] 5, pc [252, 32] 10, pc [252, 33] 2, pc [252, 34] 2, pc [252, 35] 6, pc [252, 36] 8, pc [252, 37] 5, pc [252, 38] 6, pc [252, 39] 15, pc [252, 40] 6, pc [252, 41] 6, pc [252, 42] 6, pc [252, 43] 9, pc [252, 44] 1, pc [252, 45] 1, pc [252, 46] 1, pc [253] 2, pc [254] 1, pc [255] 1, pc [255, 2] 2, pc [255, 3] 1, pc [255, 4] 1, pc [255, 5] 4, pc [256] 1, pc [257] 2, pc [258] 2, pc [259] 5, pc [260] 3, pc [260, 2] 17, pc [260, 3] 2, pc [260, 4] 2, pc [260, 5] 1, pc [260, 6] 1, pc [260, 7] 1, pc [260, 8] 1, pc [260, 9] 1, pc [260, 10] 1, pc [260, 11] 1, pc [260, 12] 1, pc [260, 13] 1, pc [260, 14] 2, pc [260, 15] 1, pc [260, 16] 1, pc [260, 17] 1, pc [260, 18] 4, pc [260, 19] 1, pc [260, 19, 2] 4, pc [260, 20] 1, pc [260, 21] 1, pc [260, 22] 2, pc [260, 23] 1, pc [260, 24] 1, pc [260, 25] 1, pc [260, 26] 1, pc [260, 27] 2, pc [260, 28] 4, pc [260, 29] 1, pc [260, 30] 4, pc [260, 31] 3, pc [260, 32] 2, pc [260, 33] 1, pc [260, 34] 1, pc [260, 35] 1, pc [260, 36] 1, pc [260, 37] 2, pc [260, 38] 1, pc [260, 39] 4, pc [260, 40] 2, pc [260, 41] 3, pc [260, 42] 1, pc [260, 43] 1, pc [260, 44] 5, pc [260, 45] 4, pc [260, 46] 5, pc [260, 47] 2, pc [260, 48] 1, pc [260, 49] 12, pc [261] 5, pc [262] 2, pc [263] 1, pc [263, 2] 3, pc [263, 3] 5, pc [281] 2, pc [281, 2] 3, pc [281, 3] 1, pc [281, 4] 12, pc [281, 5] 1, pc [281, 6] 1, pc [282] 4, pc [282, 2] 3, pc [283] 3, pc [284] 4, pc [285] 1, pc [285, 2] 3, pc [286] 2, pc [286, 2] 4, pc [287] 2, pc [287, 2] 11, pc [287, 3] 3, pc [287, 4] 1, pc [288] 1, pc [289] 1, pc [290] 1, pc [291] 3, pc [291, 2] 5, pc [291, 3] 8, pc [291, 4] 4, pc [291, 5] 2, pc [291, 6] 8, pc [291, 7] 6, pc [291, 8] 3, pc [291, 9] 2, pc [291, 10] 4, pc [291, 11] 1, pc [291, 12] 4, pc [291, 13] 1, pc [292] 1, pc [293] 1, pc [293, 2] 1, pc [294] 3, pc [295] 4, pc [296] 3, pc [296, 2] 4, pc [296, 3] 3, pc [296, 4] 2, pc [296, 5] 3, pc [296, 6] 3, pc [297] 1, pc [298] 3, pc [299] 1]

def law_322ac0000000067ItemCounts : List ItemCount := [ic [2] 9 2, ic [4, 2] 2 3, ic [8] 1 4, ic [74] 6 3, ic [74, 3] 1 2, ic [74, 4] 1 3, ic [74, 4] 5 2, ic [96] 1 15, ic [109] 3 3, ic [135] 1 4, ic [149] 1 9, ic [150] 1 2, ic [150] 2 2, ic [170] 2 7, ic [177] 1 2, ic [180, 5] 1 4, ic [180, 5] 2 5, ic [180, 5] 3 2, ic [180, 6] 1 4, ic [202, 7] 1 3, ic [215] 1 7, ic [231, 2, 2] 1 2, ic [231, 2, 7] 1 4, ic [238] 1 8, ic [238] 2 6, ic [238, 4] 2 6, ic [239] 1 3, ic [240] 4 8, ic [242, 2] 1 4, ic [242, 2] 2 4, ic [243, 2, 3] 1 4, ic [243, 2, 5] 1 2, ic [243, 2, 7] 2 2, ic [243, 2, 9] 1 4, ic [245] 1 3, ic [245, 5] 2 3, ic [245, 6] 1 3, ic [245, 7] 2 3, ic [245, 9] 2 3, ic [247] 2 2, ic [250, 9] 9 2, ic [250, 13] 1 4, ic [250, 16] 1 4, ic [251] 4 9, ic [251, 3] 1 2, ic [251, 3] 4 3, ic [251, 3] 15 7, ic [251, 5] 1 4, ic [251, 5] 2 4, ic [251, 6] 1 4, ic [251, 6] 2 4, ic [251, 7] 1 2, ic [251, 7] 2 3, ic [252] 1 2, ic [252] 3 2, ic [252] 5 3, ic [252, 4] 1 5, ic [252, 4] 2 5, ic [252, 8] 1 5, ic [252, 9] 1 2, ic [252, 9] 2 2, ic [252, 9] 3 2, ic [252, 15] 1 4, ic [252, 16, 3] 1 4, ic [252, 19] 1 20, ic [252, 20, 2] 8 4, ic [252, 21, 2] 2 2, ic [252, 21, 2] 3 7, ic [252, 26, 4] 1 3, ic [252, 27] 3 5, ic [252, 28] 1 3, ic [252, 28] 3 12, ic [252, 36] 1 2, ic [252, 36] 5 3, ic [252, 39] 8 4, ic [255, 2] 1 4, ic [260, 2] 2 4, ic [260, 2] 3 8, ic [260, 12] 1 4, ic [260, 20] 1 6, ic [260, 27] 1 3, ic [260, 34] 1 3, ic [260, 45] 1 2, ic [260, 46] 1 4, ic [260, 48] 1 4, ic [260, 49] 2 4, ic [287] 1 7, ic [291, 4] 1 9]

def law_322ac0000000067Refs : List Ref := [
  mkRef [16] 1 [252, 19] 1 0,
]

def law_322ac0000000067DanglingRefs : List Ref := [
]

def law_322ac0000000067RefsOk : Bool := law_322ac0000000067Refs.all (refOkIn law_322ac0000000067Articles law_322ac0000000067ParaCounts law_322ac0000000067ItemCounts)

theorem law_322ac0000000067_refs_ok : law_322ac0000000067RefsOk = true := by native_decide
theorem law_322ac0000000067_dangling_refs_not_ok : law_322ac0000000067DanglingRefs.all (fun r => !(refOkIn law_322ac0000000067Articles law_322ac0000000067ParaCounts law_322ac0000000067ItemCounts r)) = true := by native_decide
theorem law_322ac0000000067_refs_count : law_322ac0000000067Refs.length = 1 := by native_decide

-- 外部参照: 航空法 (昭和二十七年法律第二百三十一号)
def law_327ac0000000231Articles : List ArticleId := [aid [1], aid [2], aid [3], aid [3, 2], aid [3, 3], aid [4], aid [5], aid [6], aid [7], aid [7, 2], aid [8], aid [8, 2], aid [8, 3], aid [8, 4], aid [8, 5], aid [9], aid [10], aid [10, 2], aid [11], aid [12], aid [13], aid [13, 2], aid [13, 3], aid [13, 4], aid [13, 5], aid [14], aid [14, 2], aid [14, 3], aid [15], aid [16], aid [17], aid [18], aid [19], aid [19, 2], aid [20], aid [21], aid [22], aid [23], aid [24], aid [25], aid [26], aid [27], aid [28], aid [29], aid [29, 2], aid [30], aid [31], aid [32], aid [33], aid [34], aid [35], aid [35, 2], aid [36], aid [37], aid [38], aid [39], aid [40], aid [41], aid [42], aid [43], aid [44], aid [45], aid [46], aid [47], aid [47, 2], aid [47, 3], aid [48], aid [49], aid [50], aid [51], aid [51, 2], aid [52], aid [53], aid [54], aid [55], aid [55, 2], aid [56], aid [56, 2], aid [56, 3], aid [56, 4], aid [56, 5], aid [57], aid [58], aid [59], aid [60], aid [61], aid [62], aid [63], aid [64], aid [65], aid [66], aid [67], aid [68], aid [69], aid [70], aid [71], aid [71, 2], aid [71, 3], aid [71, 4], aid [71, 5], aid [71, 6], aid [72], aid [73], aid [73, 2], aid [73, 3], aid [73, 4], aid [74], aid [75], aid [76], aid [76, 2], aid [77], aid [78], aid [79], aid [80], aid [81], aid [81, 2], aid [82], aid [82, 2], aid [83], aid [83, 2], aid [84], aid [85], aid [86], aid [86, 2], aid [87], aid [88], aid [89], aid [90], aid [91], aid [92], aid [93], aid [94], aid [94, 2], aid [95], aid [95, 2], aid [95, 3], aid [96], aid [96, 2], aid [97], aid [98], aid [99], aid [99, 2], aid [99, 3], aid [99, 4], aid [99, 5], aid [99, 6], aid [99, 7], aid [99, 8], aid [99, 9], aid [99, 10], aid [99, 11], aid [99, 12], aid [99, 13], aid [99, 14], aid [99, 15], aid [100], aid [101], aid [102], aid [103], aid [103, 2], aid [104], aid [105], aid [106], aid [107], aid [107, 2], aid [107, 3], aid [108], aid [109], aid [110], aid [111], aid [111, 2], aid [111, 3], aid [111, 4], aid [111, 5], aid [111, 6], aid [111, 7], aid [111, 8], aid [111, 9], aid [111, 10], aid [112], aid [113], aid [113, 2], aid [114], aid [115], aid [116], aid [118], aid [119], aid [120], aid [120, 2], aid [123], aid [124], aid [125], aid [126], aid [127], aid [128], aid [129], aid [129, 2], aid [129, 3], aid [129, 4], aid [129, 5], aid [130], aid [130, 2], aid [131], aid [131, 2], aid [131, 2, 2], aid [131, 2, 3], aid [131, 2, 4], aid [131, 2, 5], aid [131, 2, 6], aid [131, 2, 7], aid [131, 2, 8], aid [131, 2, 9], aid [131, 2, 10], aid [131, 2, 11], aid [131, 2, 12], aid [131, 2, 13], aid [132], aid [132, 2], aid [132, 3], aid [132, 4], aid [132, 5], aid [132, 6], aid [132, 7], aid [132, 8], aid [132, 9], aid [132, 10], aid [132, 11], aid [132, 12], aid [132, 13], aid [132, 14], aid [132, 15], aid [132, 16], aid [132, 17], aid [132, 18], aid [132, 19], aid [132, 20], aid [132, 21], aid [132, 22], aid [132, 23], aid [132, 24], aid [132, 25], aid [132, 26], aid [132, 27], aid [132, 28], aid [132, 29], aid [132, 30], aid [132, 31], aid [132, 32], aid [132, 33], aid [132, 34], aid [132, 35], aid [132, 36], aid [132, 37], aid [132, 38], aid [132, 39], aid [132, 40], aid [132, 41], aid [132, 42], aid [132, 43], aid [132, 44], aid [132, 45], aid [132, 46], aid [132, 47], aid [132, 48], aid [132, 49], aid [132, 50], aid [132, 51], aid [132, 52], aid [132, 53], aid [132, 54], aid [132, 55], aid [132, 56], aid [132, 57], aid [132, 58], aid [132, 59], aid [132, 60], aid [132, 61], aid [132, 62], aid [132, 63], aid [132, 64], aid [132, 65], aid [132, 66], aid [132, 67], aid [132, 68], aid [132, 69], aid [132, 70], aid [132, 71], aid [132, 72], aid [132, 73], aid [132, 74], aid [132, 75], aid [132, 76], aid [132, 77], aid [132, 78], aid [132, 79], aid [132, 80], aid [132, 81], aid [132, 82], aid [132, 83], aid [132, 84], aid [132, 85], aid [132, 86], aid [132, 87], aid [132, 88], aid [132, 89], aid [132, 90], aid [132, 91], aid [132, 92], aid [133], aid [134], aid [134, 2], aid [134, 3], aid [134, 4], aid [135], aid [135, 2], aid [136], aid [137], aid [137, 2], aid [137, 3], aid [137, 4], aid [143], aid [143, 2], aid [144], aid [145], aid [145, 2], aid [145, 3], aid [146], aid [147], aid [148], aid [148, 2], aid [148, 3], aid [149], aid [149, 2], aid [149, 3], aid [150], aid [150, 2], aid [151], aid [152], aid [153], aid [154], aid [154, 2], aid [154, 3], aid [155], aid [156], aid [157], aid [157, 2], aid [157, 3], aid [157, 4], aid [157, 5], aid [157, 6], aid [157, 7], aid [157, 8], aid [157, 9], aid [157, 10], aid [157, 11], aid [158], aid [159], aid [160], aid [161], aid [162], aid [163]]

def law_327ac0000000231ParaCounts : List ParaCount := [pc [1] 1, pc [2] 22, pc [3] 1, pc [3, 2] 1, pc [3, 3] 1, pc [4] 2, pc [5] 1, pc [6] 1, pc [7] 1, pc [7, 2] 1, pc [8] 3, pc [8, 2] 1, pc [8, 3] 3, pc [8, 4] 3, pc [8, 5] 2, pc [9] 2, pc [10] 7, pc [10, 2] 2, pc [11] 3, pc [12] 4, pc [13] 5, pc [13, 2] 5, pc [13, 3] 1, pc [13, 4] 1, pc [13, 5] 2, pc [14] 1, pc [14, 2] 7, pc [14, 3] 2, pc [15] 1, pc [16] 2, pc [17] 4, pc [18] 5, pc [19] 3, pc [19, 2] 1, pc [20] 6, pc [21] 1, pc [22] 1, pc [23] 1, pc [24] 1, pc [25] 3, pc [26] 2, pc [27] 2, pc [28] 3, pc [29] 6, pc [29, 2] 2, pc [30] 1, pc [31] 3, pc [32] 1, pc [33] 3, pc [34] 3, pc [35] 5, pc [35, 2] 2, pc [36] 1, pc [37] 2, pc [38] 4, pc [39] 2, pc [40] 1, pc [41] 3, pc [42] 4, pc [43] 2, pc [44] 5, pc [45] 2, pc [46] 1, pc [47] 3, pc [47, 2] 3, pc [47, 3] 2, pc [48] 1, pc [49] 8, pc [50] 3, pc [51] 6, pc [51, 2] 3, pc [52] 3, pc [53] 3, pc [54] 2, pc [55] 4, pc [55, 2] 5, pc [56] 4, pc [56, 2] 2, pc [56, 3] 3, pc [56, 4] 7, pc [56, 5] 1, pc [57] 1, pc [58] 3, pc [59] 1, pc [60] 1, pc [61] 2, pc [62] 1, pc [63] 1, pc [64] 1, pc [65] 2, pc [66] 2, pc [67] 2, pc [68] 1, pc [69] 1, pc [70] 1, pc [71] 1, pc [71, 2] 1, pc [71, 3] 4, pc [71, 4] 3, pc [71, 5] 3, pc [71, 6] 1, pc [72] 11, pc [73] 1, pc [73, 2] 1, pc [73, 3] 1, pc [73, 4] 5, pc [74] 1, pc [75] 1, pc [76] 3, pc [76, 2] 1, pc [77] 1, pc [78] 5, pc [79] 1, pc [80] 1, pc [81] 1, pc [81, 2] 1, pc [82] 3, pc [82, 2] 1, pc [83] 1, pc [83, 2] 1, pc [84] 2, pc [85] 1, pc [86] 2, pc [86, 2] 2, pc [87] 2, pc [88] 1, pc [89] 1, pc [90] 1, pc [91] 2, pc [92] 2, pc [93] 1, pc [94] 1, pc [94, 2] 2, pc [95] 1, pc [95, 2] 4, pc [95, 3] 1, pc [96] 6, pc [96, 2] 3, pc [97] 4, pc [98] 1, pc [99] 2, pc [99, 2] 1, pc [99, 3] 3, pc [99, 4] 1, pc [99, 5] 2, pc [99, 6] 3, pc [99, 7] 2, pc [99, 8] 1, pc [99, 9] 2, pc [99, 10] 1, pc [99, 11] 1, pc [99, 12] 1, pc [99, 13] 1, pc [99, 14] 2, pc [99, 15] 1, pc [100] 4, pc [101] 2, pc [102] 2, pc [103] 1, pc [103, 2] 7, pc [104] 4, pc [105] 4, pc [106] 2, pc [107] 1, pc [107, 2] 4, pc [107, 3] 11, pc [108] 2, pc [109] 4, pc [110] 1, pc [111] 2, pc [111, 2] 1, pc [111, 3] 4, pc [111, 4] 1, pc [111, 5] 1, pc [111, 6] 1, pc [111, 7] 6, pc [111, 8] 3, pc [111, 9] 2, pc [111, 10] 1, pc [112] 1, pc [113] 2, pc [113, 2] 3, pc [114] 2, pc [115] 2, pc [116] 3, pc [118] 1, pc [119] 1, pc [120] 1, pc [120, 2] 3, pc [123] 2, pc [124] 1, pc [125] 2, pc [126] 5, pc [127] 1, pc [128] 1, pc [129] 3, pc [129, 2] 1, pc [129, 3] 3, pc [129, 4] 1, pc [129, 5] 1, pc [130] 1, pc [130, 2] 1, pc [131] 1, pc [131, 2] 1, pc [131, 2, 2] 5, pc [131, 2, 3] 4, pc [131, 2, 4] 1, pc [131, 2, 5] 9, pc [131, 2, 6] 4, pc [131, 2, 7] 6, pc [131, 2, 8] 5, pc [131, 2, 9] 1, pc [131, 2, 10] 1, pc [131, 2, 11] 1, pc [131, 2, 12] 1, pc [131, 2, 13] 1, pc [132] 1, pc [132, 2] 1, pc [132, 3] 1, pc [132, 4] 3, pc [132, 5] 2, pc [132, 6] 2, pc [132, 7] 1, pc [132, 8] 2, pc [132, 9] 1, pc [132, 10] 1, pc [132, 11] 2, pc [132, 12] 1, pc [132, 13] 10, pc [132, 14] 2, pc [132, 15] 2, pc [132, 16] 6, pc [132, 17] 3, pc [132, 18] 2, pc [132, 19] 2, pc [132, 20] 1, pc [132, 21] 1, pc [132, 22] 2, pc [132, 23] 1, pc [132, 24] 1, pc [132, 25] 1, pc [132, 26] 3, pc [132, 27] 2, pc [132, 28] 2, pc [132, 29] 1, pc [132, 30] 2, pc [132, 31] 1, pc [132, 32] 2, pc [132, 33] 2, pc [132, 34] 1, pc [132, 35] 2, pc [132, 36] 2, pc [132, 37] 1, pc [132, 38] 2, pc [132, 39] 1, pc [132, 40] 1, pc [132, 41] 1, pc [132, 42] 1, pc [132, 43] 2, pc [132, 44] 2, pc [132, 45] 1, pc [132, 46] 5, pc [132, 47] 3, pc [132, 48] 4, pc [132, 49] 2, pc [132, 50] 1, pc [132, 51] 3, pc [132, 52] 2, pc [132, 53] 1, pc [132, 54] 1, pc [132, 55] 1, pc [132, 56] 3, pc [132, 57] 2, pc [132, 58] 3, pc [132, 59] 2, pc [132, 60] 6, pc [132, 61] 3, pc [132, 62] 2, pc [132, 63] 2, pc [132, 64] 1, pc [132, 65] 3, pc [132, 66] 2, pc [132, 67] 3, pc [132, 68] 1, pc [132, 69] 1, pc [132, 70] 3, pc [132, 71] 2, pc [132, 72] 1, pc [132, 73] 1, pc [132, 74] 2, pc [132, 75] 1, pc [132, 76] 2, pc [132, 77] 1, pc [132, 78] 1, pc [132, 79] 1, pc [132, 80] 1, pc [132, 81] 1, pc [132, 82] 1, pc [132, 83] 1, pc [132, 84] 2, pc [132, 85] 4, pc [132, 86] 5, pc [132, 87] 1, pc [132, 88] 3, pc [132, 89] 2, pc [132, 90] 2, pc [132, 91] 1, pc [132, 92] 1, pc [133] 2, pc [134] 5, pc [134, 2] 1, pc [134, 3] 3, pc [134, 4] 1, pc [135] 2, pc [135, 2] 3, pc [136] 1, pc [137] 4, pc [137, 2] 1, pc [137, 3] 3, pc [137, 4] 1, pc [143] 1, pc [143, 2] 1, pc [144] 1, pc [145] 1, pc [145, 2] 1, pc [145, 3] 1, pc [146] 1, pc [147] 2, pc [148] 1, pc [148, 2] 1, pc [148, 3] 1, pc [149] 1, pc [149, 2] 1, pc [149, 3] 1, pc [150] 1, pc [150, 2] 1, pc [151] 1, pc [152] 1, pc [153] 1, pc [154] 2, pc [154, 2] 1, pc [154, 3] 1, pc [155] 1, pc [156] 2, pc [157] 2, pc [157, 2] 1, pc [157, 3] 1, pc [157, 4] 1, pc [157, 5] 1, pc [157, 6] 1, pc [157, 7] 2, pc [157, 8] 1, pc [157, 9] 1, pc [157, 10] 2, pc [157, 11] 1, pc [158] 1, pc [159] 1, pc [160] 1, pc [161] 1, pc [162] 1, pc [163] 1]

def law_327ac0000000231ItemCounts : List ItemCount := [ic [2] 17 3, ic [4] 1 4, ic [5] 1 6, ic [8] 1 3, ic [10] 4 3, ic [10] 5 5, ic [10] 6 3, ic [15] 1 2, ic [16] 2 4, ic [20] 1 7, ic [30] 1 2, ic [34] 1 3, ic [34] 2 2, ic [35] 1 3, ic [35, 2] 1 3, ic [39] 1 5, ic [47] 2 7, ic [47, 2] 2 3, ic [48] 1 6, ic [54] 2 2, ic [59] 1 4, ic [71, 3] 1 3, ic [71, 5] 1 4, ic [76] 1 5, ic [82] 2 4, ic [82, 2] 1 2, ic [91] 1 3, ic [92] 1 3, ic [95] 1 2, ic [96] 3 6, ic [96, 2] 2 2, ic [99, 3] 1 2, ic [99, 3] 2 3, ic [99, 3] 3 4, ic [99, 9] 2 4, ic [99, 13] 1 5, ic [99, 14] 1 4, ic [99, 15] 1 4, ic [100] 2 2, ic [101] 1 5, ic [103, 2] 2 4, ic [104] 1 2, ic [105] 2 3, ic [106] 2 2, ic [107, 3] 3 2, ic [110] 1 2, ic [111] 2 4, ic [111, 7] 2 5, ic [111, 8] 2 5, ic [112] 1 6, ic [113, 2] 2 2, ic [119] 1 2, ic [126] 1 3, ic [129, 4] 1 2, ic [129, 5] 1 4, ic [131] 1 4, ic [131, 2, 2] 2 8, ic [131, 2, 7] 2 6, ic [131, 2, 8] 2 3, ic [131, 2, 8] 3 3, ic [132, 4] 1 8, ic [132, 9] 1 2, ic [132, 10] 1 2, ic [132, 11] 1 3, ic [132, 13] 2 2, ic [132, 13] 5 2, ic [132, 13] 6 2, ic [132, 16] 2 2, ic [132, 26] 1 2, ic [132, 26] 2 3, ic [132, 26] 3 4, ic [132, 32] 2 4, ic [132, 36] 2 5, ic [132, 39] 1 5, ic [132, 42] 1 2, ic [132, 45] 1 3, ic [132, 46] 1 5, ic [132, 53] 1 5, ic [132, 57] 1 5, ic [132, 57] 2 2, ic [132, 66] 1 6, ic [132, 70] 2 3, ic [132, 70] 3 5, ic [132, 76] 2 4, ic [132, 79] 1 5, ic [132, 81] 1 4, ic [132, 85] 1 2, ic [132, 85] 4 2, ic [132, 86] 1 4, ic [132, 86] 2 6, ic [132, 86] 5 2, ic [132, 90] 1 3, ic [134] 1 21, ic [135] 1 35, ic [136] 1 4, ic [137] 3 4, ic [143] 1 4, ic [143, 2] 1 2, ic [145] 1 19, ic [145, 2] 1 2, ic [145, 3] 1 2, ic [146] 1 3, ic [148] 1 5, ic [148, 2] 1 2, ic [149] 1 2, ic [150] 1 19, ic [153] 1 5, ic [154] 1 21, ic [154, 3] 1 2, ic [155] 1 6, ic [156] 1 3, ic [157] 1 18, ic [157, 3] 1 3, ic [157, 4] 1 2, ic [157, 5] 1 2, ic [157, 7] 1 4, ic [157, 7] 2 2, ic [157, 9] 1 19, ic [157, 10] 1 12, ic [157, 11] 1 3, ic [158] 1 3, ic [159] 1 2, ic [160] 1 4, ic [161] 1 6, ic [162] 1 2]

def law_327ac0000000231Refs : List Ref := [
  mkRef [569] 1 [2] 1 0,
]

def law_327ac0000000231DanglingRefs : List Ref := [
]

def law_327ac0000000231RefsOk : Bool := law_327ac0000000231Refs.all (refOkIn law_327ac0000000231Articles law_327ac0000000231ParaCounts law_327ac0000000231ItemCounts)

theorem law_327ac0000000231_refs_ok : law_327ac0000000231RefsOk = true := by native_decide
theorem law_327ac0000000231_dangling_refs_not_ok : law_327ac0000000231DanglingRefs.all (fun r => !(refOkIn law_327ac0000000231Articles law_327ac0000000231ParaCounts law_327ac0000000231ItemCounts r)) = true := by native_decide
theorem law_327ac0000000231_refs_count : law_327ac0000000231Refs.length = 1 := by native_decide

-- 外部参照: 保険法 (平成二十年法律第五十六号)
def law_420ac0000000056Articles : List ArticleId := [aid [1], aid [2], aid [3], aid [4], aid [5], aid [6], aid [7], aid [8], aid [9], aid [10], aid [11], aid [12], aid [13], aid [14], aid [15], aid [16], aid [17], aid [18], aid [19], aid [20], aid [21], aid [22], aid [23], aid [24], aid [25], aid [26], aid [27], aid [28], aid [29], aid [30], aid [31], aid [32], aid [33], aid [34], aid [35], aid [36], aid [37], aid [38], aid [39], aid [40], aid [41], aid [42], aid [43], aid [44], aid [45], aid [46], aid [47], aid [48], aid [49], aid [50], aid [51], aid [52], aid [53], aid [54], aid [55], aid [56], aid [57], aid [58], aid [59], aid [60], aid [61], aid [62], aid [63], aid [64], aid [65], aid [66], aid [67], aid [68], aid [69], aid [70], aid [71], aid [72], aid [73], aid [74], aid [75], aid [76], aid [77], aid [78], aid [79], aid [80], aid [81], aid [82], aid [83], aid [84], aid [85], aid [86], aid [87], aid [88], aid [89], aid [90], aid [91], aid [92], aid [93], aid [94], aid [95], aid [96]]

def law_420ac0000000056ParaCounts : List ParaCount := [pc [1] 1, pc [2] 1, pc [3] 1, pc [4] 1, pc [5] 2, pc [6] 2, pc [7] 1, pc [8] 1, pc [9] 1, pc [10] 1, pc [11] 1, pc [12] 1, pc [13] 1, pc [14] 1, pc [15] 1, pc [16] 1, pc [17] 2, pc [18] 2, pc [19] 1, pc [20] 2, pc [21] 3, pc [22] 3, pc [23] 2, pc [24] 1, pc [25] 2, pc [26] 1, pc [27] 1, pc [28] 4, pc [29] 2, pc [30] 1, pc [31] 2, pc [32] 1, pc [33] 2, pc [34] 2, pc [35] 1, pc [36] 1, pc [37] 1, pc [38] 1, pc [39] 2, pc [40] 2, pc [41] 1, pc [42] 1, pc [43] 3, pc [44] 2, pc [45] 1, pc [46] 1, pc [47] 1, pc [48] 1, pc [49] 1, pc [50] 1, pc [51] 1, pc [52] 3, pc [53] 1, pc [54] 1, pc [55] 4, pc [56] 2, pc [57] 1, pc [58] 2, pc [59] 2, pc [60] 3, pc [61] 4, pc [62] 2, pc [63] 1, pc [64] 1, pc [65] 1, pc [66] 1, pc [67] 2, pc [68] 2, pc [69] 2, pc [70] 1, pc [71] 1, pc [72] 3, pc [73] 2, pc [74] 2, pc [75] 1, pc [76] 1, pc [77] 1, pc [78] 1, pc [79] 1, pc [80] 1, pc [81] 3, pc [82] 1, pc [83] 1, pc [84] 4, pc [85] 2, pc [86] 1, pc [87] 2, pc [88] 2, pc [89] 3, pc [90] 4, pc [91] 2, pc [92] 1, pc [93] 1, pc [94] 1, pc [95] 2, pc [96] 2]

def law_420ac0000000056ItemCounts : List ItemCount := [ic [2] 1 9, ic [6] 1 12, ic [22] 3 2, ic [23] 1 2, ic [25] 1 2, ic [28] 2 3, ic [29] 1 2, ic [30] 1 3, ic [31] 2 3, ic [32] 1 2, ic [36] 1 4, ic [40] 1 11, ic [51] 1 4, ic [55] 2 3, ic [56] 1 2, ic [57] 1 3, ic [58] 1 3, ic [59] 2 3, ic [63] 1 4, ic [64] 1 2, ic [65] 1 3, ic [69] 1 11, ic [80] 1 4, ic [84] 2 3, ic [85] 1 2, ic [86] 1 3, ic [87] 1 4, ic [88] 2 3, ic [92] 1 4, ic [93] 1 2, ic [94] 1 3]

def law_420ac0000000056Refs : List Ref := [
  mkRef [817] 2 [19] 0 0,
  mkRef [817] 2 [19] 0 0,
  mkRef [821] 1 [6] 1 0,
  mkRef [821] 1 [6] 1 0,
  mkRef [825] 1 [6] 1 0,
  mkRef [829] 1 [28] 2 0,
  mkRef [829] 1 [31] 2 0,
]

def law_420ac0000000056DanglingRefs : List Ref := [
]

def law_420ac0000000056RefsOk : Bool := law_420ac0000000056Refs.all (refOkIn law_420ac0000000056Articles law_420ac0000000056ParaCounts law_420ac0000000056ItemCounts)

theorem law_420ac0000000056_refs_ok : law_420ac0000000056RefsOk = true := by native_decide
theorem law_420ac0000000056_dangling_refs_not_ok : law_420ac0000000056DanglingRefs.all (fun r => !(refOkIn law_420ac0000000056Articles law_420ac0000000056ParaCounts law_420ac0000000056ItemCounts r)) = true := by native_decide
theorem law_420ac0000000056_refs_count : law_420ac0000000056Refs.length = 7 := by native_decide

-- 外部参照: 民法 (明治二十九年法律第八十九号)
def minpoArticles : List ArticleId := [aid [1], aid [2], aid [3], aid [3, 2], aid [4], aid [5], aid [6], aid [7], aid [8], aid [9], aid [10], aid [11], aid [12], aid [13], aid [14], aid [15], aid [16], aid [17], aid [18], aid [19], aid [20], aid [21], aid [22], aid [23], aid [24], aid [25], aid [26], aid [27], aid [28], aid [29], aid [30], aid [31], aid [32], aid [32, 2], aid [33], aid [34], aid [35], aid [36], aid [37], aid [85], aid [86], aid [87], aid [88], aid [89], aid [90], aid [91], aid [92], aid [93], aid [94], aid [95], aid [96], aid [97], aid [98], aid [98, 2], aid [99], aid [100], aid [101], aid [102], aid [103], aid [104], aid [105], aid [106], aid [107], aid [108], aid [109], aid [110], aid [111], aid [112], aid [113], aid [114], aid [115], aid [116], aid [117], aid [118], aid [119], aid [120], aid [121], aid [121, 2], aid [122], aid [123], aid [124], aid [125], aid [126], aid [127], aid [128], aid [129], aid [130], aid [131], aid [132], aid [133], aid [134], aid [135], aid [136], aid [137], aid [138], aid [139], aid [140], aid [141], aid [142], aid [143], aid [144], aid [145], aid [146], aid [147], aid [148], aid [149], aid [150], aid [151], aid [152], aid [153], aid [154], aid [158], aid [159], aid [160], aid [161], aid [162], aid [163], aid [164], aid [165], aid [166], aid [167], aid [168], aid [169], aid [175], aid [176], aid [177], aid [178], aid [179], aid [180], aid [181], aid [182], aid [183], aid [184], aid [185], aid [186], aid [187], aid [188], aid [189], aid [190], aid [191], aid [192], aid [193], aid [194], aid [195], aid [196], aid [197], aid [198], aid [199], aid [200], aid [201], aid [202], aid [203], aid [204], aid [205], aid [206], aid [207], aid [209], aid [210], aid [211], aid [212], aid [213], aid [213, 2], aid [213, 3], aid [214], aid [215], aid [216], aid [217], aid [218], aid [219], aid [220], aid [221], aid [222], aid [223], aid [224], aid [225], aid [226], aid [227], aid [228], aid [229], aid [230], aid [231], aid [232], aid [233], aid [234], aid [235], aid [236], aid [237], aid [238], aid [239], aid [240], aid [241], aid [242], aid [243], aid [244], aid [245], aid [246], aid [247], aid [248], aid [249], aid [250], aid [251], aid [252], aid [252, 2], aid [253], aid [254], aid [255], aid [256], aid [257], aid [258], aid [258, 2], aid [259], aid [260], aid [261], aid [262], aid [262, 2], aid [262, 3], aid [263], aid [264], aid [264, 2], aid [264, 3], aid [264, 4], aid [264, 5], aid [264, 6], aid [264, 7], aid [264, 8], aid [264, 9], aid [264, 10], aid [264, 11], aid [264, 12], aid [264, 13], aid [264, 14], aid [265], aid [266], aid [267], aid [268], aid [269], aid [269, 2], aid [270], aid [271], aid [272], aid [273], aid [274], aid [275], aid [276], aid [277], aid [278], aid [279], aid [280], aid [281], aid [282], aid [283], aid [284], aid [285], aid [286], aid [287], aid [288], aid [289], aid [290], aid [291], aid [292], aid [293], aid [294], aid [295], aid [296], aid [297], aid [298], aid [299], aid [300], aid [301], aid [302], aid [303], aid [304], aid [305], aid [306], aid [307], aid [308], aid [308, 2], aid [309], aid [310], aid [311], aid [312], aid [313], aid [314], aid [315], aid [316], aid [317], aid [318], aid [319], aid [320], aid [321], aid [322], aid [323], aid [324], aid [325], aid [326], aid [327], aid [328], aid [329], aid [330], aid [331], aid [332], aid [333], aid [334], aid [335], aid [336], aid [337], aid [338], aid [339], aid [340], aid [341], aid [342], aid [343], aid [344], aid [345], aid [346], aid [347], aid [348], aid [349], aid [350], aid [351], aid [352], aid [353], aid [354], aid [355], aid [356], aid [357], aid [358], aid [359], aid [360], aid [361], aid [362], aid [364], aid [366], aid [369], aid [370], aid [371], aid [372], aid [373], aid [374], aid [375], aid [376], aid [377], aid [378], aid [379], aid [380], aid [381], aid [382], aid [383], aid [384], aid [385], aid [386], aid [387], aid [388], aid [389], aid [390], aid [391], aid [392], aid [393], aid [394], aid [395], aid [396], aid [397], aid [398], aid [398, 2], aid [398, 3], aid [398, 4], aid [398, 5], aid [398, 6], aid [398, 7], aid [398, 8], aid [398, 9], aid [398, 10], aid [398, 11], aid [398, 12], aid [398, 13], aid [398, 14], aid [398, 15], aid [398, 16], aid [398, 17], aid [398, 18], aid [398, 19], aid [398, 20], aid [398, 21], aid [398, 22], aid [399], aid [400], aid [401], aid [402], aid [403], aid [404], aid [405], aid [406], aid [407], aid [408], aid [409], aid [410], aid [411], aid [412], aid [412, 2], aid [413], aid [413, 2], aid [414], aid [415], aid [416], aid [417], aid [417, 2], aid [418], aid [419], aid [420], aid [421], aid [422], aid [422, 2], aid [423], aid [423, 2], aid [423, 3], aid [423, 4], aid [423, 5], aid [423, 6], aid [423, 7], aid [424], aid [424, 2], aid [424, 3], aid [424, 4], aid [424, 5], aid [424, 6], aid [424, 7], aid [424, 8], aid [424, 9], aid [425], aid [425, 2], aid [425, 3], aid [425, 4], aid [426], aid [427], aid [428], aid [429], aid [430], aid [431], aid [432], aid [433], aid [434], aid [435], aid [435, 2], aid [436], aid [437], aid [438], aid [439], aid [440], aid [441], aid [442], aid [443], aid [444], aid [445], aid [446], aid [447], aid [448], aid [449], aid [450], aid [451], aid [452], aid [453], aid [454], aid [455], aid [456], aid [457], aid [458], aid [458, 2], aid [458, 3], aid [459], aid [459, 2], aid [460], aid [461], aid [462], aid [463], aid [464], aid [465], aid [465, 2], aid [465, 3], aid [465, 4], aid [465, 5], aid [465, 6], aid [465, 7], aid [465, 8], aid [465, 9], aid [465, 10], aid [466], aid [466, 2], aid [466, 3], aid [466, 4], aid [466, 5], aid [466, 6], aid [467], aid [468], aid [469], aid [470], aid [471], aid [472], aid [472, 2], aid [472, 3], aid [472, 4], aid [473], aid [474], aid [475], aid [476], aid [477], aid [478], aid [479], aid [481], aid [482], aid [483], aid [484], aid [485], aid [486], aid [487], aid [488], aid [489], aid [490], aid [491], aid [492], aid [493], aid [494], aid [495], aid [496], aid [497], aid [498], aid [499], aid [500], aid [501], aid [502], aid [503], aid [504], aid [505], aid [506], aid [507], aid [508], aid [509], aid [510], aid [511], aid [512], aid [512, 2], aid [513], aid [514], aid [515], aid [518], aid [519], aid [520], aid [520, 2], aid [520, 3], aid [520, 4], aid [520, 5], aid [520, 6], aid [520, 7], aid [520, 8], aid [520, 9], aid [520, 10], aid [520, 11], aid [520, 12], aid [520, 13], aid [520, 14], aid [520, 15], aid [520, 16], aid [520, 17], aid [520, 18], aid [520, 19], aid [520, 20], aid [521], aid [522], aid [523], aid [524], aid [525], aid [526], aid [527], aid [528], aid [529], aid [529, 2], aid [529, 3], aid [530], aid [531], aid [532], aid [533], aid [536], aid [537], aid [538], aid [539], aid [539, 2], aid [540], aid [541], aid [542], aid [543], aid [544], aid [545], aid [546], aid [547], aid [548], aid [548, 2], aid [548, 3], aid [548, 4], aid [549], aid [550], aid [551], aid [552], aid [553], aid [554], aid [555], aid [556], aid [557], aid [558], aid [559], aid [560], aid [561], aid [562], aid [563], aid [564], aid [565], aid [566], aid [567], aid [568], aid [569], aid [570], aid [572], aid [573], aid [574], aid [575], aid [576], aid [577], aid [578], aid [579], aid [580], aid [581], aid [582], aid [583], aid [584], aid [585], aid [586], aid [587], aid [587, 2], aid [588], aid [589], aid [590], aid [591], aid [592], aid [593], aid [593, 2], aid [594], aid [595], aid [596], aid [597], aid [598], aid [599], aid [600], aid [601], aid [602], aid [603], aid [604], aid [605], aid [605, 2], aid [605, 3], aid [605, 4], aid [606], aid [607], aid [607, 2], aid [608], aid [609], aid [610], aid [611], aid [612], aid [613], aid [614], aid [615], aid [616], aid [616, 2], aid [617], aid [618], aid [619], aid [620], aid [621], aid [622], aid [622, 2], aid [623], aid [624], aid [624, 2], aid [625], aid [626], aid [627], aid [628], aid [629], aid [630], aid [631], aid [632], aid [633], aid [634], aid [636], aid [637], aid [641], aid [642], aid [643], aid [644], aid [644, 2], aid [645], aid [646], aid [647], aid [648], aid [648, 2], aid [649], aid [650], aid [651], aid [652], aid [653], aid [654], aid [655], aid [656], aid [657], aid [657, 2], aid [658], aid [659], aid [660], aid [661], aid [662], aid [663], aid [664], aid [664, 2], aid [665], aid [665, 2], aid [666], aid [667], aid [667, 2], aid [667, 3], aid [668], aid [669], aid [670], aid [670, 2], aid [671], aid [672], aid [673], aid [674], aid [675], aid [676], aid [677], aid [677, 2], aid [678], aid [679], aid [680], aid [680, 2], aid [681], aid [682], aid [683], aid [684], aid [685], aid [686], aid [687], aid [688], aid [689], aid [690], aid [691], aid [692], aid [693], aid [694], aid [695], aid [696], aid [697], aid [698], aid [699], aid [700], aid [701], aid [702], aid [703], aid [704], aid [705], aid [706], aid [707], aid [708], aid [709], aid [710], aid [711], aid [712], aid [713], aid [714], aid [715], aid [716], aid [717], aid [718], aid [719], aid [720], aid [721], aid [722], aid [723], aid [724], aid [724, 2], aid [725], aid [726], aid [727], aid [728], aid [729], aid [730], aid [731], aid [732], aid [734], aid [735], aid [736], aid [738], aid [739], aid [740], aid [741], aid [742], aid [743], aid [744], aid [745], aid [747], aid [748], aid [749], aid [750], aid [751], aid [752], aid [755], aid [756], aid [758], aid [759], aid [760], aid [761], aid [762], aid [763], aid [764], aid [765], aid [766], aid [766, 2], aid [766, 3], aid [767], aid [768], aid [769], aid [770], aid [771], aid [772], aid [773], aid [774], aid [775], aid [776], aid [777], aid [778], aid [778, 2], aid [778, 3], aid [778, 4], aid [779], aid [780], aid [781], aid [782], aid [783], aid [784], aid [785], aid [786], aid [787], aid [788], aid [789], aid [790], aid [791], aid [792], aid [793], aid [794], aid [795], aid [796], aid [797], aid [798], aid [799], aid [800], aid [801], aid [802], aid [803], aid [804], aid [805], aid [806], aid [806, 2], aid [806, 3], aid [807], aid [808], aid [809], aid [810], aid [811], aid [811, 2], aid [812], aid [813], aid [814], aid [815], aid [816], aid [817], aid [817, 2], aid [817, 3], aid [817, 4], aid [817, 5], aid [817, 6], aid [817, 7], aid [817, 8], aid [817, 9], aid [817, 10], aid [817, 11], aid [817, 12], aid [817, 13], aid [818], aid [819], aid [820], aid [821], aid [822], aid [823], aid [824], aid [824, 2], aid [824, 3], aid [825], aid [826], aid [827], aid [828], aid [829], aid [830], aid [831], aid [832], aid [833], aid [834], aid [834, 2], aid [835], aid [836], aid [837], aid [838], aid [839], aid [840], aid [841], aid [843], aid [844], aid [845], aid [846], aid [847], aid [848], aid [849], aid [850], aid [851], aid [852], aid [853], aid [854], aid [855], aid [856], aid [857], aid [857, 2], aid [858], aid [859], aid [859, 2], aid [859, 3], aid [860], aid [860, 2], aid [860, 3], aid [861], aid [862], aid [863], aid [864], aid [865], aid [866], aid [867], aid [868], aid [869], aid [870], aid [871], aid [872], aid [873], aid [873, 2], aid [874], aid [875], aid [876], aid [876, 2], aid [876, 3], aid [876, 4], aid [876, 5], aid [876, 6], aid [876, 7], aid [876, 8], aid [876, 9], aid [876, 10], aid [877], aid [878], aid [879], aid [880], aid [881], aid [882], aid [883], aid [884], aid [885], aid [886], aid [887], aid [889], aid [890], aid [891], aid [892], aid [893], aid [894], aid [895], aid [896], aid [897], aid [897, 2], aid [898], aid [899], aid [899, 2], aid [900], aid [901], aid [902], aid [902, 2], aid [903], aid [904], aid [904, 2], aid [904, 3], aid [905], aid [906], aid [906, 2], aid [907], aid [908], aid [909], aid [909, 2], aid [910], aid [911], aid [912], aid [913], aid [914], aid [915], aid [916], aid [917], aid [918], aid [919], aid [920], aid [921], aid [922], aid [923], aid [924], aid [925], aid [926], aid [927], aid [928], aid [929], aid [930], aid [931], aid [932], aid [933], aid [934], aid [935], aid [936], aid [937], aid [938], aid [939], aid [940], aid [941], aid [942], aid [943], aid [944], aid [945], aid [946], aid [947], aid [948], aid [949], aid [950], aid [951], aid [952], aid [953], aid [954], aid [955], aid [956], aid [957], aid [958], aid [958, 2], aid [959], aid [960], aid [961], aid [962], aid [963], aid [964], aid [965], aid [966], aid [967], aid [968], aid [969], aid [969, 2], aid [970], aid [971], aid [972], aid [973], aid [974], aid [975], aid [976], aid [977], aid [978], aid [979], aid [980], aid [981], aid [982], aid [983], aid [984], aid [985], aid [986], aid [987], aid [988], aid [989], aid [990], aid [991], aid [992], aid [993], aid [994], aid [995], aid [996], aid [997], aid [998], aid [999], aid [1001], aid [1002], aid [1003], aid [1004], aid [1005], aid [1006], aid [1007], aid [1008], aid [1009], aid [1010], aid [1011], aid [1012], aid [1013], aid [1014], aid [1015], aid [1016], aid [1017], aid [1018], aid [1019], aid [1020], aid [1021], aid [1022], aid [1023], aid [1024], aid [1025], aid [1026], aid [1027], aid [1028], aid [1029], aid [1030], aid [1031], aid [1032], aid [1033], aid [1034], aid [1035], aid [1036], aid [1037], aid [1038], aid [1039], aid [1040], aid [1041], aid [1042], aid [1043], aid [1044], aid [1045], aid [1046], aid [1047], aid [1048], aid [1049], aid [1050]]

def minpoParaCounts : List ParaCount := [pc [1] 3, pc [2] 1, pc [3] 2, pc [3, 2] 1, pc [4] 1, pc [5] 3, pc [6] 2, pc [7] 1, pc [8] 1, pc [9] 1, pc [10] 1, pc [11] 1, pc [12] 1, pc [13] 4, pc [14] 2, pc [15] 3, pc [16] 1, pc [17] 4, pc [18] 3, pc [19] 2, pc [20] 4, pc [21] 1, pc [22] 1, pc [23] 2, pc [24] 1, pc [25] 2, pc [26] 1, pc [27] 3, pc [28] 1, pc [29] 2, pc [30] 2, pc [31] 1, pc [32] 2, pc [32, 2] 1, pc [33] 2, pc [34] 1, pc [35] 2, pc [36] 1, pc [37] 8, pc [85] 1, pc [86] 2, pc [87] 2, pc [88] 2, pc [89] 2, pc [90] 1, pc [91] 1, pc [92] 1, pc [93] 2, pc [94] 2, pc [95] 4, pc [96] 3, pc [97] 3, pc [98] 5, pc [98, 2] 1, pc [99] 2, pc [100] 1, pc [101] 3, pc [102] 1, pc [103] 1, pc [104] 1, pc [105] 1, pc [106] 2, pc [107] 1, pc [108] 2, pc [109] 2, pc [110] 1, pc [111] 2, pc [112] 2, pc [113] 2, pc [114] 1, pc [115] 1, pc [116] 1, pc [117] 2, pc [118] 1, pc [119] 1, pc [120] 2, pc [121] 1, pc [121, 2] 3, pc [122] 1, pc [123] 1, pc [124] 2, pc [125] 1, pc [126] 1, pc [127] 3, pc [128] 1, pc [129] 1, pc [130] 2, pc [131] 3, pc [132] 1, pc [133] 2, pc [134] 1, pc [135] 2, pc [136] 2, pc [137] 1, pc [138] 1, pc [139] 1, pc [140] 1, pc [141] 1, pc [142] 1, pc [143] 2, pc [144] 1, pc [145] 1, pc [146] 1, pc [147] 2, pc [148] 2, pc [149] 1, pc [150] 2, pc [151] 5, pc [152] 2, pc [153] 3, pc [154] 1, pc [158] 2, pc [159] 1, pc [160] 1, pc [161] 1, pc [162] 2, pc [163] 1, pc [164] 1, pc [165] 1, pc [166] 3, pc [167] 1, pc [168] 2, pc [169] 2, pc [175] 1, pc [176] 1, pc [177] 1, pc [178] 1, pc [179] 3, pc [180] 1, pc [181] 1, pc [182] 2, pc [183] 1, pc [184] 1, pc [185] 1, pc [186] 2, pc [187] 2, pc [188] 1, pc [189] 2, pc [190] 2, pc [191] 1, pc [192] 1, pc [193] 1, pc [194] 1, pc [195] 1, pc [196] 2, pc [197] 1, pc [198] 1, pc [199] 1, pc [200] 2, pc [201] 3, pc [202] 2, pc [203] 1, pc [204] 2, pc [205] 1, pc [206] 1, pc [207] 1, pc [209] 4, pc [210] 2, pc [211] 2, pc [212] 1, pc [213] 2, pc [213, 2] 7, pc [213, 3] 2, pc [214] 1, pc [215] 1, pc [216] 1, pc [217] 1, pc [218] 1, pc [219] 3, pc [220] 1, pc [221] 2, pc [222] 3, pc [223] 1, pc [224] 1, pc [225] 2, pc [226] 1, pc [227] 1, pc [228] 1, pc [229] 1, pc [230] 2, pc [231] 2, pc [232] 1, pc [233] 4, pc [234] 2, pc [235] 2, pc [236] 1, pc [237] 2, pc [238] 1, pc [239] 2, pc [240] 1, pc [241] 1, pc [242] 1, pc [243] 1, pc [244] 1, pc [245] 1, pc [246] 2, pc [247] 2, pc [248] 1, pc [249] 3, pc [250] 1, pc [251] 2, pc [252] 5, pc [252, 2] 4, pc [253] 2, pc [254] 1, pc [255] 1, pc [256] 2, pc [257] 1, pc [258] 4, pc [258, 2] 3, pc [259] 2, pc [260] 2, pc [261] 1, pc [262] 4, pc [262, 2] 5, pc [262, 3] 4, pc [263] 1, pc [264] 1, pc [264, 2] 4, pc [264, 3] 2, pc [264, 4] 1, pc [264, 5] 2, pc [264, 6] 2, pc [264, 7] 2, pc [264, 8] 5, pc [264, 9] 3, pc [264, 10] 3, pc [264, 11] 2, pc [264, 12] 2, pc [264, 13] 2, pc [264, 14] 4, pc [265] 1, pc [266] 2, pc [267] 1, pc [268] 2, pc [269] 2, pc [269, 2] 2, pc [270] 1, pc [271] 1, pc [272] 1, pc [273] 1, pc [274] 1, pc [275] 1, pc [276] 1, pc [277] 1, pc [278] 3, pc [279] 1, pc [280] 1, pc [281] 2, pc [282] 2, pc [283] 1, pc [284] 3, pc [285] 2, pc [286] 1, pc [287] 1, pc [288] 2, pc [289] 1, pc [290] 1, pc [291] 1, pc [292] 1, pc [293] 1, pc [294] 1, pc [295] 2, pc [296] 1, pc [297] 2, pc [298] 3, pc [299] 2, pc [300] 1, pc [301] 1, pc [302] 1, pc [303] 1, pc [304] 2, pc [305] 1, pc [306] 1, pc [307] 2, pc [308] 1, pc [308, 2] 1, pc [309] 2, pc [310] 1, pc [311] 1, pc [312] 1, pc [313] 2, pc [314] 1, pc [315] 1, pc [316] 1, pc [317] 1, pc [318] 1, pc [319] 1, pc [320] 1, pc [321] 1, pc [322] 1, pc [323] 1, pc [324] 1, pc [325] 1, pc [326] 1, pc [327] 2, pc [328] 1, pc [329] 2, pc [330] 3, pc [331] 2, pc [332] 1, pc [333] 1, pc [334] 1, pc [335] 4, pc [336] 1, pc [337] 1, pc [338] 2, pc [339] 1, pc [340] 1, pc [341] 1, pc [342] 1, pc [343] 1, pc [344] 1, pc [345] 1, pc [346] 1, pc [347] 1, pc [348] 1, pc [349] 1, pc [350] 1, pc [351] 1, pc [352] 1, pc [353] 1, pc [354] 1, pc [355] 1, pc [356] 1, pc [357] 1, pc [358] 1, pc [359] 1, pc [360] 2, pc [361] 1, pc [362] 2, pc [364] 1, pc [366] 4, pc [369] 2, pc [370] 1, pc [371] 1, pc [372] 1, pc [373] 1, pc [374] 2, pc [375] 2, pc [376] 2, pc [377] 2, pc [378] 1, pc [379] 1, pc [380] 1, pc [381] 1, pc [382] 1, pc [383] 1, pc [384] 1, pc [385] 1, pc [386] 1, pc [387] 2, pc [388] 1, pc [389] 2, pc [390] 1, pc [391] 1, pc [392] 2, pc [393] 1, pc [394] 2, pc [395] 2, pc [396] 1, pc [397] 1, pc [398] 1, pc [398, 2] 3, pc [398, 3] 2, pc [398, 4] 3, pc [398, 5] 1, pc [398, 6] 4, pc [398, 7] 4, pc [398, 8] 4, pc [398, 9] 5, pc [398, 10] 3, pc [398, 11] 2, pc [398, 12] 3, pc [398, 13] 1, pc [398, 14] 2, pc [398, 15] 1, pc [398, 16] 1, pc [398, 17] 2, pc [398, 18] 1, pc [398, 19] 3, pc [398, 20] 2, pc [398, 21] 2, pc [398, 22] 3, pc [399] 1, pc [400] 1, pc [401] 2, pc [402] 3, pc [403] 1, pc [404] 5, pc [405] 1, pc [406] 1, pc [407] 2, pc [408] 1, pc [409] 2, pc [410] 1, pc [411] 1, pc [412] 3, pc [412, 2] 2, pc [413] 2, pc [413, 2] 2, pc [414] 2, pc [415] 2, pc [416] 2, pc [417] 1, pc [417, 2] 2, pc [418] 1, pc [419] 3, pc [420] 3, pc [421] 1, pc [422] 1, pc [422, 2] 1, pc [423] 3, pc [423, 2] 1, pc [423, 3] 1, pc [423, 4] 1, pc [423, 5] 1, pc [423, 6] 1, pc [423, 7] 1, pc [424] 4, pc [424, 2] 1, pc [424, 3] 2, pc [424, 4] 1, pc [424, 5] 1, pc [424, 6] 2, pc [424, 7] 2, pc [424, 8] 2, pc [424, 9] 2, pc [425] 1, pc [425, 2] 1, pc [425, 3] 1, pc [425, 4] 1, pc [426] 1, pc [427] 1, pc [428] 1, pc [429] 1, pc [430] 1, pc [431] 1, pc [432] 1, pc [433] 1, pc [434] 1, pc [435] 1, pc [435, 2] 1, pc [436] 1, pc [437] 1, pc [438] 1, pc [439] 2, pc [440] 1, pc [441] 1, pc [442] 2, pc [443] 2, pc [444] 3, pc [445] 1, pc [446] 3, pc [447] 2, pc [448] 2, pc [449] 1, pc [450] 3, pc [451] 1, pc [452] 1, pc [453] 1, pc [454] 1, pc [455] 1, pc [456] 1, pc [457] 3, pc [458] 1, pc [458, 2] 1, pc [458, 3] 3, pc [459] 2, pc [459, 2] 3, pc [460] 1, pc [461] 2, pc [462] 3, pc [463] 3, pc [464] 1, pc [465] 2, pc [465, 2] 3, pc [465, 3] 4, pc [465, 4] 2, pc [465, 5] 3, pc [465, 6] 3, pc [465, 7] 3, pc [465, 8] 2, pc [465, 9] 1, pc [465, 10] 3, pc [466] 4, pc [466, 2] 3, pc [466, 3] 1, pc [466, 4] 2, pc [466, 5] 2, pc [466, 6] 3, pc [467] 2, pc [468] 2, pc [469] 3, pc [470] 4, pc [471] 2, pc [472] 3, pc [472, 2] 2, pc [472, 3] 1, pc [472, 4] 5, pc [473] 1, pc [474] 4, pc [475] 1, pc [476] 1, pc [477] 1, pc [478] 1, pc [479] 1, pc [481] 2, pc [482] 1, pc [483] 1, pc [484] 2, pc [485] 1, pc [486] 2, pc [487] 1, pc [488] 4, pc [489] 2, pc [490] 1, pc [491] 1, pc [492] 1, pc [493] 1, pc [494] 2, pc [495] 3, pc [496] 2, pc [497] 1, pc [498] 2, pc [499] 1, pc [500] 1, pc [501] 3, pc [502] 4, pc [503] 2, pc [504] 2, pc [505] 2, pc [506] 2, pc [507] 1, pc [508] 1, pc [509] 1, pc [510] 1, pc [511] 2, pc [512] 3, pc [512, 2] 1, pc [513] 1, pc [514] 2, pc [515] 2, pc [518] 2, pc [519] 1, pc [520] 1, pc [520, 2] 1, pc [520, 3] 1, pc [520, 4] 1, pc [520, 5] 1, pc [520, 6] 1, pc [520, 7] 1, pc [520, 8] 1, pc [520, 9] 1, pc [520, 10] 1, pc [520, 11] 1, pc [520, 12] 1, pc [520, 13] 1, pc [520, 14] 1, pc [520, 15] 1, pc [520, 16] 1, pc [520, 17] 1, pc [520, 18] 1, pc [520, 19] 2, pc [520, 20] 1, pc [521] 2, pc [522] 2, pc [523] 2, pc [524] 1, pc [525] 3, pc [526] 1, pc [527] 1, pc [528] 1, pc [529] 1, pc [529, 2] 2, pc [529, 3] 1, pc [530] 2, pc [531] 3, pc [532] 4, pc [533] 1, pc [536] 2, pc [537] 3, pc [538] 2, pc [539] 1, pc [539, 2] 1, pc [540] 2, pc [541] 1, pc [542] 2, pc [543] 1, pc [544] 2, pc [545] 4, pc [546] 1, pc [547] 1, pc [548] 1, pc [548, 2] 2, pc [548, 3] 2, pc [548, 4] 4, pc [549] 1, pc [550] 1, pc [551] 2, pc [552] 1, pc [553] 1, pc [554] 1, pc [555] 1, pc [556] 2, pc [557] 2, pc [558] 1, pc [559] 1, pc [560] 1, pc [561] 1, pc [562] 2, pc [563] 3, pc [564] 1, pc [565] 1, pc [566] 1, pc [567] 2, pc [568] 4, pc [569] 2, pc [570] 1, pc [572] 1, pc [573] 1, pc [574] 1, pc [575] 2, pc [576] 1, pc [577] 2, pc [578] 1, pc [579] 1, pc [580] 3, pc [581] 2, pc [582] 1, pc [583] 2, pc [584] 1, pc [585] 2, pc [586] 2, pc [587] 1, pc [587, 2] 4, pc [588] 1, pc [589] 2, pc [590] 2, pc [591] 3, pc [592] 1, pc [593] 1, pc [593, 2] 1, pc [594] 3, pc [595] 2, pc [596] 1, pc [597] 3, pc [598] 3, pc [599] 3, pc [600] 2, pc [601] 1, pc [602] 1, pc [603] 1, pc [604] 2, pc [605] 1, pc [605, 2] 4, pc [605, 3] 1, pc [605, 4] 1, pc [606] 2, pc [607] 1, pc [607, 2] 1, pc [608] 2, pc [609] 1, pc [610] 1, pc [611] 2, pc [612] 2, pc [613] 3, pc [614] 1, pc [615] 1, pc [616] 1, pc [616, 2] 1, pc [617] 2, pc [618] 1, pc [619] 2, pc [620] 1, pc [621] 1, pc [622] 1, pc [622, 2] 2, pc [623] 1, pc [624] 2, pc [624, 2] 1, pc [625] 3, pc [626] 2, pc [627] 3, pc [628] 1, pc [629] 2, pc [630] 1, pc [631] 1, pc [632] 1, pc [633] 1, pc [634] 1, pc [636] 1, pc [637] 2, pc [641] 1, pc [642] 3, pc [643] 1, pc [644] 1, pc [644, 2] 2, pc [645] 1, pc [646] 2, pc [647] 1, pc [648] 3, pc [648, 2] 2, pc [649] 1, pc [650] 3, pc [651] 2, pc [652] 1, pc [653] 1, pc [654] 1, pc [655] 1, pc [656] 1, pc [657] 1, pc [657, 2] 3, pc [658] 3, pc [659] 1, pc [660] 3, pc [661] 1, pc [662] 2, pc [663] 2, pc [664] 1, pc [664, 2] 2, pc [665] 1, pc [665, 2] 3, pc [666] 3, pc [667] 2, pc [667, 2] 2, pc [667, 3] 1, pc [668] 1, pc [669] 1, pc [670] 5, pc [670, 2] 3, pc [671] 1, pc [672] 2, pc [673] 1, pc [674] 2, pc [675] 2, pc [676] 3, pc [677] 1, pc [677, 2] 2, pc [678] 2, pc [679] 1, pc [680] 1, pc [680, 2] 2, pc [681] 3, pc [682] 1, pc [683] 1, pc [684] 1, pc [685] 2, pc [686] 1, pc [687] 1, pc [688] 3, pc [689] 1, pc [690] 1, pc [691] 2, pc [692] 1, pc [693] 2, pc [694] 1, pc [695] 1, pc [696] 1, pc [697] 2, pc [698] 1, pc [699] 1, pc [700] 1, pc [701] 1, pc [702] 3, pc [703] 1, pc [704] 1, pc [705] 1, pc [706] 1, pc [707] 2, pc [708] 1, pc [709] 1, pc [710] 1, pc [711] 1, pc [712] 1, pc [713] 1, pc [714] 2, pc [715] 3, pc [716] 1, pc [717] 3, pc [718] 2, pc [719] 2, pc [720] 2, pc [721] 1, pc [722] 2, pc [723] 1, pc [724] 1, pc [724, 2] 1, pc [725] 1, pc [726] 2, pc [727] 1, pc [728] 2, pc [729] 1, pc [730] 1, pc [731] 1, pc [732] 1, pc [734] 2, pc [735] 1, pc [736] 1, pc [738] 1, pc [739] 2, pc [740] 1, pc [741] 1, pc [742] 1, pc [743] 1, pc [744] 2, pc [745] 2, pc [747] 2, pc [748] 3, pc [749] 1, pc [750] 1, pc [751] 2, pc [752] 1, pc [755] 1, pc [756] 1, pc [758] 3, pc [759] 1, pc [760] 1, pc [761] 1, pc [762] 2, pc [763] 1, pc [764] 1, pc [765] 2, pc [766] 4, pc [766, 2] 2, pc [766, 3] 3, pc [767] 2, pc [768] 3, pc [769] 2, pc [770] 2, pc [771] 1, pc [772] 4, pc [773] 1, pc [774] 5, pc [775] 2, pc [776] 1, pc [777] 1, pc [778] 1, pc [778, 2] 4, pc [778, 3] 1, pc [778, 4] 1, pc [779] 1, pc [780] 1, pc [781] 2, pc [782] 1, pc [783] 3, pc [784] 1, pc [785] 1, pc [786] 4, pc [787] 1, pc [788] 1, pc [789] 3, pc [790] 2, pc [791] 4, pc [792] 1, pc [793] 1, pc [794] 1, pc [795] 1, pc [796] 1, pc [797] 4, pc [798] 1, pc [799] 1, pc [800] 1, pc [801] 1, pc [802] 1, pc [803] 1, pc [804] 1, pc [805] 1, pc [806] 3, pc [806, 2] 2, pc [806, 3] 2, pc [807] 1, pc [808] 2, pc [809] 1, pc [810] 1, pc [811] 6, pc [811, 2] 1, pc [812] 1, pc [813] 2, pc [814] 2, pc [815] 1, pc [816] 2, pc [817] 1, pc [817, 2] 2, pc [817, 3] 2, pc [817, 4] 1, pc [817, 5] 3, pc [817, 6] 1, pc [817, 7] 1, pc [817, 8] 2, pc [817, 9] 1, pc [817, 10] 2, pc [817, 11] 1, pc [817, 12] 2, pc [817, 13] 5, pc [818] 3, pc [819] 8, pc [820] 1, pc [821] 1, pc [822] 1, pc [823] 2, pc [824] 1, pc [824, 2] 3, pc [824, 3] 2, pc [825] 1, pc [826] 2, pc [827] 1, pc [828] 1, pc [829] 1, pc [830] 4, pc [831] 1, pc [832] 2, pc [833] 1, pc [834] 1, pc [834, 2] 2, pc [835] 1, pc [836] 1, pc [837] 2, pc [838] 1, pc [839] 2, pc [840] 3, pc [841] 1, pc [843] 4, pc [844] 1, pc [845] 1, pc [846] 1, pc [847] 1, pc [848] 1, pc [849] 1, pc [850] 1, pc [851] 1, pc [852] 1, pc [853] 2, pc [854] 1, pc [855] 2, pc [856] 1, pc [857] 1, pc [857, 2] 5, pc [858] 1, pc [859] 2, pc [859, 2] 3, pc [859, 3] 1, pc [860] 1, pc [860, 2] 4, pc [860, 3] 3, pc [861] 2, pc [862] 1, pc [863] 2, pc [864] 1, pc [865] 2, pc [866] 2, pc [867] 2, pc [868] 1, pc [869] 1, pc [870] 1, pc [871] 1, pc [872] 2, pc [873] 2, pc [873, 2] 1, pc [874] 1, pc [875] 2, pc [876] 1, pc [876, 2] 3, pc [876, 3] 2, pc [876, 4] 3, pc [876, 5] 3, pc [876, 6] 1, pc [876, 7] 3, pc [876, 8] 2, pc [876, 9] 2, pc [876, 10] 2, pc [877] 3, pc [878] 1, pc [879] 1, pc [880] 1, pc [881] 1, pc [882] 1, pc [883] 1, pc [884] 1, pc [885] 1, pc [886] 2, pc [887] 3, pc [889] 2, pc [890] 1, pc [891] 1, pc [892] 1, pc [893] 1, pc [894] 2, pc [895] 2, pc [896] 1, pc [897] 2, pc [897, 2] 2, pc [898] 2, pc [899] 1, pc [899, 2] 2, pc [900] 1, pc [901] 2, pc [902] 2, pc [902, 2] 1, pc [903] 4, pc [904] 1, pc [904, 2] 4, pc [904, 3] 1, pc [905] 2, pc [906] 1, pc [906, 2] 2, pc [907] 2, pc [908] 5, pc [909] 1, pc [909, 2] 1, pc [910] 1, pc [911] 1, pc [912] 2, pc [913] 1, pc [914] 1, pc [915] 2, pc [916] 1, pc [917] 1, pc [918] 1, pc [919] 4, pc [920] 1, pc [921] 1, pc [922] 1, pc [923] 1, pc [924] 1, pc [925] 1, pc [926] 2, pc [927] 4, pc [928] 1, pc [929] 1, pc [930] 2, pc [931] 1, pc [932] 1, pc [933] 1, pc [934] 3, pc [935] 1, pc [936] 3, pc [937] 1, pc [938] 1, pc [939] 1, pc [940] 2, pc [941] 3, pc [942] 1, pc [943] 2, pc [944] 2, pc [945] 1, pc [946] 1, pc [947] 3, pc [948] 1, pc [949] 1, pc [950] 2, pc [951] 1, pc [952] 2, pc [953] 1, pc [954] 1, pc [955] 1, pc [956] 2, pc [957] 2, pc [958] 1, pc [958, 2] 2, pc [959] 1, pc [960] 1, pc [961] 1, pc [962] 1, pc [963] 1, pc [964] 1, pc [965] 1, pc [966] 2, pc [967] 1, pc [968] 3, pc [969] 3, pc [969, 2] 2, pc [970] 2, pc [971] 1, pc [972] 3, pc [973] 2, pc [974] 1, pc [975] 1, pc [976] 5, pc [977] 1, pc [978] 1, pc [979] 4, pc [980] 1, pc [981] 1, pc [982] 1, pc [983] 1, pc [984] 1, pc [985] 2, pc [986] 2, pc [987] 1, pc [988] 1, pc [989] 2, pc [990] 1, pc [991] 1, pc [992] 1, pc [993] 2, pc [994] 2, pc [995] 1, pc [996] 1, pc [997] 2, pc [998] 1, pc [999] 2, pc [1001] 2, pc [1002] 2, pc [1003] 1, pc [1004] 3, pc [1005] 1, pc [1006] 3, pc [1007] 2, pc [1008] 1, pc [1009] 1, pc [1010] 1, pc [1011] 2, pc [1012] 3, pc [1013] 3, pc [1014] 4, pc [1015] 1, pc [1016] 2, pc [1017] 2, pc [1018] 2, pc [1019] 2, pc [1020] 1, pc [1021] 1, pc [1022] 1, pc [1023] 2, pc [1024] 1, pc [1025] 1, pc [1026] 1, pc [1027] 1, pc [1028] 3, pc [1029] 1, pc [1030] 1, pc [1031] 2, pc [1032] 4, pc [1033] 3, pc [1034] 2, pc [1035] 2, pc [1036] 1, pc [1037] 3, pc [1038] 3, pc [1039] 1, pc [1040] 2, pc [1041] 1, pc [1042] 2, pc [1043] 2, pc [1044] 3, pc [1045] 2, pc [1046] 2, pc [1047] 5, pc [1048] 1, pc [1049] 2, pc [1050] 5]

def minpoItemCounts : List ItemCount := [ic [13] 1 10, ic [37] 1 6, ic [95] 1 2, ic [95] 3 2, ic [98, 2] 1 2, ic [103] 1 2, ic [111] 1 2, ic [117] 2 3, ic [124] 2 2, ic [125] 1 6, ic [137] 1 3, ic [147] 1 4, ic [148] 1 4, ic [149] 1 2, ic [151] 1 3, ic [166] 1 2, ic [168] 1 2, ic [204] 1 3, ic [209] 1 3, ic [233] 3 3, ic [252] 2 2, ic [252] 4 4, ic [258] 2 2, ic [264, 3] 2 2, ic [264, 10] 2 2, ic [306] 1 5, ic [308, 2] 1 4, ic [311] 1 8, ic [325] 1 3, ic [330] 1 3, ic [383] 1 3, ic [384] 1 4, ic [395] 1 2, ic [398, 3] 2 3, ic [398, 20] 1 4, ic [415] 2 3, ic [424, 2] 1 3, ic [424, 3] 1 2, ic [424, 3] 2 2, ic [424, 5] 1 2, ic [424, 7] 1 2, ic [425, 4] 1 2, ic [450] 1 2, ic [460] 1 3, ic [465, 4] 1 3, ic [465, 4] 2 2, ic [465, 6] 2 4, ic [465, 9] 1 3, ic [465, 10] 1 3, ic [469] 2 2, ic [488] 4 4, ic [494] 1 2, ic [497] 1 4, ic [501] 3 5, ic [509] 1 2, ic [512] 2 2, ic [513] 1 3, ic [542] 1 5, ic [542] 2 2, ic [548, 2] 1 2, ic [548, 4] 1 2, ic [563] 2 4, ic [602] 1 4, ic [605, 4] 1 2, ic [607, 2] 1 2, ic [617] 1 3, ic [622, 2] 1 2, ic [624, 2] 1 2, ic [634] 1 2, ic [648] 3 2, ic [651] 2 2, ic [653] 1 3, ic [679] 1 4, ic [682] 1 4, ic [688] 1 3, ic [724] 1 2, ic [725] 1 3, ic [742] 1 2, ic [765] 1 2, ic [766, 2] 2 2, ic [766, 3] 1 3, ic [770] 1 4, ic [775] 1 4, ic [777] 1 4, ic [778] 1 4, ic [786] 1 3, ic [802] 1 2, ic [814] 1 3, ic [817, 10] 1 2, ic [818] 3 2, ic [819] 7 2, ic [824, 2] 1 3, ic [838] 1 2, ic [847] 1 5, ic [851] 1 4, ic [873, 2] 1 3, ic [889] 1 2, ic [891] 1 5, ic [900] 1 4, ic [904, 3] 1 2, ic [921] 1 3, ic [969] 1 2, ic [970] 1 4, ic [974] 1 3, ic [1028] 1 2, ic [1029] 1 2, ic [1037] 1 2, ic [1042] 1 2, ic [1046] 2 3, ic [1047] 1 3]

def minpoRefs : List Ref := [
  mkRef [508] 2 [524] 0 0,
  mkRef [515] 1 [349] 0 0,
  mkRef [847] 3 [384] 0 1,
  mkRef [848] 2 [330] 1 0,
]

def minpoDanglingRefs : List Ref := [
]

def minpoRefsOk : Bool := minpoRefs.all (refOkIn minpoArticles minpoParaCounts minpoItemCounts)

theorem minpo_refs_ok : minpoRefsOk = true := by native_decide
theorem minpo_dangling_refs_not_ok : minpoDanglingRefs.all (fun r => !(refOkIn minpoArticles minpoParaCounts minpoItemCounts r)) = true := by native_decide
theorem minpo_refs_count : minpoRefs.length = 4 := by native_decide

-- 外部参照: 商法 (明治三十二年法律第四十八号)
def shohoArticles : List ArticleId := [aid [1], aid [2], aid [3], aid [4], aid [5], aid [6], aid [7], aid [8], aid [9], aid [10], aid [11], aid [12], aid [13], aid [14], aid [15], aid [16], aid [17], aid [18], aid [18, 2], aid [19], aid [20], aid [21], aid [22], aid [23], aid [24], aid [25], aid [26], aid [27], aid [28], aid [29], aid [30], aid [31], aid [501], aid [502], aid [503], aid [504], aid [505], aid [506], aid [508], aid [509], aid [510], aid [511], aid [512], aid [513], aid [515], aid [516], aid [521], aid [524], aid [525], aid [526], aid [527], aid [528], aid [529], aid [530], aid [531], aid [532], aid [533], aid [534], aid [535], aid [536], aid [537], aid [538], aid [539], aid [540], aid [541], aid [542], aid [543], aid [544], aid [545], aid [546], aid [547], aid [548], aid [549], aid [550], aid [551], aid [552], aid [553], aid [554], aid [555], aid [556], aid [557], aid [558], aid [559], aid [560], aid [561], aid [562], aid [563], aid [564], aid [569], aid [570], aid [571], aid [572], aid [573], aid [574], aid [575], aid [576], aid [577], aid [578], aid [579], aid [580], aid [581], aid [582], aid [583], aid [584], aid [585], aid [586], aid [587], aid [588], aid [589], aid [590], aid [591], aid [592], aid [593], aid [594], aid [595], aid [596], aid [597], aid [598], aid [599], aid [600], aid [601], aid [602], aid [603], aid [604], aid [605], aid [606], aid [607], aid [608], aid [609], aid [610], aid [611], aid [612], aid [613], aid [614], aid [615], aid [616], aid [617], aid [684], aid [685], aid [686], aid [687], aid [688], aid [689], aid [690], aid [691], aid [692], aid [693], aid [694], aid [695], aid [696], aid [697], aid [698], aid [699], aid [700], aid [701], aid [702], aid [703], aid [704], aid [705], aid [706], aid [707], aid [708], aid [709], aid [710], aid [711], aid [712], aid [713], aid [714], aid [715], aid [737], aid [738], aid [739], aid [740], aid [741], aid [742], aid [743], aid [744], aid [745], aid [746], aid [747], aid [748], aid [749], aid [750], aid [751], aid [752], aid [753], aid [754], aid [755], aid [756], aid [757], aid [758], aid [759], aid [760], aid [761], aid [762], aid [763], aid [764], aid [765], aid [766], aid [767], aid [768], aid [769], aid [770], aid [788], aid [789], aid [790], aid [791], aid [792], aid [793], aid [794], aid [795], aid [796], aid [797], aid [798], aid [799], aid [800], aid [801], aid [802], aid [803], aid [804], aid [805], aid [806], aid [807], aid [808], aid [809], aid [810], aid [811], aid [812], aid [815], aid [816], aid [817], aid [818], aid [819], aid [820], aid [821], aid [822], aid [823], aid [824], aid [825], aid [826], aid [827], aid [828], aid [829], aid [830], aid [842], aid [843], aid [844], aid [845], aid [846], aid [847], aid [848], aid [849], aid [850]]

def shohoParaCounts : List ParaCount := [pc [1] 2, pc [2] 1, pc [3] 2, pc [4] 2, pc [5] 1, pc [6] 2, pc [7] 1, pc [8] 1, pc [9] 2, pc [10] 1, pc [11] 2, pc [12] 2, pc [13] 1, pc [14] 1, pc [15] 2, pc [16] 3, pc [17] 4, pc [18] 2, pc [18, 2] 3, pc [19] 4, pc [20] 1, pc [21] 3, pc [22] 1, pc [23] 2, pc [24] 1, pc [25] 2, pc [26] 1, pc [27] 1, pc [28] 2, pc [29] 1, pc [30] 2, pc [31] 1, pc [501] 1, pc [502] 1, pc [503] 2, pc [504] 1, pc [505] 1, pc [506] 1, pc [508] 2, pc [509] 2, pc [510] 1, pc [511] 2, pc [512] 1, pc [513] 2, pc [515] 1, pc [516] 1, pc [521] 1, pc [524] 3, pc [525] 1, pc [526] 3, pc [527] 4, pc [528] 1, pc [529] 1, pc [530] 1, pc [531] 1, pc [532] 1, pc [533] 2, pc [534] 1, pc [535] 1, pc [536] 4, pc [537] 1, pc [538] 1, pc [539] 3, pc [540] 2, pc [541] 1, pc [542] 1, pc [543] 1, pc [544] 1, pc [545] 1, pc [546] 3, pc [547] 2, pc [548] 1, pc [549] 1, pc [550] 2, pc [551] 1, pc [552] 2, pc [553] 1, pc [554] 1, pc [555] 2, pc [556] 1, pc [557] 1, pc [558] 1, pc [559] 2, pc [560] 1, pc [561] 2, pc [562] 1, pc [563] 2, pc [564] 1, pc [569] 1, pc [570] 1, pc [571] 2, pc [572] 1, pc [573] 2, pc [574] 1, pc [575] 1, pc [576] 3, pc [577] 2, pc [578] 2, pc [579] 4, pc [580] 1, pc [581] 3, pc [582] 5, pc [583] 1, pc [584] 3, pc [585] 3, pc [586] 1, pc [587] 1, pc [588] 2, pc [589] 1, pc [590] 1, pc [591] 2, pc [592] 6, pc [593] 2, pc [594] 1, pc [595] 1, pc [596] 3, pc [597] 1, pc [598] 2, pc [599] 1, pc [600] 1, pc [601] 1, pc [602] 1, pc [603] 2, pc [604] 1, pc [605] 1, pc [606] 1, pc [607] 1, pc [608] 1, pc [609] 1, pc [610] 1, pc [611] 1, pc [612] 1, pc [613] 1, pc [614] 1, pc [615] 1, pc [616] 2, pc [617] 3, pc [684] 1, pc [685] 2, pc [686] 2, pc [687] 1, pc [688] 1, pc [689] 1, pc [690] 1, pc [691] 1, pc [692] 1, pc [693] 1, pc [694] 2, pc [695] 1, pc [696] 2, pc [697] 4, pc [698] 2, pc [699] 2, pc [700] 1, pc [701] 1, pc [702] 1, pc [703] 2, pc [704] 1, pc [705] 1, pc [706] 1, pc [707] 1, pc [708] 2, pc [709] 1, pc [710] 1, pc [711] 2, pc [712] 2, pc [713] 1, pc [714] 1, pc [715] 4, pc [737] 2, pc [738] 1, pc [739] 2, pc [740] 3, pc [741] 2, pc [742] 1, pc [743] 2, pc [744] 1, pc [745] 1, pc [746] 1, pc [747] 1, pc [748] 3, pc [749] 2, pc [750] 2, pc [751] 1, pc [752] 3, pc [753] 3, pc [754] 1, pc [755] 1, pc [756] 2, pc [757] 3, pc [758] 2, pc [759] 3, pc [760] 1, pc [761] 1, pc [762] 1, pc [763] 1, pc [764] 1, pc [765] 2, pc [766] 1, pc [767] 3, pc [768] 1, pc [769] 2, pc [770] 4, pc [788] 1, pc [789] 1, pc [790] 1, pc [791] 1, pc [792] 2, pc [793] 1, pc [794] 1, pc [795] 1, pc [796] 2, pc [797] 5, pc [798] 1, pc [799] 3, pc [800] 2, pc [801] 1, pc [802] 2, pc [803] 4, pc [804] 1, pc [805] 5, pc [806] 1, pc [807] 1, pc [808] 2, pc [809] 3, pc [810] 4, pc [811] 1, pc [812] 1, pc [815] 2, pc [816] 1, pc [817] 2, pc [818] 1, pc [819] 1, pc [820] 1, pc [821] 1, pc [822] 3, pc [823] 1, pc [824] 1, pc [825] 3, pc [826] 1, pc [827] 1, pc [828] 1, pc [829] 1, pc [830] 1, pc [842] 1, pc [843] 2, pc [844] 1, pc [845] 2, pc [846] 1, pc [847] 3, pc [848] 2, pc [849] 1, pc [850] 1]

def shohoItemCounts : List ItemCount := [ic [23] 1 4, ic [28] 1 2, ic [501] 1 4, ic [502] 1 13, ic [539] 1 2, ic [541] 1 3, ic [546] 1 2, ic [569] 1 4, ic [571] 1 5, ic [577] 2 2, ic [591] 2 2, ic [601] 1 7, ic [602] 1 2, ic [694] 1 2, ic [698] 1 5, ic [708] 1 2, ic [739] 1 3, ic [741] 1 2, ic [758] 1 12, ic [770] 2 2, ic [801] 1 2, ic [809] 1 4, ic [809] 3 2, ic [810] 1 4, ic [821] 1 2, ic [823] 1 3, ic [826] 1 5, ic [827] 1 2, ic [828] 1 2, ic [842] 1 5]

def shohoRefs : List Ref := [
  mkRef [817] 2 [817] 1 0,
]

def shohoDanglingRefs : List Ref := [
]

def shohoRefsOk : Bool := shohoRefs.all (refOkIn shohoArticles shohoParaCounts shohoItemCounts)

theorem shoho_refs_ok : shohoRefsOk = true := by native_decide
theorem shoho_dangling_refs_not_ok : shohoDanglingRefs.all (fun r => !(refOkIn shohoArticles shohoParaCounts shohoItemCounts r)) = true := by native_decide
theorem shoho_refs_count : shohoRefs.length = 1 := by native_decide

