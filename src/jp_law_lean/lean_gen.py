"""抽出済みの参照構造から Lean 4 ファイルを生成する。"""

from __future__ import annotations

import re
from typing import Dict, Iterable, List, Tuple

from .parse import ArticleKey, ExternalLaw, LawStructure, normalize_article_key


def _comment_text(value: str) -> str:
    """コメント行に入れる文字列から改行を取り除く (法令名に改行が混ざる場合がある)。"""
    return re.sub(r"[\r\n]+", " ", value)


def sanitize_identifier(value: str, fallback: str = "external") -> str:
    """Leanの識別子に使えるASCII小文字名前を作る。"""
    value = re.sub(r"[^A-Za-z0-9_]", "_", value)
    value = re.sub(r"_+", "_", value).strip("_").lower()
    if not value:
        value = fallback
    if value[0].isdigit():
        value = "law_" + value
    return value


def external_identifiers(external_laws: Dict[str, ExternalLaw]) -> Dict[str, str]:
    """外部法令名から生成するLean側の接頭辞を決める。"""
    result: Dict[str, str] = {}
    used = set()
    for index, (name, law) in enumerate(external_laws.items(), 1):
        base = sanitize_identifier(law.source_name, fallback=f"external{index}")
        candidate = base
        suffix = 2
        while candidate in used:
            candidate = f"{base}_{suffix}"
            suffix += 1
        used.add(candidate)
        result[name] = candidate
    return result


def _path_literal(key: ArticleKey) -> str:
    canonical = normalize_article_key(key)
    return "[" + ", ".join(str(part) for part in canonical) + "]"


def _article_literal(key: ArticleKey) -> str:
    return f"aid {_path_literal(key)}"


def _ref_article_key(ref: Dict[str, object], prefix: str) -> ArticleKey:
    path = ref.get(f"{prefix}_path")
    if path:
        return normalize_article_key(path)  # type: ignore[arg-type]
    return normalize_article_key((int(ref[prefix]), int(ref.get(f"{prefix}_branch", 0))))


def _append_structure_tables(
    lines: List[str],
    articles: Iterable[ArticleKey],
    para_counts: Dict[ArticleKey, int],
    item_counts: Dict[Tuple[int, ...], int],
    prefix: str = "",
) -> None:
    articles = [normalize_article_key(key) for key in articles]
    article_name = f"{prefix}Articles" if prefix else "articles"
    para_name = f"{prefix}ParaCounts" if prefix else "paraCounts"
    item_name = f"{prefix}ItemCounts" if prefix else "itemCounts"

    lines.append(
        f"def {article_name} : List ArticleId := ["
        + ", ".join(_article_literal(key) for key in articles)
        + "]"
    )
    lines.append("")
    para_literals = [
        f"pc {_path_literal(key)} {para_counts[key]}"
        for key in articles
    ]
    lines.append(f"def {para_name} : List ParaCount := [" + ", ".join(para_literals) + "]")
    lines.append("")
    item_literals = []
    for key in articles:
        for item_key, count in item_counts.items():
            if item_key[:-1] == key and count > 0:
                item_literals.append(f"ic {_path_literal(key)} {item_key[-1]} {count}")
    lines.append(f"def {item_name} : List ItemCount := [" + ", ".join(item_literals) + "]")
    lines.append("")


def _ref_literal(ref: Dict[str, object]) -> str:
    return (
        "mkRef "
        f"{_path_literal(_ref_article_key(ref, 'src'))} {int(ref['para_src'])} "
        f"{_path_literal(_ref_article_key(ref, 'dst'))} "
        f"{int(ref['para'])} {int(ref['item'])}"
    )


def _append_ref_list(
    lines: List[str],
    name: str,
    refs: List[Dict[str, object]],
) -> None:
    lines.append(f"def {name} : List Ref := [")
    for ref in refs:
        lines.append(f"  {_ref_literal(ref)},")
    lines.append("]")
    lines.append("")


def generate_lean(
    structure: LawStructure,
    report: Dict[str, object],
    external_laws: Dict[str, ExternalLaw],
) -> str:
    """Boolチェッカとnative_decideによるLeanファイル本文を返す。"""
    refs: List[Dict[str, object]] = [
        ref for ref in report.get("refs", [])
        if str(ref.get("dst_namespace") or "main") == "main"
    ]
    externals: List[Dict[str, object]] = [
        ref for ref in report.get("externals", [])
        if str(ref.get("dst_namespace") or "main") == "main"
    ]
    identifiers = external_identifiers(external_laws)

    external_groups: Dict[str, List[Dict[str, object]]] = {}
    for ref in externals:
        law_name = str(ref.get("ext") or "")
        if law_name in external_laws:
            external_groups.setdefault(law_name, []).append(ref)

    lines: List[str] = []
    lines.append("set_option maxRecDepth 10000")
    title = _comment_text(structure.title or "対象法令")
    lines.append(f"-- {title} 本則の参照構造 - 自動生成")
    if structure.law_id:
        lines.append(f"-- law_id: {structure.law_id}")
    if structure.revision_id:
        lines.append(f"-- revision: {structure.revision_id}")
    lines.append("-- 相対参照・附則・準用の意味論は証明対象外")
    lines.append("")
    lines.append("structure ArticleId where")
    lines.append("  path : List Nat  -- [条, 枝番, 孫枝番, ...]")
    lines.append("  deriving Repr, DecidableEq")
    lines.append("")
    lines.append("structure ParaCount where")
    lines.append("  article : ArticleId")
    lines.append("  count : Nat")
    lines.append("  deriving Repr, DecidableEq")
    lines.append("")
    lines.append("structure ItemCount where")
    lines.append("  article : ArticleId")
    lines.append("  para : Nat")
    lines.append("  count : Nat")
    lines.append("  deriving Repr, DecidableEq")
    lines.append("")
    lines.append("structure Ref where")
    lines.append("  src : ArticleId")
    lines.append("  srcPara : Nat")
    lines.append("  dst : ArticleId")
    lines.append("  dstPara : Nat  -- 0 = 項の指定なし")
    lines.append("  dstItem : Nat  -- 0 = 号の指定なし")
    lines.append("  deriving Repr, DecidableEq")
    lines.append("")
    lines.append("def aid (path : List Nat) : ArticleId :=")
    lines.append("  { path := path }")
    lines.append("")
    lines.append("def pc (path : List Nat) (count : Nat) : ParaCount :=")
    lines.append("  { article := aid path, count := count }")
    lines.append("")
    lines.append("def ic (path : List Nat) (para count : Nat) : ItemCount :=")
    lines.append("  { article := aid path, para := para, count := count }")
    lines.append("")
    lines.append("def mkRef (srcPath : List Nat) (srcPara : Nat) (dstPath : List Nat) (dstPara dstItem : Nat) : Ref :=")
    lines.append("  { src := aid srcPath,")
    lines.append("    srcPara := srcPara,")
    lines.append("    dst := aid dstPath,")
    lines.append("    dstPara := dstPara,")
    lines.append("    dstItem := dstItem }")
    lines.append("")
    lines.append("def sameArticle (a b : ArticleId) : Bool :=")
    lines.append("  a.path == b.path")
    lines.append("")
    lines.append("def hasArticle (arts : List ArticleId) (article : ArticleId) : Bool :=")
    lines.append("  arts.any (fun entry => sameArticle entry article)")
    lines.append("")
    lines.append("def lookupParaCount (counts : List ParaCount) (article : ArticleId) : Option Nat :=")
    lines.append("  match counts.find? (fun entry => sameArticle entry.article article) with")
    lines.append("  | some entry => some entry.count")
    lines.append("  | none => none")
    lines.append("")
    lines.append("def paraExists (counts : List ParaCount) (article : ArticleId) (para : Nat) : Bool :=")
    lines.append("  (para == 0) ||")
    lines.append("    (match lookupParaCount counts article with")
    lines.append("      | some count => Nat.ble para count")
    lines.append("      | none => false)")
    lines.append("")
    lines.append("def itemExists (counts : List ItemCount) (article : ArticleId) (para item : Nat) : Bool :=")
    lines.append("  (item == 0) ||")
    lines.append("    counts.any (fun entry =>")
    lines.append("      sameArticle entry.article article &&")
    lines.append("      ((para == 0) || (entry.para == para)) &&")
    lines.append("      Nat.ble item entry.count)")
    lines.append("")
    lines.append("def refOkIn (arts : List ArticleId) (paras : List ParaCount) (items : List ItemCount) (r : Ref) : Bool :=")
    lines.append("  hasArticle arts r.dst &&")
    lines.append("  paraExists paras r.dst r.dstPara &&")
    lines.append("  itemExists items r.dst r.dstPara r.dstItem")
    lines.append("")

    _append_structure_tables(
        lines,
        structure.article_keys,
        structure.para_counts,
        structure.item_counts,
    )
    ok_refs = [ref for ref in refs if ref.get("exists", True)]
    dangling_refs = [ref for ref in refs if not ref.get("exists", True)]
    _append_ref_list(lines, "refs", ok_refs)
    _append_ref_list(lines, "danglingRefs", dangling_refs)

    lines.append("def refOk (r : Ref) : Bool := refOkIn articles paraCounts itemCounts r")
    lines.append("")
    lines.append("def allRefsOk : Bool := refs.all refOk")
    lines.append("")
    lines.append("theorem all_refs_ok : allRefsOk = true := by native_decide")
    lines.append(
        "theorem dangling_refs_not_ok : danglingRefs.all (fun r => !(refOk r)) = true := by native_decide"
    )
    lines.append(f"theorem refs_count : refs.length = {len(ok_refs)} := by native_decide")
    lines.append(
        f"theorem dangling_refs_count : danglingRefs.length = {len(dangling_refs)} := by native_decide"
    )
    lines.append(
        f"theorem articles_count : articles.length = {len(structure.article_keys)} := by native_decide"
    )
    lines.append("")

    relative_refs: List[Dict[str, object]] = [
        ref for ref in report.get("relative_refs", [])
        if str(ref.get("dst_namespace") or "main") == "main"
    ]
    rel_ok = [ref for ref in relative_refs if ref.get("exists", True)]
    rel_dangling = [ref for ref in relative_refs if not ref.get("exists", True)]
    _append_ref_list(lines, "relativeRefs", rel_ok)
    _append_ref_list(lines, "relativeDanglingRefs", rel_dangling)
    lines.append("theorem relative_refs_ok : relativeRefs.all refOk = true := by native_decide")
    lines.append(
        "theorem relative_dangling_refs_not_ok : relativeDanglingRefs.all (fun r => !(refOk r)) = true := by native_decide"
    )
    lines.append(
        f"theorem relative_refs_count : relativeRefs.length = {len(rel_ok)} := by native_decide"
    )
    lines.append(
        f"theorem relative_dangling_refs_count : relativeDanglingRefs.length = {len(rel_dangling)} := by native_decide"
    )
    lines.append("")

    for law_name, law_refs in sorted(
        external_groups.items(), key=lambda item: identifiers[item[0]]
    ):
        prefix = identifiers[law_name]
        law = external_laws[law_name]
        lines.append(f"-- 外部参照: {_comment_text(law_name)} ({_comment_text(law.law_num)})")
        _append_structure_tables(
            lines,
            law.article_keys,
            law.para_counts,
            law.item_counts,
            prefix=prefix,
        )
        refs_name = f"{prefix}Refs"
        ok_name = f"{prefix}RefsOk"
        law_ok = [ref for ref in law_refs if ref.get("exists", True)]
        law_dangling = [ref for ref in law_refs if not ref.get("exists", True)]
        _append_ref_list(lines, refs_name, law_ok)
        _append_ref_list(lines, f"{prefix}DanglingRefs", law_dangling)
        lines.append(
            f"def {ok_name} : Bool := {refs_name}.all (refOkIn {prefix}Articles {prefix}ParaCounts {prefix}ItemCounts)"
        )
        lines.append("")
        lines.append(f"theorem {prefix}_refs_ok : {ok_name} = true := by native_decide")
        lines.append(
            f"theorem {prefix}_dangling_refs_not_ok : {prefix}DanglingRefs.all (fun r => !(refOkIn {prefix}Articles {prefix}ParaCounts {prefix}ItemCounts r)) = true := by native_decide"
        )
        lines.append(
            f"theorem {prefix}_refs_count : {refs_name}.length = {len(law_ok)} := by native_decide"
        )
        lines.append("")

    unchecked = [ref for ref in externals if str(ref.get("ext") or "") not in external_laws]
    if unchecked:
        lines.append(f"-- 構造データがなくLean証明対象外の外部参照: {len(unchecked)}件")
        lines.append("")
    return "\n".join(lines) + "\n"
