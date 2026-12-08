"""条文テキストから内部・外部・相対参照を抽出し、存在確認を行う。"""

from __future__ import annotations

from collections import Counter
import re
from typing import Dict, Iterable, List, Optional, Sequence, Tuple

from .parse import ExternalLaw, LawStructure, SupplementBlock, kanji_num


NUM = r"[〇零一二三四五六七八九十百千0-9]+"
REF_RE = re.compile(
    rf"第({NUM})条(?:の({NUM}))?(?:第({NUM})項)?(?:第({NUM})号)?"
)
RANGE_RE = re.compile(
    rf"第({NUM})条(?:の({NUM}))?から第({NUM})条(?:の({NUM}))?まで"
)
RELATIVE_RE = re.compile(r"前条|前項|同条|同項|次条")
LAW_CHARS = r"一-龥ァ-ヶー"
# 法令番号の括弧書きを伴う引用は、法名が「法律」で終わる形 (…に関する法律) も多い。
# その場合は名前にひらがな (による、に関する等) が入るため、文字種を広げて受ける。
FULL_NAME_CHARS = r"一-龥ァ-ヶーぁ-ん"
FULL_LAW_CITE_RE = re.compile(
    rf"([{FULL_NAME_CHARS}]{{1,60}}法律|[{LAW_CHARS}]{{1,40}}法)（[^）]*法律第[^）]*号[^）]*）"
)
BARE_LAW_CITE_RE = re.compile(rf"([{LAW_CHARS}]{{1,40}}法)(?=第)")
IGNORED_LAW_NAMES = {"法", "法律", "この法律"}


def _canonical_law_name(raw_name: str, known_names: Sequence[str]) -> str:
    """既知の法名に合わせ、前方に取り込んだ余分な漢字を落とす。"""
    if raw_name in IGNORED_LAW_NAMES:
        return raw_name
    for name in sorted(known_names, key=len, reverse=True):
        if raw_name == name or raw_name.endswith(name):
            return name
    return raw_name


def _external_scopes(sentence: str, known_names: Sequence[str]) -> List[Tuple[int, str]]:
    """文の中で外部法令スコープが始まる位置と法名を返す。"""
    scopes: List[Tuple[int, str]] = []
    for match in FULL_LAW_CITE_RE.finditer(sentence):
        name = _canonical_law_name(match.group(1), known_names)
        if name not in IGNORED_LAW_NAMES:
            scopes.append((match.end(), name))
    for match in BARE_LAW_CITE_RE.finditer(sentence):
        name = _canonical_law_name(match.group(1), known_names)
        if name not in IGNORED_LAW_NAMES:
            scopes.append((match.end(1), name))
    scopes.sort(key=lambda item: item[0])
    return scopes


def _strip_parens(text: str) -> str:
    """括弧書き (入れ子を含む) を取り除く。"""
    out: List[str] = []
    depth = 0
    for char in text:
        if char == "（":
            depth += 1
        elif char == "）":
            depth = max(0, depth - 1)
        elif depth == 0:
            out.append(char)
    return "".join(out)


_CONNECTOR_WORDS = ["並びに", "若しくは", "もしくは", "及び", "又は", "から", "まで", "の規定"]
_PARA_CONT_RE = re.compile(rf"第{NUM}[項号編章節款目]")


def _is_connector_gap(gap: str) -> bool:
    """2つの参照の間が、列挙の接続表現だけでできているかを返す。"""
    rest = _strip_parens(gap)
    rest = _PARA_CONT_RE.sub("", rest)
    for word in _CONNECTOR_WORDS:
        rest = rest.replace(word, "")
    rest = re.sub(r"[、・\s]", "", rest)
    return rest == ""


def _context(sentence: str, start: int, end: int) -> str:
    return sentence[max(0, start - 20) : end + 5]


def _reference_record(
    article,
    para_num: int,
    match: re.Match,
    sentence: str,
    kind: str,
) -> Dict[str, object]:
    branch_text = match.group(2)
    para_text = match.group(3)
    item_text = match.group(4)
    return {
        "src": article.num,
        "src_branch": article.branch,
        "para_src": para_num,
        "dst": kanji_num(match.group(1)),
        "dst_branch": kanji_num(branch_text) if branch_text else 0,
        "para": kanji_num(para_text) if para_text else 0,
        "item": kanji_num(item_text) if item_text else 0,
        "ext": None,
        "kind": kind,
        "ctx": _context(sentence, match.start(), match.end()),
    }


def extract_sentence(
    sentence: str,
    article,
    para_num: int,
    known_external_names: Sequence[str],
) -> Tuple[List[Dict[str, object]], List[Dict[str, object]], List[Dict[str, object]]]:
    """1文から明示参照・外部参照・相対参照を抽出する。"""
    scopes = _external_scopes(sentence, known_external_names)
    events: List[Tuple[int, int, int, Dict[str, object]]] = []
    covered = [False] * len(sentence)
    order = 0

    # 範囲参照は端点だけでなく中間の条も参照として展開する。
    for range_match in RANGE_RE.finditer(sentence):
        start_article = kanji_num(range_match.group(1))
        start_branch = kanji_num(range_match.group(2)) if range_match.group(2) else 0
        end_article = kanji_num(range_match.group(3))
        end_branch = kanji_num(range_match.group(4)) if range_match.group(4) else 0
        can_expand = (
            start_branch == 0
            and end_branch == 0
            and 0 < start_article <= end_article
        )
        if not can_expand:
            continue
        for index in range(range_match.start(), range_match.end()):
            covered[index] = True
        for dst in range(start_article, end_article + 1):
            record = {
                "src": article.num,
                "src_branch": article.branch,
                "para_src": para_num,
                "dst": dst,
                "dst_branch": 0,
                "para": 0,
                "item": 0,
                "ext": None,
                "kind": "range",
                "ctx": _context(sentence, range_match.start(), range_match.end()),
            }
            events.append((range_match.start(), order, range_match.end(), record))
            order += 1

    for match in REF_RE.finditer(sentence):
        if any(covered[index] for index in range(match.start(), match.end())):
            continue
        record = _reference_record(article, para_num, match, sentence, "explicit")
        events.append((match.start(), order, match.end(), record))
        order += 1

    internal_refs: List[Dict[str, object]] = []
    external_refs: List[Dict[str, object]] = []
    # 外部スコープは「列挙が続いている間」だけ有効とする。法名の後に接続詞と
    # 項・号の続きだけで繋がる参照は同じ法の列挙だが、間に別の文節が入った
    # 素の「第X条」は自法への参照に戻る (例: 刑訴479条の2)。
    active_scope: Optional[Tuple[int, str]] = None
    scope_cursor = 0
    prev_end = 0
    for position, _, end, record in sorted(events, key=lambda item: (item[0], item[1])):
        while scope_cursor < len(scopes) and scopes[scope_cursor][0] <= position:
            active_scope = scopes[scope_cursor]
            prev_end = scopes[scope_cursor][0]
            scope_cursor += 1
        external_name = None
        if active_scope is not None:
            if _is_connector_gap(sentence[prev_end:position]):
                external_name = active_scope[1]
            else:
                active_scope = None
        if external_name:
            record["ext"] = external_name
            external_refs.append(record)
        else:
            internal_refs.append(record)
        prev_end = end

    relative_refs: List[Dict[str, object]] = []
    for match in RELATIVE_RE.finditer(sentence):
        relative_refs.append(
            {
                "src": article.num,
                "src_branch": article.branch,
                "para_src": para_num,
                "type": match.group(0),
                "ctx": _context(sentence, match.start(), match.end()),
            }
        )
    return internal_refs, external_refs, relative_refs


def _split_sentences(text: str) -> List[str]:
    """句点で文を分割する。ただし括弧内の句点 (例: 「に限る。」) では切らない。"""
    sentences: List[str] = []
    depth = 0
    start = 0
    for index, char in enumerate(text):
        if char == "（":
            depth += 1
        elif char == "）":
            depth = max(0, depth - 1)
        elif char == "。" and depth == 0:
            sentences.append(text[start:index])
            start = index + 1
    if start < len(text):
        sentences.append(text[start:])
    return sentences


def extract_from_articles(
    articles: Iterable,
    known_external_names: Sequence[str] = (),
) -> Dict[str, object]:
    """条のリストから参照を抽出する。検証は呼び出し側で行う。"""
    internal_refs: List[Dict[str, object]] = []
    external_refs: List[Dict[str, object]] = []
    relative_refs: List[Dict[str, object]] = []
    for article in articles:
        for paragraph in article.paragraphs:
            for sentence in _split_sentences(paragraph.text):
                if not sentence:
                    continue
                internal, external, relative = extract_sentence(
                    sentence,
                    article,
                    paragraph.num,
                    known_external_names,
                )
                internal_refs.extend(internal)
                external_refs.extend(external)
                relative_refs.extend(relative)
    return {
        "internal_refs": internal_refs,
        "external_refs": external_refs,
        "relative_refs": relative_refs,
    }


def existence_for_ref(
    dst: int,
    dst_branch: int,
    para: int,
    item: int,
    para_counts: Dict[Tuple[int, int], int],
    item_counts: Dict[Tuple[int, int, int], int],
) -> Dict[str, bool]:
    """条・項・号の存在確認結果を返す。項なしの号はいずれかの項で確認する。"""
    key = (dst, dst_branch)
    article_exists = key in para_counts
    para_count = para_counts.get(key, 0)
    paragraph_exists = article_exists and (para == 0 or para <= para_count)
    if item == 0:
        item_exists = True
    elif not article_exists:
        item_exists = False
    elif para != 0:
        item_exists = item_counts.get((dst, dst_branch, para), 0) >= item
    else:
        item_exists = any(
            count >= item
            for (num, branch, _), count in item_counts.items()
            if (num, branch) == key
        )
    return {
        "article_exists": article_exists,
        "paragraph_exists": paragraph_exists,
        "item_exists": item_exists,
        "exists": article_exists and paragraph_exists and item_exists,
    }


def attach_internal_existence(
    refs: List[Dict[str, object]],
    structure: LawStructure,
) -> List[Dict[str, object]]:
    """内部参照に本則の構造との突合結果を付ける。"""
    checked: List[Dict[str, object]] = []
    for ref in refs:
        record = dict(ref)
        record.update(
            existence_for_ref(
                int(record["dst"]),
                int(record.get("dst_branch", 0)),
                int(record["para"]),
                int(record["item"]),
                structure.para_counts,
                structure.item_counts,
            )
        )
        checked.append(record)
    return checked


def attach_external_existence(
    refs: List[Dict[str, object]],
    external_laws: Dict[str, ExternalLaw],
) -> List[Dict[str, object]]:
    """外部参照に対象法令側の存在確認結果を付ける。"""
    checked: List[Dict[str, object]] = []
    for ref in refs:
        record = dict(ref)
        law = external_laws.get(str(record.get("ext") or ""))
        if law is None:
            record.update(
                {
                    "checked": False,
                    "exists": None,
                    "article_exists": None,
                    "paragraph_exists": None,
                    "item_exists": None,
                }
            )
        else:
            record.update(
                existence_for_ref(
                    int(record["dst"]),
                    int(record.get("dst_branch", 0)),
                    int(record["para"]),
                    int(record["item"]),
                    law.para_counts,
                    law.item_counts,
                )
            )
            record["checked"] = True
        checked.append(record)
    return checked


def _relative_counts(relative_refs: Iterable[Dict[str, object]]) -> Dict[str, int]:
    return dict(Counter(str(ref["type"]) for ref in relative_refs))


def _dangling(refs: Iterable[Dict[str, object]]) -> Dict[str, object]:
    refs_list = list(refs)
    article = [ref for ref in refs_list if not ref["article_exists"]]
    paragraph = [
        ref
        for ref in refs_list
        if ref["article_exists"] and not ref["paragraph_exists"]
    ]
    item = [
        ref
        for ref in refs_list
        if ref["article_exists"] and ref["paragraph_exists"] and not ref["item_exists"]
    ]
    return {
        "article": article,
        "paragraph": paragraph,
        "item": item,
        "count": len(article) + len(paragraph) + len(item),
    }


def summarize_supplement(
    block: SupplementBlock,
    known_external_names: Sequence[str] = (),
) -> Dict[str, object]:
    """附則ブロックの構造と参照数を集計する。証明対象にはしない。"""
    extraction = extract_from_articles(block.articles, known_external_names)
    paragraphs = sum(len(article.paragraphs) for article in block.articles)
    items = sum(
        paragraph.item_count
        for article in block.articles
        for paragraph in article.paragraphs
    )
    return {
        "index": block.index,
        "label": block.label,
        "law_num": block.law_num,
        "articles": len(block.articles),
        "paragraphs": paragraphs,
        "items": items,
        "internal_refs": len(extraction["internal_refs"]),
        "external_refs": len(extraction["external_refs"]),
        "relative_refs": len(extraction["relative_refs"]),
        "relative_counts": _relative_counts(extraction["relative_refs"]),
    }


def analyze_structure(
    structure: LawStructure,
    external_laws: Optional[Dict[str, ExternalLaw]] = None,
) -> Dict[str, object]:
    """本則を検証対象、附則を集計対象として参照レポートを作る。"""
    external_laws = external_laws or {}
    known_names = list(external_laws.keys())
    extraction = extract_from_articles(structure.main_articles, known_names)
    refs = attach_internal_existence(extraction["internal_refs"], structure)
    externals = attach_external_existence(extraction["external_refs"], external_laws)
    relative_refs = extraction["relative_refs"]
    supplements = [
        summarize_supplement(block, known_names)
        for block in structure.supplements
    ]
    return {
        "law": {
            "title": structure.title,
            "law_id": structure.law_id,
            "revision_id": structure.revision_id,
            "main_articles": len(structure.main_articles),
        },
        "refs": refs,
        "externals": externals,
        "relative_refs": relative_refs,
        "relative_counts": _relative_counts(relative_refs),
        "dangling": _dangling(refs),
        "supplements": supplements,
        "counts": {
            "internal_refs": len(refs),
            "external_refs": len(externals),
            "relative_refs": len(relative_refs),
            "supplement_blocks": len(supplements),
        },
    }
