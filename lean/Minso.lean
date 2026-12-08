set_option maxRecDepth 10000
-- 民事訴訟法 本則の参照構造 - 自動生成
-- law_id: 408AC0000000109
-- revision: 408AC0000000109_20260624_508AC0000000046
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

def articles : List ArticleId := [aid 1 0, aid 2 0, aid 3 0, aid 3 2, aid 3 3, aid 3 4, aid 3 5, aid 3 6, aid 3 7, aid 3 8, aid 3 9, aid 3 10, aid 3 11, aid 3 12, aid 4 0, aid 5 0, aid 6 0, aid 6 2, aid 7 0, aid 8 0, aid 9 0, aid 10 0, aid 10 2, aid 11 0, aid 12 0, aid 13 0, aid 14 0, aid 15 0, aid 16 0, aid 17 0, aid 18 0, aid 19 0, aid 20 0, aid 20 2, aid 21 0, aid 22 0, aid 23 0, aid 24 0, aid 25 0, aid 26 0, aid 27 0, aid 28 0, aid 29 0, aid 30 0, aid 31 0, aid 32 0, aid 33 0, aid 34 0, aid 35 0, aid 36 0, aid 37 0, aid 38 0, aid 39 0, aid 40 0, aid 41 0, aid 42 0, aid 43 0, aid 44 0, aid 45 0, aid 46 0, aid 47 0, aid 48 0, aid 49 0, aid 50 0, aid 51 0, aid 52 0, aid 53 0, aid 54 0, aid 55 0, aid 56 0, aid 57 0, aid 58 0, aid 59 0, aid 60 0, aid 61 0, aid 62 0, aid 63 0, aid 64 0, aid 65 0, aid 66 0, aid 67 0, aid 68 0, aid 69 0, aid 70 0, aid 71 0, aid 72 0, aid 73 0, aid 74 0, aid 75 0, aid 76 0, aid 77 0, aid 78 0, aid 79 0, aid 80 0, aid 81 0, aid 82 0, aid 83 0, aid 84 0, aid 85 0, aid 86 0, aid 87 0, aid 87 2, aid 88 0, aid 89 0, aid 90 0, aid 91 0, aid 91 2, aid 91 3, aid 92 0, aid 92 2, aid 92 3, aid 92 4, aid 92 5, aid 92 6, aid 92 7, aid 92 8, aid 92 9, aid 93 0, aid 94 0, aid 95 0, aid 96 0, aid 97 0, aid 98 0, aid 99 0, aid 100 0, aid 101 0, aid 102 0, aid 102 2, aid 103 0, aid 104 0, aid 105 0, aid 106 0, aid 107 0, aid 108 0, aid 109 0, aid 109 2, aid 109 3, aid 109 4, aid 110 0, aid 111 0, aid 112 0, aid 113 0, aid 114 0, aid 115 0, aid 116 0, aid 117 0, aid 118 0, aid 119 0, aid 120 0, aid 121 0, aid 122 0, aid 123 0, aid 124 0, aid 125 0, aid 126 0, aid 127 0, aid 128 0, aid 129 0, aid 130 0, aid 131 0, aid 132 0, aid 132 2, aid 132 3, aid 132 4, aid 132 5, aid 132 6, aid 132 7, aid 132 8, aid 132 9, aid 132 10, aid 132 11, aid 132 12, aid 132 13, aid 133 0, aid 133 2, aid 133 3, aid 133 4, aid 134 0, aid 134 2, aid 135 0, aid 136 0, aid 137 0, aid 137 2, aid 138 0, aid 139 0, aid 140 0, aid 141 0, aid 142 0, aid 143 0, aid 144 0, aid 145 0, aid 146 0, aid 147 0, aid 147 2, aid 147 3, aid 148 0, aid 149 0, aid 150 0, aid 151 0, aid 152 0, aid 153 0, aid 154 0, aid 155 0, aid 156 0, aid 156 2, aid 157 0, aid 157 2, aid 158 0, aid 159 0, aid 160 0, aid 160 2, aid 161 0, aid 162 0, aid 163 0, aid 164 0, aid 165 0, aid 166 0, aid 167 0, aid 168 0, aid 169 0, aid 170 0, aid 171 0, aid 172 0, aid 173 0, aid 174 0, aid 175 0, aid 176 0, aid 176 2, aid 177 0, aid 178 0, aid 179 0, aid 180 0, aid 181 0, aid 182 0, aid 183 0, aid 184 0, aid 185 0, aid 186 0, aid 187 0, aid 188 0, aid 189 0, aid 190 0, aid 191 0, aid 192 0, aid 193 0, aid 194 0, aid 195 0, aid 196 0, aid 197 0, aid 198 0, aid 199 0, aid 200 0, aid 201 0, aid 202 0, aid 203 0, aid 203 2, aid 203 3, aid 204 0, aid 205 0, aid 206 0, aid 207 0, aid 208 0, aid 209 0, aid 210 0, aid 211 0, aid 212 0, aid 213 0, aid 214 0, aid 215 0, aid 215 2, aid 215 3, aid 215 4, aid 216 0, aid 217 0, aid 218 0, aid 219 0, aid 220 0, aid 221 0, aid 222 0, aid 223 0, aid 224 0, aid 225 0, aid 226 0, aid 227 0, aid 228 0, aid 229 0, aid 230 0, aid 231 0, aid 231 2, aid 231 3, aid 232 0, aid 232 2, aid 233 0, aid 234 0, aid 235 0, aid 236 0, aid 237 0, aid 238 0, aid 239 0, aid 240 0, aid 241 0, aid 242 0, aid 243 0, aid 244 0, aid 245 0, aid 246 0, aid 247 0, aid 248 0, aid 249 0, aid 250 0, aid 251 0, aid 252 0, aid 253 0, aid 254 0, aid 255 0, aid 256 0, aid 257 0, aid 258 0, aid 259 0, aid 260 0, aid 261 0, aid 262 0, aid 263 0, aid 264 0, aid 265 0, aid 266 0, aid 267 0, aid 267 2, aid 268 0, aid 269 0, aid 269 2, aid 270 0, aid 271 0, aid 272 0, aid 273 0, aid 274 0, aid 275 0, aid 275 2, aid 276 0, aid 277 0, aid 277 2, aid 278 0, aid 279 0, aid 280 0, aid 281 0, aid 282 0, aid 283 0, aid 284 0, aid 285 0, aid 286 0, aid 287 0, aid 288 0, aid 289 0, aid 290 0, aid 291 0, aid 292 0, aid 293 0, aid 294 0, aid 295 0, aid 296 0, aid 297 0, aid 298 0, aid 299 0, aid 300 0, aid 301 0, aid 302 0, aid 303 0, aid 304 0, aid 305 0, aid 306 0, aid 307 0, aid 308 0, aid 309 0, aid 310 0, aid 310 2, aid 311 0, aid 312 0, aid 313 0, aid 314 0, aid 315 0, aid 316 0, aid 317 0, aid 318 0, aid 319 0, aid 320 0, aid 321 0, aid 322 0, aid 323 0, aid 324 0, aid 325 0, aid 326 0, aid 327 0, aid 328 0, aid 329 0, aid 330 0, aid 331 0, aid 332 0, aid 333 0, aid 334 0, aid 335 0, aid 336 0, aid 337 0, aid 338 0, aid 339 0, aid 340 0, aid 341 0, aid 342 0, aid 343 0, aid 344 0, aid 345 0, aid 346 0, aid 347 0, aid 348 0, aid 349 0, aid 350 0, aid 351 0, aid 352 0, aid 353 0, aid 354 0, aid 355 0, aid 356 0, aid 357 0, aid 358 0, aid 359 0, aid 360 0, aid 361 0, aid 362 0, aid 363 0, aid 364 0, aid 365 0, aid 366 0, aid 367 0, aid 368 0, aid 369 0, aid 370 0, aid 371 0, aid 372 0, aid 373 0, aid 374 0, aid 375 0, aid 376 0, aid 377 0, aid 378 0, aid 379 0, aid 380 0, aid 381 0, aid 381 2, aid 381 3, aid 381 4, aid 381 5, aid 381 6, aid 381 7, aid 381 8, aid 382 0, aid 383 0, aid 384 0, aid 385 0, aid 386 0, aid 387 0, aid 388 0, aid 389 0, aid 390 0, aid 391 0, aid 392 0, aid 393 0, aid 394 0, aid 395 0, aid 396 0, aid 397 0, aid 398 0, aid 399 0, aid 400 0, aid 403 0, aid 404 0, aid 405 0]

def paraCounts : List ParaCount := [pc 1 0 1, pc 2 0 1, pc 3 0 1, pc 3 2 3, pc 3 3 1, pc 3 4 3, pc 3 5 3, pc 3 6 1, pc 3 7 6, pc 3 8 1, pc 3 9 1, pc 3 10 1, pc 3 11 1, pc 3 12 1, pc 4 0 6, pc 5 0 1, pc 6 0 3, pc 6 2 1, pc 7 0 1, pc 8 0 2, pc 9 0 2, pc 10 0 3, pc 10 2 1, pc 11 0 3, pc 12 0 1, pc 13 0 2, pc 14 0 1, pc 15 0 1, pc 16 0 2, pc 17 0 1, pc 18 0 1, pc 19 0 2, pc 20 0 2, pc 20 2 2, pc 21 0 1, pc 22 0 3, pc 23 0 2, pc 24 0 2, pc 25 0 5, pc 26 0 1, pc 27 0 1, pc 28 0 1, pc 29 0 1, pc 30 0 5, pc 31 0 1, pc 32 0 2, pc 33 0 1, pc 34 0 3, pc 35 0 3, pc 36 0 2, pc 37 0 1, pc 38 0 1, pc 39 0 1, pc 40 0 4, pc 41 0 3, pc 42 0 1, pc 43 0 2, pc 44 0 3, pc 45 0 5, pc 46 0 1, pc 47 0 4, pc 48 0 1, pc 49 0 2, pc 50 0 3, pc 51 0 1, pc 52 0 2, pc 53 0 4, pc 54 0 2, pc 55 0 4, pc 56 0 2, pc 57 0 1, pc 58 0 3, pc 59 0 1, pc 60 0 3, pc 61 0 1, pc 62 0 1, pc 63 0 1, pc 64 0 1, pc 65 0 2, pc 66 0 1, pc 67 0 2, pc 68 0 1, pc 69 0 3, pc 70 0 1, pc 71 0 8, pc 72 0 1, pc 73 0 2, pc 74 0 3, pc 75 0 7, pc 76 0 1, pc 77 0 1, pc 78 0 1, pc 79 0 4, pc 80 0 1, pc 81 0 1, pc 82 0 2, pc 83 0 3, pc 84 0 1, pc 85 0 1, pc 86 0 1, pc 87 0 3, pc 87 2 3, pc 88 0 1, pc 89 0 5, pc 90 0 1, pc 91 0 5, pc 91 2 4, pc 91 3 1, pc 92 0 10, pc 92 2 4, pc 92 3 1, pc 92 4 1, pc 92 5 4, pc 92 6 2, pc 92 7 1, pc 92 8 1, pc 92 9 2, pc 93 0 4, pc 94 0 3, pc 95 0 3, pc 96 0 2, pc 97 0 2, pc 98 0 2, pc 99 0 3, pc 100 0 2, pc 101 0 2, pc 102 0 1, pc 102 2 1, pc 103 0 2, pc 104 0 3, pc 105 0 1, pc 106 0 3, pc 107 0 3, pc 108 0 1, pc 109 0 1, pc 109 2 3, pc 109 3 2, pc 109 4 2, pc 110 0 3, pc 111 0 1, pc 112 0 3, pc 113 0 1, pc 114 0 2, pc 115 0 2, pc 116 0 2, pc 117 0 2, pc 118 0 1, pc 119 0 1, pc 120 0 1, pc 121 0 1, pc 122 0 1, pc 123 0 1, pc 124 0 5, pc 125 0 3, pc 126 0 1, pc 127 0 1, pc 128 0 2, pc 129 0 1, pc 130 0 1, pc 131 0 2, pc 132 0 2, pc 132 2 7, pc 132 3 3, pc 132 4 4, pc 132 5 2, pc 132 6 6, pc 132 7 1, pc 132 8 1, pc 132 9 1, pc 132 10 6, pc 132 11 3, pc 132 12 3, pc 132 13 1, pc 133 0 5, pc 133 2 6, pc 133 3 2, pc 133 4 7, pc 134 0 2, pc 134 2 1, pc 135 0 1, pc 136 0 1, pc 137 0 3, pc 137 2 9, pc 138 0 2, pc 139 0 1, pc 140 0 1, pc 141 0 2, pc 142 0 1, pc 143 0 4, pc 144 0 3, pc 145 0 4, pc 146 0 4, pc 147 0 1, pc 147 2 1, pc 147 3 4, pc 148 0 2, pc 149 0 4, pc 150 0 1, pc 151 0 4, pc 152 0 2, pc 153 0 1, pc 154 0 3, pc 155 0 2, pc 156 0 1, pc 156 2 1, pc 157 0 2, pc 157 2 1, pc 158 0 1, pc 159 0 3, pc 160 0 4, pc 160 2 3, pc 161 0 3, pc 162 0 2, pc 163 0 3, pc 164 0 1, pc 165 0 2, pc 166 0 1, pc 167 0 1, pc 168 0 1, pc 169 0 2, pc 170 0 5, pc 171 0 3, pc 172 0 1, pc 173 0 1, pc 174 0 1, pc 175 0 1, pc 176 0 3, pc 176 2 2, pc 177 0 1, pc 178 0 1, pc 179 0 1, pc 180 0 2, pc 181 0 2, pc 182 0 1, pc 183 0 1, pc 184 0 2, pc 185 0 3, pc 186 0 2, pc 187 0 4, pc 188 0 1, pc 189 0 4, pc 190 0 1, pc 191 0 2, pc 192 0 2, pc 193 0 2, pc 194 0 2, pc 195 0 1, pc 196 0 1, pc 197 0 2, pc 198 0 1, pc 199 0 2, pc 200 0 1, pc 201 0 5, pc 202 0 3, pc 203 0 1, pc 203 2 3, pc 203 3 3, pc 204 0 1, pc 205 0 3, pc 206 0 1, pc 207 0 2, pc 208 0 1, pc 209 0 3, pc 210 0 1, pc 211 0 1, pc 212 0 2, pc 213 0 1, pc 214 0 4, pc 215 0 4, pc 215 2 4, pc 215 3 1, pc 215 4 1, pc 216 0 1, pc 217 0 1, pc 218 0 3, pc 219 0 1, pc 220 0 1, pc 221 0 2, pc 222 0 2, pc 223 0 7, pc 224 0 3, pc 225 0 2, pc 226 0 1, pc 227 0 2, pc 228 0 5, pc 229 0 6, pc 230 0 3, pc 231 0 1, pc 231 2 2, pc 231 3 2, pc 232 0 3, pc 232 2 1, pc 233 0 1, pc 234 0 1, pc 235 0 3, pc 236 0 1, pc 237 0 1, pc 238 0 1, pc 239 0 1, pc 240 0 1, pc 241 0 1, pc 242 0 1, pc 243 0 3, pc 244 0 1, pc 245 0 1, pc 246 0 1, pc 247 0 1, pc 248 0 1, pc 249 0 3, pc 250 0 1, pc 251 0 2, pc 252 0 2, pc 253 0 2, pc 254 0 2, pc 255 0 2, pc 256 0 3, pc 257 0 3, pc 258 0 4, pc 259 0 6, pc 260 0 3, pc 261 0 6, pc 262 0 2, pc 263 0 1, pc 264 0 2, pc 265 0 5, pc 266 0 2, pc 267 0 2, pc 267 2 3, pc 268 0 1, pc 269 0 2, pc 269 2 2, pc 270 0 1, pc 271 0 1, pc 272 0 1, pc 273 0 1, pc 274 0 2, pc 275 0 4, pc 275 2 5, pc 276 0 3, pc 277 0 1, pc 277 2 1, pc 278 0 2, pc 279 0 5, pc 280 0 1, pc 281 0 2, pc 282 0 1, pc 283 0 1, pc 284 0 1, pc 285 0 1, pc 286 0 2, pc 287 0 2, pc 288 0 1, pc 289 0 2, pc 290 0 1, pc 291 0 2, pc 292 0 2, pc 293 0 3, pc 294 0 1, pc 295 0 1, pc 296 0 2, pc 297 0 1, pc 298 0 2, pc 299 0 2, pc 300 0 3, pc 301 0 2, pc 302 0 2, pc 303 0 5, pc 304 0 1, pc 305 0 1, pc 306 0 1, pc 307 0 1, pc 308 0 2, pc 309 0 1, pc 310 0 1, pc 310 2 1, pc 311 0 2, pc 312 0 3, pc 313 0 1, pc 314 0 2, pc 315 0 2, pc 316 0 2, pc 317 0 2, pc 318 0 5, pc 319 0 1, pc 320 0 1, pc 321 0 2, pc 322 0 1, pc 323 0 1, pc 324 0 1, pc 325 0 4, pc 326 0 1, pc 327 0 2, pc 328 0 2, pc 329 0 3, pc 330 0 1, pc 331 0 1, pc 332 0 1, pc 333 0 1, pc 334 0 2, pc 335 0 1, pc 336 0 3, pc 337 0 6, pc 338 0 3, pc 339 0 1, pc 340 0 2, pc 341 0 1, pc 342 0 3, pc 343 0 1, pc 344 0 1, pc 345 0 3, pc 346 0 2, pc 347 0 1, pc 348 0 3, pc 349 0 2, pc 350 0 2, pc 351 0 1, pc 352 0 5, pc 353 0 4, pc 354 0 1, pc 355 0 2, pc 356 0 1, pc 357 0 1, pc 358 0 1, pc 359 0 1, pc 360 0 3, pc 361 0 1, pc 362 0 2, pc 363 0 2, pc 364 0 1, pc 365 0 1, pc 366 0 2, pc 367 0 2, pc 368 0 3, pc 369 0 1, pc 370 0 2, pc 371 0 1, pc 372 0 3, pc 373 0 5, pc 374 0 2, pc 375 0 3, pc 376 0 2, pc 377 0 1, pc 378 0 2, pc 379 0 2, pc 380 0 2, pc 381 0 3, pc 381 2 4, pc 381 3 6, pc 381 4 3, pc 381 5 1, pc 381 6 1, pc 381 7 2, pc 381 8 4, pc 382 0 1, pc 383 0 2, pc 384 0 1, pc 385 0 4, pc 386 0 2, pc 387 0 2, pc 388 0 3, pc 389 0 2, pc 390 0 1, pc 391 0 5, pc 392 0 1, pc 393 0 1, pc 394 0 2, pc 395 0 1, pc 396 0 1, pc 397 0 1, pc 398 0 3, pc 399 0 1, pc 400 0 1, pc 403 0 2, pc 404 0 2, pc 405 0 2]

def itemCounts : List ItemCount := [ic 3 7 5 2, ic 3 7 6 2, ic 6 0 1 2, ic 6 2 1 2, ic 23 0 1 6, ic 32 0 2 3, ic 45 0 5 3, ic 46 0 1 4, ic 55 0 2 5, ic 58 0 1 4, ic 83 0 1 3, ic 92 0 1 2, ic 92 8 1 4, ic 94 0 1 2, ic 104 0 3 3, ic 107 0 1 3, ic 109 3 1 3, ic 110 0 1 4, ic 111 0 1 2, ic 115 0 1 4, ic 118 0 1 4, ic 124 0 1 6, ic 124 0 5 2, ic 132 2 1 3, ic 132 4 1 4, ic 132 5 1 4, ic 132 11 1 3, ic 132 12 1 3, ic 132 13 1 4, ic 133 4 4 2, ic 134 0 2 2, ic 146 0 1 2, ic 147 3 2 3, ic 151 0 1 6, ic 161 0 2 2, ic 161 0 3 3, ic 163 0 1 6, ic 195 0 1 4, ic 196 0 1 2, ic 197 0 1 3, ic 204 0 1 3, ic 220 0 1 4, ic 221 0 1 5, ic 223 0 4 2, ic 252 0 1 6, ic 254 0 1 2, ic 255 0 2 2, ic 256 0 3 2, ic 276 0 3 3, ic 286 0 2 2, ic 312 0 2 7, ic 316 0 1 2, ic 326 0 1 2, ic 338 0 1 10, ic 343 0 1 3, ic 373 0 3 4, ic 381 2 1 2, ic 381 4 1 2, ic 383 0 2 2, ic 387 0 1 3, ic 403 0 1 6]

def refs : List Ref := [
  mkRef 3 6 1 38 0 0 0,
  mkRef 3 10 1 3 2 0 0,
  mkRef 3 10 1 3 4 0 0,
  mkRef 3 10 1 3 6 0 0,
  mkRef 6 0 3 20 2 1 0,
  mkRef 6 2 1 4 0 0 0,
  mkRef 6 2 1 5 0 0 0,
  mkRef 7 0 1 4 0 0 0,
  mkRef 7 0 1 6 0 3 0,
  mkRef 7 0 1 38 0 0 0,
  mkRef 13 0 1 4 0 1 0,
  mkRef 13 0 1 5 0 0 0,
  mkRef 13 0 1 6 0 2 0,
  mkRef 13 0 1 6 2 0 0,
  mkRef 13 0 1 7 0 0 0,
  mkRef 13 0 2 7 0 0 0,
  mkRef 13 0 2 6 0 1 0,
  mkRef 13 0 2 7 0 0 0,
  mkRef 16 0 2 11 0 0 0,
  mkRef 20 0 1 11 0 0 0,
  mkRef 20 0 2 17 0 0 0,
  mkRef 20 0 2 6 0 1 0,
  mkRef 20 0 2 17 0 0 0,
  mkRef 20 2 1 6 0 1 0,
  mkRef 20 2 1 4 0 0 0,
  mkRef 20 2 1 5 0 0 0,
  mkRef 20 2 1 11 0 0 0,
  mkRef 20 2 1 19 0 1 0,
  mkRef 20 2 2 6 0 3 0,
  mkRef 32 0 1 40 0 4 0,
  mkRef 32 0 2 48 0 0 0,
  mkRef 32 0 2 50 0 3 0,
  mkRef 32 0 2 51 0 0 0,
  mkRef 32 0 2 318 0 1 0,
  mkRef 32 0 2 360 0 0 0,
  mkRef 32 0 2 367 0 2 0,
  mkRef 32 0 2 378 0 2 0,
  mkRef 32 0 2 381 7 2 0,
  mkRef 40 0 4 32 0 1 0,
  mkRef 45 0 5 91 0 1 0,
  mkRef 45 0 5 92 0 1 0,
  mkRef 45 0 5 91 2 1 0,
  mkRef 45 0 5 92 0 1 0,
  mkRef 45 0 5 91 3 0 0,
  mkRef 47 0 4 40 0 1 0,
  mkRef 47 0 4 43 0 0 0,
  mkRef 49 0 1 47 0 1 0,
  mkRef 50 0 3 41 0 1 0,
  mkRef 51 0 1 47 0 0 0,
  mkRef 51 0 1 48 0 0 0,
  mkRef 51 0 1 49 0 0 0,
  mkRef 52 0 2 43 0 0 0,
  mkRef 52 0 2 47 0 2 0,
  mkRef 53 0 4 46 0 0 0,
  mkRef 55 0 2 48 0 0 0,
  mkRef 55 0 2 50 0 3 0,
  mkRef 55 0 2 51 0 0 0,
  mkRef 55 0 2 318 0 1 0,
  mkRef 55 0 2 360 0 0 0,
  mkRef 55 0 2 367 0 2 0,
  mkRef 55 0 2 378 0 2 0,
  mkRef 55 0 2 381 7 2 0,
  mkRef 59 0 1 34 0 1 0,
  mkRef 59 0 1 36 0 1 0,
  mkRef 66 0 1 61 0 0 0,
  mkRef 72 0 1 275 0 0 0,
  mkRef 73 0 2 61 0 0 0,
  mkRef 73 0 2 62 0 0 0,
  mkRef 73 0 2 63 0 0 0,
  mkRef 73 0 2 64 0 0 0,
  mkRef 73 0 2 65 0 0 0,
  mkRef 73 0 2 66 0 0 0,
  mkRef 73 0 2 71 0 8 0,
  mkRef 74 0 1 71 0 1 0,
  mkRef 74 0 1 72 0 0 0,
  mkRef 74 0 2 71 0 4 0,
  mkRef 81 0 1 75 0 4 0,
  mkRef 81 0 1 76 0 0 0,
  mkRef 84 0 1 82 0 1 0,
  mkRef 85 0 1 71 0 1 0,
  mkRef 85 0 1 72 0 0 0,
  mkRef 85 0 1 73 0 1 0,
  mkRef 89 0 4 148 0 0 0,
  mkRef 89 0 4 150 0 0 0,
  mkRef 89 0 4 154 0 0 0,
  mkRef 89 0 4 155 0 0 0,
  mkRef 89 0 5 148 0 0 0,
  mkRef 89 0 5 154 0 0 0,
  mkRef 89 0 5 155 0 0 0,
  mkRef 91 0 2 264 0 0 0,
  mkRef 91 0 2 265 0 1 0,
  mkRef 91 0 2 267 0 1 0,
  mkRef 91 2 1 109 3 1 2,
  mkRef 91 2 1 132 7 0 0,
  mkRef 91 2 1 133 2 5 0,
  mkRef 92 0 1 133 0 3 0,
  mkRef 92 0 7 133 2 2 0,
  mkRef 92 5 2 92 2 0 0,
  mkRef 92 6 1 23 0 0 0,
  mkRef 92 6 1 24 0 0 0,
  mkRef 92 6 1 25 0 0 0,
  mkRef 92 7 1 92 2 1 0,
  mkRef 92 7 1 92 4 0 0,
  mkRef 92 7 1 92 5 2 0,
  mkRef 92 7 1 92 2 3 0,
  mkRef 92 9 1 23 0 0 0,
  mkRef 92 9 1 24 0 0 0,
  mkRef 92 9 1 25 0 0 0,
  mkRef 94 0 1 256 0 3 0,
  mkRef 104 0 3 106 0 1 0,
  mkRef 104 0 3 107 0 1 1,
  mkRef 106 0 2 104 0 1 0,
  mkRef 106 0 2 103 0 2 0,
  mkRef 107 0 1 109 2 0 0,
  mkRef 107 0 1 103 0 0 0,
  mkRef 107 0 1 104 0 2 0,
  mkRef 107 0 1 104 0 3 0,
  mkRef 109 4 1 109 2 1 0,
  mkRef 109 4 1 132 11 1 0,
  mkRef 109 4 1 109 2 1 0,
  mkRef 110 0 1 109 2 0 0,
  mkRef 110 0 1 107 0 1 0,
  mkRef 110 0 1 108 0 0 0,
  mkRef 110 0 1 108 0 0 0,
  mkRef 111 0 1 109 0 0 0,
  mkRef 111 0 1 109 2 1 0,
  mkRef 112 0 1 110 0 3 0,
  mkRef 113 0 1 111 0 0 0,
  mkRef 116 0 1 327 0 1 0,
  mkRef 116 0 1 380 0 2 0,
  mkRef 116 0 1 318 0 1 0,
  mkRef 116 0 1 357 0 0 0,
  mkRef 116 0 1 367 0 2 0,
  mkRef 116 0 1 378 0 1 0,
  mkRef 116 0 1 381 7 1 0,
  mkRef 128 0 2 255 0 0 0,
  mkRef 128 0 2 374 0 2 0,
  mkRef 128 0 2 255 0 1 0,
  mkRef 132 2 1 163 0 1 0,
  mkRef 132 4 1 231 0 0 0,
  mkRef 132 5 2 16 0 1 0,
  mkRef 132 5 2 21 0 0 0,
  mkRef 132 5 2 22 0 0 0,
  mkRef 132 6 1 132 4 1 1,
  mkRef 132 6 2 132 4 1 2,
  mkRef 132 6 3 132 4 1 2,
  mkRef 132 6 4 132 4 1 0,
  mkRef 132 6 4 132 13 0 0,
  mkRef 132 6 6 180 0 1 0,
  mkRef 132 6 6 132 4 1 0,
  mkRef 132 6 6 184 0 1 0,
  mkRef 132 6 6 132 4 1 1,
  mkRef 132 6 6 213 0 0 0,
  mkRef 132 6 6 231 3 2 0,
  mkRef 132 6 6 132 4 1 1,
  mkRef 132 7 1 91 0 0 0,
  mkRef 132 7 1 132 4 1 0,
  mkRef 132 7 1 133 0 3 0,
  mkRef 132 7 1 91 2 0 0,
  mkRef 132 7 1 132 4 1 0,
  mkRef 132 7 1 133 0 3 0,
  mkRef 132 7 1 91 3 0 0,
  mkRef 132 7 1 132 4 1 0,
  mkRef 132 7 1 91 0 1 0,
  mkRef 132 7 1 91 2 1 0,
  mkRef 132 7 1 91 0 3 0,
  mkRef 132 7 1 91 2 2 0,
  mkRef 132 7 1 91 3 0 0,
  mkRef 132 7 1 91 0 4 0,
  mkRef 132 8 1 132 4 1 0,
  mkRef 132 9 1 132 4 1 0,
  mkRef 132 11 1 54 0 1 0,
  mkRef 132 11 2 109 2 1 0,
  mkRef 132 12 1 92 0 1 0,
  mkRef 132 12 1 133 0 2 0,
  mkRef 132 12 1 133 2 2 0,
  mkRef 132 13 1 92 0 1 0,
  mkRef 132 13 1 133 2 2 0,
  mkRef 132 13 1 133 3 1 0,
  mkRef 133 0 3 132 4 1 0,
  mkRef 133 2 5 132 4 1 0,
  mkRef 133 3 1 100 0 0 0,
  mkRef 133 4 1 133 2 2 0,
  mkRef 133 4 2 133 2 1 0,
  mkRef 133 4 4 133 2 2 0,
  mkRef 137 0 1 134 0 2 0,
  mkRef 138 0 2 137 0 0 0,
  mkRef 144 0 1 30 0 3 0,
  mkRef 144 0 2 30 0 3 0,
  mkRef 145 0 1 11 0 0 0,
  mkRef 145 0 2 6 0 1 0,
  mkRef 145 0 4 143 0 2 0,
  mkRef 146 0 1 11 0 0 0,
  mkRef 146 0 2 6 0 1 0,
  mkRef 147 0 1 143 0 2 0,
  mkRef 147 0 1 144 0 3 0,
  mkRef 147 0 1 145 0 4 0,
  mkRef 151 0 3 132 13 0 0,
  mkRef 156 2 1 147 3 1 0,
  mkRef 157 2 1 147 3 3 0,
  mkRef 157 2 1 156 2 0 0,
  mkRef 157 2 1 170 0 5 0,
  mkRef 160 2 3 71 0 4 0,
  mkRef 161 0 3 91 2 1 0,
  mkRef 163 0 1 196 0 0 0,
  mkRef 163 0 1 197 0 0 0,
  mkRef 166 0 1 162 0 1 0,
  mkRef 170 0 2 231 0 0 0,
  mkRef 170 0 2 231 2 1 0,
  mkRef 170 0 2 186 0 2 0,
  mkRef 170 0 2 205 0 3 0,
  mkRef 170 0 2 278 0 2 0,
  mkRef 170 0 2 215 0 4 0,
  mkRef 170 0 2 278 0 2 0,
  mkRef 170 0 2 218 0 3 0,
  mkRef 170 0 5 148 0 0 0,
  mkRef 170 0 5 149 0 0 0,
  mkRef 170 0 5 150 0 0 0,
  mkRef 170 0 5 151 0 0 0,
  mkRef 170 0 5 152 0 1 0,
  mkRef 170 0 5 153 0 0 0,
  mkRef 170 0 5 154 0 0 0,
  mkRef 170 0 5 155 0 0 0,
  mkRef 170 0 5 156 0 0 0,
  mkRef 170 0 5 157 0 0 0,
  mkRef 170 0 5 158 0 0 0,
  mkRef 170 0 5 159 0 0 0,
  mkRef 170 0 5 162 0 0 0,
  mkRef 170 0 5 165 0 0 0,
  mkRef 170 0 5 166 0 0 0,
  mkRef 171 0 2 150 0 0 0,
  mkRef 171 0 2 157 2 0 0,
  mkRef 171 0 3 186 0 1 0,
  mkRef 171 0 3 231 0 0 0,
  mkRef 171 0 3 229 0 2 0,
  mkRef 171 0 3 231 0 0 0,
  mkRef 174 0 1 167 0 0 0,
  mkRef 176 0 1 162 0 1 0,
  mkRef 176 0 3 149 0 0 0,
  mkRef 176 0 3 150 0 0 0,
  mkRef 176 0 3 165 0 2 0,
  mkRef 176 2 2 150 0 0 0,
  mkRef 178 0 1 176 0 3 0,
  mkRef 178 0 1 165 0 2 0,
  mkRef 197 0 1 191 0 1 0,
  mkRef 199 0 1 197 0 1 1,
  mkRef 200 0 1 192 0 0 0,
  mkRef 200 0 1 193 0 0 0,
  mkRef 201 0 3 196 0 0 0,
  mkRef 201 0 4 196 0 0 0,
  mkRef 201 0 5 198 0 0 0,
  mkRef 201 0 5 199 0 0 0,
  mkRef 201 0 5 192 0 0 0,
  mkRef 201 0 5 193 0 0 0,
  mkRef 206 0 1 202 0 3 0,
  mkRef 210 0 1 195 0 0 0,
  mkRef 210 0 1 201 0 2 0,
  mkRef 210 0 1 202 0 0 0,
  mkRef 210 0 1 203 0 0 0,
  mkRef 210 0 1 204 0 0 0,
  mkRef 210 0 1 206 0 0 0,
  mkRef 212 0 2 196 0 0 0,
  mkRef 212 0 2 201 0 4 0,
  mkRef 215 4 1 215 2 4 0,
  mkRef 216 0 1 191 0 0 0,
  mkRef 216 0 1 197 0 0 0,
  mkRef 216 0 1 198 0 0 0,
  mkRef 216 0 1 199 0 0 0,
  mkRef 216 0 1 201 0 1 0,
  mkRef 216 0 1 192 0 0 0,
  mkRef 216 0 1 193 0 0 0,
  mkRef 220 0 1 196 0 0 0,
  mkRef 220 0 1 197 0 1 2,
  mkRef 223 0 3 220 0 0 4,
  mkRef 223 0 4 220 0 0 4,
  mkRef 223 0 5 220 0 0 4,
  mkRef 223 0 6 220 0 0 4,
  mkRef 226 0 1 219 0 0 0,
  mkRef 227 0 2 132 13 0 0,
  mkRef 229 0 2 219 0 0 0,
  mkRef 229 0 2 223 0 0 0,
  mkRef 229 0 2 224 0 1 0,
  mkRef 229 0 2 226 0 0 0,
  mkRef 229 0 2 227 0 1 0,
  mkRef 229 0 5 223 0 1 0,
  mkRef 231 3 1 220 0 0 0,
  mkRef 231 3 1 221 0 0 0,
  mkRef 231 3 1 222 0 0 0,
  mkRef 231 3 1 223 0 0 0,
  mkRef 231 3 1 224 0 0 0,
  mkRef 231 3 1 225 0 0 0,
  mkRef 231 3 1 226 0 0 0,
  mkRef 231 3 1 227 0 0 0,
  mkRef 231 3 1 228 0 0 0,
  mkRef 231 3 1 230 0 0 0,
  mkRef 231 3 1 220 0 0 0,
  mkRef 231 3 1 221 0 1 3,
  mkRef 231 3 1 222 0 0 0,
  mkRef 231 3 1 223 0 1 0,
  mkRef 231 3 1 226 0 0 0,
  mkRef 231 3 1 220 0 0 1,
  mkRef 231 3 1 221 0 0 0,
  mkRef 231 3 1 222 0 0 0,
  mkRef 231 3 1 223 0 0 0,
  mkRef 231 3 1 224 0 0 0,
  mkRef 231 3 1 225 0 0 0,
  mkRef 231 3 1 224 0 1 0,
  mkRef 231 3 1 226 0 0 0,
  mkRef 231 3 1 219 0 0 0,
  mkRef 231 3 1 231 2 1 0,
  mkRef 231 3 1 227 0 0 0,
  mkRef 231 3 1 228 0 2 0,
  mkRef 231 3 2 223 0 1 0,
  mkRef 231 3 2 226 0 0 0,
  mkRef 232 0 1 219 0 0 0,
  mkRef 232 0 1 223 0 0 0,
  mkRef 232 0 1 224 0 0 0,
  mkRef 232 0 1 226 0 0 0,
  mkRef 232 0 1 227 0 1 0,
  mkRef 232 0 2 223 0 1 0,
  mkRef 239 0 1 235 0 1 0,
  mkRef 255 0 1 253 0 2 0,
  mkRef 255 0 1 285 0 0 0,
  mkRef 255 0 1 355 0 2 0,
  mkRef 255 0 1 357 0 0 0,
  mkRef 255 0 1 378 0 1 0,
  mkRef 255 0 1 381 7 1 0,
  mkRef 255 0 1 160 0 2 0,
  mkRef 255 0 1 261 0 5 0,
  mkRef 255 0 1 285 0 0 0,
  mkRef 255 0 1 357 0 0 0,
  mkRef 255 0 1 378 0 1 0,
  mkRef 255 0 2 109 2 0 0,
  mkRef 256 0 3 94 0 2 0,
  mkRef 256 0 3 109 0 0 0,
  mkRef 256 0 3 109 2 0 0,
  mkRef 258 0 2 61 0 0 0,
  mkRef 258 0 2 62 0 0 0,
  mkRef 258 0 2 63 0 0 0,
  mkRef 258 0 2 64 0 0 0,
  mkRef 258 0 2 65 0 0 0,
  mkRef 258 0 2 66 0 0 0,
  mkRef 259 0 6 76 0 0 0,
  mkRef 259 0 6 77 0 0 0,
  mkRef 259 0 6 79 0 0 0,
  mkRef 259 0 6 80 0 0 0,
  mkRef 267 0 2 255 0 2 0,
  mkRef 269 2 1 6 0 1 0,
  mkRef 269 2 1 20 2 1 0,
  mkRef 274 0 1 22 0 0 0,
  mkRef 275 0 4 264 0 0 0,
  mkRef 275 0 4 265 0 0 0,
  mkRef 276 0 3 91 2 1 0,
  mkRef 277 0 1 158 0 0 0,
  mkRef 278 0 2 205 0 2 0,
  mkRef 278 0 2 215 0 2 0,
  mkRef 280 0 1 252 0 1 0,
  mkRef 281 0 2 11 0 2 0,
  mkRef 285 0 1 254 0 2 0,
  mkRef 288 0 1 137 0 0 0,
  mkRef 288 0 1 286 0 2 0,
  mkRef 288 0 1 137 2 0 0,
  mkRef 289 0 2 137 0 0 0,
  mkRef 292 0 2 261 0 3 0,
  mkRef 292 0 2 262 0 1 0,
  mkRef 292 0 2 263 0 0 0,
  mkRef 297 0 1 269 0 0 0,
  mkRef 298 0 2 167 0 0 0,
  mkRef 298 0 2 178 0 0 0,
  mkRef 299 0 1 11 0 0 0,
  mkRef 299 0 2 6 0 1 0,
  mkRef 303 0 5 189 0 0 0,
  mkRef 310 0 1 259 0 2 0,
  mkRef 310 2 1 6 0 1 0,
  mkRef 310 2 1 20 2 1 0,
  mkRef 311 0 2 281 0 1 0,
  mkRef 312 0 2 34 0 2 0,
  mkRef 312 0 2 59 0 0 0,
  mkRef 312 0 2 6 0 1 0,
  mkRef 314 0 2 288 0 0 0,
  mkRef 314 0 2 289 0 2 0,
  mkRef 317 0 2 312 0 1 0,
  mkRef 318 0 2 312 0 1 0,
  mkRef 318 0 4 320 0 0 0,
  mkRef 318 0 5 313 0 0 0,
  mkRef 318 0 5 314 0 0 0,
  mkRef 318 0 5 315 0 0 0,
  mkRef 318 0 5 316 0 1 0,
  mkRef 321 0 2 311 0 2 0,
  mkRef 325 0 1 312 0 1 0,
  mkRef 325 0 2 312 0 1 0,
  mkRef 327 0 2 321 0 1 0,
  mkRef 327 0 2 311 0 2 0,
  mkRef 336 0 3 327 0 1 0,
  mkRef 336 0 3 334 0 2 0,
  mkRef 337 0 1 330 0 0 0,
  mkRef 337 0 6 313 0 0 0,
  mkRef 337 0 6 315 0 0 0,
  mkRef 337 0 6 318 0 3 0,
  mkRef 342 0 3 338 0 1 3,
  mkRef 347 0 1 345 0 1 0,
  mkRef 349 0 2 338 0 0 0,
  mkRef 352 0 2 231 3 1 0,
  mkRef 352 0 2 223 0 0 0,
  mkRef 352 0 2 226 0 0 0,
  mkRef 352 0 4 186 0 1 0,
  mkRef 355 0 2 147 0 0 0,
  mkRef 357 0 1 254 0 2 0,
  mkRef 360 0 3 261 0 3 0,
  mkRef 360 0 3 262 0 1 0,
  mkRef 360 0 3 263 0 0 0,
  mkRef 363 0 2 258 0 4 0,
  mkRef 365 0 1 275 0 2 0,
  mkRef 366 0 1 395 0 0 0,
  mkRef 366 0 1 398 0 1 0,
  mkRef 366 0 2 391 0 1 0,
  mkRef 367 0 2 350 0 2 0,
  mkRef 367 0 2 351 0 0 0,
  mkRef 373 0 3 368 0 1 0,
  mkRef 373 0 3 368 0 3 0,
  mkRef 374 0 2 254 0 2 0,
  mkRef 374 0 2 255 0 0 0,
  mkRef 376 0 2 76 0 0 0,
  mkRef 376 0 2 77 0 0 0,
  mkRef 376 0 2 79 0 0 0,
  mkRef 376 0 2 80 0 0 0,
  mkRef 378 0 1 254 0 2 0,
  mkRef 378 0 1 374 0 2 0,
  mkRef 378 0 2 358 0 0 0,
  mkRef 378 0 2 359 0 0 0,
  mkRef 378 0 2 360 0 0 0,
  mkRef 379 0 2 362 0 0 0,
  mkRef 379 0 2 363 0 0 0,
  mkRef 379 0 2 369 0 0 0,
  mkRef 379 0 2 372 0 2 0,
  mkRef 379 0 2 375 0 0 0,
  mkRef 380 0 1 378 0 2 0,
  mkRef 380 0 1 359 0 0 0,
  mkRef 380 0 2 327 0 0 0,
  mkRef 381 0 1 368 0 3 0,
  mkRef 381 0 3 189 0 0 0,
  mkRef 381 3 6 93 0 3 0,
  mkRef 381 5 1 381 3 4 0,
  mkRef 381 7 2 358 0 0 0,
  mkRef 381 7 2 359 0 0 0,
  mkRef 381 7 2 360 0 0 0,
  mkRef 381 7 2 364 0 0 0,
  mkRef 381 8 4 362 0 0 0,
  mkRef 381 8 4 363 0 0 0,
  mkRef 385 0 1 382 0 0 0,
  mkRef 385 0 1 383 0 0 0,
  mkRef 387 0 1 382 0 0 0,
  mkRef 389 0 1 74 0 1 0,
  mkRef 389 0 2 74 0 1 0,
  mkRef 391 0 3 385 0 2 0,
  mkRef 391 0 5 260 0 0 0,
  mkRef 391 0 5 388 0 2 0,
  mkRef 397 0 1 399 0 0 0,
  mkRef 397 0 1 383 0 0 0,
  mkRef 398 0 1 383 0 0 0,
  mkRef 398 0 2 383 0 1 0,
  mkRef 399 0 1 109 3 0 0,
  mkRef 399 0 1 109 2 1 0,
  mkRef 403 0 1 327 0 1 0,
  mkRef 403 0 1 380 0 2 0,
  mkRef 403 0 1 117 0 1 0,
  mkRef 404 0 1 327 0 1 0,
  mkRef 405 0 2 76 0 0 0,
  mkRef 405 0 2 77 0 0 0,
  mkRef 405 0 2 79 0 0 0,
  mkRef 405 0 2 80 0 0 0,
]

def danglingRefs : List Ref := [
]

def refOk (r : Ref) : Bool := refOkIn articles paraCounts itemCounts r

def allRefsOk : Bool := refs.all refOk

theorem all_refs_ok : allRefsOk = true := by native_decide
theorem dangling_refs_not_ok : danglingRefs.all (fun r => !(refOk r)) = true := by native_decide
theorem refs_count : refs.length = 471 := by native_decide
theorem dangling_refs_count : danglingRefs.length = 0 := by native_decide
theorem articles_count : articles.length = 475 := by native_decide

def relativeRefs : List Ref := [
  mkRef 3 2 2 3 2 1 0,
  mkRef 3 4 3 3 3 0 0,
  mkRef 3 7 2 3 7 1 0,
  mkRef 3 7 3 3 7 2 0,
  mkRef 3 10 1 3 9 0 0,
  mkRef 4 0 3 4 0 2 0,
  mkRef 4 0 5 4 0 4 0,
  mkRef 6 0 2 6 0 1 0,
  mkRef 6 2 1 6 0 1 1,
  mkRef 6 2 1 6 0 1 2,
  mkRef 7 0 1 6 2 0 0,
  mkRef 8 0 2 8 0 1 0,
  mkRef 11 0 2 11 0 1 0,
  mkRef 11 0 3 11 0 2 0,
  mkRef 13 0 2 13 0 1 0,
  mkRef 16 0 2 16 0 1 0,
  mkRef 20 0 2 19 0 1 0,
  mkRef 20 0 2 20 0 1 0,
  mkRef 20 0 2 19 0 1 0,
  mkRef 20 2 1 6 0 1 0,
  mkRef 23 0 2 23 0 1 0,
  mkRef 25 0 2 25 0 1 0,
  mkRef 30 0 1 29 0 0 0,
  mkRef 30 0 2 30 0 1 0,
  mkRef 30 0 4 30 0 3 0,
  mkRef 36 0 2 36 0 1 0,
  mkRef 40 0 2 40 0 1 0,
  mkRef 41 0 2 41 0 1 0,
  mkRef 44 0 2 44 0 1 0,
  mkRef 45 0 5 44 0 1 0,
  mkRef 45 0 5 44 0 2 0,
  mkRef 46 0 1 45 0 1 0,
  mkRef 46 0 1 45 0 2 0,
  mkRef 47 0 2 47 0 1 0,
  mkRef 47 0 3 47 0 2 0,
  mkRef 47 0 4 47 0 1 0,
  mkRef 47 0 4 47 0 1 0,
  mkRef 48 0 1 47 0 1 0,
  mkRef 49 0 2 49 0 1 0,
  mkRef 50 0 2 50 0 1 0,
  mkRef 51 0 1 50 0 0 0,
  mkRef 52 0 2 52 0 1 0,
  mkRef 54 0 2 54 0 1 0,
  mkRef 56 0 2 56 0 1 0,
  mkRef 58 0 3 58 0 2 0,
  mkRef 60 0 2 60 0 1 0,
  mkRef 65 0 2 65 0 1 0,
  mkRef 66 0 1 65 0 0 0,
  mkRef 69 0 2 69 0 1 0,
  mkRef 69 0 3 69 0 2 0,
  mkRef 70 0 1 69 0 2 0,
  mkRef 71 0 2 71 0 1 0,
  mkRef 71 0 5 71 0 4 0,
  mkRef 71 0 6 71 0 5 0,
  mkRef 72 0 1 71 0 2 0,
  mkRef 73 0 2 73 0 1 0,
  mkRef 73 0 2 71 0 2 0,
  mkRef 73 0 2 73 0 1 0,
  mkRef 73 0 2 71 0 3 0,
  mkRef 73 0 2 73 0 1 0,
  mkRef 73 0 2 71 0 5 0,
  mkRef 73 0 2 71 0 2 0,
  mkRef 74 0 1 73 0 1 0,
  mkRef 74 0 2 74 0 1 0,
  mkRef 74 0 3 74 0 2 0,
  mkRef 75 0 2 75 0 1 0,
  mkRef 76 0 1 77 0 0 0,
  mkRef 77 0 1 76 0 0 0,
  mkRef 79 0 2 79 0 1 0,
  mkRef 81 0 1 80 0 0 0,
  mkRef 87 0 2 87 0 1 0,
  mkRef 89 0 3 89 0 2 0,
  mkRef 89 0 3 89 0 2 0,
  mkRef 89 0 5 89 0 4 0,
  mkRef 91 0 1 91 2 1 0,
  mkRef 91 0 2 91 0 1 0,
  mkRef 91 0 4 91 0 3 0,
  mkRef 91 2 1 91 3 0 0,
  mkRef 91 2 4 91 0 2 0,
  mkRef 92 0 2 92 0 1 0,
  mkRef 92 0 3 92 0 1 0,
  mkRef 92 0 4 92 0 3 0,
  mkRef 92 0 6 92 0 1 1,
  mkRef 92 0 7 92 0 6 0,
  mkRef 92 0 7 92 0 6 0,
  mkRef 92 0 8 92 0 1 0,
  mkRef 92 0 9 92 0 1 2,
  mkRef 92 0 10 92 0 9 0,
  mkRef 92 2 2 92 2 1 0,
  mkRef 92 3 1 92 2 1 0,
  mkRef 92 3 1 92 2 1 0,
  mkRef 92 3 1 92 2 1 0,
  mkRef 92 6 1 25 0 2 0,
  mkRef 92 7 1 92 2 0 0,
  mkRef 92 9 1 92 8 0 0,
  mkRef 92 9 2 92 8 0 0,
  mkRef 93 0 4 93 0 3 0,
  mkRef 97 0 2 97 0 1 0,
  mkRef 97 0 2 96 0 1 0,
  mkRef 100 0 2 100 0 1 0,
  mkRef 100 0 2 100 0 1 0,
  mkRef 100 0 2 100 0 1 0,
  mkRef 103 0 2 103 0 1 0,
  mkRef 103 0 2 104 0 1 0,
  mkRef 104 0 2 104 0 1 0,
  mkRef 104 0 2 103 0 0 0,
  mkRef 104 0 3 103 0 0 0,
  mkRef 104 0 3 103 0 0 0,
  mkRef 104 0 3 105 0 0 0,
  mkRef 104 0 3 106 0 1 0,
  mkRef 105 0 1 104 0 1 0,
  mkRef 105 0 1 104 0 1 0,
  mkRef 107 0 1 106 0 0 0,
  mkRef 107 0 1 103 0 1 0,
  mkRef 107 0 1 104 0 2 0,
  mkRef 107 0 1 104 0 3 0,
  mkRef 107 0 2 107 0 1 2,
  mkRef 107 0 2 107 0 1 2,
  mkRef 109 2 1 109 0 0 0,
  mkRef 109 2 1 109 3 1 1,
  mkRef 109 2 1 109 3 1 2,
  mkRef 109 2 2 109 2 1 0,
  mkRef 109 2 2 109 2 1 0,
  mkRef 109 2 3 109 2 2 0,
  mkRef 109 3 1 109 2 1 0,
  mkRef 109 3 1 109 2 1 0,
  mkRef 109 3 2 109 3 1 1,
  mkRef 109 3 2 109 3 1 2,
  mkRef 109 3 2 109 3 1 3,
  mkRef 109 4 1 109 2 1 0,
  mkRef 109 4 1 109 2 1 0,
  mkRef 109 4 2 109 4 1 0,
  mkRef 109 4 2 109 3 0 0,
  mkRef 109 4 2 109 3 1 3,
  mkRef 110 0 2 110 0 1 0,
  mkRef 111 0 1 109 2 1 0,
  mkRef 112 0 1 111 0 0 0,
  mkRef 112 0 1 111 0 0 0,
  mkRef 112 0 2 112 0 1 0,
  mkRef 115 0 2 115 0 1 0,
  mkRef 116 0 2 116 0 1 0,
  mkRef 116 0 2 116 0 1 0,
  mkRef 116 0 2 116 0 1 0,
  mkRef 117 0 2 117 0 1 0,
  mkRef 124 0 2 124 0 1 0,
  mkRef 125 0 3 125 0 2 0,
  mkRef 131 0 2 131 0 1 0,
  mkRef 132 2 2 132 2 1 2,
  mkRef 132 2 2 132 2 1 3,
  mkRef 132 2 4 132 2 1 0,
  mkRef 132 2 6 132 2 1 0,
  mkRef 132 2 6 132 2 1 0,
  mkRef 132 3 1 132 2 3 0,
  mkRef 132 3 2 132 2 1 0,
  mkRef 132 3 2 132 3 1 0,
  mkRef 132 3 2 132 2 4 0,
  mkRef 132 4 1 132 3 1 0,
  mkRef 132 4 1 132 5 1 2,
  mkRef 132 4 2 132 4 1 0,
  mkRef 132 4 4 132 4 1 0,
  mkRef 132 5 1 132 4 1 1,
  mkRef 132 5 1 132 4 1 2,
  mkRef 132 5 1 132 4 1 3,
  mkRef 132 5 1 132 4 1 4,
  mkRef 132 5 2 132 4 1 0,
  mkRef 132 6 2 132 4 1 4,
  mkRef 132 6 2 132 4 1 3,
  mkRef 132 6 3 132 4 1 4,
  mkRef 132 6 3 132 6 2 0,
  mkRef 132 6 3 132 6 2 0,
  mkRef 132 6 5 132 7 0 0,
  mkRef 132 6 5 132 6 4 0,
  mkRef 132 10 2 132 10 1 0,
  mkRef 132 10 6 132 10 5 0,
  mkRef 132 11 1 132 10 1 0,
  mkRef 132 11 2 132 11 1 0,
  mkRef 132 11 3 132 11 1 0,
  mkRef 132 12 1 132 11 1 0,
  mkRef 132 12 1 92 0 1 2,
  mkRef 132 12 1 92 0 1 0,
  mkRef 132 12 1 92 0 1 0,
  mkRef 132 12 1 133 2 2 0,
  mkRef 132 12 1 133 2 2 0,
  mkRef 132 12 1 133 2 2 0,
  mkRef 132 12 2 132 12 1 0,
  mkRef 132 12 2 132 12 1 0,
  mkRef 132 12 3 132 12 2 0,
  mkRef 132 13 1 132 12 1 0,
  mkRef 132 13 1 92 0 1 2,
  mkRef 132 13 1 133 0 2 0,
  mkRef 132 13 1 133 2 2 0,
  mkRef 133 0 2 133 0 1 0,
  mkRef 133 0 2 133 0 1 0,
  mkRef 133 0 2 133 2 2 0,
  mkRef 133 0 3 133 0 2 0,
  mkRef 133 0 3 133 2 0 0,
  mkRef 133 2 2 133 2 1 0,
  mkRef 133 2 3 133 2 2 0,
  mkRef 133 2 6 133 2 5 0,
  mkRef 133 3 2 133 2 5 0,
  mkRef 133 3 2 133 3 1 0,
  mkRef 133 4 1 133 3 1 0,
  mkRef 133 4 2 133 3 1 0,
  mkRef 133 4 3 133 4 2 0,
  mkRef 133 4 4 133 3 0 0,
  mkRef 137 0 2 137 0 1 0,
  mkRef 137 0 3 137 0 2 0,
  mkRef 137 2 2 137 2 1 0,
  mkRef 137 2 4 137 2 3 0,
  mkRef 137 2 6 137 2 5 0,
  mkRef 137 2 7 137 2 6 0,
  mkRef 137 2 8 137 2 7 0,
  mkRef 137 2 9 137 2 8 0,
  mkRef 141 0 2 141 0 1 0,
  mkRef 143 0 3 143 0 2 0,
  mkRef 144 0 3 143 0 1 0,
  mkRef 145 0 2 145 0 1 0,
  mkRef 145 0 2 145 0 1 0,
  mkRef 145 0 2 6 0 1 0,
  mkRef 145 0 2 145 0 1 0,
  mkRef 145 0 3 145 0 1 0,
  mkRef 146 0 2 6 0 1 0,
  mkRef 146 0 2 146 0 1 1,
  mkRef 147 3 2 147 3 1 0,
  mkRef 147 3 3 147 3 2 0,
  mkRef 149 0 2 149 0 1 0,
  mkRef 150 0 1 149 0 1 0,
  mkRef 151 0 2 151 0 1 0,
  mkRef 151 0 3 151 0 2 0,
  mkRef 155 0 2 155 0 1 0,
  mkRef 157 0 2 157 0 1 0,
  mkRef 160 0 2 160 0 1 0,
  mkRef 160 0 3 160 0 2 0,
  mkRef 160 2 1 160 0 2 0,
  mkRef 160 2 2 160 2 1 0,
  mkRef 160 2 3 160 2 1 0,
  mkRef 161 0 3 91 2 2 0,
  mkRef 162 0 2 162 0 1 0,
  mkRef 163 0 2 163 0 1 0,
  mkRef 163 0 3 163 0 1 0,
  mkRef 170 0 4 170 0 3 0,
  mkRef 170 0 4 170 0 3 0,
  mkRef 171 0 2 170 0 2 0,
  mkRef 171 0 2 170 0 5 0,
  mkRef 171 0 2 170 0 5 0,
  mkRef 176 2 2 176 0 0 0,
  mkRef 176 2 2 176 0 3 0,
  mkRef 178 0 1 177 0 0 0,
  mkRef 185 0 2 185 0 1 0,
  mkRef 186 0 2 186 0 1 0,
  mkRef 187 0 2 187 0 1 0,
  mkRef 187 0 4 187 0 3 0,
  mkRef 191 0 2 191 0 1 0,
  mkRef 192 0 2 192 0 1 0,
  mkRef 193 0 2 193 0 1 0,
  mkRef 194 0 2 194 0 1 0,
  mkRef 197 0 2 197 0 1 0,
  mkRef 199 0 2 199 0 1 0,
  mkRef 202 0 2 202 0 1 0,
  mkRef 202 0 3 202 0 2 0,
  mkRef 203 2 2 203 2 1 0,
  mkRef 203 3 1 204 0 0 2,
  mkRef 203 3 1 204 0 0 0,
  mkRef 203 3 3 203 2 3 0,
  mkRef 205 0 2 205 0 1 0,
  mkRef 205 0 2 205 0 1 0,
  mkRef 205 0 3 205 0 2 0,
  mkRef 205 0 3 205 0 2 0,
  mkRef 209 0 2 209 0 1 0,
  mkRef 209 0 3 209 0 1 0,
  mkRef 212 0 2 201 0 2 0,
  mkRef 215 0 2 215 0 1 0,
  mkRef 215 0 2 215 0 1 0,
  mkRef 215 0 2 215 0 1 0,
  mkRef 215 0 4 215 0 2 0,
  mkRef 215 2 2 215 2 1 0,
  mkRef 215 2 3 215 2 2 0,
  mkRef 215 2 4 215 2 3 0,
  mkRef 218 0 2 218 0 1 0,
  mkRef 218 0 3 218 0 1 0,
  mkRef 220 0 1 196 0 0 0,
  mkRef 220 0 1 197 0 1 3,
  mkRef 221 0 2 220 0 0 4,
  mkRef 222 0 1 221 0 1 1,
  mkRef 222 0 1 221 0 1 1,
  mkRef 222 0 2 222 0 1 0,
  mkRef 222 0 2 222 0 1 0,
  mkRef 223 0 4 223 0 3 0,
  mkRef 224 0 2 224 0 1 0,
  mkRef 225 0 2 225 0 1 0,
  mkRef 229 0 4 229 0 3 0,
  mkRef 229 0 6 229 0 5 0,
  mkRef 230 0 2 230 0 1 0,
  mkRef 230 0 3 230 0 1 0,
  mkRef 231 2 2 231 2 1 0,
  mkRef 231 3 1 228 0 4 0,
  mkRef 231 3 1 231 2 1 0,
  mkRef 231 3 1 220 0 0 2,
  mkRef 231 3 1 220 0 0 4,
  mkRef 231 3 1 223 0 1 0,
  mkRef 231 3 1 224 0 1 0,
  mkRef 231 3 1 225 0 1 0,
  mkRef 231 3 1 226 0 0 0,
  mkRef 231 3 1 228 0 3 0,
  mkRef 231 3 2 231 3 1 0,
  mkRef 231 3 2 231 3 1 0,
  mkRef 232 0 2 232 0 1 0,
  mkRef 232 0 3 232 0 2 0,
  mkRef 235 0 3 235 0 2 0,
  mkRef 243 0 3 243 0 2 0,
  mkRef 252 0 2 252 0 1 0,
  mkRef 253 0 1 252 0 1 0,
  mkRef 253 0 2 253 0 1 0,
  mkRef 254 0 1 253 0 0 0,
  mkRef 254 0 2 254 0 1 0,
  mkRef 255 0 1 254 0 2 0,
  mkRef 255 0 2 255 0 1 0,
  mkRef 256 0 3 256 0 2 0,
  mkRef 256 0 3 109 0 0 0,
  mkRef 256 0 3 109 2 1 0,
  mkRef 257 0 2 257 0 1 0,
  mkRef 258 0 3 258 0 2 0,
  mkRef 259 0 4 259 0 3 0,
  mkRef 260 0 3 260 0 2 0,
  mkRef 261 0 4 261 0 3 0,
  mkRef 261 0 5 261 0 4 0,
  mkRef 261 0 6 261 0 5 0,
  mkRef 265 0 2 265 0 1 0,
  mkRef 265 0 2 265 0 1 0,
  mkRef 265 0 4 265 0 3 0,
  mkRef 267 0 2 267 0 1 0,
  mkRef 267 2 1 267 0 1 0,
  mkRef 267 2 2 267 2 1 0,
  mkRef 269 0 1 268 0 0 0,
  mkRef 269 0 2 269 0 1 0,
  mkRef 269 2 2 269 0 2 0,
  mkRef 269 2 2 269 2 1 0,
  mkRef 274 0 2 274 0 1 0,
  mkRef 275 0 2 275 0 1 0,
  mkRef 275 2 2 275 2 1 0,
  mkRef 275 2 4 275 2 3 0,
  mkRef 276 0 2 276 0 1 0,
  mkRef 276 0 3 276 0 2 0,
  mkRef 276 0 3 276 0 2 0,
  mkRef 276 0 3 91 2 2 0,
  mkRef 278 0 2 278 0 1 0,
  mkRef 278 0 2 278 0 1 0,
  mkRef 279 0 4 279 0 3 0,
  mkRef 279 0 4 279 0 3 0,
  mkRef 280 0 1 252 0 1 2,
  mkRef 280 0 1 252 0 1 3,
  mkRef 281 0 2 281 0 1 0,
  mkRef 287 0 2 287 0 1 0,
  mkRef 291 0 2 291 0 1 0,
  mkRef 295 0 1 294 0 0 0,
  mkRef 298 0 2 178 0 0 0,
  mkRef 299 0 2 299 0 1 0,
  mkRef 299 0 2 6 0 1 0,
  mkRef 299 0 2 299 0 1 0,
  mkRef 301 0 2 301 0 1 0,
  mkRef 301 0 2 301 0 1 0,
  mkRef 303 0 1 302 0 1 0,
  mkRef 303 0 2 303 0 1 0,
  mkRef 308 0 1 307 0 0 0,
  mkRef 312 0 2 6 0 1 0,
  mkRef 314 0 2 313 0 0 0,
  mkRef 316 0 1 315 0 1 0,
  mkRef 316 0 1 315 0 2 0,
  mkRef 316 0 2 316 0 1 0,
  mkRef 317 0 1 316 0 1 0,
  mkRef 318 0 2 318 0 1 0,
  mkRef 318 0 4 318 0 3 0,
  mkRef 325 0 1 326 0 0 0,
  mkRef 325 0 2 326 0 0 0,
  mkRef 325 0 4 325 0 3 0,
  mkRef 327 0 2 327 0 1 0,
  mkRef 329 0 2 329 0 1 0,
  mkRef 329 0 3 329 0 1 0,
  mkRef 331 0 1 330 0 0 0,
  mkRef 336 0 2 336 0 1 0,
  mkRef 337 0 1 336 0 1 0,
  mkRef 337 0 2 337 0 1 0,
  mkRef 337 0 2 337 0 1 0,
  mkRef 337 0 3 337 0 2 0,
  mkRef 337 0 3 336 0 1 0,
  mkRef 337 0 6 336 0 2 0,
  mkRef 337 0 6 318 0 4 0,
  mkRef 337 0 6 336 0 3 0,
  mkRef 338 0 2 338 0 1 4,
  mkRef 339 0 1 338 0 1 0,
  mkRef 339 0 1 338 0 1 4,
  mkRef 339 0 1 338 0 2 0,
  mkRef 342 0 3 338 0 1 10,
  mkRef 345 0 3 345 0 2 0,
  mkRef 346 0 2 346 0 1 0,
  mkRef 347 0 1 346 0 1 0,
  mkRef 348 0 2 348 0 1 0,
  mkRef 348 0 3 348 0 2 0,
  mkRef 349 0 2 348 0 0 0,
  mkRef 349 0 2 349 0 1 0,
  mkRef 352 0 2 231 3 1 0,
  mkRef 353 0 2 353 0 1 0,
  mkRef 353 0 3 353 0 2 0,
  mkRef 354 0 1 353 0 3 0,
  mkRef 355 0 2 355 0 1 0,
  mkRef 355 0 2 355 0 1 0,
  mkRef 356 0 1 355 0 1 0,
  mkRef 362 0 1 361 0 0 0,
  mkRef 362 0 2 362 0 1 0,
  mkRef 362 0 2 361 0 0 0,
  mkRef 365 0 1 275 0 2 0,
  mkRef 366 0 2 366 0 1 0,
  mkRef 367 0 2 366 0 0 0,
  mkRef 368 0 3 368 0 2 0,
  mkRef 370 0 2 370 0 1 0,
  mkRef 373 0 2 373 0 1 0,
  mkRef 373 0 4 373 0 3 0,
  mkRef 374 0 2 374 0 1 0,
  mkRef 375 0 2 375 0 1 0,
  mkRef 376 0 2 376 0 1 0,
  mkRef 378 0 2 378 0 1 0,
  mkRef 379 0 2 379 0 1 0,
  mkRef 380 0 1 379 0 1 0,
  mkRef 380 0 2 380 0 1 0,
  mkRef 381 0 2 381 0 1 0,
  mkRef 381 2 2 381 2 1 0,
  mkRef 381 2 2 381 2 1 0,
  mkRef 381 2 3 381 2 2 0,
  mkRef 381 3 1 381 2 2 0,
  mkRef 381 3 2 381 3 1 0,
  mkRef 381 3 3 381 2 2 0,
  mkRef 381 3 4 381 3 3 0,
  mkRef 381 4 2 381 4 1 0,
  mkRef 381 7 2 381 7 1 0,
  mkRef 381 8 2 381 8 1 0,
  mkRef 385 0 2 385 0 1 0,
  mkRef 385 0 3 385 0 2 0,
  mkRef 385 0 4 385 0 3 0,
  mkRef 387 0 2 387 0 1 0,
  mkRef 388 0 1 387 0 2 0,
  mkRef 389 0 2 389 0 1 0,
  mkRef 391 0 4 391 0 3 0,
  mkRef 394 0 2 394 0 1 0,
  mkRef 397 0 1 398 0 1 0,
  mkRef 397 0 1 383 0 0 0,
  mkRef 398 0 1 397 0 0 0,
  mkRef 398 0 2 398 0 1 0,
  mkRef 398 0 2 398 0 1 0,
  mkRef 398 0 2 383 0 2 1,
  mkRef 398 0 3 398 0 2 0,
  mkRef 399 0 1 109 2 1 0,
  mkRef 403 0 1 404 0 0 0,
  mkRef 403 0 2 403 0 1 0,
  mkRef 404 0 1 403 0 1 0,
  mkRef 404 0 2 404 0 1 0,
  mkRef 405 0 2 405 0 1 0,
]

def relativeDanglingRefs : List Ref := [
]

theorem relative_refs_ok : relativeRefs.all refOk = true := by native_decide
theorem relative_dangling_refs_not_ok : relativeDanglingRefs.all (fun r => !(refOk r)) = true := by native_decide
theorem relative_refs_count : relativeRefs.length = 456 := by native_decide
theorem relative_dangling_refs_count : relativeDanglingRefs.length = 0 := by native_decide

-- 外部参照: 刑事訴訟法 (昭和二十三年法律第百三十一号)
def keisoArticles : List ArticleId := [aid 1 0, aid 2 0, aid 3 0, aid 4 0, aid 5 0, aid 6 0, aid 7 0, aid 8 0, aid 9 0, aid 10 0, aid 11 0, aid 12 0, aid 13 0, aid 14 0, aid 15 0, aid 16 0, aid 17 0, aid 18 0, aid 19 0, aid 20 0, aid 21 0, aid 22 0, aid 23 0, aid 24 0, aid 25 0, aid 26 0, aid 27 0, aid 28 0, aid 29 0, aid 30 0, aid 31 0, aid 31 2, aid 32 0, aid 33 0, aid 34 0, aid 35 0, aid 36 0, aid 36 2, aid 36 3, aid 37 0, aid 37 2, aid 37 3, aid 37 4, aid 37 5, aid 38 0, aid 38 2, aid 38 3, aid 38 4, aid 39 0, aid 40 0, aid 41 0, aid 42 0, aid 43 0, aid 44 0, aid 45 0, aid 46 0, aid 47 0, aid 48 0, aid 49 0, aid 50 0, aid 51 0, aid 52 0, aid 53 0, aid 53 2, aid 54 0, aid 55 0, aid 56 0, aid 57 0, aid 58 0, aid 59 0, aid 60 0, aid 61 0, aid 62 0, aid 63 0, aid 64 0, aid 65 0, aid 66 0, aid 67 0, aid 68 0, aid 69 0, aid 70 0, aid 71 0, aid 72 0, aid 73 0, aid 74 0, aid 75 0, aid 76 0, aid 77 0, aid 78 0, aid 79 0, aid 80 0, aid 81 0, aid 82 0, aid 83 0, aid 84 0, aid 85 0, aid 86 0, aid 87 0, aid 88 0, aid 89 0, aid 90 0, aid 91 0, aid 92 0, aid 93 0, aid 94 0, aid 95 0, aid 95 2, aid 95 3, aid 95 4, aid 96 0, aid 97 0, aid 98 0, aid 98 2, aid 98 3, aid 98 4, aid 98 5, aid 98 6, aid 98 7, aid 98 8, aid 98 9, aid 98 10, aid 98 11, aid 99 0, aid 100 0, aid 101 0, aid 102 0, aid 102 2, aid 103 0, aid 104 0, aid 105 0, aid 105 2, aid 106 0, aid 107 0, aid 108 0, aid 109 0, aid 110 0, aid 110 2, aid 111 0, aid 111 2, aid 112 0, aid 113 0, aid 114 0, aid 115 0, aid 116 0, aid 117 0, aid 118 0, aid 119 0, aid 120 0, aid 121 0, aid 122 0, aid 123 0, aid 123 2, aid 124 0, aid 124 2, aid 125 0, aid 126 0, aid 127 0, aid 128 0, aid 129 0, aid 130 0, aid 131 0, aid 132 0, aid 133 0, aid 134 0, aid 135 0, aid 136 0, aid 137 0, aid 138 0, aid 139 0, aid 140 0, aid 141 0, aid 142 0, aid 143 0, aid 143 2, aid 144 0, aid 145 0, aid 146 0, aid 147 0, aid 148 0, aid 149 0, aid 150 0, aid 151 0, aid 152 0, aid 153 0, aid 153 2, aid 154 0, aid 155 0, aid 156 0, aid 157 0, aid 157 2, aid 157 3, aid 157 4, aid 157 5, aid 157 6, aid 158 0, aid 159 0, aid 160 0, aid 161 0, aid 162 0, aid 163 0, aid 164 0, aid 165 0, aid 166 0, aid 167 0, aid 167 2, aid 168 0, aid 169 0, aid 170 0, aid 171 0, aid 172 0, aid 173 0, aid 174 0, aid 175 0, aid 176 0, aid 177 0, aid 178 0, aid 179 0, aid 180 0, aid 181 0, aid 182 0, aid 183 0, aid 184 0, aid 185 0, aid 186 0, aid 187 0, aid 187 2, aid 188 0, aid 188 2, aid 188 3, aid 188 4, aid 188 5, aid 188 6, aid 188 7, aid 189 0, aid 190 0, aid 191 0, aid 192 0, aid 193 0, aid 194 0, aid 195 0, aid 196 0, aid 197 0, aid 198 0, aid 199 0, aid 200 0, aid 201 0, aid 201 2, aid 202 0, aid 203 0, aid 204 0, aid 205 0, aid 206 0, aid 207 0, aid 207 2, aid 207 3, aid 208 0, aid 208 2, aid 208 3, aid 208 4, aid 208 5, aid 209 0, aid 210 0, aid 211 0, aid 212 0, aid 213 0, aid 214 0, aid 215 0, aid 216 0, aid 217 0, aid 218 0, aid 219 0, aid 220 0, aid 221 0, aid 222 0, aid 222 2, aid 222 3, aid 223 0, aid 224 0, aid 224 2, aid 225 0, aid 226 0, aid 227 0, aid 228 0, aid 229 0, aid 230 0, aid 231 0, aid 232 0, aid 233 0, aid 234 0, aid 235 0, aid 236 0, aid 237 0, aid 238 0, aid 239 0, aid 240 0, aid 241 0, aid 242 0, aid 243 0, aid 244 0, aid 245 0, aid 246 0, aid 247 0, aid 248 0, aid 249 0, aid 250 0, aid 251 0, aid 252 0, aid 253 0, aid 254 0, aid 255 0, aid 256 0, aid 256 2, aid 257 0, aid 258 0, aid 259 0, aid 260 0, aid 261 0, aid 262 0, aid 263 0, aid 264 0, aid 265 0, aid 266 0, aid 267 0, aid 267 2, aid 268 0, aid 269 0, aid 270 0, aid 271 0, aid 271 2, aid 271 3, aid 271 4, aid 271 5, aid 271 6, aid 271 7, aid 271 8, aid 272 0, aid 273 0, aid 274 0, aid 275 0, aid 276 0, aid 277 0, aid 278 0, aid 278 2, aid 278 3, aid 279 0, aid 280 0, aid 281 0, aid 281 2, aid 281 3, aid 281 4, aid 281 5, aid 281 6, aid 282 0, aid 283 0, aid 284 0, aid 285 0, aid 286 0, aid 286 2, aid 287 0, aid 288 0, aid 289 0, aid 290 0, aid 290 2, aid 290 3, aid 291 0, aid 291 2, aid 291 3, aid 292 0, aid 292 2, aid 293 0, aid 294 0, aid 295 0, aid 296 0, aid 297 0, aid 298 0, aid 299 0, aid 299 2, aid 299 3, aid 299 4, aid 299 5, aid 299 6, aid 299 7, aid 300 0, aid 301 0, aid 301 2, aid 302 0, aid 303 0, aid 304 0, aid 304 2, aid 305 0, aid 306 0, aid 307 0, aid 307 2, aid 307 3, aid 308 0, aid 309 0, aid 310 0, aid 311 0, aid 312 0, aid 312 2, aid 313 0, aid 313 2, aid 314 0, aid 315 0, aid 315 2, aid 316 0, aid 316 2, aid 316 3, aid 316 4, aid 316 5, aid 316 6, aid 316 7, aid 316 8, aid 316 9, aid 316 10, aid 316 11, aid 316 12, aid 316 13, aid 316 14, aid 316 15, aid 316 16, aid 316 17, aid 316 18, aid 316 19, aid 316 20, aid 316 21, aid 316 22, aid 316 23, aid 316 24, aid 316 25, aid 316 26, aid 316 27, aid 316 28, aid 316 29, aid 316 30, aid 316 31, aid 316 32, aid 316 33, aid 316 34, aid 316 35, aid 316 36, aid 316 37, aid 316 38, aid 316 39, aid 317 0, aid 318 0, aid 319 0, aid 320 0, aid 321 0, aid 321 2, aid 321 3, aid 322 0, aid 323 0, aid 324 0, aid 325 0, aid 326 0, aid 327 0, aid 328 0, aid 329 0, aid 330 0, aid 331 0, aid 332 0, aid 333 0, aid 334 0, aid 335 0, aid 336 0, aid 337 0, aid 338 0, aid 339 0, aid 340 0, aid 341 0, aid 342 0, aid 342 2, aid 342 3, aid 342 4, aid 342 5, aid 342 6, aid 342 7, aid 342 8, aid 343 0, aid 343 2, aid 343 3, aid 344 0, aid 345 0, aid 345 2, aid 345 3, aid 345 4, aid 346 0, aid 346 2, aid 347 0, aid 348 0, aid 349 0, aid 349 2, aid 350 0, aid 350 2, aid 350 3, aid 350 4, aid 350 5, aid 350 6, aid 350 7, aid 350 8, aid 350 9, aid 350 10, aid 350 11, aid 350 12, aid 350 13, aid 350 14, aid 350 15, aid 350 16, aid 350 17, aid 350 18, aid 350 19, aid 350 20, aid 350 21, aid 350 22, aid 350 23, aid 350 24, aid 350 25, aid 350 26, aid 350 27, aid 350 28, aid 350 29, aid 351 0, aid 352 0, aid 353 0, aid 354 0, aid 355 0, aid 356 0, aid 357 0, aid 358 0, aid 359 0, aid 360 0, aid 360 2, aid 360 3, aid 361 0, aid 362 0, aid 363 0, aid 364 0, aid 365 0, aid 366 0, aid 367 0, aid 368 0, aid 372 0, aid 373 0, aid 374 0, aid 375 0, aid 376 0, aid 377 0, aid 378 0, aid 379 0, aid 380 0, aid 381 0, aid 382 0, aid 382 2, aid 383 0, aid 384 0, aid 385 0, aid 386 0, aid 387 0, aid 388 0, aid 389 0, aid 390 0, aid 390 2, aid 391 0, aid 392 0, aid 393 0, aid 394 0, aid 395 0, aid 396 0, aid 397 0, aid 398 0, aid 399 0, aid 400 0, aid 401 0, aid 402 0, aid 402 2, aid 403 0, aid 403 2, aid 403 3, aid 403 4, aid 404 0, aid 405 0, aid 406 0, aid 407 0, aid 408 0, aid 409 0, aid 410 0, aid 411 0, aid 412 0, aid 413 0, aid 413 2, aid 414 0, aid 415 0, aid 416 0, aid 417 0, aid 418 0, aid 419 0, aid 420 0, aid 421 0, aid 422 0, aid 423 0, aid 424 0, aid 425 0, aid 426 0, aid 427 0, aid 428 0, aid 429 0, aid 430 0, aid 431 0, aid 432 0, aid 433 0, aid 434 0, aid 435 0, aid 436 0, aid 437 0, aid 438 0, aid 439 0, aid 440 0, aid 441 0, aid 442 0, aid 443 0, aid 444 0, aid 445 0, aid 446 0, aid 447 0, aid 448 0, aid 449 0, aid 450 0, aid 450 2, aid 450 3, aid 451 0, aid 452 0, aid 453 0, aid 454 0, aid 455 0, aid 456 0, aid 457 0, aid 458 0, aid 459 0, aid 460 0, aid 461 0, aid 461 2, aid 462 0, aid 462 2, aid 463 0, aid 463 2, aid 464 0, aid 465 0, aid 466 0, aid 467 0, aid 468 0, aid 469 0, aid 470 0, aid 471 0, aid 472 0, aid 473 0, aid 474 0, aid 475 0, aid 476 0, aid 477 0, aid 478 0, aid 479 0, aid 479 2, aid 480 0, aid 481 0, aid 482 0, aid 483 0, aid 483 2, aid 484 0, aid 484 2, aid 485 0, aid 485 2, aid 486 0, aid 487 0, aid 488 0, aid 489 0, aid 490 0, aid 491 0, aid 492 0, aid 492 2, aid 493 0, aid 494 0, aid 494 2, aid 494 3, aid 494 4, aid 494 5, aid 494 6, aid 494 7, aid 494 8, aid 494 9, aid 494 10, aid 494 11, aid 494 12, aid 494 13, aid 494 14, aid 495 0, aid 496 0, aid 497 0, aid 498 0, aid 498 2, aid 499 0, aid 499 2, aid 500 0, aid 500 2, aid 500 3, aid 500 4, aid 501 0, aid 502 0, aid 503 0, aid 504 0, aid 505 0, aid 506 0, aid 507 0, aid 508 0, aid 509 0, aid 510 0, aid 511 0, aid 511 2, aid 512 0, aid 513 0, aid 513 2, aid 514 0, aid 515 0, aid 516 0]

def keisoParaCounts : List ParaCount := [pc 1 0 1, pc 2 0 3, pc 3 0 2, pc 4 0 1, pc 5 0 2, pc 6 0 1, pc 7 0 1, pc 8 0 2, pc 9 0 2, pc 10 0 2, pc 11 0 2, pc 12 0 2, pc 13 0 1, pc 14 0 2, pc 15 0 1, pc 16 0 1, pc 17 0 2, pc 18 0 1, pc 19 0 3, pc 20 0 1, pc 21 0 2, pc 22 0 1, pc 23 0 4, pc 24 0 2, pc 25 0 1, pc 26 0 2, pc 27 0 2, pc 28 0 1, pc 29 0 3, pc 30 0 2, pc 31 0 2, pc 31 2 3, pc 32 0 2, pc 33 0 1, pc 34 0 1, pc 35 0 1, pc 36 0 1, pc 36 2 1, pc 36 3 2, pc 37 0 1, pc 37 2 2, pc 37 3 3, pc 37 4 1, pc 37 5 1, pc 38 0 2, pc 38 2 1, pc 38 3 4, pc 38 4 1, pc 39 0 3, pc 40 0 2, pc 41 0 1, pc 42 0 3, pc 43 0 4, pc 44 0 2, pc 45 0 1, pc 46 0 1, pc 47 0 1, pc 48 0 3, pc 49 0 1, pc 50 0 2, pc 51 0 2, pc 52 0 1, pc 53 0 4, pc 53 2 4, pc 54 0 1, pc 55 0 3, pc 56 0 2, pc 57 0 1, pc 58 0 1, pc 59 0 1, pc 60 0 3, pc 61 0 1, pc 62 0 1, pc 63 0 1, pc 64 0 3, pc 65 0 3, pc 66 0 5, pc 67 0 3, pc 68 0 1, pc 69 0 1, pc 70 0 2, pc 71 0 1, pc 72 0 2, pc 73 0 3, pc 74 0 1, pc 75 0 1, pc 76 0 4, pc 77 0 4, pc 78 0 2, pc 79 0 1, pc 80 0 1, pc 81 0 1, pc 82 0 3, pc 83 0 3, pc 84 0 2, pc 85 0 1, pc 86 0 1, pc 87 0 2, pc 88 0 2, pc 89 0 1, pc 90 0 1, pc 91 0 2, pc 92 0 2, pc 93 0 8, pc 94 0 3, pc 95 0 6, pc 95 2 1, pc 95 3 2, pc 95 4 3, pc 96 0 7, pc 97 0 3, pc 98 0 3, pc 98 2 1, pc 98 3 1, pc 98 4 4, pc 98 5 2, pc 98 6 3, pc 98 7 2, pc 98 8 2, pc 98 9 9, pc 98 10 3, pc 98 11 1, pc 99 0 3, pc 100 0 3, pc 101 0 1, pc 102 0 2, pc 102 2 2, pc 103 0 1, pc 104 0 2, pc 105 0 1, pc 105 2 1, pc 106 0 1, pc 107 0 3, pc 108 0 4, pc 109 0 1, pc 110 0 1, pc 110 2 1, pc 111 0 3, pc 111 2 1, pc 112 0 2, pc 113 0 3, pc 114 0 2, pc 115 0 1, pc 116 0 2, pc 117 0 1, pc 118 0 1, pc 119 0 1, pc 120 0 3, pc 121 0 3, pc 122 0 1, pc 123 0 4, pc 123 2 2, pc 124 0 2, pc 124 2 2, pc 125 0 4, pc 126 0 1, pc 127 0 1, pc 128 0 1, pc 129 0 1, pc 130 0 3, pc 131 0 2, pc 132 0 1, pc 133 0 2, pc 134 0 2, pc 135 0 1, pc 136 0 1, pc 137 0 2, pc 138 0 2, pc 139 0 1, pc 140 0 1, pc 141 0 1, pc 142 0 1, pc 143 0 1, pc 143 2 1, pc 144 0 1, pc 145 0 2, pc 146 0 1, pc 147 0 1, pc 148 0 1, pc 149 0 1, pc 150 0 2, pc 151 0 1, pc 152 0 1, pc 153 0 1, pc 153 2 1, pc 154 0 1, pc 155 0 2, pc 156 0 2, pc 157 0 3, pc 157 2 2, pc 157 3 2, pc 157 4 2, pc 157 5 2, pc 157 6 5, pc 158 0 3, pc 159 0 3, pc 160 0 2, pc 161 0 1, pc 162 0 1, pc 163 0 5, pc 164 0 2, pc 165 0 1, pc 166 0 1, pc 167 0 6, pc 167 2 2, pc 168 0 6, pc 169 0 1, pc 170 0 1, pc 171 0 1, pc 172 0 2, pc 173 0 2, pc 174 0 1, pc 175 0 1, pc 176 0 1, pc 177 0 1, pc 178 0 1, pc 179 0 2, pc 180 0 3, pc 181 0 4, pc 182 0 1, pc 183 0 2, pc 184 0 1, pc 185 0 1, pc 186 0 1, pc 187 0 1, pc 187 2 1, pc 188 0 1, pc 188 2 4, pc 188 3 3, pc 188 4 1, pc 188 5 3, pc 188 6 2, pc 188 7 1, pc 189 0 2, pc 190 0 1, pc 191 0 2, pc 192 0 1, pc 193 0 4, pc 194 0 2, pc 195 0 1, pc 196 0 1, pc 197 0 5, pc 198 0 5, pc 199 0 3, pc 200 0 2, pc 201 0 2, pc 201 2 4, pc 202 0 1, pc 203 0 5, pc 204 0 5, pc 205 0 4, pc 206 0 2, pc 207 0 5, pc 207 2 2, pc 207 3 5, pc 208 0 2, pc 208 2 1, pc 208 3 1, pc 208 4 2, pc 208 5 1, pc 209 0 1, pc 210 0 2, pc 211 0 1, pc 212 0 2, pc 213 0 1, pc 214 0 1, pc 215 0 2, pc 216 0 1, pc 217 0 1, pc 218 0 9, pc 219 0 4, pc 220 0 4, pc 221 0 1, pc 222 0 12, pc 222 2 2, pc 222 3 1, pc 223 0 2, pc 224 0 3, pc 224 2 1, pc 225 0 4, pc 226 0 1, pc 227 0 2, pc 228 0 2, pc 229 0 2, pc 230 0 1, pc 231 0 2, pc 232 0 1, pc 233 0 2, pc 234 0 1, pc 235 0 1, pc 236 0 1, pc 237 0 3, pc 238 0 2, pc 239 0 2, pc 240 0 1, pc 241 0 2, pc 242 0 1, pc 243 0 1, pc 244 0 1, pc 245 0 1, pc 246 0 1, pc 247 0 1, pc 248 0 1, pc 249 0 1, pc 250 0 4, pc 251 0 1, pc 252 0 1, pc 253 0 2, pc 254 0 2, pc 255 0 2, pc 256 0 6, pc 256 2 1, pc 257 0 1, pc 258 0 1, pc 259 0 1, pc 260 0 1, pc 261 0 1, pc 262 0 2, pc 263 0 2, pc 264 0 1, pc 265 0 2, pc 266 0 1, pc 267 0 1, pc 267 2 1, pc 268 0 5, pc 269 0 1, pc 270 0 2, pc 271 0 2, pc 271 2 4, pc 271 3 4, pc 271 4 5, pc 271 5 5, pc 271 6 6, pc 271 7 2, pc 271 8 6, pc 272 0 2, pc 273 0 3, pc 274 0 1, pc 275 0 1, pc 276 0 3, pc 277 0 1, pc 278 0 1, pc 278 2 1, pc 278 3 6, pc 279 0 1, pc 280 0 3, pc 281 0 1, pc 281 2 1, pc 281 3 1, pc 281 4 2, pc 281 5 2, pc 281 6 2, pc 282 0 2, pc 283 0 1, pc 284 0 1, pc 285 0 2, pc 286 0 1, pc 286 2 1, pc 287 0 2, pc 288 0 2, pc 289 0 3, pc 290 0 1, pc 290 2 4, pc 290 3 2, pc 291 0 5, pc 291 2 1, pc 291 3 1, pc 292 0 1, pc 292 2 9, pc 293 0 2, pc 294 0 1, pc 295 0 6, pc 296 0 1, pc 297 0 3, pc 298 0 2, pc 299 0 2, pc 299 2 1, pc 299 3 1, pc 299 4 11, pc 299 5 6, pc 299 6 6, pc 299 7 3, pc 300 0 1, pc 301 0 1, pc 301 2 4, pc 302 0 1, pc 303 0 1, pc 304 0 3, pc 304 2 1, pc 305 0 6, pc 306 0 2, pc 307 0 1, pc 307 2 3, pc 307 3 1, pc 308 0 1, pc 309 0 3, pc 310 0 1, pc 311 0 3, pc 312 0 7, pc 312 2 4, pc 313 0 2, pc 313 2 2, pc 314 0 4, pc 315 0 1, pc 315 2 1, pc 316 0 1, pc 316 2 3, pc 316 3 2, pc 316 4 2, pc 316 5 1, pc 316 6 3, pc 316 7 1, pc 316 8 2, pc 316 9 3, pc 316 10 1, pc 316 11 1, pc 316 12 2, pc 316 13 4, pc 316 14 5, pc 316 15 3, pc 316 16 2, pc 316 17 3, pc 316 18 1, pc 316 19 2, pc 316 20 2, pc 316 21 4, pc 316 22 5, pc 316 23 3, pc 316 24 1, pc 316 25 3, pc 316 26 3, pc 316 27 3, pc 316 28 2, pc 316 29 1, pc 316 30 1, pc 316 31 2, pc 316 32 2, pc 316 33 3, pc 316 34 5, pc 316 35 1, pc 316 36 3, pc 316 37 3, pc 316 38 4, pc 316 39 5, pc 317 0 1, pc 318 0 1, pc 319 0 3, pc 320 0 2, pc 321 0 4, pc 321 2 3, pc 321 3 2, pc 322 0 2, pc 323 0 1, pc 324 0 2, pc 325 0 1, pc 326 0 2, pc 327 0 1, pc 328 0 1, pc 329 0 1, pc 330 0 1, pc 331 0 2, pc 332 0 1, pc 333 0 2, pc 334 0 1, pc 335 0 2, pc 336 0 1, pc 337 0 1, pc 338 0 1, pc 339 0 2, pc 340 0 1, pc 341 0 1, pc 342 0 1, pc 342 2 1, pc 342 3 1, pc 342 4 5, pc 342 5 3, pc 342 6 2, pc 342 7 4, pc 342 8 2, pc 343 0 2, pc 343 2 1, pc 343 3 1, pc 344 0 2, pc 345 0 1, pc 345 2 2, pc 345 3 1, pc 345 4 2, pc 346 0 1, pc 346 2 1, pc 347 0 4, pc 348 0 3, pc 349 0 3, pc 349 2 5, pc 350 0 1, pc 350 2 3, pc 350 3 2, pc 350 4 1, pc 350 5 3, pc 350 6 2, pc 350 7 3, pc 350 8 1, pc 350 9 1, pc 350 10 2, pc 350 11 1, pc 350 12 2, pc 350 13 2, pc 350 14 2, pc 350 15 2, pc 350 16 6, pc 350 17 2, pc 350 18 1, pc 350 19 1, pc 350 20 2, pc 350 21 1, pc 350 22 1, pc 350 23 1, pc 350 24 2, pc 350 25 2, pc 350 26 1, pc 350 27 1, pc 350 28 1, pc 350 29 1, pc 351 0 2, pc 352 0 1, pc 353 0 1, pc 354 0 1, pc 355 0 1, pc 356 0 1, pc 357 0 1, pc 358 0 1, pc 359 0 1, pc 360 0 1, pc 360 2 1, pc 360 3 1, pc 361 0 1, pc 362 0 1, pc 363 0 2, pc 364 0 1, pc 365 0 1, pc 366 0 2, pc 367 0 1, pc 368 0 1, pc 372 0 1, pc 373 0 1, pc 374 0 1, pc 375 0 1, pc 376 0 2, pc 377 0 1, pc 378 0 1, pc 379 0 1, pc 380 0 1, pc 381 0 1, pc 382 0 1, pc 382 2 3, pc 383 0 1, pc 384 0 1, pc 385 0 2, pc 386 0 2, pc 387 0 1, pc 388 0 1, pc 389 0 1, pc 390 0 1, pc 390 2 1, pc 391 0 1, pc 392 0 2, pc 393 0 4, pc 394 0 1, pc 395 0 1, pc 396 0 1, pc 397 0 2, pc 398 0 1, pc 399 0 1, pc 400 0 1, pc 401 0 1, pc 402 0 1, pc 402 2 2, pc 403 0 2, pc 403 2 2, pc 403 3 3, pc 403 4 2, pc 404 0 1, pc 405 0 1, pc 406 0 1, pc 407 0 1, pc 408 0 1, pc 409 0 1, pc 410 0 2, pc 411 0 1, pc 412 0 1, pc 413 0 1, pc 413 2 1, pc 414 0 1, pc 415 0 3, pc 416 0 1, pc 417 0 2, pc 418 0 1, pc 419 0 1, pc 420 0 3, pc 421 0 1, pc 422 0 1, pc 423 0 2, pc 424 0 2, pc 425 0 1, pc 426 0 2, pc 427 0 1, pc 428 0 3, pc 429 0 6, pc 430 0 3, pc 431 0 1, pc 432 0 1, pc 433 0 2, pc 434 0 1, pc 435 0 1, pc 436 0 3, pc 437 0 1, pc 438 0 1, pc 439 0 2, pc 440 0 2, pc 441 0 1, pc 442 0 2, pc 443 0 2, pc 444 0 1, pc 445 0 1, pc 446 0 1, pc 447 0 2, pc 448 0 3, pc 449 0 2, pc 450 0 1, pc 450 2 3, pc 450 3 2, pc 451 0 4, pc 452 0 1, pc 453 0 1, pc 454 0 1, pc 455 0 1, pc 456 0 1, pc 457 0 1, pc 458 0 1, pc 459 0 1, pc 460 0 2, pc 461 0 1, pc 461 2 2, pc 462 0 2, pc 462 2 2, pc 463 0 6, pc 463 2 3, pc 464 0 1, pc 465 0 2, pc 466 0 1, pc 467 0 1, pc 468 0 6, pc 469 0 2, pc 470 0 1, pc 471 0 1, pc 472 0 2, pc 473 0 1, pc 474 0 1, pc 475 0 2, pc 476 0 1, pc 477 0 2, pc 478 0 1, pc 479 0 4, pc 479 2 1, pc 480 0 1, pc 481 0 2, pc 482 0 1, pc 483 0 1, pc 483 2 1, pc 484 0 1, pc 484 2 1, pc 485 0 1, pc 485 2 1, pc 486 0 2, pc 487 0 1, pc 488 0 1, pc 489 0 1, pc 490 0 2, pc 491 0 1, pc 492 0 1, pc 492 2 1, pc 493 0 2, pc 494 0 2, pc 494 2 1, pc 494 3 1, pc 494 4 1, pc 494 5 1, pc 494 6 1, pc 494 7 2, pc 494 8 2, pc 494 9 1, pc 494 10 2, pc 494 11 1, pc 494 12 3, pc 494 13 1, pc 494 14 1, pc 495 0 4, pc 496 0 1, pc 497 0 2, pc 498 0 2, pc 498 2 3, pc 499 0 4, pc 499 2 2, pc 500 0 2, pc 500 2 1, pc 500 3 2, pc 500 4 1, pc 501 0 1, pc 502 0 1, pc 503 0 2, pc 504 0 1, pc 505 0 1, pc 506 0 1, pc 507 0 1, pc 508 0 2, pc 509 0 5, pc 510 0 3, pc 511 0 3, pc 511 2 2, pc 512 0 1, pc 513 0 13, pc 513 2 2, pc 514 0 1, pc 515 0 4, pc 516 0 1]

def keisoItemCounts : List ItemCount := [ic 9 0 1 3, ic 15 0 1 2, ic 17 0 1 2, ic 20 0 1 7, ic 37 0 1 5, ic 38 3 1 5, ic 58 0 1 2, ic 60 0 1 3, ic 89 0 1 6, ic 95 4 1 2, ic 96 0 1 6, ic 98 4 4 2, ic 98 8 1 3, ic 98 9 2 2, ic 102 2 1 2, ic 104 0 1 2, ic 110 2 1 2, ic 117 0 1 2, ic 123 0 3 2, ic 145 0 1 2, ic 147 0 1 3, ic 157 2 1 2, ic 157 6 1 3, ic 157 6 2 8, ic 188 3 1 2, ic 188 6 1 2, ic 201 2 1 2, ic 207 3 1 2, ic 212 0 2 4, ic 220 0 1 2, ic 222 0 11 3, ic 250 0 1 3, ic 250 0 2 7, ic 250 0 3 3, ic 256 0 2 3, ic 266 0 1 2, ic 271 2 1 2, ic 271 5 1 2, ic 271 5 2 2, ic 271 8 1 5, ic 281 4 1 2, ic 290 2 1 3, ic 290 3 1 2, ic 299 5 1 3, ic 299 5 2 5, ic 301 2 1 3, ic 301 2 4 4, ic 316 5 1 13, ic 316 14 1 2, ic 316 14 3 3, ic 316 14 4 3, ic 316 15 1 9, ic 316 15 3 2, ic 316 18 1 2, ic 316 20 2 2, ic 316 33 1 5, ic 321 0 1 3, ic 321 3 1 2, ic 323 0 1 3, ic 337 0 1 4, ic 338 0 1 4, ic 339 0 1 5, ic 342 7 2 2, ic 342 8 1 3, ic 350 2 1 2, ic 350 2 2 5, ic 350 10 1 3, ic 350 12 2 3, ic 350 22 1 4, ic 350 25 1 4, ic 377 0 1 3, ic 378 0 1 4, ic 383 0 1 2, ic 386 0 1 3, ic 402 2 1 3, ic 402 2 2 2, ic 403 3 1 2, ic 403 4 1 2, ic 405 0 1 3, ic 411 0 1 5, ic 429 0 1 5, ic 435 0 1 7, ic 436 0 1 2, ic 439 0 1 4, ic 450 2 3 2, ic 451 0 2 2, ic 458 0 1 2, ic 482 0 1 8, ic 485 2 1 3, ic 494 5 1 4, ic 494 14 1 4, ic 495 0 2 2, ic 500 4 1 3]

def keisoRefs : List Ref := [
  mkRef 189 0 3 511 0 0 0,
  mkRef 189 0 3 511 2 0 0,
  mkRef 189 0 3 513 0 7 0,
  mkRef 189 0 3 513 0 1 0,
]

def keisoDanglingRefs : List Ref := [
]

def keisoRefsOk : Bool := keisoRefs.all (refOkIn keisoArticles keisoParaCounts keisoItemCounts)

theorem keiso_refs_ok : keisoRefsOk = true := by native_decide
theorem keiso_dangling_refs_not_ok : keisoDanglingRefs.all (fun r => !(refOkIn keisoArticles keisoParaCounts keisoItemCounts r)) = true := by native_decide
theorem keiso_refs_count : keisoRefs.length = 4 := by native_decide

-- 外部参照: 地方自治法 (昭和二十二年法律第六十七号)
def law_322ac0000000067Articles : List ArticleId := [aid 1 0, aid 1 2, aid 1 3, aid 2 0, aid 3 0, aid 4 0, aid 4 2, aid 5 0, aid 6 0, aid 6 2, aid 7 0, aid 7 2, aid 8 0, aid 8 2, aid 9 0, aid 9 2, aid 9 3, aid 9 4, aid 9 5, aid 10 0, aid 11 0, aid 12 0, aid 13 0, aid 13 2, aid 14 0, aid 15 0, aid 16 0, aid 17 0, aid 18 0, aid 19 0, aid 20 0, aid 74 0, aid 74 2, aid 74 3, aid 74 4, aid 75 0, aid 76 0, aid 77 0, aid 78 0, aid 79 0, aid 80 0, aid 81 0, aid 82 0, aid 83 0, aid 84 0, aid 85 0, aid 86 0, aid 87 0, aid 88 0, aid 89 0, aid 90 0, aid 91 0, aid 92 0, aid 92 2, aid 93 0, aid 94 0, aid 95 0, aid 96 0, aid 97 0, aid 98 0, aid 99 0, aid 100 0, aid 100 2, aid 101 0, aid 102 0, aid 102 2, aid 103 0, aid 104 0, aid 105 0, aid 105 2, aid 106 0, aid 107 0, aid 108 0, aid 109 0, aid 110 0, aid 112 0, aid 113 0, aid 114 0, aid 115 0, aid 115 2, aid 115 3, aid 116 0, aid 117 0, aid 118 0, aid 119 0, aid 120 0, aid 121 0, aid 122 0, aid 123 0, aid 124 0, aid 125 0, aid 126 0, aid 127 0, aid 128 0, aid 129 0, aid 130 0, aid 131 0, aid 132 0, aid 133 0, aid 134 0, aid 135 0, aid 136 0, aid 137 0, aid 138 0, aid 138 2, aid 138 3, aid 138 4, aid 139 0, aid 140 0, aid 141 0, aid 142 0, aid 143 0, aid 144 0, aid 145 0, aid 146 0, aid 147 0, aid 148 0, aid 149 0, aid 150 0, aid 151 0, aid 152 0, aid 153 0, aid 154 0, aid 154 2, aid 155 0, aid 156 0, aid 157 0, aid 158 0, aid 159 0, aid 160 0, aid 161 0, aid 162 0, aid 163 0, aid 164 0, aid 165 0, aid 166 0, aid 167 0, aid 168 0, aid 169 0, aid 170 0, aid 171 0, aid 172 0, aid 173 0, aid 174 0, aid 175 0, aid 176 0, aid 177 0, aid 178 0, aid 179 0, aid 180 0, aid 180 2, aid 180 3, aid 180 4, aid 180 5, aid 180 6, aid 180 7, aid 180 8, aid 180 9, aid 181 0, aid 182 0, aid 183 0, aid 184 0, aid 184 2, aid 185 0, aid 185 2, aid 186 0, aid 187 0, aid 188 0, aid 189 0, aid 190 0, aid 191 0, aid 192 0, aid 193 0, aid 194 0, aid 195 0, aid 196 0, aid 197 0, aid 197 2, aid 198 0, aid 198 2, aid 198 3, aid 198 4, aid 199 0, aid 199 2, aid 199 3, aid 200 0, aid 200 2, aid 201 0, aid 202 0, aid 202 2, aid 202 3, aid 202 4, aid 202 5, aid 202 6, aid 202 7, aid 202 8, aid 202 9, aid 203 0, aid 203 2, aid 204 0, aid 204 2, aid 205 0, aid 206 0, aid 207 0, aid 208 0, aid 209 0, aid 210 0, aid 211 0, aid 212 0, aid 213 0, aid 214 0, aid 215 0, aid 216 0, aid 217 0, aid 218 0, aid 219 0, aid 220 0, aid 221 0, aid 222 0, aid 223 0, aid 224 0, aid 225 0, aid 226 0, aid 227 0, aid 228 0, aid 229 0, aid 230 0, aid 231 0, aid 231 2, aid 231 3, aid 231 4, aid 232 0, aid 232 2, aid 232 3, aid 232 4, aid 232 5, aid 232 6, aid 233 0, aid 233 2, aid 234 0, aid 234 2, aid 234 3, aid 235 0, aid 235 2, aid 235 3, aid 235 4, aid 235 5, aid 236 0, aid 237 0, aid 238 0, aid 238 2, aid 238 3, aid 238 4, aid 238 5, aid 238 6, aid 238 7, aid 239 0, aid 240 0, aid 241 0, aid 242 0, aid 242 2, aid 242 3, aid 243 0, aid 243 2, aid 243 3, aid 243 4, aid 243 5, aid 244 0, aid 244 2, aid 244 3, aid 244 4, aid 244 5, aid 244 6, aid 245 0, aid 245 2, aid 245 3, aid 245 4, aid 245 5, aid 245 6, aid 245 7, aid 245 8, aid 245 9, aid 246 0, aid 247 0, aid 248 0, aid 249 0, aid 250 0, aid 250 2, aid 250 3, aid 250 4, aid 250 5, aid 250 6, aid 250 7, aid 250 8, aid 250 9, aid 250 10, aid 250 11, aid 250 12, aid 250 13, aid 250 14, aid 250 15, aid 250 16, aid 250 17, aid 250 18, aid 250 19, aid 250 20, aid 251 0, aid 251 2, aid 251 3, aid 251 4, aid 251 5, aid 251 6, aid 251 7, aid 252 0, aid 252 2, aid 252 3, aid 252 4, aid 252 5, aid 252 6, aid 252 7, aid 252 8, aid 252 9, aid 252 10, aid 252 11, aid 252 12, aid 252 13, aid 252 14, aid 252 15, aid 252 16, aid 252 17, aid 252 18, aid 252 19, aid 252 20, aid 252 21, aid 252 22, aid 252 23, aid 252 24, aid 252 25, aid 252 26, aid 252 27, aid 252 28, aid 252 29, aid 252 30, aid 252 31, aid 252 32, aid 252 33, aid 252 34, aid 252 35, aid 252 36, aid 252 37, aid 252 38, aid 252 39, aid 252 40, aid 252 41, aid 252 42, aid 252 43, aid 252 44, aid 252 45, aid 252 46, aid 253 0, aid 254 0, aid 255 0, aid 255 2, aid 255 3, aid 255 4, aid 255 5, aid 256 0, aid 257 0, aid 258 0, aid 259 0, aid 260 0, aid 260 2, aid 260 3, aid 260 4, aid 260 5, aid 260 6, aid 260 7, aid 260 8, aid 260 9, aid 260 10, aid 260 11, aid 260 12, aid 260 13, aid 260 14, aid 260 15, aid 260 16, aid 260 17, aid 260 18, aid 260 19, aid 260 20, aid 260 21, aid 260 22, aid 260 23, aid 260 24, aid 260 25, aid 260 26, aid 260 27, aid 260 28, aid 260 29, aid 260 30, aid 260 31, aid 260 32, aid 260 33, aid 260 34, aid 260 35, aid 260 36, aid 260 37, aid 260 38, aid 260 39, aid 260 40, aid 260 41, aid 260 42, aid 260 43, aid 260 44, aid 260 45, aid 260 46, aid 260 47, aid 260 48, aid 260 49, aid 261 0, aid 262 0, aid 263 0, aid 263 2, aid 263 3, aid 264 0, aid 281 0, aid 281 2, aid 281 3, aid 281 4, aid 281 5, aid 281 6, aid 282 0, aid 282 2, aid 283 0, aid 284 0, aid 285 0, aid 285 2, aid 286 0, aid 286 2, aid 287 0, aid 287 2, aid 287 3, aid 287 4, aid 288 0, aid 289 0, aid 290 0, aid 291 0, aid 291 2, aid 291 3, aid 291 4, aid 291 5, aid 291 6, aid 291 7, aid 291 8, aid 291 9, aid 291 10, aid 291 11, aid 291 12, aid 291 13, aid 292 0, aid 293 0, aid 293 2, aid 294 0, aid 295 0, aid 296 0, aid 296 2, aid 296 3, aid 296 4, aid 296 5, aid 296 6, aid 297 0, aid 298 0, aid 299 0]

def law_322ac0000000067ParaCounts : List ParaCount := [pc 1 0 1, pc 1 2 2, pc 1 3 3, pc 2 0 17, pc 3 0 7, pc 4 0 3, pc 4 2 4, pc 5 0 2, pc 6 0 4, pc 6 2 5, pc 7 0 8, pc 7 2 3, pc 8 0 3, pc 8 2 6, pc 9 0 11, pc 9 2 6, pc 9 3 6, pc 9 4 1, pc 9 5 2, pc 10 0 2, pc 11 0 1, pc 12 0 2, pc 13 0 3, pc 13 2 1, pc 14 0 3, pc 15 0 2, pc 16 0 5, pc 17 0 1, pc 18 0 1, pc 19 0 3, pc 20 0 1, pc 74 0 9, pc 74 2 13, pc 74 3 4, pc 74 4 6, pc 75 0 6, pc 76 0 4, pc 77 0 1, pc 78 0 1, pc 79 0 1, pc 80 0 4, pc 81 0 2, pc 82 0 2, pc 83 0 1, pc 84 0 1, pc 85 0 2, pc 86 0 4, pc 87 0 2, pc 88 0 2, pc 89 0 3, pc 90 0 7, pc 91 0 8, pc 92 0 2, pc 92 2 1, pc 93 0 2, pc 94 0 1, pc 95 0 1, pc 96 0 2, pc 97 0 2, pc 98 0 2, pc 99 0 1, pc 100 0 20, pc 100 2 1, pc 101 0 8, pc 102 0 7, pc 102 2 8, pc 103 0 2, pc 104 0 1, pc 105 0 1, pc 105 2 1, pc 106 0 3, pc 107 0 1, pc 108 0 1, pc 109 0 9, pc 110 0 1, pc 112 0 3, pc 113 0 1, pc 114 0 2, pc 115 0 2, pc 115 2 2, pc 115 3 1, pc 116 0 2, pc 117 0 1, pc 118 0 6, pc 119 0 1, pc 120 0 1, pc 121 0 2, pc 122 0 1, pc 123 0 4, pc 124 0 1, pc 125 0 1, pc 126 0 1, pc 127 0 3, pc 128 0 1, pc 129 0 2, pc 130 0 3, pc 131 0 1, pc 132 0 1, pc 133 0 1, pc 134 0 2, pc 135 0 3, pc 136 0 1, pc 137 0 1, pc 138 0 8, pc 138 2 4, pc 138 3 3, pc 138 4 3, pc 139 0 2, pc 140 0 2, pc 141 0 2, pc 142 0 1, pc 143 0 4, pc 144 0 1, pc 145 0 1, pc 146 0 1, pc 147 0 1, pc 148 0 1, pc 149 0 1, pc 150 0 9, pc 151 0 1, pc 152 0 3, pc 153 0 2, pc 154 0 1, pc 154 2 1, pc 155 0 3, pc 156 0 5, pc 157 0 4, pc 158 0 2, pc 159 0 2, pc 160 0 1, pc 161 0 2, pc 162 0 1, pc 163 0 1, pc 164 0 2, pc 165 0 2, pc 166 0 3, pc 167 0 3, pc 168 0 2, pc 169 0 2, pc 170 0 3, pc 171 0 5, pc 172 0 4, pc 173 0 1, pc 174 0 4, pc 175 0 2, pc 176 0 8, pc 177 0 3, pc 178 0 3, pc 179 0 4, pc 180 0 2, pc 180 2 1, pc 180 3 1, pc 180 4 2, pc 180 5 8, pc 180 6 1, pc 180 7 1, pc 180 8 1, pc 180 9 2, pc 181 0 2, pc 182 0 8, pc 183 0 4, pc 184 0 2, pc 184 2 2, pc 185 0 2, pc 185 2 1, pc 186 0 1, pc 187 0 3, pc 188 0 1, pc 189 0 3, pc 190 0 1, pc 191 0 3, pc 192 0 1, pc 193 0 1, pc 194 0 1, pc 195 0 2, pc 196 0 6, pc 197 0 1, pc 197 2 2, pc 198 0 1, pc 198 2 2, pc 198 3 2, pc 198 4 5, pc 199 0 15, pc 199 2 1, pc 199 3 4, pc 200 0 7, pc 200 2 4, pc 201 0 1, pc 202 0 1, pc 202 2 5, pc 202 3 3, pc 202 4 4, pc 202 5 5, pc 202 6 5, pc 202 7 3, pc 202 8 1, pc 202 9 1, pc 203 0 4, pc 203 2 5, pc 204 0 3, pc 204 2 1, pc 205 0 1, pc 206 0 4, pc 207 0 1, pc 208 0 2, pc 209 0 2, pc 210 0 1, pc 211 0 2, pc 212 0 2, pc 213 0 2, pc 214 0 1, pc 215 0 1, pc 216 0 1, pc 217 0 2, pc 218 0 4, pc 219 0 2, pc 220 0 3, pc 221 0 3, pc 222 0 2, pc 223 0 1, pc 224 0 1, pc 225 0 1, pc 226 0 1, pc 227 0 1, pc 228 0 3, pc 229 0 5, pc 230 0 2, pc 231 0 1, pc 231 2 5, pc 231 3 12, pc 231 4 9, pc 232 0 2, pc 232 2 1, pc 232 3 1, pc 232 4 2, pc 232 5 2, pc 232 6 2, pc 233 0 7, pc 233 2 1, pc 234 0 6, pc 234 2 2, pc 234 3 1, pc 235 0 2, pc 235 2 3, pc 235 3 3, pc 235 4 3, pc 235 5 1, pc 236 0 4, pc 237 0 3, pc 238 0 4, pc 238 2 3, pc 238 3 2, pc 238 4 9, pc 238 5 9, pc 238 6 2, pc 238 7 4, pc 239 0 5, pc 240 0 4, pc 241 0 8, pc 242 0 11, pc 242 2 12, pc 242 3 5, pc 243 0 1, pc 243 2 10, pc 243 3 3, pc 243 4 1, pc 243 5 1, pc 244 0 3, pc 244 2 11, pc 244 3 3, pc 244 4 4, pc 244 5 2, pc 244 6 4, pc 245 0 1, pc 245 2 1, pc 245 3 6, pc 245 4 3, pc 245 5 5, pc 245 6 1, pc 245 7 4, pc 245 8 15, pc 245 9 5, pc 246 0 1, pc 247 0 3, pc 248 0 1, pc 249 0 2, pc 250 0 2, pc 250 2 3, pc 250 3 2, pc 250 4 1, pc 250 5 1, pc 250 6 2, pc 250 7 2, pc 250 8 2, pc 250 9 17, pc 250 10 3, pc 250 11 4, pc 250 12 1, pc 250 13 7, pc 250 14 5, pc 250 15 2, pc 250 16 2, pc 250 17 2, pc 250 18 2, pc 250 19 2, pc 250 20 1, pc 251 0 6, pc 251 2 10, pc 251 3 15, pc 251 4 1, pc 251 5 10, pc 251 6 6, pc 251 7 5, pc 252 0 8, pc 252 2 7, pc 252 3 3, pc 252 4 2, pc 252 5 1, pc 252 6 1, pc 252 7 3, pc 252 8 1, pc 252 9 5, pc 252 10 1, pc 252 11 5, pc 252 12 1, pc 252 13 1, pc 252 14 3, pc 252 15 1, pc 252 16 1, pc 252 17 4, pc 252 18 4, pc 252 19 2, pc 252 20 11, pc 252 21 1, pc 252 22 2, pc 252 23 1, pc 252 24 3, pc 252 25 1, pc 252 26 1, pc 252 27 3, pc 252 28 3, pc 252 29 1, pc 252 30 2, pc 252 31 5, pc 252 32 10, pc 252 33 2, pc 252 34 2, pc 252 35 6, pc 252 36 8, pc 252 37 5, pc 252 38 6, pc 252 39 15, pc 252 40 6, pc 252 41 6, pc 252 42 6, pc 252 43 9, pc 252 44 1, pc 252 45 1, pc 252 46 1, pc 253 0 2, pc 254 0 1, pc 255 0 1, pc 255 2 2, pc 255 3 1, pc 255 4 1, pc 255 5 4, pc 256 0 1, pc 257 0 2, pc 258 0 2, pc 259 0 5, pc 260 0 3, pc 260 2 17, pc 260 3 2, pc 260 4 2, pc 260 5 1, pc 260 6 1, pc 260 7 1, pc 260 8 1, pc 260 9 1, pc 260 10 1, pc 260 11 1, pc 260 12 1, pc 260 13 1, pc 260 14 2, pc 260 15 1, pc 260 16 1, pc 260 17 1, pc 260 18 4, pc 260 19 1, pc 260 20 1, pc 260 21 1, pc 260 22 2, pc 260 23 1, pc 260 24 1, pc 260 25 1, pc 260 26 1, pc 260 27 2, pc 260 28 4, pc 260 29 1, pc 260 30 4, pc 260 31 3, pc 260 32 2, pc 260 33 1, pc 260 34 1, pc 260 35 1, pc 260 36 1, pc 260 37 2, pc 260 38 1, pc 260 39 4, pc 260 40 2, pc 260 41 3, pc 260 42 1, pc 260 43 1, pc 260 44 5, pc 260 45 4, pc 260 46 5, pc 260 47 2, pc 260 48 1, pc 260 49 12, pc 261 0 5, pc 262 0 2, pc 263 0 1, pc 263 2 3, pc 263 3 5, pc 264 0 1, pc 281 0 2, pc 281 2 3, pc 281 3 1, pc 281 4 12, pc 281 5 1, pc 281 6 1, pc 282 0 4, pc 282 2 3, pc 283 0 3, pc 284 0 4, pc 285 0 1, pc 285 2 3, pc 286 0 2, pc 286 2 4, pc 287 0 2, pc 287 2 11, pc 287 3 3, pc 287 4 1, pc 288 0 1, pc 289 0 1, pc 290 0 1, pc 291 0 3, pc 291 2 5, pc 291 3 8, pc 291 4 4, pc 291 5 2, pc 291 6 8, pc 291 7 6, pc 291 8 3, pc 291 9 2, pc 291 10 4, pc 291 11 1, pc 291 12 4, pc 291 13 1, pc 292 0 1, pc 293 0 1, pc 293 2 1, pc 294 0 3, pc 295 0 4, pc 296 0 3, pc 296 2 4, pc 296 3 3, pc 296 4 2, pc 296 5 3, pc 296 6 3, pc 297 0 1, pc 298 0 3, pc 299 0 1]

def law_322ac0000000067ItemCounts : List ItemCount := [ic 2 0 9 2, ic 4 2 2 3, ic 8 0 1 4, ic 74 0 6 3, ic 74 3 1 2, ic 74 4 1 3, ic 74 4 5 2, ic 96 0 1 15, ic 109 0 3 3, ic 135 0 1 4, ic 149 0 1 9, ic 150 0 1 2, ic 150 0 2 2, ic 170 0 2 7, ic 177 0 1 2, ic 180 5 1 4, ic 180 5 2 5, ic 180 5 3 2, ic 180 6 1 4, ic 202 7 1 3, ic 215 0 1 7, ic 238 0 1 8, ic 238 0 2 6, ic 238 4 2 6, ic 239 0 1 3, ic 240 0 4 8, ic 242 2 1 4, ic 242 2 2 4, ic 245 0 1 3, ic 245 5 2 3, ic 245 6 1 3, ic 245 7 2 3, ic 245 9 2 3, ic 247 0 2 2, ic 250 9 9 2, ic 250 13 1 4, ic 250 16 1 4, ic 251 0 4 9, ic 251 3 1 2, ic 251 3 4 3, ic 251 3 15 7, ic 251 5 1 4, ic 251 5 2 4, ic 251 6 1 4, ic 251 6 2 4, ic 251 7 1 2, ic 251 7 2 3, ic 252 0 1 2, ic 252 0 3 2, ic 252 0 5 3, ic 252 4 1 5, ic 252 4 2 5, ic 252 8 1 5, ic 252 9 1 2, ic 252 9 2 2, ic 252 9 3 2, ic 252 15 1 4, ic 252 19 1 20, ic 252 27 3 5, ic 252 28 1 3, ic 252 28 3 12, ic 252 36 1 2, ic 252 36 5 3, ic 252 39 8 4, ic 255 2 1 4, ic 260 2 2 4, ic 260 2 3 8, ic 260 12 1 4, ic 260 20 1 6, ic 260 27 1 3, ic 260 34 1 3, ic 260 45 1 2, ic 260 46 1 4, ic 260 48 1 4, ic 260 49 2 4, ic 287 0 1 7, ic 291 4 1 9]

def law_322ac0000000067Refs : List Ref := [
  mkRef 132 11 1 153 0 1 0,
]

def law_322ac0000000067DanglingRefs : List Ref := [
]

def law_322ac0000000067RefsOk : Bool := law_322ac0000000067Refs.all (refOkIn law_322ac0000000067Articles law_322ac0000000067ParaCounts law_322ac0000000067ItemCounts)

theorem law_322ac0000000067_refs_ok : law_322ac0000000067RefsOk = true := by native_decide
theorem law_322ac0000000067_dangling_refs_not_ok : law_322ac0000000067DanglingRefs.all (fun r => !(refOkIn law_322ac0000000067Articles law_322ac0000000067ParaCounts law_322ac0000000067ItemCounts r)) = true := by native_decide
theorem law_322ac0000000067_refs_count : law_322ac0000000067Refs.length = 1 := by native_decide

-- 外部参照: 国の利害に関係のある訴訟についての法務大臣の権限等に関する法律 (昭和二十二年法律第百九十四号)
def law_322ac0000000194Articles : List ArticleId := [aid 1 0, aid 2 0, aid 3 0, aid 4 0, aid 5 0, aid 6 0, aid 6 2, aid 6 3, aid 7 0, aid 8 0, aid 9 0, aid 10 0]

def law_322ac0000000194ParaCounts : List ParaCount := [pc 1 0 1, pc 2 0 4, pc 3 0 1, pc 4 0 1, pc 5 0 3, pc 6 0 2, pc 6 2 5, pc 6 3 5, pc 7 0 4, pc 8 0 1, pc 9 0 1, pc 10 0 1]

def law_322ac0000000194ItemCounts : List ItemCount := []

def law_322ac0000000194Refs : List Ref := [
  mkRef 132 11 1 2 0 0 0,
  mkRef 132 11 1 5 0 1 0,
  mkRef 132 11 1 6 0 2 0,
  mkRef 132 11 1 6 2 4 0,
  mkRef 132 11 1 6 3 4 0,
  mkRef 132 11 1 7 0 3 0,
]

def law_322ac0000000194DanglingRefs : List Ref := [
]

def law_322ac0000000194RefsOk : Bool := law_322ac0000000194Refs.all (refOkIn law_322ac0000000194Articles law_322ac0000000194ParaCounts law_322ac0000000194ItemCounts)

theorem law_322ac0000000194_refs_ok : law_322ac0000000194RefsOk = true := by native_decide
theorem law_322ac0000000194_dangling_refs_not_ok : law_322ac0000000194DanglingRefs.all (fun r => !(refOkIn law_322ac0000000194Articles law_322ac0000000194ParaCounts law_322ac0000000194ItemCounts r)) = true := by native_decide
theorem law_322ac0000000194_refs_count : law_322ac0000000194Refs.length = 6 := by native_decide

-- 外部参照: 不正競争防止法 (平成五年法律第四十七号)
def law_405ac0000000047Articles : List ArticleId := [aid 1 0, aid 2 0, aid 3 0, aid 4 0, aid 5 0, aid 5 2, aid 6 0, aid 7 0, aid 8 0, aid 9 0, aid 10 0, aid 11 0, aid 12 0, aid 13 0, aid 14 0, aid 15 0, aid 16 0, aid 17 0, aid 18 0, aid 19 0, aid 19 2, aid 19 3, aid 19 4, aid 20 0, aid 21 0, aid 22 0, aid 23 0, aid 24 0, aid 25 0, aid 26 0, aid 27 0, aid 28 0, aid 29 0, aid 30 0, aid 31 0, aid 32 0, aid 33 0, aid 33 2, aid 34 0, aid 35 0, aid 36 0, aid 37 0, aid 38 0, aid 39 0, aid 40 0]

def law_405ac0000000047ParaCounts : List ParaCount := [pc 1 0 1, pc 2 0 11, pc 3 0 2, pc 4 0 1, pc 5 0 5, pc 5 2 4, pc 6 0 1, pc 7 0 5, pc 8 0 1, pc 9 0 1, pc 10 0 5, pc 11 0 5, pc 12 0 3, pc 13 0 5, pc 14 0 1, pc 15 0 2, pc 16 0 3, pc 17 0 1, pc 18 0 2, pc 19 0 2, pc 19 2 2, pc 19 3 1, pc 19 4 2, pc 20 0 1, pc 21 0 15, pc 22 0 3, pc 23 0 5, pc 24 0 2, pc 25 0 2, pc 26 0 2, pc 27 0 1, pc 28 0 1, pc 29 0 1, pc 30 0 2, pc 31 0 1, pc 32 0 4, pc 33 0 1, pc 33 2 2, pc 34 0 1, pc 35 0 4, pc 36 0 3, pc 37 0 2, pc 38 0 2, pc 39 0 1, pc 40 0 1]

def law_405ac0000000047ItemCounts : List ItemCount := [ic 2 0 1 22, ic 5 0 1 2, ic 5 0 3 6, ic 5 2 3 3, ic 10 0 1 2, ic 10 0 2 3, ic 15 0 1 2, ic 18 0 2 5, ic 19 0 1 10, ic 19 0 2 3, ic 21 0 1 5, ic 21 0 2 5, ic 21 0 3 7, ic 21 0 4 4, ic 21 0 5 3, ic 21 0 13 2, ic 22 0 1 3, ic 29 0 1 2, ic 37 0 1 6]

def law_405ac0000000047Refs : List Ref := [
  mkRef 6 2 1 2 0 1 0,
  mkRef 92 0 1 2 0 6 0,
]

def law_405ac0000000047DanglingRefs : List Ref := [
]

def law_405ac0000000047RefsOk : Bool := law_405ac0000000047Refs.all (refOkIn law_405ac0000000047Articles law_405ac0000000047ParaCounts law_405ac0000000047ItemCounts)

theorem law_405ac0000000047_refs_ok : law_405ac0000000047RefsOk = true := by native_decide
theorem law_405ac0000000047_dangling_refs_not_ok : law_405ac0000000047DanglingRefs.all (fun r => !(refOkIn law_405ac0000000047Articles law_405ac0000000047ParaCounts law_405ac0000000047ItemCounts r)) = true := by native_decide
theorem law_405ac0000000047_refs_count : law_405ac0000000047Refs.length = 2 := by native_decide

-- 外部参照: 株式等の振替に関する法律 (平成十三年法律第七十五号)
def law_413ac0000000075_2Articles : List ArticleId := [aid 1 0, aid 2 0, aid 3 0, aid 4 0, aid 5 0, aid 6 0, aid 6 2, aid 7 0, aid 8 0, aid 9 0, aid 10 0, aid 11 0, aid 12 0, aid 13 0, aid 14 0, aid 15 0, aid 16 0, aid 17 0, aid 18 0, aid 19 0, aid 20 0, aid 21 0, aid 22 0, aid 23 0, aid 24 0, aid 25 0, aid 26 0, aid 27 0, aid 28 0, aid 29 0, aid 30 0, aid 31 0, aid 32 0, aid 33 0, aid 34 0, aid 35 0, aid 36 0, aid 37 0, aid 38 0, aid 39 0, aid 40 0, aid 41 0, aid 42 0, aid 43 0, aid 44 0, aid 45 0, aid 46 0, aid 47 0, aid 48 0, aid 49 0, aid 50 0, aid 51 0, aid 52 0, aid 53 0, aid 54 0, aid 55 0, aid 56 0, aid 57 0, aid 58 0, aid 59 0, aid 60 0, aid 61 0, aid 61 2, aid 62 0, aid 63 0, aid 64 0, aid 65 0, aid 65 2, aid 66 0, aid 67 0, aid 68 0, aid 69 0, aid 69 2, aid 70 0, aid 70 2, aid 70 3, aid 71 0, aid 72 0, aid 73 0, aid 74 0, aid 75 0, aid 76 0, aid 77 0, aid 78 0, aid 79 0, aid 80 0, aid 81 0, aid 82 0, aid 83 0, aid 84 0, aid 85 0, aid 86 0, aid 86 2, aid 86 3, aid 86 4, aid 87 0, aid 88 0, aid 89 0, aid 90 0, aid 91 0, aid 92 0, aid 93 0, aid 94 0, aid 95 0, aid 96 0, aid 97 0, aid 98 0, aid 99 0, aid 100 0, aid 101 0, aid 102 0, aid 103 0, aid 104 0, aid 105 0, aid 106 0, aid 107 0, aid 108 0, aid 109 0, aid 110 0, aid 111 0, aid 112 0, aid 113 0, aid 114 0, aid 115 0, aid 116 0, aid 116 2, aid 117 0, aid 117 2, aid 118 0, aid 119 0, aid 120 0, aid 121 0, aid 121 2, aid 121 3, aid 121 4, aid 121 5, aid 122 0, aid 122 2, aid 123 0, aid 123 2, aid 124 0, aid 124 2, aid 125 0, aid 126 0, aid 127 0, aid 127 2, aid 127 3, aid 127 4, aid 127 5, aid 127 6, aid 127 7, aid 127 8, aid 127 9, aid 127 10, aid 127 11, aid 127 12, aid 127 13, aid 127 14, aid 127 15, aid 127 16, aid 127 17, aid 127 18, aid 127 19, aid 127 20, aid 127 21, aid 127 22, aid 127 23, aid 127 24, aid 127 25, aid 127 26, aid 127 27, aid 127 28, aid 127 29, aid 127 30, aid 127 31, aid 127 32, aid 128 0, aid 129 0, aid 130 0, aid 131 0, aid 132 0, aid 133 0, aid 133 2, aid 134 0, aid 135 0, aid 136 0, aid 137 0, aid 138 0, aid 139 0, aid 140 0, aid 141 0, aid 142 0, aid 143 0, aid 144 0, aid 145 0, aid 146 0, aid 147 0, aid 148 0, aid 149 0, aid 150 0, aid 151 0, aid 152 0, aid 153 0, aid 154 0, aid 155 0, aid 156 0, aid 157 0, aid 158 0, aid 159 0, aid 159 2, aid 160 0, aid 160 2, aid 161 0, aid 162 0, aid 163 0, aid 164 0, aid 165 0, aid 166 0, aid 167 0, aid 168 0, aid 169 0, aid 169 2, aid 170 0, aid 171 0, aid 172 0, aid 173 0, aid 174 0, aid 175 0, aid 176 0, aid 177 0, aid 178 0, aid 179 0, aid 180 0, aid 181 0, aid 182 0, aid 183 0, aid 184 0, aid 185 0, aid 186 0, aid 187 0, aid 188 0, aid 189 0, aid 189 2, aid 190 0, aid 191 0, aid 192 0, aid 193 0, aid 194 0, aid 195 0, aid 196 0, aid 197 0, aid 198 0, aid 198 2, aid 199 0, aid 200 0, aid 201 0, aid 202 0, aid 203 0, aid 204 0, aid 205 0, aid 206 0, aid 207 0, aid 208 0, aid 209 0, aid 210 0, aid 211 0, aid 212 0, aid 213 0, aid 214 0, aid 215 0, aid 216 0, aid 217 0, aid 218 0, aid 219 0, aid 220 0, aid 221 0, aid 222 0, aid 223 0, aid 223 2, aid 224 0, aid 225 0, aid 226 0, aid 227 0, aid 228 0, aid 229 0, aid 230 0, aid 231 0, aid 232 0, aid 233 0, aid 234 0, aid 235 0, aid 236 0, aid 237 0, aid 238 0, aid 239 0, aid 240 0, aid 241 0, aid 242 0, aid 243 0, aid 244 0, aid 245 0, aid 246 0, aid 247 0, aid 247 2, aid 247 3, aid 247 4, aid 248 0, aid 249 0, aid 250 0, aid 251 0, aid 252 0, aid 253 0, aid 254 0, aid 255 0, aid 256 0, aid 257 0, aid 258 0, aid 259 0, aid 260 0, aid 261 0, aid 262 0, aid 263 0, aid 264 0, aid 265 0, aid 266 0, aid 267 0, aid 268 0, aid 269 0, aid 269 2, aid 270 0, aid 271 0, aid 272 0, aid 273 0, aid 274 0, aid 275 0, aid 276 0, aid 277 0, aid 278 0, aid 279 0, aid 280 0, aid 281 0, aid 282 0, aid 283 0, aid 284 0, aid 285 0, aid 286 0, aid 287 0, aid 288 0, aid 289 0, aid 290 0, aid 291 0, aid 292 0, aid 293 0, aid 294 0, aid 295 0, aid 296 0, aid 297 0]

def law_413ac0000000075_2ParaCounts : List ParaCount := [pc 1 0 1, pc 2 0 11, pc 3 0 2, pc 4 0 3, pc 5 0 3, pc 6 0 2, pc 6 2 1, pc 7 0 1, pc 8 0 1, pc 9 0 2, pc 10 0 2, pc 11 0 2, pc 12 0 3, pc 13 0 3, pc 14 0 1, pc 15 0 1, pc 16 0 2, pc 17 0 1, pc 18 0 2, pc 19 0 1, pc 20 0 3, pc 21 0 1, pc 22 0 2, pc 23 0 1, pc 24 0 5, pc 25 0 6, pc 26 0 1, pc 27 0 6, pc 28 0 1, pc 29 0 6, pc 30 0 1, pc 31 0 7, pc 32 0 1, pc 33 0 1, pc 34 0 4, pc 35 0 1, pc 36 0 4, pc 37 0 1, pc 38 0 3, pc 39 0 1, pc 40 0 1, pc 41 0 3, pc 42 0 1, pc 43 0 3, pc 44 0 2, pc 45 0 2, pc 46 0 1, pc 47 0 3, pc 48 0 1, pc 49 0 1, pc 50 0 1, pc 51 0 3, pc 52 0 1, pc 53 0 1, pc 54 0 1, pc 55 0 2, pc 56 0 1, pc 57 0 1, pc 58 0 1, pc 59 0 4, pc 60 0 6, pc 61 0 1, pc 61 2 2, pc 62 0 2, pc 63 0 2, pc 64 0 2, pc 65 0 1, pc 65 2 1, pc 66 0 1, pc 67 0 3, pc 68 0 6, pc 69 0 3, pc 69 2 5, pc 70 0 8, pc 70 2 3, pc 70 3 4, pc 71 0 8, pc 72 0 1, pc 73 0 1, pc 74 0 1, pc 75 0 2, pc 76 0 1, pc 77 0 1, pc 78 0 5, pc 79 0 5, pc 80 0 2, pc 81 0 2, pc 82 0 3, pc 83 0 3, pc 84 0 4, pc 85 0 2, pc 86 0 4, pc 86 2 4, pc 86 3 3, pc 86 4 1, pc 87 0 2, pc 88 0 1, pc 89 0 2, pc 90 0 3, pc 91 0 6, pc 92 0 3, pc 93 0 7, pc 94 0 7, pc 95 0 8, pc 96 0 7, pc 97 0 1, pc 98 0 1, pc 99 0 1, pc 100 0 2, pc 101 0 1, pc 102 0 1, pc 103 0 5, pc 104 0 5, pc 105 0 2, pc 106 0 2, pc 107 0 6, pc 108 0 5, pc 109 0 3, pc 110 0 3, pc 111 0 3, pc 112 0 1, pc 113 0 1, pc 114 0 2, pc 115 0 1, pc 116 0 1, pc 116 2 1, pc 117 0 1, pc 117 2 1, pc 118 0 1, pc 119 0 1, pc 120 0 1, pc 121 0 1, pc 121 2 6, pc 121 3 6, pc 121 4 4, pc 121 5 1, pc 122 0 1, pc 122 2 6, pc 123 0 1, pc 123 2 1, pc 124 0 1, pc 124 2 6, pc 125 0 1, pc 126 0 2, pc 127 0 1, pc 127 2 2, pc 127 3 3, pc 127 4 6, pc 127 5 3, pc 127 6 5, pc 127 7 8, pc 127 8 3, pc 127 9 8, pc 127 10 4, pc 127 11 5, pc 127 12 5, pc 127 13 5, pc 127 14 5, pc 127 15 1, pc 127 16 1, pc 127 17 1, pc 127 18 2, pc 127 19 1, pc 127 20 1, pc 127 21 5, pc 127 22 5, pc 127 23 2, pc 127 24 2, pc 127 25 3, pc 127 26 1, pc 127 27 4, pc 127 28 1, pc 127 29 2, pc 127 30 1, pc 127 31 1, pc 127 32 2, pc 128 0 2, pc 129 0 6, pc 130 0 3, pc 131 0 5, pc 132 0 8, pc 133 0 3, pc 133 2 4, pc 134 0 6, pc 135 0 4, pc 136 0 5, pc 137 0 5, pc 138 0 6, pc 139 0 1, pc 140 0 1, pc 141 0 1, pc 142 0 2, pc 143 0 1, pc 144 0 1, pc 145 0 6, pc 146 0 6, pc 147 0 4, pc 148 0 4, pc 149 0 3, pc 150 0 6, pc 151 0 8, pc 152 0 3, pc 153 0 1, pc 154 0 5, pc 155 0 8, pc 156 0 3, pc 157 0 4, pc 158 0 2, pc 159 0 3, pc 159 2 2, pc 160 0 5, pc 160 2 4, pc 161 0 3, pc 162 0 2, pc 163 0 1, pc 164 0 3, pc 165 0 6, pc 166 0 3, pc 167 0 5, pc 168 0 8, pc 169 0 3, pc 169 2 4, pc 170 0 6, pc 171 0 4, pc 172 0 1, pc 173 0 1, pc 174 0 1, pc 175 0 1, pc 176 0 2, pc 177 0 1, pc 178 0 1, pc 179 0 5, pc 180 0 5, pc 181 0 2, pc 182 0 2, pc 183 0 8, pc 184 0 4, pc 185 0 4, pc 186 0 5, pc 187 0 2, pc 188 0 1, pc 189 0 5, pc 189 2 3, pc 190 0 1, pc 191 0 2, pc 192 0 2, pc 193 0 3, pc 194 0 6, pc 195 0 3, pc 196 0 5, pc 197 0 8, pc 198 0 3, pc 198 2 4, pc 199 0 8, pc 200 0 4, pc 201 0 1, pc 202 0 6, pc 203 0 6, pc 204 0 1, pc 205 0 1, pc 206 0 1, pc 207 0 2, pc 208 0 1, pc 209 0 1, pc 210 0 6, pc 211 0 5, pc 212 0 2, pc 213 0 2, pc 214 0 3, pc 215 0 8, pc 216 0 5, pc 217 0 4, pc 218 0 5, pc 219 0 2, pc 220 0 1, pc 221 0 2, pc 222 0 6, pc 223 0 5, pc 223 2 3, pc 224 0 1, pc 225 0 2, pc 226 0 3, pc 227 0 4, pc 228 0 2, pc 229 0 1, pc 230 0 7, pc 231 0 1, pc 232 0 2, pc 233 0 3, pc 234 0 2, pc 235 0 2, pc 236 0 3, pc 237 0 2, pc 238 0 4, pc 239 0 2, pc 240 0 6, pc 241 0 4, pc 242 0 5, pc 243 0 3, pc 244 0 1, pc 245 0 4, pc 246 0 2, pc 247 0 2, pc 247 2 2, pc 247 3 2, pc 247 4 1, pc 248 0 2, pc 249 0 2, pc 250 0 1, pc 251 0 2, pc 252 0 1, pc 253 0 1, pc 254 0 2, pc 255 0 1, pc 256 0 4, pc 257 0 8, pc 258 0 6, pc 259 0 8, pc 260 0 7, pc 261 0 1, pc 262 0 4, pc 263 0 1, pc 264 0 4, pc 265 0 4, pc 266 0 8, pc 267 0 7, pc 268 0 1, pc 269 0 1, pc 269 2 1, pc 270 0 1, pc 271 0 4, pc 272 0 3, pc 273 0 8, pc 274 0 7, pc 275 0 1, pc 276 0 1, pc 277 0 1, pc 278 0 5, pc 279 0 1, pc 280 0 1, pc 281 0 1, pc 282 0 2, pc 283 0 1, pc 284 0 1, pc 285 0 7, pc 286 0 3, pc 287 0 1, pc 288 0 3, pc 289 0 1, pc 290 0 1, pc 291 0 1, pc 292 0 1, pc 293 0 1, pc 294 0 1, pc 295 0 1, pc 296 0 1, pc 297 0 1]

def law_413ac0000000075_2ItemCounts : List ItemCount := [ic 2 0 1 24, ic 2 0 7 3, ic 2 0 9 3, ic 3 0 1 7, ic 4 0 1 6, ic 4 0 2 7, ic 11 0 1 7, ic 22 0 1 4, ic 23 0 1 4, ic 25 0 4 2, ic 27 0 2 2, ic 27 0 4 2, ic 29 0 2 2, ic 29 0 4 2, ic 31 0 2 2, ic 31 0 4 2, ic 40 0 1 2, ic 41 0 1 2, ic 44 0 1 13, ic 47 0 1 4, ic 56 0 1 8, ic 58 0 1 44, ic 66 0 1 2, ic 68 0 2 2, ic 68 0 3 6, ic 68 0 4 3, ic 68 0 5 3, ic 69 0 1 7, ic 69 0 2 2, ic 69 2 1 4, ic 70 0 3 4, ic 70 0 4 4, ic 70 0 5 4, ic 70 0 7 2, ic 70 2 2 2, ic 71 0 3 2, ic 71 0 4 2, ic 71 0 5 2, ic 78 0 1 2, ic 79 0 1 2, ic 79 0 2 2, ic 79 0 4 2, ic 79 0 5 2, ic 80 0 1 2, ic 80 0 2 2, ic 81 0 1 2, ic 81 0 2 2, ic 86 0 1 4, ic 91 0 2 2, ic 91 0 3 6, ic 91 0 4 3, ic 91 0 5 3, ic 92 0 1 5, ic 92 0 2 2, ic 93 0 5 2, ic 93 0 6 2, ic 94 0 5 2, ic 94 0 6 2, ic 95 0 3 4, ic 95 0 4 4, ic 95 0 5 4, ic 95 0 7 2, ic 96 0 3 2, ic 96 0 4 2, ic 96 0 5 2, ic 103 0 1 2, ic 104 0 1 2, ic 104 0 2 2, ic 104 0 4 2, ic 104 0 5 2, ic 105 0 1 2, ic 105 0 2 2, ic 106 0 1 2, ic 106 0 2 2, ic 107 0 1 2, ic 108 0 1 2, ic 108 0 2 2, ic 108 0 4 2, ic 108 0 5 2, ic 109 0 1 2, ic 109 0 2 2, ic 109 0 3 3, ic 110 0 1 2, ic 110 0 2 2, ic 110 0 3 3, ic 121 2 1 4, ic 121 2 4 2, ic 121 2 5 2, ic 121 3 1 5, ic 121 3 4 3, ic 121 3 5 3, ic 121 4 1 2, ic 122 2 1 4, ic 122 2 4 2, ic 122 2 5 2, ic 124 2 1 4, ic 124 2 4 2, ic 124 2 5 2, ic 127 4 2 2, ic 127 4 3 7, ic 127 4 4 3, ic 127 4 5 3, ic 127 5 1 8, ic 127 5 2 2, ic 127 6 1 4, ic 127 7 3 4, ic 127 7 4 4, ic 127 7 5 4, ic 127 7 7 2, ic 127 8 2 2, ic 127 9 3 2, ic 127 9 4 2, ic 127 9 5 2, ic 127 10 1 2, ic 127 11 1 4, ic 127 12 1 4, ic 127 13 1 7, ic 127 13 3 2, ic 127 14 1 7, ic 127 21 1 2, ic 127 22 1 2, ic 127 22 2 2, ic 127 22 4 2, ic 127 22 5 2, ic 127 23 1 2, ic 127 23 2 2, ic 127 24 1 2, ic 127 24 2 2, ic 129 0 2 2, ic 129 0 3 7, ic 129 0 4 3, ic 129 0 5 3, ic 130 0 1 9, ic 130 0 2 2, ic 131 0 1 4, ic 132 0 3 6, ic 132 0 4 5, ic 132 0 5 5, ic 132 0 7 3, ic 133 0 2 2, ic 134 0 4 2, ic 134 0 5 2, ic 135 0 1 2, ic 136 0 1 4, ic 137 0 1 4, ic 138 0 1 7, ic 138 0 3 2, ic 145 0 1 2, ic 146 0 1 2, ic 146 0 2 2, ic 146 0 4 2, ic 146 0 5 2, ic 147 0 1 2, ic 147 0 3 4, ic 148 0 1 2, ic 151 0 1 7, ic 151 0 2 3, ic 152 0 3 2, ic 154 0 3 4, ic 159 0 3 2, ic 159 2 2 4, ic 162 0 1 2, ic 165 0 2 2, ic 165 0 3 6, ic 165 0 4 3, ic 165 0 5 3, ic 166 0 1 9, ic 166 0 2 2, ic 167 0 1 4, ic 168 0 3 6, ic 168 0 4 5, ic 168 0 5 5, ic 168 0 7 3, ic 169 0 2 2, ic 170 0 4 2, ic 170 0 5 2, ic 171 0 1 2, ic 179 0 1 2, ic 180 0 1 2, ic 180 0 2 2, ic 180 0 4 2, ic 180 0 5 2, ic 181 0 1 2, ic 182 0 1 2, ic 186 0 2 3, ic 194 0 2 2, ic 194 0 3 6, ic 194 0 4 3, ic 194 0 5 3, ic 195 0 1 9, ic 195 0 2 2, ic 196 0 1 4, ic 197 0 3 6, ic 197 0 4 5, ic 197 0 5 5, ic 197 0 7 3, ic 198 0 2 2, ic 199 0 3 2, ic 199 0 4 2, ic 199 0 5 2, ic 200 0 1 2, ic 202 0 3 3, ic 202 0 4 2, ic 202 0 5 2, ic 203 0 3 4, ic 203 0 4 2, ic 203 0 5 2, ic 210 0 1 2, ic 210 0 2 3, ic 211 0 1 2, ic 211 0 2 2, ic 211 0 4 2, ic 211 0 5 2, ic 212 0 1 2, ic 212 0 2 2, ic 213 0 1 2, ic 213 0 2 2, ic 218 0 2 3, ic 222 0 1 4, ic 222 0 5 2, ic 225 0 1 3, ic 230 0 3 3, ic 230 0 4 2, ic 230 0 5 2, ic 240 0 3 4, ic 240 0 4 2, ic 240 0 5 2, ic 241 0 1 2, ic 242 0 1 4, ic 276 0 1 4, ic 282 0 1 2, ic 289 0 1 8, ic 290 0 1 2, ic 291 0 1 5, ic 293 0 1 5, ic 294 0 1 3, ic 295 0 1 15, ic 296 0 1 6, ic 297 0 1 2]

def law_413ac0000000075_2Refs : List Ref := [
  mkRef 76 0 1 278 0 1 0,
]

def law_413ac0000000075_2DanglingRefs : List Ref := [
]

def law_413ac0000000075_2RefsOk : Bool := law_413ac0000000075_2Refs.all (refOkIn law_413ac0000000075_2Articles law_413ac0000000075_2ParaCounts law_413ac0000000075_2ItemCounts)

theorem law_413ac0000000075_2_refs_ok : law_413ac0000000075_2RefsOk = true := by native_decide
theorem law_413ac0000000075_2_dangling_refs_not_ok : law_413ac0000000075_2DanglingRefs.all (fun r => !(refOkIn law_413ac0000000075_2Articles law_413ac0000000075_2ParaCounts law_413ac0000000075_2ItemCounts r)) = true := by native_decide
theorem law_413ac0000000075_2_refs_count : law_413ac0000000075_2Refs.length = 1 := by native_decide

-- 外部参照: 民間事業者による信書の送達に関する法律 (平成十四年法律第九十九号)
def law_414ac0000000099Articles : List ArticleId := [aid 1 0, aid 2 0, aid 3 0, aid 4 0, aid 5 0, aid 6 0, aid 7 0, aid 8 0, aid 9 0, aid 10 0, aid 11 0, aid 12 0, aid 13 0, aid 14 0, aid 15 0, aid 16 0, aid 17 0, aid 18 0, aid 19 0, aid 20 0, aid 21 0, aid 22 0, aid 23 0, aid 24 0, aid 25 0, aid 26 0, aid 27 0, aid 28 0, aid 29 0, aid 30 0, aid 31 0, aid 32 0, aid 33 0, aid 34 0, aid 35 0, aid 36 0, aid 37 0, aid 38 0, aid 39 0, aid 40 0, aid 41 0, aid 42 0, aid 43 0, aid 44 0, aid 45 0, aid 46 0, aid 47 0, aid 48 0, aid 49 0, aid 50 0, aid 51 0, aid 52 0]

def law_414ac0000000099ParaCounts : List ParaCount := [pc 1 0 1, pc 2 0 9, pc 3 0 1, pc 4 0 1, pc 5 0 2, pc 6 0 1, pc 7 0 2, pc 8 0 1, pc 9 0 1, pc 10 0 1, pc 11 0 1, pc 12 0 3, pc 13 0 4, pc 14 0 4, pc 15 0 3, pc 16 0 4, pc 17 0 2, pc 18 0 1, pc 19 0 3, pc 20 0 1, pc 21 0 2, pc 22 0 3, pc 23 0 2, pc 24 0 2, pc 25 0 1, pc 26 0 1, pc 27 0 1, pc 28 0 1, pc 29 0 1, pc 30 0 2, pc 31 0 1, pc 32 0 1, pc 33 0 3, pc 34 0 1, pc 35 0 2, pc 36 0 1, pc 37 0 4, pc 38 0 1, pc 39 0 3, pc 40 0 3, pc 41 0 1, pc 42 0 1, pc 43 0 1, pc 44 0 2, pc 45 0 3, pc 46 0 1, pc 47 0 1, pc 48 0 2, pc 49 0 1, pc 50 0 1, pc 51 0 1, pc 52 0 1]

def law_414ac0000000099ItemCounts : List ItemCount := [ic 2 0 4 2, ic 2 0 7 3, ic 3 0 1 4, ic 7 0 1 3, ic 8 0 1 3, ic 9 0 1 4, ic 16 0 2 4, ic 17 0 2 2, ic 23 0 2 2, ic 24 0 2 2, ic 27 0 1 4, ic 28 0 1 2, ic 30 0 1 3, ic 31 0 1 3, ic 33 0 2 2, ic 36 0 1 3, ic 38 0 1 4, ic 47 0 1 10, ic 48 0 1 4, ic 52 0 1 2]

def law_414ac0000000099Refs : List Ref := [
  mkRef 107 0 1 2 0 6 0,
  mkRef 107 0 1 2 0 9 0,
  mkRef 107 0 1 2 0 2 0,
]

def law_414ac0000000099DanglingRefs : List Ref := [
]

def law_414ac0000000099RefsOk : Bool := law_414ac0000000099Refs.all (refOkIn law_414ac0000000099Articles law_414ac0000000099ParaCounts law_414ac0000000099ItemCounts)

theorem law_414ac0000000099_refs_ok : law_414ac0000000099RefsOk = true := by native_decide
theorem law_414ac0000000099_dangling_refs_not_ok : law_414ac0000000099DanglingRefs.all (fun r => !(refOkIn law_414ac0000000099Articles law_414ac0000000099ParaCounts law_414ac0000000099ItemCounts r)) = true := by native_decide
theorem law_414ac0000000099_refs_count : law_414ac0000000099Refs.length = 3 := by native_decide

-- 外部参照: 知的財産基本法 (平成十四年法律第百二十二号)
def law_414ac0000000122Articles : List ArticleId := [aid 1 0, aid 2 0, aid 3 0, aid 4 0, aid 5 0, aid 6 0, aid 7 0, aid 8 0, aid 9 0, aid 10 0, aid 11 0, aid 12 0, aid 13 0, aid 14 0, aid 15 0, aid 16 0, aid 17 0, aid 18 0, aid 19 0, aid 20 0, aid 21 0, aid 22 0, aid 23 0, aid 24 0, aid 25 0, aid 26 0, aid 27 0, aid 28 0, aid 29 0, aid 30 0, aid 31 0, aid 32 0, aid 33 0]

def law_414ac0000000122ParaCounts : List ParaCount := [pc 1 0 1, pc 2 0 3, pc 3 0 1, pc 4 0 1, pc 5 0 1, pc 6 0 1, pc 7 0 3, pc 8 0 2, pc 9 0 1, pc 10 0 1, pc 11 0 1, pc 12 0 1, pc 13 0 1, pc 14 0 2, pc 15 0 1, pc 16 0 2, pc 17 0 1, pc 18 0 2, pc 19 0 2, pc 20 0 1, pc 21 0 1, pc 22 0 1, pc 23 0 7, pc 24 0 1, pc 25 0 1, pc 26 0 1, pc 27 0 2, pc 28 0 2, pc 29 0 2, pc 30 0 2, pc 31 0 1, pc 32 0 1, pc 33 0 1]

def law_414ac0000000122ItemCounts : List ItemCount := [ic 23 0 2 4, ic 25 0 1 2, ic 29 0 2 2]

def law_414ac0000000122Refs : List Ref := [
  mkRef 3 5 3 2 0 2 0,
]

def law_414ac0000000122DanglingRefs : List Ref := [
]

def law_414ac0000000122RefsOk : Bool := law_414ac0000000122Refs.all (refOkIn law_414ac0000000122Articles law_414ac0000000122ParaCounts law_414ac0000000122ItemCounts)

theorem law_414ac0000000122_refs_ok : law_414ac0000000122RefsOk = true := by native_decide
theorem law_414ac0000000122_dangling_refs_not_ok : law_414ac0000000122DanglingRefs.all (fun r => !(refOkIn law_414ac0000000122Articles law_414ac0000000122ParaCounts law_414ac0000000122ItemCounts r)) = true := by native_decide
theorem law_414ac0000000122_refs_count : law_414ac0000000122Refs.length = 1 := by native_decide

-- 外部参照: 会社法 (平成十七年法律第八十六号)
def law_417ac0000000086Articles : List ArticleId := [aid 1 0, aid 2 0, aid 3 0, aid 4 0, aid 5 0, aid 6 0, aid 7 0, aid 8 0, aid 9 0, aid 10 0, aid 11 0, aid 12 0, aid 13 0, aid 14 0, aid 15 0, aid 16 0, aid 17 0, aid 18 0, aid 19 0, aid 20 0, aid 21 0, aid 22 0, aid 23 0, aid 23 2, aid 24 0, aid 25 0, aid 26 0, aid 27 0, aid 28 0, aid 29 0, aid 30 0, aid 31 0, aid 32 0, aid 33 0, aid 34 0, aid 35 0, aid 36 0, aid 37 0, aid 38 0, aid 39 0, aid 40 0, aid 41 0, aid 42 0, aid 43 0, aid 44 0, aid 45 0, aid 46 0, aid 47 0, aid 48 0, aid 49 0, aid 50 0, aid 51 0, aid 52 0, aid 52 2, aid 53 0, aid 54 0, aid 55 0, aid 56 0, aid 57 0, aid 58 0, aid 59 0, aid 60 0, aid 61 0, aid 62 0, aid 63 0, aid 64 0, aid 65 0, aid 66 0, aid 67 0, aid 68 0, aid 69 0, aid 70 0, aid 71 0, aid 72 0, aid 73 0, aid 74 0, aid 75 0, aid 76 0, aid 77 0, aid 78 0, aid 79 0, aid 80 0, aid 81 0, aid 82 0, aid 83 0, aid 84 0, aid 85 0, aid 86 0, aid 87 0, aid 88 0, aid 89 0, aid 90 0, aid 91 0, aid 92 0, aid 93 0, aid 94 0, aid 95 0, aid 96 0, aid 97 0, aid 98 0, aid 99 0, aid 100 0, aid 101 0, aid 102 0, aid 102 2, aid 103 0, aid 104 0, aid 105 0, aid 106 0, aid 107 0, aid 108 0, aid 109 0, aid 110 0, aid 111 0, aid 112 0, aid 113 0, aid 114 0, aid 115 0, aid 116 0, aid 117 0, aid 118 0, aid 119 0, aid 120 0, aid 121 0, aid 122 0, aid 123 0, aid 124 0, aid 125 0, aid 126 0, aid 127 0, aid 128 0, aid 129 0, aid 130 0, aid 131 0, aid 132 0, aid 133 0, aid 134 0, aid 135 0, aid 136 0, aid 137 0, aid 138 0, aid 139 0, aid 140 0, aid 141 0, aid 142 0, aid 143 0, aid 144 0, aid 145 0, aid 146 0, aid 147 0, aid 148 0, aid 149 0, aid 150 0, aid 151 0, aid 152 0, aid 153 0, aid 154 0, aid 154 2, aid 155 0, aid 156 0, aid 157 0, aid 158 0, aid 159 0, aid 160 0, aid 161 0, aid 162 0, aid 163 0, aid 164 0, aid 165 0, aid 166 0, aid 167 0, aid 168 0, aid 169 0, aid 170 0, aid 171 0, aid 171 2, aid 171 3, aid 172 0, aid 173 0, aid 173 2, aid 174 0, aid 175 0, aid 176 0, aid 177 0, aid 178 0, aid 179 0, aid 179 2, aid 179 3, aid 179 4, aid 179 5, aid 179 6, aid 179 7, aid 179 8, aid 179 9, aid 179 10, aid 180 0, aid 181 0, aid 182 0, aid 182 2, aid 182 3, aid 182 4, aid 182 5, aid 182 6, aid 183 0, aid 184 0, aid 185 0, aid 186 0, aid 187 0, aid 188 0, aid 189 0, aid 190 0, aid 191 0, aid 192 0, aid 193 0, aid 194 0, aid 195 0, aid 196 0, aid 197 0, aid 198 0, aid 199 0, aid 200 0, aid 201 0, aid 202 0, aid 202 2, aid 203 0, aid 204 0, aid 205 0, aid 206 0, aid 206 2, aid 207 0, aid 208 0, aid 209 0, aid 210 0, aid 211 0, aid 212 0, aid 213 0, aid 213 2, aid 213 3, aid 214 0, aid 215 0, aid 216 0, aid 217 0, aid 218 0, aid 219 0, aid 220 0, aid 221 0, aid 222 0, aid 223 0, aid 224 0, aid 225 0, aid 226 0, aid 227 0, aid 228 0, aid 229 0, aid 230 0, aid 231 0, aid 232 0, aid 233 0, aid 234 0, aid 235 0, aid 236 0, aid 237 0, aid 238 0, aid 239 0, aid 240 0, aid 241 0, aid 242 0, aid 243 0, aid 244 0, aid 244 2, aid 245 0, aid 246 0, aid 247 0, aid 248 0, aid 249 0, aid 250 0, aid 251 0, aid 252 0, aid 253 0, aid 254 0, aid 255 0, aid 256 0, aid 257 0, aid 258 0, aid 259 0, aid 260 0, aid 261 0, aid 262 0, aid 263 0, aid 264 0, aid 265 0, aid 266 0, aid 267 0, aid 268 0, aid 269 0, aid 270 0, aid 271 0, aid 272 0, aid 272 2, aid 273 0, aid 274 0, aid 275 0, aid 276 0, aid 277 0, aid 278 0, aid 279 0, aid 280 0, aid 281 0, aid 282 0, aid 283 0, aid 284 0, aid 285 0, aid 286 0, aid 286 2, aid 286 3, aid 287 0, aid 288 0, aid 289 0, aid 290 0, aid 291 0, aid 292 0, aid 293 0, aid 294 0, aid 295 0, aid 296 0, aid 297 0, aid 298 0, aid 299 0, aid 300 0, aid 301 0, aid 302 0, aid 303 0, aid 304 0, aid 305 0, aid 306 0, aid 307 0, aid 308 0, aid 309 0, aid 310 0, aid 311 0, aid 312 0, aid 313 0, aid 314 0, aid 315 0, aid 316 0, aid 317 0, aid 318 0, aid 319 0, aid 320 0, aid 321 0, aid 322 0, aid 323 0, aid 324 0, aid 325 0, aid 325 2, aid 325 3, aid 325 4, aid 325 5, aid 325 6, aid 325 7, aid 326 0, aid 327 0, aid 327 2, aid 328 0, aid 329 0, aid 330 0, aid 331 0, aid 331 2, aid 332 0, aid 333 0, aid 334 0, aid 335 0, aid 336 0, aid 337 0, aid 338 0, aid 339 0, aid 340 0, aid 341 0, aid 342 0, aid 342 2, aid 343 0, aid 344 0, aid 344 2, aid 345 0, aid 346 0, aid 347 0, aid 348 0, aid 348 2, aid 349 0, aid 350 0, aid 351 0, aid 352 0, aid 353 0, aid 354 0, aid 355 0, aid 356 0, aid 357 0, aid 358 0, aid 359 0, aid 360 0, aid 361 0, aid 362 0, aid 363 0, aid 364 0, aid 365 0, aid 366 0, aid 367 0, aid 368 0, aid 369 0, aid 370 0, aid 371 0, aid 372 0, aid 373 0, aid 374 0, aid 375 0, aid 376 0, aid 377 0, aid 378 0, aid 379 0, aid 380 0, aid 381 0, aid 382 0, aid 383 0, aid 384 0, aid 385 0, aid 386 0, aid 387 0, aid 388 0, aid 389 0, aid 390 0, aid 391 0, aid 392 0, aid 393 0, aid 394 0, aid 395 0, aid 396 0, aid 397 0, aid 398 0, aid 399 0, aid 399 2, aid 399 3, aid 399 4, aid 399 5, aid 399 6, aid 399 7, aid 399 8, aid 399 9, aid 399 10, aid 399 11, aid 399 12, aid 399 13, aid 399 14, aid 400 0, aid 401 0, aid 402 0, aid 403 0, aid 404 0, aid 405 0, aid 406 0, aid 407 0, aid 408 0, aid 409 0, aid 410 0, aid 411 0, aid 412 0, aid 413 0, aid 414 0, aid 415 0, aid 416 0, aid 417 0, aid 418 0, aid 419 0, aid 420 0, aid 421 0, aid 422 0, aid 423 0, aid 424 0, aid 425 0, aid 426 0, aid 427 0, aid 428 0, aid 429 0, aid 430 0, aid 430 2, aid 430 3, aid 431 0, aid 432 0, aid 433 0, aid 434 0, aid 435 0, aid 436 0, aid 437 0, aid 438 0, aid 439 0, aid 440 0, aid 441 0, aid 442 0, aid 443 0, aid 444 0, aid 445 0, aid 446 0, aid 447 0, aid 448 0, aid 449 0, aid 450 0, aid 451 0, aid 452 0, aid 453 0, aid 454 0, aid 455 0, aid 456 0, aid 457 0, aid 458 0, aid 459 0, aid 460 0, aid 461 0, aid 462 0, aid 463 0, aid 464 0, aid 465 0, aid 466 0, aid 467 0, aid 468 0, aid 469 0, aid 470 0, aid 471 0, aid 472 0, aid 473 0, aid 474 0, aid 475 0, aid 476 0, aid 477 0, aid 478 0, aid 479 0, aid 480 0, aid 481 0, aid 482 0, aid 483 0, aid 484 0, aid 485 0, aid 486 0, aid 487 0, aid 488 0, aid 489 0, aid 490 0, aid 491 0, aid 492 0, aid 493 0, aid 494 0, aid 495 0, aid 496 0, aid 497 0, aid 498 0, aid 499 0, aid 500 0, aid 501 0, aid 502 0, aid 503 0, aid 504 0, aid 505 0, aid 506 0, aid 507 0, aid 508 0, aid 509 0, aid 510 0, aid 511 0, aid 512 0, aid 513 0, aid 514 0, aid 515 0, aid 516 0, aid 517 0, aid 518 0, aid 518 2, aid 519 0, aid 520 0, aid 521 0, aid 522 0, aid 523 0, aid 524 0, aid 525 0, aid 526 0, aid 527 0, aid 528 0, aid 529 0, aid 530 0, aid 531 0, aid 532 0, aid 533 0, aid 534 0, aid 535 0, aid 536 0, aid 537 0, aid 538 0, aid 539 0, aid 540 0, aid 541 0, aid 542 0, aid 543 0, aid 544 0, aid 545 0, aid 546 0, aid 547 0, aid 548 0, aid 549 0, aid 550 0, aid 551 0, aid 552 0, aid 553 0, aid 554 0, aid 555 0, aid 556 0, aid 557 0, aid 558 0, aid 559 0, aid 560 0, aid 561 0, aid 562 0, aid 563 0, aid 564 0, aid 565 0, aid 566 0, aid 567 0, aid 568 0, aid 569 0, aid 570 0, aid 571 0, aid 572 0, aid 573 0, aid 574 0, aid 575 0, aid 576 0, aid 577 0, aid 578 0, aid 579 0, aid 580 0, aid 581 0, aid 582 0, aid 583 0, aid 584 0, aid 585 0, aid 586 0, aid 587 0, aid 588 0, aid 589 0, aid 590 0, aid 591 0, aid 592 0, aid 593 0, aid 594 0, aid 595 0, aid 596 0, aid 597 0, aid 598 0, aid 599 0, aid 600 0, aid 601 0, aid 602 0, aid 603 0, aid 604 0, aid 605 0, aid 606 0, aid 607 0, aid 608 0, aid 609 0, aid 610 0, aid 611 0, aid 612 0, aid 613 0, aid 614 0, aid 615 0, aid 616 0, aid 617 0, aid 618 0, aid 619 0, aid 620 0, aid 621 0, aid 622 0, aid 623 0, aid 624 0, aid 625 0, aid 626 0, aid 627 0, aid 628 0, aid 629 0, aid 630 0, aid 631 0, aid 632 0, aid 633 0, aid 634 0, aid 635 0, aid 636 0, aid 637 0, aid 638 0, aid 639 0, aid 640 0, aid 641 0, aid 642 0, aid 643 0, aid 644 0, aid 645 0, aid 646 0, aid 647 0, aid 648 0, aid 649 0, aid 650 0, aid 651 0, aid 652 0, aid 653 0, aid 654 0, aid 655 0, aid 656 0, aid 657 0, aid 658 0, aid 659 0, aid 660 0, aid 661 0, aid 662 0, aid 663 0, aid 664 0, aid 665 0, aid 666 0, aid 667 0, aid 668 0, aid 669 0, aid 670 0, aid 671 0, aid 672 0, aid 673 0, aid 674 0, aid 675 0, aid 676 0, aid 677 0, aid 678 0, aid 679 0, aid 680 0, aid 681 0, aid 682 0, aid 683 0, aid 684 0, aid 685 0, aid 686 0, aid 687 0, aid 688 0, aid 689 0, aid 690 0, aid 691 0, aid 692 0, aid 693 0, aid 694 0, aid 695 0, aid 695 2, aid 696 0, aid 697 0, aid 698 0, aid 699 0, aid 700 0, aid 701 0, aid 702 0, aid 703 0, aid 704 0, aid 705 0, aid 706 0, aid 707 0, aid 708 0, aid 709 0, aid 710 0, aid 711 0, aid 712 0, aid 713 0, aid 714 0, aid 714 2, aid 714 3, aid 714 4, aid 714 5, aid 714 6, aid 714 7, aid 715 0, aid 716 0, aid 717 0, aid 718 0, aid 719 0, aid 720 0, aid 721 0, aid 722 0, aid 723 0, aid 724 0, aid 725 0, aid 726 0, aid 727 0, aid 728 0, aid 729 0, aid 730 0, aid 731 0, aid 732 0, aid 733 0, aid 734 0, aid 735 0, aid 735 2, aid 736 0, aid 737 0, aid 738 0, aid 739 0, aid 740 0, aid 741 0, aid 742 0, aid 743 0, aid 744 0, aid 745 0, aid 746 0, aid 747 0, aid 748 0, aid 749 0, aid 750 0, aid 751 0, aid 752 0, aid 753 0, aid 754 0, aid 755 0, aid 756 0, aid 757 0, aid 758 0, aid 759 0, aid 760 0, aid 761 0, aid 762 0, aid 763 0, aid 764 0, aid 765 0, aid 766 0, aid 767 0, aid 768 0, aid 769 0, aid 770 0, aid 771 0, aid 772 0, aid 773 0, aid 774 0, aid 774 2, aid 774 3, aid 774 4, aid 774 5, aid 774 6, aid 774 7, aid 774 8, aid 774 9, aid 774 10, aid 774 11, aid 775 0, aid 776 0, aid 777 0, aid 778 0, aid 779 0, aid 780 0, aid 781 0, aid 782 0, aid 783 0, aid 784 0, aid 784 2, aid 785 0, aid 786 0, aid 787 0, aid 788 0, aid 789 0, aid 790 0, aid 791 0, aid 792 0, aid 793 0, aid 794 0, aid 795 0, aid 796 0, aid 796 2, aid 797 0, aid 798 0, aid 799 0, aid 800 0, aid 801 0, aid 802 0, aid 803 0, aid 804 0, aid 805 0, aid 805 2, aid 806 0, aid 807 0, aid 808 0, aid 809 0, aid 810 0, aid 811 0, aid 812 0, aid 813 0, aid 814 0, aid 815 0, aid 816 0, aid 816 2, aid 816 3, aid 816 4, aid 816 5, aid 816 6, aid 816 7, aid 816 8, aid 816 9, aid 816 10, aid 817 0, aid 818 0, aid 819 0, aid 820 0, aid 821 0, aid 822 0, aid 823 0, aid 824 0, aid 825 0, aid 826 0, aid 827 0, aid 828 0, aid 829 0, aid 830 0, aid 831 0, aid 832 0, aid 833 0, aid 834 0, aid 835 0, aid 836 0, aid 837 0, aid 838 0, aid 839 0, aid 840 0, aid 841 0, aid 842 0, aid 843 0, aid 844 0, aid 844 2, aid 845 0, aid 846 0, aid 846 2, aid 846 3, aid 846 4, aid 846 5, aid 846 6, aid 846 7, aid 846 8, aid 846 9, aid 847 0, aid 847 2, aid 847 3, aid 847 4, aid 848 0, aid 849 0, aid 849 2, aid 850 0, aid 851 0, aid 852 0, aid 853 0, aid 854 0, aid 855 0, aid 856 0, aid 857 0, aid 858 0, aid 859 0, aid 860 0, aid 861 0, aid 862 0, aid 863 0, aid 864 0, aid 865 0, aid 866 0, aid 867 0, aid 868 0, aid 869 0, aid 870 0, aid 870 2, aid 871 0, aid 872 0, aid 872 2, aid 873 0, aid 874 0, aid 875 0, aid 876 0, aid 877 0, aid 878 0, aid 879 0, aid 880 0, aid 881 0, aid 882 0, aid 883 0, aid 884 0, aid 885 0, aid 886 0, aid 887 0, aid 888 0, aid 889 0, aid 890 0, aid 891 0, aid 892 0, aid 893 0, aid 894 0, aid 895 0, aid 896 0, aid 897 0, aid 898 0, aid 899 0, aid 900 0, aid 901 0, aid 902 0, aid 903 0, aid 904 0, aid 905 0, aid 906 0, aid 907 0, aid 908 0, aid 909 0, aid 910 0, aid 911 0, aid 912 0, aid 913 0, aid 914 0, aid 915 0, aid 916 0, aid 917 0, aid 918 0, aid 919 0, aid 920 0, aid 921 0, aid 922 0, aid 923 0, aid 924 0, aid 925 0, aid 926 0, aid 927 0, aid 928 0, aid 929 0, aid 930 0, aid 933 0, aid 934 0, aid 935 0, aid 936 0, aid 937 0, aid 938 0, aid 939 0, aid 940 0, aid 941 0, aid 942 0, aid 943 0, aid 944 0, aid 945 0, aid 946 0, aid 947 0, aid 948 0, aid 949 0, aid 950 0, aid 951 0, aid 952 0, aid 953 0, aid 954 0, aid 955 0, aid 956 0, aid 957 0, aid 958 0, aid 959 0, aid 960 0, aid 961 0, aid 962 0, aid 963 0, aid 964 0, aid 965 0, aid 966 0, aid 967 0, aid 968 0, aid 969 0, aid 970 0, aid 971 0, aid 972 0, aid 973 0, aid 974 0, aid 975 0, aid 976 0, aid 977 0, aid 978 0, aid 979 0]

def law_417ac0000000086ParaCounts : List ParaCount := [pc 1 0 1, pc 2 0 1, pc 3 0 1, pc 4 0 1, pc 5 0 1, pc 6 0 3, pc 7 0 1, pc 8 0 2, pc 9 0 1, pc 10 0 1, pc 11 0 3, pc 12 0 2, pc 13 0 1, pc 14 0 2, pc 15 0 1, pc 16 0 1, pc 17 0 2, pc 18 0 1, pc 19 0 2, pc 20 0 1, pc 21 0 3, pc 22 0 4, pc 23 0 2, pc 23 2 3, pc 24 0 2, pc 25 0 2, pc 26 0 2, pc 27 0 1, pc 28 0 1, pc 29 0 1, pc 30 0 2, pc 31 0 4, pc 32 0 2, pc 33 0 11, pc 34 0 2, pc 35 0 1, pc 36 0 3, pc 37 0 3, pc 38 0 4, pc 39 0 5, pc 40 0 5, pc 41 0 3, pc 42 0 1, pc 43 0 5, pc 44 0 5, pc 45 0 2, pc 46 0 3, pc 47 0 3, pc 48 0 3, pc 49 0 1, pc 50 0 2, pc 51 0 2, pc 52 0 3, pc 52 2 5, pc 53 0 2, pc 54 0 1, pc 55 0 1, pc 56 0 1, pc 57 0 2, pc 58 0 3, pc 59 0 7, pc 60 0 2, pc 61 0 1, pc 62 0 1, pc 63 0 3, pc 64 0 2, pc 65 0 2, pc 66 0 1, pc 67 0 2, pc 68 0 7, pc 69 0 1, pc 70 0 2, pc 71 0 4, pc 72 0 3, pc 73 0 4, pc 74 0 7, pc 75 0 4, pc 76 0 5, pc 77 0 2, pc 78 0 1, pc 79 0 2, pc 80 0 1, pc 81 0 4, pc 82 0 4, pc 83 0 1, pc 84 0 1, pc 85 0 3, pc 86 0 1, pc 87 0 2, pc 88 0 2, pc 89 0 5, pc 90 0 2, pc 91 0 1, pc 92 0 4, pc 93 0 3, pc 94 0 2, pc 95 0 1, pc 96 0 1, pc 97 0 1, pc 98 0 1, pc 99 0 1, pc 100 0 2, pc 101 0 2, pc 102 0 6, pc 102 2 2, pc 103 0 4, pc 104 0 1, pc 105 0 2, pc 106 0 1, pc 107 0 2, pc 108 0 3, pc 109 0 3, pc 110 0 1, pc 111 0 2, pc 112 0 2, pc 113 0 4, pc 114 0 2, pc 115 0 1, pc 116 0 9, pc 117 0 7, pc 118 0 10, pc 119 0 8, pc 120 0 5, pc 121 0 1, pc 122 0 4, pc 123 0 1, pc 124 0 5, pc 125 0 5, pc 126 0 5, pc 127 0 1, pc 128 0 2, pc 129 0 2, pc 130 0 2, pc 131 0 2, pc 132 0 3, pc 133 0 2, pc 134 0 1, pc 135 0 3, pc 136 0 1, pc 137 0 2, pc 138 0 1, pc 139 0 2, pc 140 0 5, pc 141 0 4, pc 142 0 4, pc 143 0 2, pc 144 0 7, pc 145 0 1, pc 146 0 2, pc 147 0 3, pc 148 0 1, pc 149 0 4, pc 150 0 2, pc 151 0 2, pc 152 0 3, pc 153 0 3, pc 154 0 3, pc 154 2 4, pc 155 0 1, pc 156 0 2, pc 157 0 3, pc 158 0 2, pc 159 0 2, pc 160 0 5, pc 161 0 1, pc 162 0 1, pc 163 0 1, pc 164 0 2, pc 165 0 3, pc 166 0 3, pc 167 0 4, pc 168 0 3, pc 169 0 4, pc 170 0 5, pc 171 0 3, pc 171 2 2, pc 171 3 1, pc 172 0 5, pc 173 0 2, pc 173 2 3, pc 174 0 1, pc 175 0 2, pc 176 0 3, pc 177 0 5, pc 178 0 2, pc 179 0 3, pc 179 2 3, pc 179 3 4, pc 179 4 4, pc 179 5 2, pc 179 6 8, pc 179 7 2, pc 179 8 3, pc 179 9 2, pc 179 10 3, pc 180 0 4, pc 181 0 2, pc 182 0 2, pc 182 2 2, pc 182 3 1, pc 182 4 7, pc 182 5 7, pc 182 6 3, pc 183 0 2, pc 184 0 2, pc 185 0 1, pc 186 0 3, pc 187 0 2, pc 188 0 3, pc 189 0 3, pc 190 0 1, pc 191 0 1, pc 192 0 3, pc 193 0 7, pc 194 0 4, pc 195 0 3, pc 196 0 3, pc 197 0 5, pc 198 0 5, pc 199 0 5, pc 200 0 4, pc 201 0 5, pc 202 0 5, pc 202 2 3, pc 203 0 7, pc 204 0 4, pc 205 0 5, pc 206 0 1, pc 206 2 5, pc 207 0 10, pc 208 0 5, pc 209 0 4, pc 210 0 1, pc 211 0 2, pc 212 0 2, pc 213 0 4, pc 213 2 2, pc 213 3 2, pc 214 0 1, pc 215 0 4, pc 216 0 1, pc 217 0 6, pc 218 0 5, pc 219 0 4, pc 220 0 3, pc 221 0 1, pc 222 0 1, pc 223 0 1, pc 224 0 2, pc 225 0 4, pc 226 0 2, pc 227 0 1, pc 228 0 2, pc 229 0 2, pc 230 0 4, pc 231 0 2, pc 232 0 2, pc 233 0 1, pc 234 0 6, pc 235 0 2, pc 236 0 4, pc 237 0 1, pc 238 0 5, pc 239 0 4, pc 240 0 4, pc 241 0 5, pc 242 0 8, pc 243 0 4, pc 244 0 3, pc 244 2 6, pc 245 0 2, pc 246 0 3, pc 247 0 1, pc 248 0 1, pc 249 0 1, pc 250 0 4, pc 251 0 1, pc 252 0 5, pc 253 0 4, pc 254 0 3, pc 255 0 2, pc 256 0 4, pc 257 0 3, pc 258 0 4, pc 259 0 2, pc 260 0 3, pc 261 0 1, pc 262 0 1, pc 263 0 2, pc 264 0 1, pc 265 0 2, pc 266 0 1, pc 267 0 5, pc 268 0 3, pc 269 0 2, pc 270 0 4, pc 271 0 2, pc 272 0 5, pc 272 2 4, pc 273 0 3, pc 274 0 4, pc 275 0 5, pc 276 0 2, pc 277 0 1, pc 278 0 3, pc 279 0 3, pc 280 0 6, pc 281 0 3, pc 282 0 3, pc 283 0 1, pc 284 0 10, pc 285 0 2, pc 286 0 4, pc 286 2 2, pc 286 3 2, pc 287 0 1, pc 288 0 2, pc 289 0 1, pc 290 0 1, pc 291 0 2, pc 292 0 2, pc 293 0 5, pc 294 0 6, pc 295 0 3, pc 296 0 3, pc 297 0 4, pc 298 0 4, pc 299 0 4, pc 300 0 1, pc 301 0 2, pc 302 0 4, pc 303 0 4, pc 304 0 1, pc 305 0 6, pc 306 0 7, pc 307 0 3, pc 308 0 2, pc 309 0 5, pc 310 0 8, pc 311 0 5, pc 312 0 6, pc 313 0 3, pc 314 0 1, pc 315 0 2, pc 316 0 2, pc 317 0 1, pc 318 0 5, pc 319 0 5, pc 320 0 1, pc 321 0 1, pc 322 0 4, pc 323 0 1, pc 324 0 3, pc 325 0 1, pc 325 2 1, pc 325 3 3, pc 325 4 4, pc 325 5 5, pc 325 6 1, pc 325 7 1, pc 326 0 2, pc 327 0 6, pc 327 2 1, pc 328 0 2, pc 329 0 3, pc 330 0 1, pc 331 0 6, pc 331 2 4, pc 332 0 7, pc 333 0 3, pc 334 0 2, pc 335 0 3, pc 336 0 4, pc 337 0 3, pc 338 0 3, pc 339 0 2, pc 340 0 6, pc 341 0 1, pc 342 0 6, pc 342 2 4, pc 343 0 4, pc 344 0 3, pc 344 2 3, pc 345 0 5, pc 346 0 8, pc 347 0 2, pc 348 0 4, pc 348 2 3, pc 349 0 5, pc 350 0 1, pc 351 0 3, pc 352 0 2, pc 353 0 1, pc 354 0 1, pc 355 0 1, pc 356 0 2, pc 357 0 3, pc 358 0 7, pc 359 0 3, pc 360 0 3, pc 361 0 7, pc 362 0 5, pc 363 0 2, pc 364 0 1, pc 365 0 2, pc 366 0 3, pc 367 0 4, pc 368 0 2, pc 369 0 5, pc 370 0 1, pc 371 0 6, pc 372 0 3, pc 373 0 4, pc 374 0 6, pc 375 0 4, pc 376 0 3, pc 377 0 2, pc 378 0 3, pc 379 0 3, pc 380 0 1, pc 381 0 4, pc 382 0 1, pc 383 0 4, pc 384 0 1, pc 385 0 2, pc 386 0 2, pc 387 0 3, pc 388 0 1, pc 389 0 7, pc 390 0 4, pc 391 0 1, pc 392 0 2, pc 393 0 4, pc 394 0 4, pc 395 0 1, pc 396 0 6, pc 397 0 5, pc 398 0 5, pc 399 0 4, pc 399 2 4, pc 399 3 4, pc 399 4 1, pc 399 5 1, pc 399 6 2, pc 399 7 5, pc 399 8 1, pc 399 9 3, pc 399 10 5, pc 399 11 4, pc 399 12 1, pc 399 13 6, pc 399 14 1, pc 400 0 4, pc 401 0 4, pc 402 0 8, pc 403 0 3, pc 404 0 4, pc 405 0 4, pc 406 0 1, pc 407 0 2, pc 408 0 5, pc 409 0 3, pc 410 0 1, pc 411 0 3, pc 412 0 5, pc 413 0 5, pc 414 0 1, pc 415 0 1, pc 416 0 4, pc 417 0 5, pc 418 0 1, pc 419 0 3, pc 420 0 3, pc 421 0 1, pc 422 0 2, pc 423 0 4, pc 424 0 1, pc 425 0 5, pc 426 0 8, pc 427 0 5, pc 428 0 2, pc 429 0 2, pc 430 0 1, pc 430 2 7, pc 430 3 3, pc 431 0 1, pc 432 0 2, pc 433 0 4, pc 434 0 1, pc 435 0 4, pc 436 0 3, pc 437 0 1, pc 438 0 3, pc 439 0 1, pc 440 0 4, pc 441 0 4, pc 442 0 4, pc 443 0 1, pc 444 0 7, pc 445 0 6, pc 446 0 1, pc 447 0 3, pc 448 0 3, pc 449 0 7, pc 450 0 3, pc 451 0 3, pc 452 0 1, pc 453 0 1, pc 454 0 5, pc 455 0 2, pc 456 0 1, pc 457 0 3, pc 458 0 1, pc 459 0 3, pc 460 0 2, pc 461 0 2, pc 462 0 3, pc 463 0 2, pc 464 0 2, pc 465 0 2, pc 466 0 1, pc 467 0 2, pc 468 0 3, pc 469 0 9, pc 470 0 7, pc 471 0 1, pc 472 0 2, pc 473 0 1, pc 474 0 1, pc 475 0 1, pc 476 0 1, pc 477 0 7, pc 478 0 8, pc 479 0 4, pc 480 0 2, pc 481 0 1, pc 482 0 4, pc 483 0 6, pc 484 0 3, pc 485 0 1, pc 486 0 4, pc 487 0 2, pc 488 0 2, pc 489 0 8, pc 490 0 6, pc 491 0 1, pc 492 0 4, pc 493 0 1, pc 494 0 3, pc 495 0 2, pc 496 0 3, pc 497 0 3, pc 498 0 1, pc 499 0 2, pc 500 0 2, pc 501 0 3, pc 502 0 1, pc 503 0 3, pc 504 0 3, pc 505 0 3, pc 506 0 1, pc 507 0 4, pc 508 0 4, pc 509 0 3, pc 510 0 1, pc 511 0 2, pc 512 0 2, pc 513 0 1, pc 514 0 1, pc 515 0 3, pc 516 0 1, pc 517 0 2, pc 518 0 2, pc 518 2 1, pc 519 0 3, pc 520 0 1, pc 521 0 1, pc 522 0 3, pc 523 0 1, pc 524 0 3, pc 525 0 2, pc 526 0 2, pc 527 0 2, pc 528 0 2, pc 529 0 1, pc 530 0 2, pc 531 0 2, pc 532 0 3, pc 533 0 1, pc 534 0 1, pc 535 0 3, pc 536 0 3, pc 537 0 2, pc 538 0 4, pc 539 0 2, pc 540 0 3, pc 541 0 2, pc 542 0 2, pc 543 0 1, pc 544 0 3, pc 545 0 4, pc 546 0 2, pc 547 0 3, pc 548 0 5, pc 549 0 4, pc 550 0 2, pc 551 0 2, pc 552 0 2, pc 553 0 1, pc 554 0 3, pc 555 0 4, pc 556 0 3, pc 557 0 3, pc 558 0 2, pc 559 0 1, pc 560 0 1, pc 561 0 1, pc 562 0 1, pc 563 0 1, pc 564 0 2, pc 565 0 1, pc 566 0 1, pc 567 0 2, pc 568 0 1, pc 569 0 2, pc 570 0 1, pc 571 0 4, pc 572 0 1, pc 573 0 1, pc 574 0 4, pc 575 0 2, pc 576 0 4, pc 577 0 1, pc 578 0 1, pc 579 0 1, pc 580 0 2, pc 581 0 2, pc 582 0 2, pc 583 0 4, pc 584 0 1, pc 585 0 4, pc 586 0 2, pc 587 0 2, pc 588 0 2, pc 589 0 2, pc 590 0 3, pc 591 0 6, pc 592 0 2, pc 593 0 5, pc 594 0 2, pc 595 0 2, pc 596 0 1, pc 597 0 1, pc 598 0 2, pc 599 0 5, pc 600 0 1, pc 601 0 1, pc 602 0 1, pc 603 0 2, pc 604 0 3, pc 605 0 1, pc 606 0 3, pc 607 0 2, pc 608 0 5, pc 609 0 3, pc 610 0 1, pc 611 0 7, pc 612 0 2, pc 613 0 1, pc 614 0 1, pc 615 0 2, pc 616 0 1, pc 617 0 4, pc 618 0 2, pc 619 0 1, pc 620 0 2, pc 621 0 3, pc 622 0 2, pc 623 0 2, pc 624 0 3, pc 625 0 1, pc 626 0 4, pc 627 0 6, pc 628 0 1, pc 629 0 2, pc 630 0 3, pc 631 0 2, pc 632 0 2, pc 633 0 2, pc 634 0 2, pc 635 0 5, pc 636 0 2, pc 637 0 1, pc 638 0 3, pc 639 0 2, pc 640 0 2, pc 641 0 1, pc 642 0 2, pc 643 0 1, pc 644 0 1, pc 645 0 1, pc 646 0 1, pc 647 0 4, pc 648 0 3, pc 649 0 1, pc 650 0 3, pc 651 0 2, pc 652 0 1, pc 653 0 1, pc 654 0 2, pc 655 0 6, pc 656 0 3, pc 657 0 1, pc 658 0 3, pc 659 0 1, pc 660 0 2, pc 661 0 2, pc 662 0 3, pc 663 0 1, pc 664 0 1, pc 665 0 3, pc 666 0 1, pc 667 0 2, pc 668 0 2, pc 669 0 2, pc 670 0 5, pc 671 0 2, pc 672 0 5, pc 673 0 2, pc 674 0 1, pc 675 0 1, pc 676 0 1, pc 677 0 7, pc 678 0 2, pc 679 0 1, pc 680 0 1, pc 681 0 1, pc 682 0 4, pc 683 0 1, pc 684 0 5, pc 685 0 5, pc 686 0 1, pc 687 0 1, pc 688 0 3, pc 689 0 2, pc 690 0 2, pc 691 0 3, pc 692 0 1, pc 693 0 2, pc 694 0 2, pc 695 0 3, pc 695 2 4, pc 696 0 1, pc 697 0 2, pc 698 0 1, pc 699 0 2, pc 700 0 2, pc 701 0 2, pc 702 0 1, pc 703 0 1, pc 704 0 2, pc 705 0 4, pc 706 0 4, pc 707 0 1, pc 708 0 1, pc 709 0 2, pc 710 0 2, pc 711 0 3, pc 712 0 1, pc 713 0 1, pc 714 0 4, pc 714 2 1, pc 714 3 1, pc 714 4 5, pc 714 5 2, pc 714 6 1, pc 714 7 1, pc 715 0 1, pc 716 0 1, pc 717 0 3, pc 718 0 4, pc 719 0 1, pc 720 0 5, pc 721 0 4, pc 722 0 2, pc 723 0 3, pc 724 0 3, pc 725 0 4, pc 726 0 3, pc 727 0 3, pc 728 0 2, pc 729 0 2, pc 730 0 1, pc 731 0 3, pc 732 0 1, pc 733 0 1, pc 734 0 2, pc 735 0 1, pc 735 2 4, pc 736 0 3, pc 737 0 2, pc 738 0 1, pc 739 0 3, pc 740 0 3, pc 741 0 3, pc 742 0 2, pc 743 0 1, pc 744 0 4, pc 745 0 6, pc 746 0 2, pc 747 0 5, pc 748 0 1, pc 749 0 3, pc 750 0 6, pc 751 0 3, pc 752 0 6, pc 753 0 5, pc 754 0 5, pc 755 0 4, pc 756 0 4, pc 757 0 1, pc 758 0 1, pc 759 0 10, pc 760 0 1, pc 761 0 10, pc 762 0 2, pc 763 0 2, pc 764 0 11, pc 765 0 4, pc 766 0 10, pc 767 0 1, pc 768 0 3, pc 769 0 6, pc 770 0 3, pc 771 0 5, pc 772 0 2, pc 773 0 5, pc 774 0 5, pc 774 2 1, pc 774 3 5, pc 774 4 7, pc 774 5 2, pc 774 6 1, pc 774 7 2, pc 774 8 2, pc 774 9 1, pc 774 10 1, pc 774 11 6, pc 775 0 3, pc 776 0 3, pc 777 0 10, pc 778 0 8, pc 779 0 5, pc 780 0 3, pc 781 0 2, pc 782 0 3, pc 783 0 6, pc 784 0 2, pc 784 2 1, pc 785 0 9, pc 786 0 7, pc 787 0 10, pc 788 0 8, pc 789 0 5, pc 790 0 3, pc 791 0 4, pc 792 0 1, pc 793 0 2, pc 794 0 3, pc 795 0 4, pc 796 0 3, pc 796 2 1, pc 797 0 9, pc 798 0 7, pc 799 0 5, pc 800 0 2, pc 801 0 6, pc 802 0 2, pc 803 0 3, pc 804 0 5, pc 805 0 1, pc 805 2 1, pc 806 0 9, pc 807 0 7, pc 808 0 10, pc 809 0 8, pc 810 0 5, pc 811 0 4, pc 812 0 1, pc 813 0 2, pc 814 0 2, pc 815 0 6, pc 816 0 2, pc 816 2 3, pc 816 3 3, pc 816 4 2, pc 816 5 1, pc 816 6 9, pc 816 7 7, pc 816 8 5, pc 816 9 6, pc 816 10 3, pc 817 0 4, pc 818 0 2, pc 819 0 4, pc 820 0 3, pc 821 0 2, pc 822 0 4, pc 823 0 1, pc 824 0 4, pc 825 0 7, pc 826 0 1, pc 827 0 2, pc 828 0 2, pc 829 0 1, pc 830 0 2, pc 831 0 2, pc 832 0 1, pc 833 0 2, pc 834 0 1, pc 835 0 3, pc 836 0 3, pc 837 0 1, pc 838 0 1, pc 839 0 1, pc 840 0 6, pc 841 0 2, pc 842 0 2, pc 843 0 4, pc 844 0 5, pc 844 2 2, pc 845 0 1, pc 846 0 1, pc 846 2 2, pc 846 3 1, pc 846 4 1, pc 846 5 2, pc 846 6 1, pc 846 7 1, pc 846 8 1, pc 846 9 1, pc 847 0 5, pc 847 2 9, pc 847 3 10, pc 847 4 3, pc 848 0 1, pc 849 0 11, pc 849 2 1, pc 850 0 4, pc 851 0 3, pc 852 0 3, pc 853 0 2, pc 854 0 4, pc 855 0 1, pc 856 0 1, pc 857 0 1, pc 858 0 6, pc 859 0 1, pc 860 0 1, pc 861 0 1, pc 862 0 1, pc 863 0 2, pc 864 0 1, pc 865 0 4, pc 866 0 1, pc 867 0 1, pc 868 0 6, pc 869 0 1, pc 870 0 2, pc 870 2 8, pc 871 0 1, pc 872 0 1, pc 872 2 2, pc 873 0 1, pc 874 0 1, pc 875 0 1, pc 876 0 1, pc 877 0 1, pc 878 0 2, pc 879 0 4, pc 880 0 2, pc 881 0 1, pc 882 0 2, pc 883 0 2, pc 884 0 2, pc 885 0 2, pc 886 0 5, pc 887 0 5, pc 888 0 4, pc 889 0 4, pc 890 0 6, pc 891 0 5, pc 892 0 4, pc 893 0 4, pc 894 0 2, pc 895 0 1, pc 896 0 2, pc 897 0 2, pc 898 0 5, pc 899 0 5, pc 900 0 1, pc 901 0 5, pc 902 0 4, pc 903 0 1, pc 904 0 4, pc 905 0 2, pc 906 0 5, pc 907 0 1, pc 908 0 2, pc 909 0 1, pc 910 0 1, pc 911 0 3, pc 912 0 1, pc 913 0 1, pc 914 0 1, pc 915 0 3, pc 916 0 1, pc 917 0 1, pc 918 0 1, pc 919 0 1, pc 920 0 1, pc 921 0 1, pc 922 0 2, pc 923 0 1, pc 924 0 2, pc 925 0 1, pc 926 0 1, pc 927 0 1, pc 928 0 4, pc 929 0 1, pc 930 0 1, pc 933 0 5, pc 934 0 2, pc 935 0 2, pc 936 0 2, pc 937 0 3, pc 938 0 6, pc 939 0 4, pc 940 0 3, pc 941 0 1, pc 942 0 2, pc 943 0 1, pc 944 0 2, pc 945 0 2, pc 946 0 4, pc 947 0 1, pc 948 0 1, pc 949 0 2, pc 950 0 1, pc 951 0 2, pc 952 0 1, pc 953 0 1, pc 954 0 1, pc 955 0 2, pc 956 0 2, pc 957 0 3, pc 958 0 3, pc 959 0 1, pc 960 0 2, pc 961 0 1, pc 962 0 1, pc 963 0 5, pc 964 0 2, pc 965 0 1, pc 966 0 1, pc 967 0 2, pc 968 0 2, pc 969 0 1, pc 970 0 6, pc 971 0 2, pc 972 0 1, pc 973 0 1, pc 974 0 1, pc 975 0 1, pc 976 0 1, pc 977 0 1, pc 978 0 1, pc 979 0 2]

def law_417ac0000000086ItemCounts : List ItemCount := [ic 2 0 1 38, ic 12 0 1 4, ic 17 0 1 2, ic 25 0 1 2, ic 27 0 1 5, ic 28 0 1 4, ic 31 0 2 4, ic 32 0 1 3, ic 33 0 10 3, ic 33 0 11 5, ic 38 0 3 3, ic 45 0 1 5, ic 46 0 1 4, ic 48 0 1 3, ic 52 0 2 2, ic 52 2 1 2, ic 58 0 1 4, ic 59 0 1 5, ic 59 0 3 2, ic 62 0 1 2, ic 67 0 1 5, ic 68 0 2 2, ic 74 0 7 2, ic 81 0 3 2, ic 82 0 3 2, ic 87 0 2 2, ic 93 0 1 4, ic 99 0 1 2, ic 100 0 1 3, ic 101 0 1 3, ic 105 0 1 3, ic 107 0 1 3, ic 107 0 2 3, ic 108 0 1 9, ic 108 0 2 9, ic 111 0 2 3, ic 113 0 3 2, ic 114 0 2 3, ic 116 0 1 3, ic 116 0 2 2, ic 118 0 1 2, ic 121 0 1 4, ic 125 0 2 2, ic 125 0 3 4, ic 132 0 1 3, ic 134 0 1 4, ic 135 0 2 5, ic 138 0 1 2, ic 140 0 1 2, ic 142 0 1 2, ic 145 0 1 3, ic 148 0 1 2, ic 151 0 1 14, ic 154 0 2 5, ic 155 0 1 13, ic 156 0 1 3, ic 157 0 1 4, ic 162 0 1 2, ic 167 0 2 4, ic 167 0 3 2, ic 170 0 1 2, ic 170 0 2 4, ic 171 0 1 3, ic 171 2 1 2, ic 171 2 2 4, ic 172 0 1 2, ic 173 0 2 4, ic 173 2 3 4, ic 175 0 1 2, ic 179 2 1 6, ic 179 4 1 2, ic 179 5 1 4, ic 179 5 2 4, ic 179 7 1 3, ic 179 7 2 3, ic 179 10 3 4, ic 180 0 2 4, ic 182 2 1 2, ic 182 2 2 4, ic 182 4 2 2, ic 182 6 3 4, ic 183 0 2 3, ic 186 0 1 3, ic 189 0 2 6, ic 191 0 1 2, ic 193 0 1 2, ic 197 0 1 2, ic 197 0 3 2, ic 197 0 5 2, ic 199 0 1 5, ic 202 0 1 2, ic 202 0 3 4, ic 202 0 4 3, ic 202 2 1 2, ic 203 0 1 4, ic 203 0 2 2, ic 206 0 1 2, ic 206 2 1 2, ic 207 0 9 5, ic 207 0 10 4, ic 209 0 1 2, ic 210 0 1 2, ic 212 0 1 2, ic 213 0 1 3, ic 213 0 2 2, ic 213 0 4 2, ic 213 2 1 2, ic 216 0 1 4, ic 218 0 1 3, ic 219 0 1 9, ic 219 0 2 6, ic 221 0 1 4, ic 230 0 1 2, ic 231 0 2 2, ic 234 0 1 9, ic 234 0 4 2, ic 236 0 1 11, ic 236 0 3 2, ic 238 0 1 7, ic 238 0 3 2, ic 239 0 1 3, ic 239 0 2 2, ic 241 0 1 2, ic 241 0 3 4, ic 241 0 4 3, ic 242 0 1 4, ic 242 0 2 2, ic 243 0 2 2, ic 244 0 3 2, ic 244 2 1 2, ic 245 0 1 2, ic 247 0 1 2, ic 249 0 1 3, ic 252 0 2 2, ic 252 0 3 4, ic 259 0 1 2, ic 261 0 1 3, ic 264 0 1 2, ic 269 0 1 2, ic 272 0 1 7, ic 272 0 3 3, ic 275 0 1 2, ic 275 0 3 4, ic 278 0 1 4, ic 280 0 1 2, ic 283 0 1 2, ic 284 0 9 5, ic 284 0 10 4, ic 285 0 1 3, ic 286 0 1 3, ic 286 0 2 2, ic 286 0 4 2, ic 286 2 1 3, ic 289 0 1 2, ic 293 0 1 8, ic 293 0 2 8, ic 297 0 4 2, ic 298 0 1 5, ic 299 0 2 2, ic 305 0 4 4, ic 307 0 1 2, ic 309 0 2 12, ic 309 0 3 3, ic 310 0 7 2, ic 310 0 8 4, ic 311 0 5 4, ic 312 0 6 4, ic 318 0 4 2, ic 319 0 3 2, ic 322 0 1 15, ic 324 0 2 7, ic 324 0 3 2, ic 325 2 1 4, ic 325 3 1 7, ic 325 4 2 3, ic 325 6 1 4, ic 327 0 1 4, ic 331 0 1 4, ic 332 0 7 3, ic 333 0 3 3, ic 336 0 4 4, ic 337 0 3 3, ic 340 0 1 3, ic 348 0 3 5, ic 356 0 1 3, ic 358 0 1 2, ic 359 0 1 2, ic 361 0 1 6, ic 361 0 7 2, ic 362 0 2 3, ic 362 0 4 7, ic 363 0 1 2, ic 371 0 2 2, ic 373 0 1 2, ic 374 0 2 2, ic 378 0 1 2, ic 378 0 2 4, ic 380 0 1 3, ic 386 0 1 3, ic 386 0 2 4, ic 388 0 1 3, ic 389 0 4 2, ic 390 0 2 3, ic 394 0 2 2, ic 396 0 2 2, ic 396 0 5 3, ic 399 2 3 3, ic 399 2 4 3, ic 399 7 1 2, ic 399 7 3 2, ic 399 7 4 2, ic 399 7 5 4, ic 399 11 2 2, ic 399 13 1 3, ic 399 13 4 6, ic 399 13 5 22, ic 404 0 2 2, ic 404 0 4 3, ic 408 0 1 2, ic 408 0 3 2, ic 408 0 4 2, ic 408 0 5 4, ic 409 0 3 6, ic 413 0 2 2, ic 416 0 1 2, ic 416 0 4 24, ic 418 0 1 2, ic 423 0 3 3, ic 425 0 1 2, ic 425 0 2 3, ic 425 0 3 3, ic 427 0 4 3, ic 429 0 2 4, ic 430 2 1 2, ic 430 2 2 3, ic 433 0 1 2, ic 433 0 2 5, ic 436 0 2 2, ic 438 0 1 4, ic 441 0 1 2, ic 441 0 4 3, ic 442 0 1 2, ic 442 0 2 2, ic 442 0 3 4, ic 444 0 7 2, ic 446 0 1 7, ic 447 0 1 3, ic 448 0 1 3, ic 449 0 1 2, ic 449 0 2 3, ic 449 0 6 2, ic 450 0 1 2, ic 451 0 1 2, ic 454 0 1 3, ic 454 0 2 2, ic 454 0 4 2, ic 455 0 2 2, ic 459 0 1 4, ic 461 0 1 8, ic 461 0 2 6, ic 462 0 1 6, ic 465 0 1 10, ic 467 0 1 6, ic 468 0 2 2, ic 469 0 1 2, ic 469 0 2 2, ic 469 0 4 2, ic 471 0 1 6, ic 474 0 1 2, ic 475 0 1 3, ic 478 0 1 3, ic 478 0 7 3, ic 479 0 2 2, ic 480 0 1 2, ic 481 0 1 3, ic 482 0 3 4, ic 486 0 3 3, ic 487 0 2 4, ic 489 0 2 3, ic 489 0 6 6, ic 489 0 7 2, ic 496 0 2 4, ic 497 0 1 3, ic 504 0 1 2, ic 504 0 2 2, ic 505 0 1 2, ic 505 0 3 2, ic 509 0 1 3, ic 510 0 1 2, ic 512 0 1 3, ic 514 0 1 4, ic 517 0 1 4, ic 517 0 2 3, ic 518 0 1 4, ic 518 0 2 4, ic 522 0 1 6, ic 535 0 1 6, ic 535 0 2 2, ic 536 0 1 3, ic 547 0 3 2, ic 548 0 1 4, ic 554 0 1 2, ic 559 0 1 2, ic 566 0 1 2, ic 567 0 1 2, ic 569 0 2 4, ic 573 0 1 2, ic 574 0 1 3, ic 574 0 2 2, ic 574 0 3 2, ic 576 0 1 6, ic 580 0 1 2, ic 594 0 1 2, ic 595 0 1 2, ic 607 0 1 8, ic 618 0 1 2, ic 626 0 4 4, ic 627 0 2 2, ic 635 0 2 2, ic 638 0 1 3, ic 638 0 2 2, ic 638 0 3 3, ic 641 0 1 7, ic 643 0 1 2, ic 644 0 1 3, ic 647 0 1 3, ic 649 0 1 3, ic 670 0 2 2, ic 674 0 1 4, ic 676 0 1 14, ic 677 0 1 3, ic 677 0 2 3, ic 680 0 1 2, ic 681 0 1 7, ic 684 0 2 2, ic 684 0 3 3, ic 690 0 1 2, ic 694 0 1 2, ic 697 0 1 3, ic 703 0 1 3, ic 706 0 1 2, ic 710 0 2 4, ic 714 0 1 4, ic 714 4 1 3, ic 714 4 2 4, ic 714 4 3 2, ic 717 0 3 2, ic 718 0 3 2, ic 719 0 1 4, ic 724 0 2 2, ic 731 0 3 2, ic 733 0 1 4, ic 735 2 3 2, ic 737 0 1 3, ic 744 0 1 9, ic 746 0 1 9, ic 747 0 4 3, ic 749 0 1 6, ic 749 0 2 2, ic 750 0 3 4, ic 751 0 1 7, ic 751 0 2 2, ic 753 0 1 11, ic 753 0 3 2, ic 754 0 3 3, ic 755 0 1 9, ic 758 0 1 8, ic 759 0 8 4, ic 760 0 1 7, ic 763 0 1 12, ic 764 0 9 3, ic 765 0 1 8, ic 768 0 1 6, ic 768 0 2 2, ic 769 0 3 4, ic 770 0 1 5, ic 770 0 2 2, ic 773 0 1 10, ic 773 0 3 2, ic 774 0 3 3, ic 774 3 1 11, ic 774 3 3 2, ic 774 4 1 3, ic 774 4 2 2, ic 774 7 1 2, ic 774 11 3 3, ic 774 11 4 4, ic 774 11 5 4, ic 775 0 2 3, ic 775 0 3 4, ic 779 0 2 3, ic 782 0 1 3, ic 782 0 2 5, ic 782 0 3 4, ic 784 2 1 2, ic 785 0 1 2, ic 785 0 2 2, ic 785 0 4 2, ic 787 0 1 3, ic 787 0 3 3, ic 789 0 1 3, ic 789 0 2 4, ic 791 0 1 2, ic 791 0 3 4, ic 792 0 1 2, ic 793 0 1 2, ic 794 0 2 3, ic 794 0 3 4, ic 795 0 2 3, ic 795 0 4 3, ic 796 0 2 2, ic 796 2 1 2, ic 797 0 2 2, ic 797 0 4 2, ic 799 0 1 3, ic 799 0 2 4, ic 801 0 3 3, ic 801 0 4 4, ic 802 0 1 3, ic 803 0 1 3, ic 803 0 2 5, ic 803 0 3 4, ic 806 0 1 2, ic 806 0 2 2, ic 808 0 1 3, ic 808 0 3 3, ic 810 0 1 3, ic 810 0 2 4, ic 811 0 1 2, ic 811 0 3 4, ic 812 0 1 2, ic 813 0 1 2, ic 815 0 3 3, ic 815 0 4 4, ic 816 2 2 3, ic 816 2 3 4, ic 816 3 3 2, ic 816 4 1 2, ic 816 6 2 2, ic 816 6 4 2, ic 816 8 2 4, ic 816 10 3 4, ic 822 0 1 2, ic 824 0 1 3, ic 827 0 1 4, ic 828 0 1 13, ic 828 0 2 13, ic 829 0 1 3, ic 831 0 1 3, ic 832 0 1 2, ic 833 0 1 2, ic 834 0 1 22, ic 843 0 1 4, ic 846 2 2 2, ic 847 2 1 2, ic 847 2 3 2, ic 847 3 1 2, ic 847 3 2 2, ic 849 0 2 2, ic 849 0 3 3, ic 849 0 10 2, ic 849 2 1 3, ic 851 0 1 2, ic 853 0 1 3, ic 854 0 1 2, ic 859 0 1 5, ic 860 0 1 2, ic 861 0 1 2, ic 863 0 1 2, ic 868 0 2 2, ic 870 0 1 11, ic 870 0 2 6, ic 871 0 1 2, ic 872 0 1 5, ic 874 0 1 4, ic 886 0 4 2, ic 887 0 1 2, ic 898 0 1 4, ic 911 0 1 2, ic 911 0 2 5, ic 911 0 3 30, ic 912 0 1 10, ic 913 0 1 12, ic 914 0 1 11, ic 915 0 3 2, ic 916 0 1 4, ic 917 0 1 4, ic 922 0 1 3, ic 922 0 2 3, ic 924 0 1 3, ic 924 0 2 3, ic 925 0 1 6, ic 928 0 1 3, ic 928 0 2 3, ic 929 0 1 3, ic 933 0 1 2, ic 933 0 2 7, ic 937 0 1 3, ic 937 0 2 2, ic 937 0 3 8, ic 938 0 1 3, ic 938 0 2 5, ic 938 0 3 2, ic 939 0 1 3, ic 940 0 1 4, ic 940 0 3 3, ic 943 0 1 3, ic 944 0 1 2, ic 944 0 2 3, ic 947 0 1 4, ic 951 0 2 4, ic 954 0 1 5, ic 955 0 2 2, ic 959 0 1 5, ic 960 0 1 8, ic 960 0 2 6, ic 963 0 5 3, ic 964 0 1 4, ic 966 0 1 5, ic 967 0 1 3, ic 968 0 1 5, ic 974 0 1 3, ic 976 0 1 38, ic 977 0 1 3, ic 978 0 1 3]

def law_417ac0000000086Refs : List Ref := [
  mkRef 3 3 1 2 0 0 2,
]

def law_417ac0000000086DanglingRefs : List Ref := [
]

def law_417ac0000000086RefsOk : Bool := law_417ac0000000086Refs.all (refOkIn law_417ac0000000086Articles law_417ac0000000086ParaCounts law_417ac0000000086ItemCounts)

theorem law_417ac0000000086_refs_ok : law_417ac0000000086RefsOk = true := by native_decide
theorem law_417ac0000000086_dangling_refs_not_ok : law_417ac0000000086DanglingRefs.all (fun r => !(refOkIn law_417ac0000000086Articles law_417ac0000000086ParaCounts law_417ac0000000086ItemCounts r)) = true := by native_decide
theorem law_417ac0000000086_refs_count : law_417ac0000000086Refs.length = 1 := by native_decide

-- 外部参照: 家畜遺伝資源に係る不正競争の防止に関する法律 (令和二年法律第二十二号)
def law_502ac0000000022Articles : List ArticleId := [aid 1 0, aid 2 0, aid 3 0, aid 4 0, aid 5 0, aid 6 0, aid 7 0, aid 8 0, aid 9 0, aid 10 0, aid 11 0, aid 12 0, aid 13 0, aid 14 0, aid 15 0, aid 16 0, aid 17 0, aid 18 0, aid 19 0]

def law_502ac0000000022ParaCounts : List ParaCount := [pc 1 0 1, pc 2 0 3, pc 3 0 2, pc 4 0 1, pc 5 0 2, pc 6 0 1, pc 7 0 1, pc 8 0 5, pc 9 0 1, pc 10 0 1, pc 11 0 5, pc 12 0 5, pc 13 0 3, pc 14 0 5, pc 15 0 1, pc 16 0 1, pc 17 0 1, pc 18 0 5, pc 19 0 3]

def law_502ac0000000022ItemCounts : List ItemCount := [ic 2 0 3 13, ic 11 0 1 2, ic 11 0 2 3, ic 16 0 1 2, ic 18 0 1 11]

def law_502ac0000000022Refs : List Ref := [
  mkRef 6 2 1 2 0 3 0,
]

def law_502ac0000000022DanglingRefs : List Ref := [
]

def law_502ac0000000022RefsOk : Bool := law_502ac0000000022Refs.all (refOkIn law_502ac0000000022Articles law_502ac0000000022ParaCounts law_502ac0000000022ItemCounts)

theorem law_502ac0000000022_refs_ok : law_502ac0000000022RefsOk = true := by native_decide
theorem law_502ac0000000022_dangling_refs_not_ok : law_502ac0000000022DanglingRefs.all (fun r => !(refOkIn law_502ac0000000022Articles law_502ac0000000022ParaCounts law_502ac0000000022ItemCounts r)) = true := by native_decide
theorem law_502ac0000000022_refs_count : law_502ac0000000022Refs.length = 1 := by native_decide

-- 外部参照: 民法 (明治二十九年法律第八十九号)
def minpoArticles : List ArticleId := [aid 1 0, aid 2 0, aid 3 0, aid 3 2, aid 4 0, aid 5 0, aid 6 0, aid 7 0, aid 8 0, aid 9 0, aid 10 0, aid 11 0, aid 12 0, aid 13 0, aid 14 0, aid 15 0, aid 16 0, aid 17 0, aid 18 0, aid 19 0, aid 20 0, aid 21 0, aid 22 0, aid 23 0, aid 24 0, aid 25 0, aid 26 0, aid 27 0, aid 28 0, aid 29 0, aid 30 0, aid 31 0, aid 32 0, aid 32 2, aid 33 0, aid 34 0, aid 35 0, aid 36 0, aid 37 0, aid 38 0, aid 85 0, aid 86 0, aid 87 0, aid 88 0, aid 89 0, aid 90 0, aid 91 0, aid 92 0, aid 93 0, aid 94 0, aid 95 0, aid 96 0, aid 97 0, aid 98 0, aid 98 2, aid 99 0, aid 100 0, aid 101 0, aid 102 0, aid 103 0, aid 104 0, aid 105 0, aid 106 0, aid 107 0, aid 108 0, aid 109 0, aid 110 0, aid 111 0, aid 112 0, aid 113 0, aid 114 0, aid 115 0, aid 116 0, aid 117 0, aid 118 0, aid 119 0, aid 120 0, aid 121 0, aid 121 2, aid 122 0, aid 123 0, aid 124 0, aid 125 0, aid 126 0, aid 127 0, aid 128 0, aid 129 0, aid 130 0, aid 131 0, aid 132 0, aid 133 0, aid 134 0, aid 135 0, aid 136 0, aid 137 0, aid 138 0, aid 139 0, aid 140 0, aid 141 0, aid 142 0, aid 143 0, aid 144 0, aid 145 0, aid 146 0, aid 147 0, aid 148 0, aid 149 0, aid 150 0, aid 151 0, aid 152 0, aid 153 0, aid 154 0, aid 155 0, aid 158 0, aid 159 0, aid 160 0, aid 161 0, aid 162 0, aid 163 0, aid 164 0, aid 165 0, aid 166 0, aid 167 0, aid 168 0, aid 169 0, aid 170 0, aid 175 0, aid 176 0, aid 177 0, aid 178 0, aid 179 0, aid 180 0, aid 181 0, aid 182 0, aid 183 0, aid 184 0, aid 185 0, aid 186 0, aid 187 0, aid 188 0, aid 189 0, aid 190 0, aid 191 0, aid 192 0, aid 193 0, aid 194 0, aid 195 0, aid 196 0, aid 197 0, aid 198 0, aid 199 0, aid 200 0, aid 201 0, aid 202 0, aid 203 0, aid 204 0, aid 205 0, aid 206 0, aid 207 0, aid 208 0, aid 209 0, aid 210 0, aid 211 0, aid 212 0, aid 213 0, aid 213 2, aid 213 3, aid 214 0, aid 215 0, aid 216 0, aid 217 0, aid 218 0, aid 219 0, aid 220 0, aid 221 0, aid 222 0, aid 223 0, aid 224 0, aid 225 0, aid 226 0, aid 227 0, aid 228 0, aid 229 0, aid 230 0, aid 231 0, aid 232 0, aid 233 0, aid 234 0, aid 235 0, aid 236 0, aid 237 0, aid 238 0, aid 239 0, aid 240 0, aid 241 0, aid 242 0, aid 243 0, aid 244 0, aid 245 0, aid 246 0, aid 247 0, aid 248 0, aid 249 0, aid 250 0, aid 251 0, aid 252 0, aid 252 2, aid 253 0, aid 254 0, aid 255 0, aid 256 0, aid 257 0, aid 258 0, aid 258 2, aid 259 0, aid 260 0, aid 261 0, aid 262 0, aid 262 2, aid 262 3, aid 263 0, aid 264 0, aid 264 2, aid 264 3, aid 264 4, aid 264 5, aid 264 6, aid 264 7, aid 264 8, aid 264 9, aid 264 10, aid 264 11, aid 264 12, aid 264 13, aid 264 14, aid 265 0, aid 266 0, aid 267 0, aid 268 0, aid 269 0, aid 269 2, aid 270 0, aid 271 0, aid 272 0, aid 273 0, aid 274 0, aid 275 0, aid 276 0, aid 277 0, aid 278 0, aid 279 0, aid 280 0, aid 281 0, aid 282 0, aid 283 0, aid 284 0, aid 285 0, aid 286 0, aid 287 0, aid 288 0, aid 289 0, aid 290 0, aid 291 0, aid 292 0, aid 293 0, aid 294 0, aid 295 0, aid 296 0, aid 297 0, aid 298 0, aid 299 0, aid 300 0, aid 301 0, aid 302 0, aid 303 0, aid 304 0, aid 305 0, aid 306 0, aid 307 0, aid 308 0, aid 308 2, aid 309 0, aid 310 0, aid 311 0, aid 312 0, aid 313 0, aid 314 0, aid 315 0, aid 316 0, aid 317 0, aid 318 0, aid 319 0, aid 320 0, aid 321 0, aid 322 0, aid 323 0, aid 324 0, aid 325 0, aid 326 0, aid 327 0, aid 328 0, aid 329 0, aid 330 0, aid 331 0, aid 332 0, aid 333 0, aid 334 0, aid 335 0, aid 336 0, aid 337 0, aid 338 0, aid 339 0, aid 340 0, aid 341 0, aid 342 0, aid 343 0, aid 344 0, aid 345 0, aid 346 0, aid 347 0, aid 348 0, aid 349 0, aid 350 0, aid 351 0, aid 352 0, aid 353 0, aid 354 0, aid 355 0, aid 356 0, aid 357 0, aid 358 0, aid 359 0, aid 360 0, aid 361 0, aid 362 0, aid 363 0, aid 364 0, aid 365 0, aid 366 0, aid 367 0, aid 369 0, aid 370 0, aid 371 0, aid 372 0, aid 373 0, aid 374 0, aid 375 0, aid 376 0, aid 377 0, aid 378 0, aid 379 0, aid 380 0, aid 381 0, aid 382 0, aid 383 0, aid 384 0, aid 385 0, aid 386 0, aid 387 0, aid 388 0, aid 389 0, aid 390 0, aid 391 0, aid 392 0, aid 393 0, aid 394 0, aid 395 0, aid 396 0, aid 397 0, aid 398 0, aid 398 2, aid 398 3, aid 398 4, aid 398 5, aid 398 6, aid 398 7, aid 398 8, aid 398 9, aid 398 10, aid 398 11, aid 398 12, aid 398 13, aid 398 14, aid 398 15, aid 398 16, aid 398 17, aid 398 18, aid 398 19, aid 398 20, aid 398 21, aid 398 22, aid 399 0, aid 400 0, aid 401 0, aid 402 0, aid 403 0, aid 404 0, aid 405 0, aid 406 0, aid 407 0, aid 408 0, aid 409 0, aid 410 0, aid 411 0, aid 412 0, aid 412 2, aid 413 0, aid 413 2, aid 414 0, aid 415 0, aid 416 0, aid 417 0, aid 417 2, aid 418 0, aid 419 0, aid 420 0, aid 421 0, aid 422 0, aid 422 2, aid 423 0, aid 423 2, aid 423 3, aid 423 4, aid 423 5, aid 423 6, aid 423 7, aid 424 0, aid 424 2, aid 424 3, aid 424 4, aid 424 5, aid 424 6, aid 424 7, aid 424 8, aid 424 9, aid 425 0, aid 425 2, aid 425 3, aid 425 4, aid 426 0, aid 427 0, aid 428 0, aid 429 0, aid 430 0, aid 431 0, aid 432 0, aid 433 0, aid 434 0, aid 435 0, aid 435 2, aid 436 0, aid 437 0, aid 438 0, aid 439 0, aid 440 0, aid 441 0, aid 442 0, aid 443 0, aid 444 0, aid 445 0, aid 446 0, aid 447 0, aid 448 0, aid 449 0, aid 450 0, aid 451 0, aid 452 0, aid 453 0, aid 454 0, aid 455 0, aid 456 0, aid 457 0, aid 458 0, aid 458 2, aid 458 3, aid 459 0, aid 459 2, aid 460 0, aid 461 0, aid 462 0, aid 463 0, aid 464 0, aid 465 0, aid 465 2, aid 465 3, aid 465 4, aid 465 5, aid 465 6, aid 465 7, aid 465 8, aid 465 9, aid 465 10, aid 466 0, aid 466 2, aid 466 3, aid 466 4, aid 466 5, aid 466 6, aid 467 0, aid 468 0, aid 469 0, aid 470 0, aid 471 0, aid 472 0, aid 472 2, aid 472 3, aid 472 4, aid 473 0, aid 474 0, aid 475 0, aid 476 0, aid 477 0, aid 478 0, aid 479 0, aid 480 0, aid 481 0, aid 482 0, aid 483 0, aid 484 0, aid 485 0, aid 486 0, aid 487 0, aid 488 0, aid 489 0, aid 490 0, aid 491 0, aid 492 0, aid 493 0, aid 494 0, aid 495 0, aid 496 0, aid 497 0, aid 498 0, aid 499 0, aid 500 0, aid 501 0, aid 502 0, aid 503 0, aid 504 0, aid 505 0, aid 506 0, aid 507 0, aid 508 0, aid 509 0, aid 510 0, aid 511 0, aid 512 0, aid 512 2, aid 513 0, aid 514 0, aid 515 0, aid 516 0, aid 518 0, aid 519 0, aid 520 0, aid 520 2, aid 520 3, aid 520 4, aid 520 5, aid 520 6, aid 520 7, aid 520 8, aid 520 9, aid 520 10, aid 520 11, aid 520 12, aid 520 13, aid 520 14, aid 520 15, aid 520 16, aid 520 17, aid 520 18, aid 520 19, aid 520 20, aid 521 0, aid 522 0, aid 523 0, aid 524 0, aid 525 0, aid 526 0, aid 527 0, aid 528 0, aid 529 0, aid 529 2, aid 529 3, aid 530 0, aid 531 0, aid 532 0, aid 533 0, aid 534 0, aid 536 0, aid 537 0, aid 538 0, aid 539 0, aid 539 2, aid 540 0, aid 541 0, aid 542 0, aid 543 0, aid 544 0, aid 545 0, aid 546 0, aid 547 0, aid 548 0, aid 548 2, aid 548 3, aid 548 4, aid 549 0, aid 550 0, aid 551 0, aid 552 0, aid 553 0, aid 554 0, aid 555 0, aid 556 0, aid 557 0, aid 558 0, aid 559 0, aid 560 0, aid 561 0, aid 562 0, aid 563 0, aid 564 0, aid 565 0, aid 566 0, aid 567 0, aid 568 0, aid 569 0, aid 570 0, aid 571 0, aid 572 0, aid 573 0, aid 574 0, aid 575 0, aid 576 0, aid 577 0, aid 578 0, aid 579 0, aid 580 0, aid 581 0, aid 582 0, aid 583 0, aid 584 0, aid 585 0, aid 586 0, aid 587 0, aid 587 2, aid 588 0, aid 589 0, aid 590 0, aid 591 0, aid 592 0, aid 593 0, aid 593 2, aid 594 0, aid 595 0, aid 596 0, aid 597 0, aid 598 0, aid 599 0, aid 600 0, aid 601 0, aid 602 0, aid 603 0, aid 604 0, aid 605 0, aid 605 2, aid 605 3, aid 605 4, aid 606 0, aid 607 0, aid 607 2, aid 608 0, aid 609 0, aid 610 0, aid 611 0, aid 612 0, aid 613 0, aid 614 0, aid 615 0, aid 616 0, aid 616 2, aid 617 0, aid 618 0, aid 619 0, aid 620 0, aid 621 0, aid 622 0, aid 622 2, aid 623 0, aid 624 0, aid 624 2, aid 625 0, aid 626 0, aid 627 0, aid 628 0, aid 629 0, aid 630 0, aid 631 0, aid 632 0, aid 633 0, aid 634 0, aid 635 0, aid 636 0, aid 637 0, aid 638 0, aid 641 0, aid 642 0, aid 643 0, aid 644 0, aid 644 2, aid 645 0, aid 646 0, aid 647 0, aid 648 0, aid 648 2, aid 649 0, aid 650 0, aid 651 0, aid 652 0, aid 653 0, aid 654 0, aid 655 0, aid 656 0, aid 657 0, aid 657 2, aid 658 0, aid 659 0, aid 660 0, aid 661 0, aid 662 0, aid 663 0, aid 664 0, aid 664 2, aid 665 0, aid 665 2, aid 666 0, aid 667 0, aid 667 2, aid 667 3, aid 668 0, aid 669 0, aid 670 0, aid 670 2, aid 671 0, aid 672 0, aid 673 0, aid 674 0, aid 675 0, aid 676 0, aid 677 0, aid 677 2, aid 678 0, aid 679 0, aid 680 0, aid 680 2, aid 681 0, aid 682 0, aid 683 0, aid 684 0, aid 685 0, aid 686 0, aid 687 0, aid 688 0, aid 689 0, aid 690 0, aid 691 0, aid 692 0, aid 693 0, aid 694 0, aid 695 0, aid 696 0, aid 697 0, aid 698 0, aid 699 0, aid 700 0, aid 701 0, aid 702 0, aid 703 0, aid 704 0, aid 705 0, aid 706 0, aid 707 0, aid 708 0, aid 709 0, aid 710 0, aid 711 0, aid 712 0, aid 713 0, aid 714 0, aid 715 0, aid 716 0, aid 717 0, aid 718 0, aid 719 0, aid 720 0, aid 721 0, aid 722 0, aid 723 0, aid 724 0, aid 724 2, aid 725 0, aid 726 0, aid 727 0, aid 728 0, aid 729 0, aid 730 0, aid 731 0, aid 732 0, aid 733 0, aid 734 0, aid 735 0, aid 736 0, aid 737 0, aid 738 0, aid 739 0, aid 740 0, aid 741 0, aid 742 0, aid 743 0, aid 744 0, aid 745 0, aid 746 0, aid 747 0, aid 748 0, aid 749 0, aid 750 0, aid 751 0, aid 752 0, aid 753 0, aid 755 0, aid 756 0, aid 757 0, aid 758 0, aid 759 0, aid 760 0, aid 761 0, aid 762 0, aid 763 0, aid 764 0, aid 765 0, aid 766 0, aid 766 2, aid 766 3, aid 767 0, aid 768 0, aid 769 0, aid 770 0, aid 771 0, aid 772 0, aid 773 0, aid 774 0, aid 775 0, aid 776 0, aid 777 0, aid 778 0, aid 778 2, aid 778 3, aid 778 4, aid 779 0, aid 780 0, aid 781 0, aid 782 0, aid 783 0, aid 784 0, aid 785 0, aid 786 0, aid 787 0, aid 788 0, aid 789 0, aid 790 0, aid 791 0, aid 792 0, aid 793 0, aid 794 0, aid 795 0, aid 796 0, aid 797 0, aid 798 0, aid 799 0, aid 800 0, aid 801 0, aid 802 0, aid 803 0, aid 804 0, aid 805 0, aid 806 0, aid 806 2, aid 806 3, aid 807 0, aid 808 0, aid 809 0, aid 810 0, aid 811 0, aid 811 2, aid 812 0, aid 813 0, aid 814 0, aid 815 0, aid 816 0, aid 817 0, aid 817 2, aid 817 3, aid 817 4, aid 817 5, aid 817 6, aid 817 7, aid 817 8, aid 817 9, aid 817 10, aid 817 11, aid 817 12, aid 817 13, aid 818 0, aid 819 0, aid 820 0, aid 821 0, aid 822 0, aid 823 0, aid 824 0, aid 824 2, aid 824 3, aid 825 0, aid 826 0, aid 827 0, aid 828 0, aid 829 0, aid 830 0, aid 831 0, aid 832 0, aid 833 0, aid 834 0, aid 834 2, aid 835 0, aid 836 0, aid 837 0, aid 838 0, aid 839 0, aid 840 0, aid 841 0, aid 842 0, aid 843 0, aid 844 0, aid 845 0, aid 846 0, aid 847 0, aid 848 0, aid 849 0, aid 850 0, aid 851 0, aid 852 0, aid 853 0, aid 854 0, aid 855 0, aid 856 0, aid 857 0, aid 857 2, aid 858 0, aid 859 0, aid 859 2, aid 859 3, aid 860 0, aid 860 2, aid 860 3, aid 861 0, aid 862 0, aid 863 0, aid 864 0, aid 865 0, aid 866 0, aid 867 0, aid 868 0, aid 869 0, aid 870 0, aid 871 0, aid 872 0, aid 873 0, aid 873 2, aid 874 0, aid 875 0, aid 876 0, aid 876 2, aid 876 3, aid 876 4, aid 876 5, aid 876 6, aid 876 7, aid 876 8, aid 876 9, aid 876 10, aid 877 0, aid 878 0, aid 879 0, aid 880 0, aid 881 0, aid 882 0, aid 883 0, aid 884 0, aid 885 0, aid 886 0, aid 887 0, aid 888 0, aid 889 0, aid 890 0, aid 891 0, aid 892 0, aid 893 0, aid 894 0, aid 895 0, aid 896 0, aid 897 0, aid 897 2, aid 898 0, aid 899 0, aid 899 2, aid 900 0, aid 901 0, aid 902 0, aid 902 2, aid 903 0, aid 904 0, aid 904 2, aid 904 3, aid 905 0, aid 906 0, aid 906 2, aid 907 0, aid 908 0, aid 909 0, aid 909 2, aid 910 0, aid 911 0, aid 912 0, aid 913 0, aid 914 0, aid 915 0, aid 916 0, aid 917 0, aid 918 0, aid 919 0, aid 920 0, aid 921 0, aid 922 0, aid 923 0, aid 924 0, aid 925 0, aid 926 0, aid 927 0, aid 928 0, aid 929 0, aid 930 0, aid 931 0, aid 932 0, aid 933 0, aid 934 0, aid 935 0, aid 936 0, aid 937 0, aid 938 0, aid 939 0, aid 940 0, aid 941 0, aid 942 0, aid 943 0, aid 944 0, aid 945 0, aid 946 0, aid 947 0, aid 948 0, aid 949 0, aid 950 0, aid 951 0, aid 952 0, aid 953 0, aid 954 0, aid 955 0, aid 956 0, aid 957 0, aid 958 0, aid 958 2, aid 959 0, aid 960 0, aid 961 0, aid 962 0, aid 963 0, aid 964 0, aid 965 0, aid 966 0, aid 967 0, aid 968 0, aid 969 0, aid 969 2, aid 970 0, aid 971 0, aid 972 0, aid 973 0, aid 974 0, aid 975 0, aid 976 0, aid 977 0, aid 978 0, aid 979 0, aid 980 0, aid 981 0, aid 982 0, aid 983 0, aid 984 0, aid 985 0, aid 986 0, aid 987 0, aid 988 0, aid 989 0, aid 990 0, aid 991 0, aid 992 0, aid 993 0, aid 994 0, aid 995 0, aid 996 0, aid 997 0, aid 998 0, aid 999 0, aid 1000 0, aid 1001 0, aid 1002 0, aid 1003 0, aid 1004 0, aid 1005 0, aid 1006 0, aid 1007 0, aid 1008 0, aid 1009 0, aid 1010 0, aid 1011 0, aid 1012 0, aid 1013 0, aid 1014 0, aid 1015 0, aid 1016 0, aid 1017 0, aid 1018 0, aid 1019 0, aid 1020 0, aid 1021 0, aid 1022 0, aid 1023 0, aid 1024 0, aid 1025 0, aid 1026 0, aid 1027 0, aid 1028 0, aid 1029 0, aid 1030 0, aid 1031 0, aid 1032 0, aid 1033 0, aid 1034 0, aid 1035 0, aid 1036 0, aid 1037 0, aid 1038 0, aid 1039 0, aid 1040 0, aid 1041 0, aid 1042 0, aid 1043 0, aid 1044 0, aid 1045 0, aid 1046 0, aid 1047 0, aid 1048 0, aid 1049 0, aid 1050 0]

def minpoParaCounts : List ParaCount := [pc 1 0 3, pc 2 0 1, pc 3 0 2, pc 3 2 1, pc 4 0 1, pc 5 0 3, pc 6 0 2, pc 7 0 1, pc 8 0 1, pc 9 0 1, pc 10 0 1, pc 11 0 1, pc 12 0 1, pc 13 0 4, pc 14 0 2, pc 15 0 3, pc 16 0 1, pc 17 0 4, pc 18 0 3, pc 19 0 2, pc 20 0 4, pc 21 0 1, pc 22 0 1, pc 23 0 2, pc 24 0 1, pc 25 0 2, pc 26 0 1, pc 27 0 3, pc 28 0 1, pc 29 0 2, pc 30 0 2, pc 31 0 1, pc 32 0 2, pc 32 2 1, pc 33 0 2, pc 34 0 1, pc 35 0 2, pc 36 0 1, pc 37 0 8, pc 38 0 1, pc 85 0 1, pc 86 0 2, pc 87 0 2, pc 88 0 2, pc 89 0 2, pc 90 0 1, pc 91 0 1, pc 92 0 1, pc 93 0 2, pc 94 0 2, pc 95 0 4, pc 96 0 3, pc 97 0 3, pc 98 0 5, pc 98 2 1, pc 99 0 2, pc 100 0 1, pc 101 0 3, pc 102 0 1, pc 103 0 1, pc 104 0 1, pc 105 0 1, pc 106 0 2, pc 107 0 1, pc 108 0 2, pc 109 0 2, pc 110 0 1, pc 111 0 2, pc 112 0 2, pc 113 0 2, pc 114 0 1, pc 115 0 1, pc 116 0 1, pc 117 0 2, pc 118 0 1, pc 119 0 1, pc 120 0 2, pc 121 0 1, pc 121 2 3, pc 122 0 1, pc 123 0 1, pc 124 0 2, pc 125 0 1, pc 126 0 1, pc 127 0 3, pc 128 0 1, pc 129 0 1, pc 130 0 2, pc 131 0 3, pc 132 0 1, pc 133 0 2, pc 134 0 1, pc 135 0 2, pc 136 0 2, pc 137 0 1, pc 138 0 1, pc 139 0 1, pc 140 0 1, pc 141 0 1, pc 142 0 1, pc 143 0 2, pc 144 0 1, pc 145 0 1, pc 146 0 1, pc 147 0 2, pc 148 0 2, pc 149 0 1, pc 150 0 2, pc 151 0 5, pc 152 0 2, pc 153 0 3, pc 154 0 1, pc 155 0 1, pc 158 0 2, pc 159 0 1, pc 160 0 1, pc 161 0 1, pc 162 0 2, pc 163 0 1, pc 164 0 1, pc 165 0 1, pc 166 0 3, pc 167 0 1, pc 168 0 2, pc 169 0 2, pc 170 0 1, pc 175 0 1, pc 176 0 1, pc 177 0 1, pc 178 0 1, pc 179 0 3, pc 180 0 1, pc 181 0 1, pc 182 0 2, pc 183 0 1, pc 184 0 1, pc 185 0 1, pc 186 0 2, pc 187 0 2, pc 188 0 1, pc 189 0 2, pc 190 0 2, pc 191 0 1, pc 192 0 1, pc 193 0 1, pc 194 0 1, pc 195 0 1, pc 196 0 2, pc 197 0 1, pc 198 0 1, pc 199 0 1, pc 200 0 2, pc 201 0 3, pc 202 0 2, pc 203 0 1, pc 204 0 2, pc 205 0 1, pc 206 0 1, pc 207 0 1, pc 208 0 1, pc 209 0 4, pc 210 0 2, pc 211 0 2, pc 212 0 1, pc 213 0 2, pc 213 2 7, pc 213 3 2, pc 214 0 1, pc 215 0 1, pc 216 0 1, pc 217 0 1, pc 218 0 1, pc 219 0 3, pc 220 0 1, pc 221 0 2, pc 222 0 3, pc 223 0 1, pc 224 0 1, pc 225 0 2, pc 226 0 1, pc 227 0 1, pc 228 0 1, pc 229 0 1, pc 230 0 2, pc 231 0 2, pc 232 0 1, pc 233 0 4, pc 234 0 2, pc 235 0 2, pc 236 0 1, pc 237 0 2, pc 238 0 1, pc 239 0 2, pc 240 0 1, pc 241 0 1, pc 242 0 1, pc 243 0 1, pc 244 0 1, pc 245 0 1, pc 246 0 2, pc 247 0 2, pc 248 0 1, pc 249 0 3, pc 250 0 1, pc 251 0 2, pc 252 0 5, pc 252 2 4, pc 253 0 2, pc 254 0 1, pc 255 0 1, pc 256 0 2, pc 257 0 1, pc 258 0 4, pc 258 2 3, pc 259 0 2, pc 260 0 2, pc 261 0 1, pc 262 0 4, pc 262 2 5, pc 262 3 4, pc 263 0 1, pc 264 0 1, pc 264 2 4, pc 264 3 2, pc 264 4 1, pc 264 5 2, pc 264 6 2, pc 264 7 2, pc 264 8 5, pc 264 9 3, pc 264 10 3, pc 264 11 2, pc 264 12 2, pc 264 13 2, pc 264 14 4, pc 265 0 1, pc 266 0 2, pc 267 0 1, pc 268 0 2, pc 269 0 2, pc 269 2 2, pc 270 0 1, pc 271 0 1, pc 272 0 1, pc 273 0 1, pc 274 0 1, pc 275 0 1, pc 276 0 1, pc 277 0 1, pc 278 0 3, pc 279 0 1, pc 280 0 1, pc 281 0 2, pc 282 0 2, pc 283 0 1, pc 284 0 3, pc 285 0 2, pc 286 0 1, pc 287 0 1, pc 288 0 2, pc 289 0 1, pc 290 0 1, pc 291 0 1, pc 292 0 1, pc 293 0 1, pc 294 0 1, pc 295 0 2, pc 296 0 1, pc 297 0 2, pc 298 0 3, pc 299 0 2, pc 300 0 1, pc 301 0 1, pc 302 0 1, pc 303 0 1, pc 304 0 2, pc 305 0 1, pc 306 0 1, pc 307 0 2, pc 308 0 1, pc 308 2 1, pc 309 0 2, pc 310 0 1, pc 311 0 1, pc 312 0 1, pc 313 0 2, pc 314 0 1, pc 315 0 1, pc 316 0 1, pc 317 0 1, pc 318 0 1, pc 319 0 1, pc 320 0 1, pc 321 0 1, pc 322 0 1, pc 323 0 1, pc 324 0 1, pc 325 0 1, pc 326 0 1, pc 327 0 2, pc 328 0 1, pc 329 0 2, pc 330 0 3, pc 331 0 2, pc 332 0 1, pc 333 0 1, pc 334 0 1, pc 335 0 4, pc 336 0 1, pc 337 0 1, pc 338 0 2, pc 339 0 1, pc 340 0 1, pc 341 0 1, pc 342 0 1, pc 343 0 1, pc 344 0 1, pc 345 0 1, pc 346 0 1, pc 347 0 1, pc 348 0 1, pc 349 0 1, pc 350 0 1, pc 351 0 1, pc 352 0 1, pc 353 0 1, pc 354 0 1, pc 355 0 1, pc 356 0 1, pc 357 0 1, pc 358 0 1, pc 359 0 1, pc 360 0 2, pc 361 0 1, pc 362 0 2, pc 363 0 1, pc 364 0 1, pc 365 0 1, pc 366 0 4, pc 367 0 1, pc 369 0 2, pc 370 0 1, pc 371 0 1, pc 372 0 1, pc 373 0 1, pc 374 0 2, pc 375 0 2, pc 376 0 2, pc 377 0 2, pc 378 0 1, pc 379 0 1, pc 380 0 1, pc 381 0 1, pc 382 0 1, pc 383 0 1, pc 384 0 1, pc 385 0 1, pc 386 0 1, pc 387 0 2, pc 388 0 1, pc 389 0 2, pc 390 0 1, pc 391 0 1, pc 392 0 2, pc 393 0 1, pc 394 0 2, pc 395 0 2, pc 396 0 1, pc 397 0 1, pc 398 0 1, pc 398 2 3, pc 398 3 2, pc 398 4 3, pc 398 5 1, pc 398 6 4, pc 398 7 4, pc 398 8 4, pc 398 9 5, pc 398 10 3, pc 398 11 2, pc 398 12 3, pc 398 13 1, pc 398 14 2, pc 398 15 1, pc 398 16 1, pc 398 17 2, pc 398 18 1, pc 398 19 3, pc 398 20 2, pc 398 21 2, pc 398 22 3, pc 399 0 1, pc 400 0 1, pc 401 0 2, pc 402 0 3, pc 403 0 1, pc 404 0 5, pc 405 0 1, pc 406 0 1, pc 407 0 2, pc 408 0 1, pc 409 0 2, pc 410 0 1, pc 411 0 1, pc 412 0 3, pc 412 2 2, pc 413 0 2, pc 413 2 2, pc 414 0 2, pc 415 0 2, pc 416 0 2, pc 417 0 1, pc 417 2 2, pc 418 0 1, pc 419 0 3, pc 420 0 3, pc 421 0 1, pc 422 0 1, pc 422 2 1, pc 423 0 3, pc 423 2 1, pc 423 3 1, pc 423 4 1, pc 423 5 1, pc 423 6 1, pc 423 7 1, pc 424 0 4, pc 424 2 1, pc 424 3 2, pc 424 4 1, pc 424 5 1, pc 424 6 2, pc 424 7 2, pc 424 8 2, pc 424 9 2, pc 425 0 1, pc 425 2 1, pc 425 3 1, pc 425 4 1, pc 426 0 1, pc 427 0 1, pc 428 0 1, pc 429 0 1, pc 430 0 1, pc 431 0 1, pc 432 0 1, pc 433 0 1, pc 434 0 1, pc 435 0 1, pc 435 2 1, pc 436 0 1, pc 437 0 1, pc 438 0 1, pc 439 0 2, pc 440 0 1, pc 441 0 1, pc 442 0 2, pc 443 0 2, pc 444 0 3, pc 445 0 1, pc 446 0 3, pc 447 0 2, pc 448 0 2, pc 449 0 1, pc 450 0 3, pc 451 0 1, pc 452 0 1, pc 453 0 1, pc 454 0 1, pc 455 0 1, pc 456 0 1, pc 457 0 3, pc 458 0 1, pc 458 2 1, pc 458 3 3, pc 459 0 2, pc 459 2 3, pc 460 0 1, pc 461 0 2, pc 462 0 3, pc 463 0 3, pc 464 0 1, pc 465 0 2, pc 465 2 3, pc 465 3 4, pc 465 4 2, pc 465 5 3, pc 465 6 3, pc 465 7 3, pc 465 8 2, pc 465 9 1, pc 465 10 3, pc 466 0 4, pc 466 2 3, pc 466 3 1, pc 466 4 2, pc 466 5 2, pc 466 6 3, pc 467 0 2, pc 468 0 2, pc 469 0 3, pc 470 0 4, pc 471 0 2, pc 472 0 3, pc 472 2 2, pc 472 3 1, pc 472 4 5, pc 473 0 1, pc 474 0 4, pc 475 0 1, pc 476 0 1, pc 477 0 1, pc 478 0 1, pc 479 0 1, pc 480 0 1, pc 481 0 2, pc 482 0 1, pc 483 0 1, pc 484 0 2, pc 485 0 1, pc 486 0 2, pc 487 0 1, pc 488 0 4, pc 489 0 2, pc 490 0 1, pc 491 0 1, pc 492 0 1, pc 493 0 1, pc 494 0 2, pc 495 0 3, pc 496 0 2, pc 497 0 1, pc 498 0 2, pc 499 0 1, pc 500 0 1, pc 501 0 3, pc 502 0 4, pc 503 0 2, pc 504 0 2, pc 505 0 2, pc 506 0 2, pc 507 0 1, pc 508 0 1, pc 509 0 1, pc 510 0 1, pc 511 0 2, pc 512 0 3, pc 512 2 1, pc 513 0 1, pc 514 0 2, pc 515 0 2, pc 516 0 1, pc 518 0 2, pc 519 0 1, pc 520 0 1, pc 520 2 1, pc 520 3 1, pc 520 4 1, pc 520 5 1, pc 520 6 1, pc 520 7 1, pc 520 8 1, pc 520 9 1, pc 520 10 1, pc 520 11 1, pc 520 12 1, pc 520 13 1, pc 520 14 1, pc 520 15 1, pc 520 16 1, pc 520 17 1, pc 520 18 1, pc 520 19 2, pc 520 20 1, pc 521 0 2, pc 522 0 2, pc 523 0 2, pc 524 0 1, pc 525 0 3, pc 526 0 1, pc 527 0 1, pc 528 0 1, pc 529 0 1, pc 529 2 2, pc 529 3 1, pc 530 0 2, pc 531 0 3, pc 532 0 4, pc 533 0 1, pc 534 0 1, pc 536 0 2, pc 537 0 3, pc 538 0 2, pc 539 0 1, pc 539 2 1, pc 540 0 2, pc 541 0 1, pc 542 0 2, pc 543 0 1, pc 544 0 2, pc 545 0 4, pc 546 0 1, pc 547 0 1, pc 548 0 1, pc 548 2 2, pc 548 3 2, pc 548 4 4, pc 549 0 1, pc 550 0 1, pc 551 0 2, pc 552 0 1, pc 553 0 1, pc 554 0 1, pc 555 0 1, pc 556 0 2, pc 557 0 2, pc 558 0 1, pc 559 0 1, pc 560 0 1, pc 561 0 1, pc 562 0 2, pc 563 0 3, pc 564 0 1, pc 565 0 1, pc 566 0 1, pc 567 0 2, pc 568 0 4, pc 569 0 2, pc 570 0 1, pc 571 0 1, pc 572 0 1, pc 573 0 1, pc 574 0 1, pc 575 0 2, pc 576 0 1, pc 577 0 2, pc 578 0 1, pc 579 0 1, pc 580 0 3, pc 581 0 2, pc 582 0 1, pc 583 0 2, pc 584 0 1, pc 585 0 2, pc 586 0 2, pc 587 0 1, pc 587 2 4, pc 588 0 1, pc 589 0 2, pc 590 0 2, pc 591 0 3, pc 592 0 1, pc 593 0 1, pc 593 2 1, pc 594 0 3, pc 595 0 2, pc 596 0 1, pc 597 0 3, pc 598 0 3, pc 599 0 3, pc 600 0 2, pc 601 0 1, pc 602 0 1, pc 603 0 1, pc 604 0 2, pc 605 0 1, pc 605 2 4, pc 605 3 1, pc 605 4 1, pc 606 0 2, pc 607 0 1, pc 607 2 1, pc 608 0 2, pc 609 0 1, pc 610 0 1, pc 611 0 2, pc 612 0 2, pc 613 0 3, pc 614 0 1, pc 615 0 1, pc 616 0 1, pc 616 2 1, pc 617 0 2, pc 618 0 1, pc 619 0 2, pc 620 0 1, pc 621 0 1, pc 622 0 1, pc 622 2 2, pc 623 0 1, pc 624 0 2, pc 624 2 1, pc 625 0 3, pc 626 0 2, pc 627 0 3, pc 628 0 1, pc 629 0 2, pc 630 0 1, pc 631 0 1, pc 632 0 1, pc 633 0 1, pc 634 0 1, pc 635 0 1, pc 636 0 1, pc 637 0 2, pc 638 0 1, pc 641 0 1, pc 642 0 3, pc 643 0 1, pc 644 0 1, pc 644 2 2, pc 645 0 1, pc 646 0 2, pc 647 0 1, pc 648 0 3, pc 648 2 2, pc 649 0 1, pc 650 0 3, pc 651 0 2, pc 652 0 1, pc 653 0 1, pc 654 0 1, pc 655 0 1, pc 656 0 1, pc 657 0 1, pc 657 2 3, pc 658 0 3, pc 659 0 1, pc 660 0 3, pc 661 0 1, pc 662 0 2, pc 663 0 2, pc 664 0 1, pc 664 2 2, pc 665 0 1, pc 665 2 3, pc 666 0 3, pc 667 0 2, pc 667 2 2, pc 667 3 1, pc 668 0 1, pc 669 0 1, pc 670 0 5, pc 670 2 3, pc 671 0 1, pc 672 0 2, pc 673 0 1, pc 674 0 2, pc 675 0 2, pc 676 0 3, pc 677 0 1, pc 677 2 2, pc 678 0 2, pc 679 0 1, pc 680 0 1, pc 680 2 2, pc 681 0 3, pc 682 0 1, pc 683 0 1, pc 684 0 1, pc 685 0 2, pc 686 0 1, pc 687 0 1, pc 688 0 3, pc 689 0 1, pc 690 0 1, pc 691 0 2, pc 692 0 1, pc 693 0 2, pc 694 0 1, pc 695 0 1, pc 696 0 1, pc 697 0 2, pc 698 0 1, pc 699 0 1, pc 700 0 1, pc 701 0 1, pc 702 0 3, pc 703 0 1, pc 704 0 1, pc 705 0 1, pc 706 0 1, pc 707 0 2, pc 708 0 1, pc 709 0 1, pc 710 0 1, pc 711 0 1, pc 712 0 1, pc 713 0 1, pc 714 0 2, pc 715 0 3, pc 716 0 1, pc 717 0 3, pc 718 0 2, pc 719 0 2, pc 720 0 2, pc 721 0 1, pc 722 0 2, pc 723 0 1, pc 724 0 1, pc 724 2 1, pc 725 0 1, pc 726 0 2, pc 727 0 1, pc 728 0 2, pc 729 0 1, pc 730 0 1, pc 731 0 1, pc 732 0 1, pc 733 0 1, pc 734 0 2, pc 735 0 1, pc 736 0 1, pc 737 0 1, pc 738 0 1, pc 739 0 2, pc 740 0 1, pc 741 0 1, pc 742 0 1, pc 743 0 1, pc 744 0 2, pc 745 0 2, pc 746 0 1, pc 747 0 2, pc 748 0 3, pc 749 0 1, pc 750 0 1, pc 751 0 2, pc 752 0 1, pc 753 0 1, pc 755 0 1, pc 756 0 1, pc 757 0 1, pc 758 0 3, pc 759 0 1, pc 760 0 1, pc 761 0 1, pc 762 0 2, pc 763 0 1, pc 764 0 1, pc 765 0 2, pc 766 0 4, pc 766 2 2, pc 766 3 3, pc 767 0 2, pc 768 0 3, pc 769 0 2, pc 770 0 2, pc 771 0 1, pc 772 0 4, pc 773 0 1, pc 774 0 5, pc 775 0 2, pc 776 0 1, pc 777 0 1, pc 778 0 1, pc 778 2 4, pc 778 3 1, pc 778 4 1, pc 779 0 1, pc 780 0 1, pc 781 0 2, pc 782 0 1, pc 783 0 3, pc 784 0 1, pc 785 0 1, pc 786 0 4, pc 787 0 1, pc 788 0 1, pc 789 0 3, pc 790 0 2, pc 791 0 4, pc 792 0 1, pc 793 0 1, pc 794 0 1, pc 795 0 1, pc 796 0 1, pc 797 0 4, pc 798 0 1, pc 799 0 1, pc 800 0 1, pc 801 0 1, pc 802 0 1, pc 803 0 1, pc 804 0 1, pc 805 0 1, pc 806 0 3, pc 806 2 2, pc 806 3 2, pc 807 0 1, pc 808 0 2, pc 809 0 1, pc 810 0 1, pc 811 0 6, pc 811 2 1, pc 812 0 1, pc 813 0 2, pc 814 0 2, pc 815 0 1, pc 816 0 2, pc 817 0 1, pc 817 2 2, pc 817 3 2, pc 817 4 1, pc 817 5 3, pc 817 6 1, pc 817 7 1, pc 817 8 2, pc 817 9 1, pc 817 10 2, pc 817 11 1, pc 817 12 2, pc 817 13 5, pc 818 0 3, pc 819 0 8, pc 820 0 1, pc 821 0 1, pc 822 0 1, pc 823 0 2, pc 824 0 1, pc 824 2 3, pc 824 3 2, pc 825 0 1, pc 826 0 2, pc 827 0 1, pc 828 0 1, pc 829 0 1, pc 830 0 4, pc 831 0 1, pc 832 0 2, pc 833 0 1, pc 834 0 1, pc 834 2 2, pc 835 0 1, pc 836 0 1, pc 837 0 2, pc 838 0 1, pc 839 0 2, pc 840 0 3, pc 841 0 1, pc 842 0 1, pc 843 0 4, pc 844 0 1, pc 845 0 1, pc 846 0 1, pc 847 0 1, pc 848 0 1, pc 849 0 1, pc 850 0 1, pc 851 0 1, pc 852 0 1, pc 853 0 2, pc 854 0 1, pc 855 0 2, pc 856 0 1, pc 857 0 1, pc 857 2 5, pc 858 0 1, pc 859 0 2, pc 859 2 3, pc 859 3 1, pc 860 0 1, pc 860 2 4, pc 860 3 3, pc 861 0 2, pc 862 0 1, pc 863 0 2, pc 864 0 1, pc 865 0 2, pc 866 0 2, pc 867 0 2, pc 868 0 1, pc 869 0 1, pc 870 0 1, pc 871 0 1, pc 872 0 2, pc 873 0 2, pc 873 2 1, pc 874 0 1, pc 875 0 2, pc 876 0 1, pc 876 2 3, pc 876 3 2, pc 876 4 3, pc 876 5 3, pc 876 6 1, pc 876 7 3, pc 876 8 2, pc 876 9 2, pc 876 10 2, pc 877 0 3, pc 878 0 1, pc 879 0 1, pc 880 0 1, pc 881 0 1, pc 882 0 1, pc 883 0 1, pc 884 0 1, pc 885 0 1, pc 886 0 2, pc 887 0 3, pc 888 0 1, pc 889 0 2, pc 890 0 1, pc 891 0 1, pc 892 0 1, pc 893 0 1, pc 894 0 2, pc 895 0 2, pc 896 0 1, pc 897 0 2, pc 897 2 2, pc 898 0 2, pc 899 0 1, pc 899 2 2, pc 900 0 1, pc 901 0 2, pc 902 0 2, pc 902 2 1, pc 903 0 4, pc 904 0 1, pc 904 2 4, pc 904 3 1, pc 905 0 2, pc 906 0 1, pc 906 2 2, pc 907 0 2, pc 908 0 5, pc 909 0 1, pc 909 2 1, pc 910 0 1, pc 911 0 1, pc 912 0 2, pc 913 0 1, pc 914 0 1, pc 915 0 2, pc 916 0 1, pc 917 0 1, pc 918 0 1, pc 919 0 4, pc 920 0 1, pc 921 0 1, pc 922 0 1, pc 923 0 1, pc 924 0 1, pc 925 0 1, pc 926 0 2, pc 927 0 4, pc 928 0 1, pc 929 0 1, pc 930 0 2, pc 931 0 1, pc 932 0 1, pc 933 0 1, pc 934 0 3, pc 935 0 1, pc 936 0 3, pc 937 0 1, pc 938 0 1, pc 939 0 1, pc 940 0 2, pc 941 0 3, pc 942 0 1, pc 943 0 2, pc 944 0 2, pc 945 0 1, pc 946 0 1, pc 947 0 3, pc 948 0 1, pc 949 0 1, pc 950 0 2, pc 951 0 1, pc 952 0 2, pc 953 0 1, pc 954 0 1, pc 955 0 1, pc 956 0 2, pc 957 0 2, pc 958 0 1, pc 958 2 2, pc 959 0 1, pc 960 0 1, pc 961 0 1, pc 962 0 1, pc 963 0 1, pc 964 0 1, pc 965 0 1, pc 966 0 2, pc 967 0 1, pc 968 0 3, pc 969 0 3, pc 969 2 2, pc 970 0 2, pc 971 0 1, pc 972 0 3, pc 973 0 2, pc 974 0 1, pc 975 0 1, pc 976 0 5, pc 977 0 1, pc 978 0 1, pc 979 0 4, pc 980 0 1, pc 981 0 1, pc 982 0 1, pc 983 0 1, pc 984 0 1, pc 985 0 2, pc 986 0 2, pc 987 0 1, pc 988 0 1, pc 989 0 2, pc 990 0 1, pc 991 0 1, pc 992 0 1, pc 993 0 2, pc 994 0 2, pc 995 0 1, pc 996 0 1, pc 997 0 2, pc 998 0 1, pc 999 0 2, pc 1000 0 1, pc 1001 0 2, pc 1002 0 2, pc 1003 0 1, pc 1004 0 3, pc 1005 0 1, pc 1006 0 3, pc 1007 0 2, pc 1008 0 1, pc 1009 0 1, pc 1010 0 1, pc 1011 0 2, pc 1012 0 3, pc 1013 0 3, pc 1014 0 4, pc 1015 0 1, pc 1016 0 2, pc 1017 0 2, pc 1018 0 2, pc 1019 0 2, pc 1020 0 1, pc 1021 0 1, pc 1022 0 1, pc 1023 0 2, pc 1024 0 1, pc 1025 0 1, pc 1026 0 1, pc 1027 0 1, pc 1028 0 3, pc 1029 0 1, pc 1030 0 1, pc 1031 0 2, pc 1032 0 4, pc 1033 0 3, pc 1034 0 2, pc 1035 0 2, pc 1036 0 1, pc 1037 0 3, pc 1038 0 3, pc 1039 0 1, pc 1040 0 2, pc 1041 0 1, pc 1042 0 2, pc 1043 0 2, pc 1044 0 3, pc 1045 0 2, pc 1046 0 2, pc 1047 0 5, pc 1048 0 1, pc 1049 0 2, pc 1050 0 5]

def minpoItemCounts : List ItemCount := [ic 13 0 1 10, ic 37 0 1 6, ic 95 0 1 2, ic 95 0 3 2, ic 98 2 1 2, ic 103 0 1 2, ic 111 0 1 2, ic 117 0 2 3, ic 124 0 2 2, ic 125 0 1 6, ic 137 0 1 3, ic 147 0 1 4, ic 148 0 1 4, ic 149 0 1 2, ic 151 0 1 3, ic 166 0 1 2, ic 168 0 1 2, ic 204 0 1 3, ic 209 0 1 3, ic 233 0 3 3, ic 252 0 2 2, ic 252 0 4 4, ic 258 0 2 2, ic 264 3 2 2, ic 264 10 2 2, ic 306 0 1 5, ic 308 2 1 4, ic 311 0 1 8, ic 325 0 1 3, ic 330 0 1 3, ic 383 0 1 3, ic 384 0 1 4, ic 395 0 1 2, ic 398 3 2 3, ic 398 20 1 4, ic 415 0 2 3, ic 424 2 1 3, ic 424 3 1 2, ic 424 3 2 2, ic 424 5 1 2, ic 424 7 1 2, ic 425 4 1 2, ic 450 0 1 2, ic 460 0 1 3, ic 465 4 1 3, ic 465 4 2 2, ic 465 6 2 4, ic 465 9 1 3, ic 465 10 1 3, ic 469 0 2 2, ic 488 0 4 4, ic 494 0 1 2, ic 497 0 1 4, ic 501 0 3 5, ic 509 0 1 2, ic 512 0 2 2, ic 513 0 1 3, ic 542 0 1 5, ic 542 0 2 2, ic 548 2 1 2, ic 548 4 1 2, ic 563 0 2 4, ic 602 0 1 4, ic 605 4 1 2, ic 607 2 1 2, ic 617 0 1 3, ic 622 2 1 2, ic 624 2 1 2, ic 634 0 1 2, ic 648 0 3 2, ic 651 0 2 2, ic 653 0 1 3, ic 679 0 1 4, ic 682 0 1 4, ic 688 0 1 3, ic 724 0 1 2, ic 725 0 1 3, ic 742 0 1 2, ic 765 0 1 2, ic 766 2 2 2, ic 766 3 1 3, ic 770 0 1 4, ic 775 0 1 4, ic 777 0 1 4, ic 778 0 1 4, ic 786 0 1 3, ic 802 0 1 2, ic 814 0 1 3, ic 817 10 1 2, ic 818 0 3 2, ic 819 0 7 2, ic 824 2 1 3, ic 838 0 1 2, ic 847 0 1 5, ic 851 0 1 4, ic 873 2 1 3, ic 889 0 1 2, ic 891 0 1 5, ic 900 0 1 4, ic 904 3 1 2, ic 921 0 1 3, ic 969 0 1 2, ic 970 0 1 4, ic 974 0 1 3, ic 1028 0 1 2, ic 1029 0 1 2, ic 1037 0 1 2, ic 1042 0 1 2, ic 1046 0 2 3, ic 1047 0 1 3]

def minpoRefs : List Ref := [
  mkRef 113 0 1 98 0 3 0,
  mkRef 125 0 1 264 2 1 0,
  mkRef 125 0 1 264 2 4 0,
  mkRef 125 0 1 264 2 4 0,
  mkRef 125 0 3 264 8 1 0,
]

def minpoDanglingRefs : List Ref := [
]

def minpoRefsOk : Bool := minpoRefs.all (refOkIn minpoArticles minpoParaCounts minpoItemCounts)

theorem minpo_refs_ok : minpoRefsOk = true := by native_decide
theorem minpo_dangling_refs_not_ok : minpoDanglingRefs.all (fun r => !(refOkIn minpoArticles minpoParaCounts minpoItemCounts r)) = true := by native_decide
theorem minpo_refs_count : minpoRefs.length = 5 := by native_decide

