set_option maxRecDepth 10000
-- 刑法 本則の参照構造 - 自動生成
-- law_id: 140AC0000000045
-- revision: 140AC0000000045_20260521_507AC0000000039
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

def articles : List ArticleId := [aid 1 0, aid 2 0, aid 3 0, aid 3 2, aid 4 0, aid 4 2, aid 5 0, aid 6 0, aid 7 0, aid 7 2, aid 8 0, aid 9 0, aid 10 0, aid 11 0, aid 12 0, aid 13 0, aid 14 0, aid 15 0, aid 16 0, aid 17 0, aid 18 0, aid 19 0, aid 19 2, aid 20 0, aid 21 0, aid 22 0, aid 23 0, aid 24 0, aid 25 0, aid 25 2, aid 26 0, aid 26 2, aid 26 3, aid 27 0, aid 27 2, aid 27 3, aid 27 4, aid 27 5, aid 27 6, aid 27 7, aid 28 0, aid 29 0, aid 30 0, aid 31 0, aid 32 0, aid 33 0, aid 34 0, aid 34 2, aid 35 0, aid 36 0, aid 37 0, aid 38 0, aid 39 0, aid 40 0, aid 41 0, aid 42 0, aid 43 0, aid 44 0, aid 45 0, aid 46 0, aid 47 0, aid 48 0, aid 49 0, aid 50 0, aid 51 0, aid 52 0, aid 53 0, aid 54 0, aid 55 0, aid 56 0, aid 57 0, aid 58 0, aid 59 0, aid 60 0, aid 61 0, aid 62 0, aid 63 0, aid 64 0, aid 65 0, aid 66 0, aid 67 0, aid 68 0, aid 69 0, aid 70 0, aid 71 0, aid 72 0, aid 73 0, aid 77 0, aid 78 0, aid 79 0, aid 80 0, aid 81 0, aid 82 0, aid 83 0, aid 87 0, aid 88 0, aid 89 0, aid 90 0, aid 92 0, aid 93 0, aid 94 0, aid 95 0, aid 95 2, aid 96 0, aid 96 2, aid 96 3, aid 96 4, aid 96 5, aid 96 6, aid 97 0, aid 98 0, aid 99 0, aid 100 0, aid 101 0, aid 102 0, aid 103 0, aid 104 0, aid 105 0, aid 105 2, aid 106 0, aid 107 0, aid 108 0, aid 109 0, aid 110 0, aid 111 0, aid 112 0, aid 113 0, aid 114 0, aid 115 0, aid 116 0, aid 117 0, aid 117 2, aid 118 0, aid 119 0, aid 120 0, aid 121 0, aid 122 0, aid 123 0, aid 124 0, aid 125 0, aid 126 0, aid 127 0, aid 128 0, aid 129 0, aid 130 0, aid 131 0, aid 132 0, aid 133 0, aid 134 0, aid 135 0, aid 136 0, aid 137 0, aid 138 0, aid 139 0, aid 140 0, aid 141 0, aid 142 0, aid 143 0, aid 144 0, aid 145 0, aid 146 0, aid 147 0, aid 148 0, aid 149 0, aid 150 0, aid 151 0, aid 152 0, aid 153 0, aid 154 0, aid 155 0, aid 156 0, aid 157 0, aid 158 0, aid 159 0, aid 160 0, aid 161 0, aid 161 2, aid 162 0, aid 163 0, aid 163 2, aid 163 3, aid 163 4, aid 163 5, aid 164 0, aid 165 0, aid 166 0, aid 167 0, aid 168 0, aid 168 2, aid 168 3, aid 169 0, aid 170 0, aid 171 0, aid 172 0, aid 173 0, aid 174 0, aid 175 0, aid 176 0, aid 177 0, aid 178 0, aid 179 0, aid 180 0, aid 181 0, aid 182 0, aid 183 0, aid 184 0, aid 185 0, aid 186 0, aid 187 0, aid 188 0, aid 189 0, aid 190 0, aid 191 0, aid 192 0, aid 193 0, aid 194 0, aid 195 0, aid 196 0, aid 197 0, aid 197 2, aid 197 3, aid 197 4, aid 197 5, aid 198 0, aid 199 0, aid 200 0, aid 201 0, aid 202 0, aid 203 0, aid 204 0, aid 205 0, aid 206 0, aid 207 0, aid 208 0, aid 208 2, aid 209 0, aid 210 0, aid 211 0, aid 212 0, aid 213 0, aid 214 0, aid 215 0, aid 216 0, aid 217 0, aid 218 0, aid 219 0, aid 220 0, aid 221 0, aid 222 0, aid 223 0, aid 224 0, aid 225 0, aid 225 2, aid 226 0, aid 226 2, aid 226 3, aid 227 0, aid 228 0, aid 228 2, aid 228 3, aid 229 0, aid 230 0, aid 230 2, aid 231 0, aid 232 0, aid 233 0, aid 234 0, aid 234 2, aid 235 0, aid 235 2, aid 236 0, aid 237 0, aid 238 0, aid 239 0, aid 240 0, aid 241 0, aid 242 0, aid 243 0, aid 244 0, aid 245 0, aid 246 0, aid 246 2, aid 247 0, aid 248 0, aid 249 0, aid 250 0, aid 251 0, aid 252 0, aid 253 0, aid 254 0, aid 255 0, aid 256 0, aid 257 0, aid 258 0, aid 259 0, aid 260 0, aid 261 0, aid 262 0, aid 262 2, aid 263 0, aid 264 0]

def paraCounts : List ParaCount := [pc 1 0 2, pc 2 0 1, pc 3 0 1, pc 3 2 1, pc 4 0 1, pc 4 2 1, pc 5 0 1, pc 6 0 1, pc 7 0 2, pc 7 2 1, pc 8 0 1, pc 9 0 1, pc 10 0 3, pc 11 0 2, pc 12 0 3, pc 13 0 1, pc 14 0 2, pc 15 0 1, pc 16 0 2, pc 17 0 1, pc 18 0 6, pc 19 0 2, pc 19 2 1, pc 20 0 1, pc 21 0 1, pc 22 0 1, pc 23 0 2, pc 24 0 2, pc 25 0 2, pc 25 2 3, pc 26 0 1, pc 26 2 1, pc 26 3 1, pc 27 0 6, pc 27 2 3, pc 27 3 3, pc 27 4 1, pc 27 5 1, pc 27 6 1, pc 27 7 6, pc 28 0 1, pc 29 0 3, pc 30 0 2, pc 31 0 1, pc 32 0 1, pc 33 0 2, pc 34 0 2, pc 34 2 2, pc 35 0 1, pc 36 0 2, pc 37 0 2, pc 38 0 3, pc 39 0 2, pc 40 0 1, pc 41 0 1, pc 42 0 2, pc 43 0 1, pc 44 0 1, pc 45 0 1, pc 46 0 2, pc 47 0 1, pc 48 0 2, pc 49 0 2, pc 50 0 1, pc 51 0 2, pc 52 0 1, pc 53 0 2, pc 54 0 2, pc 55 0 1, pc 56 0 2, pc 57 0 1, pc 58 0 1, pc 59 0 1, pc 60 0 1, pc 61 0 2, pc 62 0 2, pc 63 0 1, pc 64 0 1, pc 65 0 2, pc 66 0 1, pc 67 0 1, pc 68 0 1, pc 69 0 1, pc 70 0 1, pc 71 0 1, pc 72 0 1, pc 73 0 1, pc 77 0 2, pc 78 0 1, pc 79 0 1, pc 80 0 1, pc 81 0 1, pc 82 0 1, pc 83 0 1, pc 87 0 1, pc 88 0 1, pc 89 0 1, pc 90 0 1, pc 92 0 2, pc 93 0 1, pc 94 0 1, pc 95 0 2, pc 95 2 1, pc 96 0 1, pc 96 2 1, pc 96 3 2, pc 96 4 1, pc 96 5 1, pc 96 6 2, pc 97 0 1, pc 98 0 1, pc 99 0 1, pc 100 0 2, pc 101 0 1, pc 102 0 1, pc 103 0 1, pc 104 0 1, pc 105 0 1, pc 105 2 1, pc 106 0 1, pc 107 0 1, pc 108 0 1, pc 109 0 2, pc 110 0 2, pc 111 0 2, pc 112 0 1, pc 113 0 1, pc 114 0 1, pc 115 0 1, pc 116 0 2, pc 117 0 2, pc 117 2 1, pc 118 0 2, pc 119 0 1, pc 120 0 2, pc 121 0 1, pc 122 0 1, pc 123 0 1, pc 124 0 2, pc 125 0 2, pc 126 0 3, pc 127 0 1, pc 128 0 1, pc 129 0 2, pc 130 0 1, pc 131 0 1, pc 132 0 1, pc 133 0 1, pc 134 0 2, pc 135 0 1, pc 136 0 1, pc 137 0 1, pc 138 0 1, pc 139 0 2, pc 140 0 1, pc 141 0 1, pc 142 0 1, pc 143 0 1, pc 144 0 1, pc 145 0 1, pc 146 0 1, pc 147 0 1, pc 148 0 2, pc 149 0 2, pc 150 0 1, pc 151 0 1, pc 152 0 1, pc 153 0 1, pc 154 0 2, pc 155 0 3, pc 156 0 1, pc 157 0 3, pc 158 0 2, pc 159 0 3, pc 160 0 1, pc 161 0 2, pc 161 2 4, pc 162 0 2, pc 163 0 2, pc 163 2 3, pc 163 3 1, pc 163 4 3, pc 163 5 1, pc 164 0 2, pc 165 0 2, pc 166 0 2, pc 167 0 2, pc 168 0 1, pc 168 2 3, pc 168 3 1, pc 169 0 1, pc 170 0 1, pc 171 0 1, pc 172 0 1, pc 173 0 1, pc 174 0 1, pc 175 0 2, pc 176 0 3, pc 177 0 3, pc 178 0 1, pc 179 0 2, pc 180 0 1, pc 181 0 2, pc 182 0 3, pc 183 0 1, pc 184 0 1, pc 185 0 1, pc 186 0 2, pc 187 0 3, pc 188 0 2, pc 189 0 1, pc 190 0 1, pc 191 0 1, pc 192 0 1, pc 193 0 1, pc 194 0 1, pc 195 0 2, pc 196 0 1, pc 197 0 2, pc 197 2 1, pc 197 3 3, pc 197 4 1, pc 197 5 1, pc 198 0 1, pc 199 0 1, pc 200 0 1, pc 201 0 1, pc 202 0 1, pc 203 0 1, pc 204 0 1, pc 205 0 1, pc 206 0 1, pc 207 0 1, pc 208 0 1, pc 208 2 2, pc 209 0 2, pc 210 0 1, pc 211 0 1, pc 212 0 1, pc 213 0 1, pc 214 0 1, pc 215 0 2, pc 216 0 1, pc 217 0 1, pc 218 0 1, pc 219 0 1, pc 220 0 1, pc 221 0 1, pc 222 0 2, pc 223 0 3, pc 224 0 1, pc 225 0 1, pc 225 2 2, pc 226 0 1, pc 226 2 5, pc 226 3 1, pc 227 0 4, pc 228 0 1, pc 228 2 1, pc 228 3 1, pc 229 0 1, pc 230 0 2, pc 230 2 3, pc 231 0 1, pc 232 0 2, pc 233 0 1, pc 234 0 1, pc 234 2 2, pc 235 0 1, pc 235 2 1, pc 236 0 2, pc 237 0 1, pc 238 0 1, pc 239 0 1, pc 240 0 1, pc 241 0 3, pc 242 0 1, pc 243 0 1, pc 244 0 3, pc 245 0 1, pc 246 0 2, pc 246 2 1, pc 247 0 1, pc 248 0 1, pc 249 0 2, pc 250 0 1, pc 251 0 1, pc 252 0 2, pc 253 0 1, pc 254 0 1, pc 255 0 1, pc 256 0 2, pc 257 0 2, pc 258 0 1, pc 259 0 1, pc 260 0 1, pc 261 0 1, pc 262 0 1, pc 262 2 1, pc 263 0 1, pc 264 0 1]

def itemCounts : List ItemCount := [ic 2 0 1 8, ic 3 0 1 17, ic 3 2 1 6, ic 4 0 1 3, ic 19 0 1 4, ic 25 0 1 2, ic 26 0 1 3, ic 26 2 1 3, ic 27 0 3 2, ic 27 2 1 3, ic 27 4 1 3, ic 27 5 1 2, ic 27 7 3 2, ic 29 0 1 4, ic 32 0 1 6, ic 68 0 1 6, ic 72 0 1 4, ic 77 0 1 3, ic 96 2 1 3, ic 106 0 1 3, ic 155 0 1 2, ic 159 0 1 2, ic 168 2 1 2, ic 176 0 1 8, ic 182 0 1 3, ic 182 0 3 2]

def refs : List Ref := [
  mkRef 2 0 1 77 0 0 0,
  mkRef 2 0 1 78 0 0 0,
  mkRef 2 0 1 79 0 0 0,
  mkRef 2 0 1 81 0 0 0,
  mkRef 2 0 1 82 0 0 0,
  mkRef 2 0 1 87 0 0 0,
  mkRef 2 0 1 88 0 0 0,
  mkRef 2 0 1 148 0 0 0,
  mkRef 2 0 1 154 0 0 0,
  mkRef 2 0 1 155 0 0 0,
  mkRef 2 0 1 157 0 0 0,
  mkRef 2 0 1 158 0 0 0,
  mkRef 2 0 1 161 2 0 0,
  mkRef 2 0 1 162 0 0 0,
  mkRef 2 0 1 163 0 0 0,
  mkRef 2 0 1 163 2 0 0,
  mkRef 2 0 1 163 5 0 0,
  mkRef 2 0 1 164 0 0 0,
  mkRef 2 0 1 165 0 0 0,
  mkRef 2 0 1 166 0 0 0,
  mkRef 2 0 1 164 0 2 0,
  mkRef 2 0 1 165 0 2 0,
  mkRef 2 0 1 166 0 2 0,
  mkRef 3 0 1 108 0 0 0,
  mkRef 3 0 1 109 0 1 0,
  mkRef 3 0 1 119 0 0 0,
  mkRef 3 0 1 159 0 0 0,
  mkRef 3 0 1 160 0 0 0,
  mkRef 3 0 1 161 0 0 0,
  mkRef 3 0 1 161 2 0 0,
  mkRef 3 0 1 167 0 0 0,
  mkRef 3 0 1 176 0 0 0,
  mkRef 3 0 1 177 0 0 0,
  mkRef 3 0 1 179 0 0 0,
  mkRef 3 0 1 180 0 0 0,
  mkRef 3 0 1 181 0 0 0,
  mkRef 3 0 1 184 0 0 0,
  mkRef 3 0 1 198 0 0 0,
  mkRef 3 0 1 199 0 0 0,
  mkRef 3 0 1 204 0 0 0,
  mkRef 3 0 1 205 0 0 0,
  mkRef 3 0 1 214 0 0 0,
  mkRef 3 0 1 215 0 0 0,
  mkRef 3 0 1 216 0 0 0,
  mkRef 3 0 1 218 0 0 0,
  mkRef 3 0 1 219 0 0 0,
  mkRef 3 0 1 220 0 0 0,
  mkRef 3 0 1 221 0 0 0,
  mkRef 3 0 1 224 0 0 0,
  mkRef 3 0 1 225 0 0 0,
  mkRef 3 0 1 226 0 0 0,
  mkRef 3 0 1 227 0 0 0,
  mkRef 3 0 1 228 0 0 0,
  mkRef 3 0 1 230 0 0 0,
  mkRef 3 0 1 235 0 0 0,
  mkRef 3 0 1 236 0 0 0,
  mkRef 3 0 1 238 0 0 0,
  mkRef 3 0 1 239 0 0 0,
  mkRef 3 0 1 240 0 0 0,
  mkRef 3 0 1 241 0 1 0,
  mkRef 3 0 1 243 0 0 0,
  mkRef 3 0 1 246 0 0 0,
  mkRef 3 0 1 247 0 0 0,
  mkRef 3 0 1 248 0 0 0,
  mkRef 3 0 1 249 0 0 0,
  mkRef 3 0 1 250 0 0 0,
  mkRef 3 0 1 253 0 0 0,
  mkRef 3 0 1 256 0 2 0,
  mkRef 3 2 1 176 0 0 0,
  mkRef 3 2 1 177 0 0 0,
  mkRef 3 2 1 179 0 0 0,
  mkRef 3 2 1 180 0 0 0,
  mkRef 3 2 1 181 0 0 0,
  mkRef 3 2 1 199 0 0 0,
  mkRef 3 2 1 204 0 0 0,
  mkRef 3 2 1 205 0 0 0,
  mkRef 3 2 1 220 0 0 0,
  mkRef 3 2 1 221 0 0 0,
  mkRef 3 2 1 224 0 0 0,
  mkRef 3 2 1 225 0 0 0,
  mkRef 3 2 1 226 0 0 0,
  mkRef 3 2 1 227 0 0 0,
  mkRef 3 2 1 228 0 0 0,
  mkRef 3 2 1 236 0 0 0,
  mkRef 3 2 1 238 0 0 0,
  mkRef 3 2 1 239 0 0 0,
  mkRef 3 2 1 240 0 0 0,
  mkRef 3 2 1 241 0 1 0,
  mkRef 4 0 1 101 0 0 0,
  mkRef 4 0 1 156 0 0 0,
  mkRef 4 0 1 193 0 0 0,
  mkRef 4 0 1 195 0 2 0,
  mkRef 4 0 1 197 0 0 0,
  mkRef 4 0 1 197 4 0 0,
  mkRef 4 0 1 195 0 2 0,
  mkRef 4 0 1 196 0 0 0,
  mkRef 4 2 1 2 0 0 0,
  mkRef 20 0 1 19 0 1 1,
  mkRef 25 2 3 26 2 0 2,
  mkRef 26 0 1 25 0 1 2,
  mkRef 26 2 1 25 2 1 0,
  mkRef 26 3 1 27 7 2 0,
  mkRef 26 3 1 27 6 0 0,
  mkRef 26 3 1 27 7 6 0,
  mkRef 27 0 3 25 0 0 0,
  mkRef 27 0 3 26 0 0 0,
  mkRef 27 0 3 26 2 0 0,
  mkRef 27 0 3 27 4 0 0,
  mkRef 27 0 3 34 2 0 0,
  mkRef 27 3 3 27 5 0 2,
  mkRef 27 4 1 27 2 1 3,
  mkRef 27 5 1 27 3 1 0,
  mkRef 27 7 3 25 0 1 0,
  mkRef 27 7 3 27 2 1 0,
  mkRef 27 7 3 27 4 0 0,
  mkRef 27 7 3 27 5 0 0,
  mkRef 27 7 3 34 2 0 0,
  mkRef 27 7 3 56 0 1 0,
  mkRef 48 0 1 46 0 1 0,
  mkRef 53 0 1 46 0 0 0,
  mkRef 54 0 2 49 0 2 0,
  mkRef 71 0 1 68 0 0 0,
  mkRef 87 0 1 81 0 0 0,
  mkRef 87 0 1 82 0 0 0,
  mkRef 88 0 1 81 0 0 0,
  mkRef 88 0 1 82 0 0 0,
  mkRef 96 5 1 96 0 0 0,
  mkRef 111 0 1 109 0 2 0,
  mkRef 111 0 1 108 0 0 0,
  mkRef 111 0 1 109 0 1 0,
  mkRef 112 0 1 108 0 0 0,
  mkRef 112 0 1 109 0 1 0,
  mkRef 113 0 1 108 0 0 0,
  mkRef 113 0 1 109 0 1 0,
  mkRef 115 0 1 109 0 1 0,
  mkRef 115 0 1 110 0 1 0,
  mkRef 116 0 1 108 0 0 0,
  mkRef 116 0 1 109 0 0 0,
  mkRef 116 0 2 109 0 0 0,
  mkRef 116 0 2 110 0 0 0,
  mkRef 117 0 1 108 0 0 0,
  mkRef 117 0 1 109 0 0 0,
  mkRef 117 0 1 109 0 0 0,
  mkRef 117 0 1 110 0 0 0,
  mkRef 117 2 1 116 0 0 0,
  mkRef 122 0 1 119 0 0 0,
  mkRef 122 0 1 120 0 0 0,
  mkRef 127 0 1 125 0 0 0,
  mkRef 128 0 1 124 0 1 0,
  mkRef 128 0 1 125 0 0 0,
  mkRef 128 0 1 126 0 1 0,
  mkRef 132 0 1 130 0 0 0,
  mkRef 155 0 1 165 0 0 0,
  mkRef 155 0 1 167 0 0 0,
  mkRef 155 0 1 165 0 0 0,
  mkRef 155 0 1 167 0 0 0,
  mkRef 158 0 1 154 0 0 0,
  mkRef 163 4 1 163 2 1 0,
  mkRef 163 4 2 163 2 1 0,
  mkRef 163 5 1 163 2 0 0,
  mkRef 168 0 1 164 0 2 0,
  mkRef 168 0 1 165 0 2 0,
  mkRef 168 0 1 166 0 2 0,
  mkRef 177 0 1 179 0 2 0,
  mkRef 179 0 1 176 0 1 0,
  mkRef 179 0 2 177 0 1 0,
  mkRef 180 0 1 176 0 0 0,
  mkRef 180 0 1 177 0 0 0,
  mkRef 181 0 1 176 0 0 0,
  mkRef 181 0 1 179 0 1 0,
  mkRef 181 0 2 177 0 0 0,
  mkRef 181 0 2 179 0 2 0,
  mkRef 191 0 1 189 0 0 0,
  mkRef 198 0 1 197 0 0 0,
  mkRef 198 0 1 197 4 0 0,
  mkRef 201 0 1 199 0 0 0,
  mkRef 203 0 1 199 0 0 0,
  mkRef 227 0 1 224 0 0 0,
  mkRef 227 0 1 225 0 0 0,
  mkRef 227 0 2 225 2 1 0,
  mkRef 227 0 4 225 2 1 0,
  mkRef 228 0 1 224 0 0 0,
  mkRef 228 0 1 225 0 0 0,
  mkRef 228 0 1 225 2 1 0,
  mkRef 228 0 1 226 0 0 0,
  mkRef 228 0 1 226 3 0 0,
  mkRef 228 2 1 225 2 0 0,
  mkRef 228 2 1 227 0 2 0,
  mkRef 228 3 1 225 2 1 0,
  mkRef 229 0 1 224 0 0 0,
  mkRef 229 0 1 227 0 1 0,
  mkRef 241 0 1 177 0 0 0,
  mkRef 243 0 1 235 0 0 0,
  mkRef 243 0 1 236 0 0 0,
  mkRef 243 0 1 238 0 0 0,
  mkRef 243 0 1 239 0 0 0,
  mkRef 243 0 1 240 0 0 0,
  mkRef 243 0 1 241 0 3 0,
  mkRef 244 0 1 235 0 0 0,
  mkRef 244 0 1 235 2 0 0,
  mkRef 251 0 1 242 0 0 0,
  mkRef 251 0 1 244 0 0 0,
  mkRef 251 0 1 245 0 0 0,
  mkRef 255 0 1 244 0 0 0,
  mkRef 264 0 1 259 0 0 0,
  mkRef 264 0 1 261 0 0 0,
]

def danglingRefs : List Ref := [
]

def refOk (r : Ref) : Bool := refOkIn articles paraCounts itemCounts r

def allRefsOk : Bool := refs.all refOk

theorem all_refs_ok : allRefsOk = true := by native_decide
theorem dangling_refs_not_ok : danglingRefs.all (fun r => !(refOk r)) = true := by native_decide
theorem refs_count : refs.length = 206 := by native_decide
theorem dangling_refs_count : danglingRefs.length = 0 := by native_decide
theorem articles_count : articles.length = 301 := by native_decide

def relativeRefs : List Ref := [
  mkRef 1 0 2 1 0 1 0,
  mkRef 3 0 1 2 0 0 5,
  mkRef 3 0 1 167 0 2 0,
  mkRef 3 0 1 218 0 0 0,
  mkRef 3 2 1 241 0 1 0,
  mkRef 4 2 1 4 0 0 0,
  mkRef 10 0 1 9 0 0 0,
  mkRef 19 2 1 19 0 1 3,
  mkRef 25 0 2 25 0 1 0,
  mkRef 25 0 2 25 2 1 0,
  mkRef 25 2 1 25 0 1 0,
  mkRef 25 2 1 25 0 2 0,
  mkRef 25 2 2 25 2 1 0,
  mkRef 25 2 3 25 2 2 0,
  mkRef 25 2 3 25 0 2 0,
  mkRef 26 0 1 26 2 0 3,
  mkRef 26 3 1 27 0 2 0,
  mkRef 26 3 1 27 0 6 0,
  mkRef 27 0 2 27 0 1 0,
  mkRef 27 0 2 27 0 1 0,
  mkRef 27 0 3 27 0 2 0,
  mkRef 27 0 3 27 0 2 0,
  mkRef 27 0 3 27 2 1 0,
  mkRef 27 0 4 27 0 2 0,
  mkRef 27 0 4 27 0 2 0,
  mkRef 27 0 5 27 0 2 0,
  mkRef 27 2 2 27 2 1 0,
  mkRef 27 2 3 27 2 2 0,
  mkRef 27 3 1 27 2 1 0,
  mkRef 27 3 2 27 3 1 0,
  mkRef 27 3 3 27 3 2 0,
  mkRef 27 7 2 27 7 1 0,
  mkRef 27 7 2 27 7 1 0,
  mkRef 27 7 2 27 7 1 0,
  mkRef 27 7 3 27 7 2 0,
  mkRef 27 7 3 27 7 2 0,
  mkRef 27 7 3 27 7 1 0,
  mkRef 27 7 4 27 7 2 0,
  mkRef 27 7 4 27 7 2 0,
  mkRef 27 7 5 27 7 2 0,
  mkRef 29 0 3 29 0 2 0,
  mkRef 30 0 2 30 0 1 0,
  mkRef 37 0 2 37 0 1 0,
  mkRef 42 0 2 42 0 1 0,
  mkRef 51 0 2 51 0 1 0,
  mkRef 54 0 2 54 0 1 0,
  mkRef 56 0 2 56 0 1 0,
  mkRef 61 0 2 61 0 1 0,
  mkRef 71 0 1 70 0 0 0,
  mkRef 77 0 2 77 0 1 0,
  mkRef 77 0 2 77 0 1 3,
  mkRef 92 0 2 92 0 1 0,
  mkRef 95 0 2 95 0 1 0,
  mkRef 96 3 2 96 3 1 0,
  mkRef 96 5 1 96 4 0 0,
  mkRef 96 6 2 96 6 1 0,
  mkRef 98 0 1 97 0 0 0,
  mkRef 100 0 2 100 0 1 0,
  mkRef 109 0 2 109 0 1 0,
  mkRef 110 0 2 110 0 1 0,
  mkRef 111 0 1 110 0 2 0,
  mkRef 111 0 2 110 0 2 0,
  mkRef 111 0 2 110 0 1 0,
  mkRef 116 0 2 116 0 1 0,
  mkRef 117 0 2 117 0 1 0,
  mkRef 117 2 1 117 0 1 0,
  mkRef 120 0 1 119 0 0 0,
  mkRef 120 0 2 120 0 1 0,
  mkRef 124 0 2 124 0 1 0,
  mkRef 125 0 2 125 0 1 0,
  mkRef 126 0 2 126 0 1 0,
  mkRef 127 0 1 126 0 0 0,
  mkRef 129 0 2 129 0 1 0,
  mkRef 134 0 2 134 0 1 0,
  mkRef 148 0 2 148 0 1 0,
  mkRef 149 0 2 149 0 1 0,
  mkRef 154 0 2 154 0 1 0,
  mkRef 155 0 2 155 0 1 0,
  mkRef 158 0 1 157 0 0 0,
  mkRef 158 0 1 157 0 1 0,
  mkRef 158 0 1 157 0 2 0,
  mkRef 158 0 2 158 0 1 0,
  mkRef 159 0 2 159 0 1 0,
  mkRef 161 0 2 161 0 1 0,
  mkRef 161 2 2 161 2 1 0,
  mkRef 161 2 4 161 2 3 0,
  mkRef 162 0 2 162 0 1 0,
  mkRef 163 0 2 163 0 1 0,
  mkRef 163 2 2 163 2 1 0,
  mkRef 163 2 2 163 2 1 0,
  mkRef 163 2 2 163 2 1 0,
  mkRef 163 2 3 163 2 1 0,
  mkRef 163 2 3 163 2 1 0,
  mkRef 163 3 1 163 2 1 0,
  mkRef 163 3 1 163 2 3 0,
  mkRef 163 4 1 163 2 1 0,
  mkRef 163 4 2 163 4 1 0,
  mkRef 163 4 2 163 4 1 0,
  mkRef 163 4 3 163 4 1 0,
  mkRef 163 5 1 163 4 1 0,
  mkRef 164 0 2 164 0 1 0,
  mkRef 165 0 2 165 0 1 0,
  mkRef 166 0 2 166 0 1 0,
  mkRef 167 0 2 167 0 1 0,
  mkRef 168 0 1 167 0 2 0,
  mkRef 168 2 2 168 2 1 1,
  mkRef 168 2 2 168 2 1 0,
  mkRef 168 2 3 168 2 2 0,
  mkRef 168 3 1 168 2 1 0,
  mkRef 168 3 1 168 2 1 0,
  mkRef 170 0 1 169 0 0 0,
  mkRef 173 0 1 172 0 0 0,
  mkRef 175 0 2 175 0 1 0,
  mkRef 175 0 2 175 0 1 0,
  mkRef 175 0 2 175 0 1 0,
  mkRef 176 0 2 176 0 1 0,
  mkRef 177 0 1 176 0 1 0,
  mkRef 177 0 2 177 0 1 0,
  mkRef 180 0 1 179 0 0 0,
  mkRef 182 0 2 182 0 1 0,
  mkRef 195 0 2 195 0 1 0,
  mkRef 197 3 2 197 3 1 0,
  mkRef 203 0 1 202 0 0 0,
  mkRef 208 2 2 208 2 1 0,
  mkRef 209 0 2 209 0 1 0,
  mkRef 215 0 2 215 0 1 0,
  mkRef 216 0 1 215 0 0 0,
  mkRef 221 0 1 220 0 0 0,
  mkRef 222 0 2 222 0 1 0,
  mkRef 223 0 2 223 0 1 0,
  mkRef 225 2 2 225 2 1 0,
  mkRef 226 2 4 226 2 3 0,
  mkRef 228 0 1 227 0 1 0,
  mkRef 229 0 1 224 0 0 0,
  mkRef 230 2 1 230 0 1 0,
  mkRef 230 2 2 230 2 1 0,
  mkRef 230 2 3 230 0 1 0,
  mkRef 234 0 1 233 0 0 0,
  mkRef 234 2 2 234 2 1 0,
  mkRef 236 0 2 236 0 1 0,
  mkRef 236 0 2 236 0 1 0,
  mkRef 241 0 1 177 0 0 0,
  mkRef 241 0 2 241 0 1 0,
  mkRef 244 0 2 244 0 1 0,
  mkRef 244 0 2 244 0 1 0,
  mkRef 246 0 2 246 0 1 0,
  mkRef 246 0 2 246 0 1 0,
  mkRef 246 2 1 246 0 0 0,
  mkRef 249 0 2 249 0 1 0,
  mkRef 249 0 2 249 0 1 0,
  mkRef 252 0 2 252 0 1 0,
  mkRef 256 0 2 256 0 1 0,
  mkRef 257 0 1 256 0 0 0,
  mkRef 257 0 2 257 0 1 0,
  mkRef 264 0 1 263 0 0 0,
]

def relativeDanglingRefs : List Ref := [
]

theorem relative_refs_ok : relativeRefs.all refOk = true := by native_decide
theorem relative_dangling_refs_not_ok : relativeDanglingRefs.all (fun r => !(refOk r)) = true := by native_decide
theorem relative_refs_count : relativeRefs.length = 155 := by native_decide
theorem relative_dangling_refs_count : relativeDanglingRefs.length = 0 := by native_decide

