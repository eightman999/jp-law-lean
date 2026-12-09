# reading confirmation 量産 rubric 追補

基本 rubric は consult/READING-PILOT.md。pilot (200 件 + blind 二次 60 件)
で得た作法の明確化をここに足す。packet は v2 (削除フラグ・対象法令の
収録条数と最大条番号・附則 block 数・他 namespace 存在を含む)。

## 境界ルール (pilot で運用が固まったもの)

1. **renumbered-same-law (extractor) vs stale-renumbering (versioned)**:
   引用の内容が現行テキスト内に一意の対応先として残っていれば
   extractor、規定・制度自体が消滅していれば versioned。
2. **削除 placeholder 条への参照**: 内容を必要とする直接参照で対象条が
   削除 placeholder の場合は real / article-missing (理由に削除条と明記)。
   範囲参照の端点に過ぎず、残存する条で範囲が機能する場合は real に
   しない (extractor / other-reading か ambiguous)。
3. **旧版での存在を排除できない場合**: 現行での欠落が確認できても、
   引用元が古く旧版に存在した可能性を corpus から排除できない場合は
   real にせず ambiguous (subcode `old-version-unverifiable`) か、
   文脈が旧版を明示していれば versioned。
4. **corpus 収録が部分的な法令**: 対象法令の収録条数・最大条番号から
   見て未収録の範囲への参照は ambiguous (subcode `corpus-partial`)。
   packet の収録条数と、対象条番号の関係を必ず見ること。

## ambiguous の subcode

- `corpus-partial`: 対象法令の corpus 収録が部分的で存否を確認できない
- `old-version-unverifiable`: 旧版での存否を検証する材料が無い
- `context-insufficient`: 引用文の文脈だけでは帰属・意味が確定できない

## packet v2 の読み方

- 条の存在=False かつ 削除 placeholder=True は「条はあるが削除済み」。
- 他 namespace 存在が表示されたら、その namespace 側に実在する。
- それでも packet の数値は一次情報に過ぎない。判定の決め手になる
  条・項・号は parse_law で自分でも確認すること (pilot の作法どおり)。
