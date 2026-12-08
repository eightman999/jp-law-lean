"""e-Gov 法令API v2 のJSONから条・項・号の構造を読み取る。"""

from __future__ import annotations

from dataclasses import dataclass, field
import re
from typing import Any, Dict, Iterable, List, Optional, Tuple


KANJI_DIGITS = {
    "〇": 0,
    "零": 0,
    "一": 1,
    "二": 2,
    "三": 3,
    "四": 4,
    "五": 5,
    "六": 6,
    "七": 7,
    "八": 8,
    "九": 9,
}
KANJI_UNITS = {"十": 10, "百": 100, "千": 1000}


def kanji_num(text: Optional[str]) -> int:
    """法令条文で使われる漢数字を整数に変換する。空値は0を返す。"""
    if not text:
        return 0
    text = str(text).strip()
    if text.isdigit():
        return int(text)

    total = 0
    section = 0
    digit = 0
    seen = False
    for char in text:
        if char in KANJI_DIGITS:
            digit = KANJI_DIGITS[char]
            seen = True
        elif char in KANJI_UNITS:
            unit = KANJI_UNITS[char]
            section += (digit or 1) * unit
            digit = 0
            seen = True
        else:
            raise ValueError(f"not a Japanese numeral: {text!r}")
    if not seen:
        raise ValueError(f"not a Japanese numeral: {text!r}")
    total = section + digit
    return total


def parse_article_num(raw: Any) -> Tuple[int, int]:
    """条番号を (条, 枝番) に分解する。枝番がなければ0。"""
    if raw is None:
        raise ValueError("article Num is missing")
    value = str(raw).strip()
    if not value:
        raise ValueError("article Num is empty")

    normalized = value.replace("-", "_").replace("－", "_").replace("—", "_")
    parts = normalized.split("_", 1)
    try:
        num = int(parts[0])
    except ValueError as exc:
        match = re.search(r"\d+", parts[0])
        if not match:
            raise ValueError(f"unsupported article Num: {raw!r}") from exc
        num = int(match.group(0))

    branch = 0
    if len(parts) == 2 and parts[1]:
        match = re.search(r"\d+", parts[1])
        if not match:
            raise ValueError(f"unsupported article branch Num: {raw!r}")
        branch = int(match.group(0))
    return num, branch


def article_key(num: int, branch: int = 0) -> str:
    """外部JSONでも使われる条キー表記を返す。"""
    return str(num) if branch == 0 else f"{num}_{branch}"


def text_of(node: Any) -> str:
    """XML変換JSONのノードから文字列を再帰的に連結する。"""
    if isinstance(node, str):
        return node
    if isinstance(node, list):
        return "".join(text_of(child) for child in node)
    if isinstance(node, dict):
        return "".join(text_of(child) for child in node.get("children", []))
    return ""


def text_of_excluding(node: Any, excluded_tags: set[str]) -> str:
    """指定した構造タグの内側を除いて文字列を連結する。"""
    if isinstance(node, str):
        return node
    if isinstance(node, list):
        return "".join(text_of_excluding(child, excluded_tags) for child in node)
    if isinstance(node, dict):
        if node.get("tag") in excluded_tags:
            return ""
        return "".join(text_of_excluding(child, excluded_tags) for child in node.get("children", []))
    return ""


@dataclass
class ExtractionUnit:
    """参照抽出を行う最小の構造単位。"""

    text: str
    unit_type: str
    structural_path: str
    paragraph_num: int
    item_num: int = 0
    subitem_nums: Tuple[int, ...] = ()
    table_index: int = 0
    table_row: int = 0
    table_column: int = 0
    column_index: int = 0
    table_role: str = ""

    def as_dict(self) -> Dict[str, Any]:
        return {
            "text": self.text,
            "unit_type": self.unit_type,
            "structural_path": self.structural_path,
            "paragraph_num": self.paragraph_num,
            "item_num": self.item_num,
            "subitem_nums": list(self.subitem_nums),
            "table_index": self.table_index,
            "table_row": self.table_row,
            "table_column": self.table_column,
            "column_index": self.column_index,
            "table_role": self.table_role,
        }


@dataclass
class Paragraph:
    num: int
    text: str
    item_count: int
    units: List[ExtractionUnit] = field(default_factory=list)


@dataclass
class Article:
    num: int
    branch: int
    paragraphs: List[Paragraph]
    kind: str = "main"
    raw_num: str = ""
    suppl_index: Optional[int] = None

    @property
    def key(self) -> Tuple[int, int]:
        return (self.num, self.branch)

    @property
    def item_counts(self) -> Dict[int, int]:
        return {paragraph.num: paragraph.item_count for paragraph in self.paragraphs}


@dataclass
class SupplementBlock:
    index: int
    articles: List[Article] = field(default_factory=list)
    label: str = ""
    law_num: str = ""


@dataclass
class LawStructure:
    articles: List[Article]
    main_articles: List[Article]
    supplements: List[SupplementBlock]
    title: str = ""
    law_id: str = ""
    revision_id: str = ""

    @property
    def article_keys(self) -> List[Tuple[int, int]]:
        return [article.key for article in self.main_articles]

    @property
    def para_counts(self) -> Dict[Tuple[int, int], int]:
        # 第X条のYのZ (孫枝番) は (条, 枝番) に潰れるため、先勝ちで本体を残す
        counts: Dict[Tuple[int, int], int] = {}
        for article in self.main_articles:
            counts.setdefault(article.key, len(article.paragraphs))
        return counts

    @property
    def item_counts(self) -> Dict[Tuple[int, int, int], int]:
        counts: Dict[Tuple[int, int, int], int] = {}
        for article in self.main_articles:
            for paragraph in article.paragraphs:
                counts[(article.num, article.branch, paragraph.num)] = paragraph.item_count
        return counts


def _children(node: Dict[str, Any]) -> Iterable[Any]:
    return node.get("children", []) or []


def _direct_children(node: Dict[str, Any], tag: str) -> List[Dict[str, Any]]:
    return [
        child
        for child in _children(node)
        if isinstance(child, dict) and child.get("tag") == tag
    ]




def _positive_int(raw: Any, fallback: int) -> int:
    try:
        value = int(str(raw))
        return value if value > 0 else fallback
    except (TypeError, ValueError):
        return fallback


def _append_unit(
    units: List[ExtractionUnit],
    text: str,
    unit_type: str,
    structural_path: str,
    paragraph_num: int,
    item_num: int = 0,
    subitem_nums: Tuple[int, ...] = (),
    table_index: int = 0,
    table_row: int = 0,
    table_column: int = 0,
    column_index: int = 0,
) -> None:
    if not text.strip():
        return
    units.append(
        ExtractionUnit(
            text=text,
            unit_type=unit_type,
            structural_path=structural_path,
            paragraph_num=paragraph_num,
            item_num=item_num,
            subitem_nums=tuple(subitem_nums),
            table_index=table_index,
            table_row=table_row,
            table_column=table_column,
            column_index=column_index,
        )
    )


def _reading_role_for_header(text: str) -> str:
    compact = re.sub(r"\s+", "", text)
    if "読み替えられる字句" in compact or "読替えられる字句" in compact:
        return "準用元法令"
    if "読み替える字句" in compact or "読替える字句" in compact:
        return "準用先"
    if (
        "読み替える規定" in compact
        or "読替える規定" in compact
        or "対象規定" in compact
        or ("読み替える" in compact and compact.endswith("の規定"))
    ):
        return "読替対象"
    return ""


def _assign_reading_table_roles(
    units: List[ExtractionUnit],
    start: int,
    row_texts: List[List[str]],
    lead_text: str,
) -> None:
    """読替表らしい表に限り、列の意味役割を conservative に付ける。"""
    if not row_texts:
        return
    roles: List[str] = []
    header = row_texts[0]
    if any(_reading_role_for_header(cell) for cell in header):
        width = max(len(row) for row in row_texts)
        roles = [_reading_role_for_header(header[index]) if index < len(header) else "" for index in range(width)]
    elif (
        "読み替" in lead_text
        and "上欄" in lead_text
        and "中欄" in lead_text
        and "下欄" in lead_text
        and max(len(row) for row in row_texts) >= 3
    ):
        width = max(len(row) for row in row_texts)
        roles = ["読替対象", "準用元法令", "準用先"] + [""] * max(0, width - 3)
    if not any(roles):
        return
    for unit in units[start:]:
        if unit.table_column and unit.table_column <= len(roles):
            unit.table_role = roles[unit.table_column - 1]


def _add_table_units(
    units: List[ExtractionUnit],
    table_struct: Dict[str, Any],
    base_path: str,
    paragraph_num: int,
    item_num: int,
    subitem_nums: Tuple[int, ...],
    table_index: int,
    lead_text: str,
) -> None:
    start = len(units)
    row_texts: List[List[str]] = []
    table = next(
        (
            child
            for child in _direct_children(table_struct, "Table")
        ),
        None,
    )
    if table is None:
        return
    for row_index, row in enumerate(_direct_children(table, "TableRow"), 1):
        columns = _direct_children(row, "TableColumn")
        row_texts.append([text_of(column) for column in columns])
        for column_index, column in enumerate(columns, 1):
            text = text_of(column)
            _append_unit(
                units,
                text,
                "TableColumn",
                f"{base_path}/表{table_index}/行{row_index}/列{column_index}",
                paragraph_num,
                item_num=item_num,
                subitem_nums=subitem_nums,
                table_index=table_index,
                table_row=row_index,
                table_column=column_index,
            )
    _assign_reading_table_roles(units, start, row_texts, lead_text)


def _add_list_units(
    units: List[ExtractionUnit],
    list_node: Dict[str, Any],
    base_path: str,
    paragraph_num: int,
    item_num: int,
    subitem_nums: Tuple[int, ...],
) -> None:
    for list_sentence in _direct_children(list_node, "ListSentence"):
        direct_text = text_of_excluding(list_sentence, {"Column"})
        _append_unit(
            units,
            direct_text,
            "List",
            f"{base_path}/リスト",
            paragraph_num,
            item_num=item_num,
            subitem_nums=subitem_nums,
        )
        for column_index, column in enumerate(_direct_children(list_sentence, "Column"), 1):
            _append_unit(
                units,
                text_of(column),
                "Column",
                f"{base_path}/リスト/列{column_index}",
                paragraph_num,
                item_num=item_num,
                subitem_nums=subitem_nums,
                column_index=column_index,
            )


def _add_sentence_container_units(
    units: List[ExtractionUnit],
    container: Dict[str, Any],
    unit_type: str,
    base_path: str,
    paragraph_num: int,
    item_num: int,
    subitem_nums: Tuple[int, ...],
) -> None:
    direct_text = text_of_excluding(container, {"Column"})
    _append_unit(
        units,
        direct_text,
        unit_type,
        base_path,
        paragraph_num,
        item_num=item_num,
        subitem_nums=subitem_nums,
    )
    for column_index, column in enumerate(_direct_children(container, "Column"), 1):
        _append_unit(
            units,
            text_of(column),
            "Column",
            f"{base_path}/列{column_index}",
            paragraph_num,
            item_num=item_num,
            subitem_nums=subitem_nums,
            column_index=column_index,
        )


def _parse_structural_units(
    paragraph_node: Dict[str, Any],
    article_label: str,
    paragraph_num: int,
) -> List[ExtractionUnit]:
    """Paragraph 以下を XML の構造境界を保った extraction units に分解する。"""
    units: List[ExtractionUnit] = []
    base_path = f"条{article_label}/項{paragraph_num}"
    table_counter = {"count": 0}
    paragraph_lead = "".join(
        text_of(child)
        for child in _direct_children(paragraph_node, "ParagraphSentence")
    )

    def add_table(node: Dict[str, Any], path: str, item_num: int, subitem_nums: Tuple[int, ...]) -> None:
        table_counter["count"] += 1
        _add_table_units(
            units,
            node,
            path,
            paragraph_num,
            item_num,
            subitem_nums,
            table_counter["count"],
            paragraph_lead,
        )

    def add_subitem(node: Dict[str, Any], path: str, item_num: int, parents: Tuple[int, ...], level: int, fallback: int) -> None:
        subitem_num = _positive_int(node.get("attr", {}).get("Num"), fallback)
        current_parents = parents + (subitem_num,)
        sub_path = f"{path}/枝{level}-{subitem_num}"
        sentence_tag = f"Subitem{level}Sentence"
        child_sub_fallbacks = {level + 1: 0}
        for child in _children(node):
            if not isinstance(child, dict):
                continue
            tag = child.get("tag")
            if tag == sentence_tag:
                _add_sentence_container_units(
                    units, child, f"Subitem{level}", sub_path, paragraph_num, item_num, current_parents
                )
            elif tag == f"Subitem{level + 1}" and level < 3:
                child_sub_fallbacks[level + 1] += 1
                add_subitem(child, sub_path, item_num, current_parents, level + 1, child_sub_fallbacks[level + 1])
            elif tag == "TableStruct":
                add_table(child, sub_path, item_num, current_parents)
            elif tag == "List":
                _add_list_units(units, child, sub_path, paragraph_num, item_num, current_parents)

    item_fallback = 0
    for child in _children(paragraph_node):
        if not isinstance(child, dict):
            continue
        tag = child.get("tag")
        if tag == "ParagraphSentence":
            _append_unit(
                units,
                text_of(child),
                "ParagraphSentence",
                base_path,
                paragraph_num,
            )
        elif tag == "Item":
            item_fallback += 1
            item_num = _positive_int(child.get("attr", {}).get("Num"), item_fallback)
            item_path = f"{base_path}/号{item_num}"
            subitem_fallbacks = {1: 0}
            for item_child in _children(child):
                if not isinstance(item_child, dict):
                    continue
                item_tag = item_child.get("tag")
                if item_tag == "ItemSentence":
                    _add_sentence_container_units(
                        units, item_child, "Item", item_path, paragraph_num, item_num, ()
                    )
                elif item_tag == "Subitem1":
                    subitem_fallbacks[1] += 1
                    add_subitem(item_child, item_path, item_num, (), 1, subitem_fallbacks[1])
                elif item_tag == "TableStruct":
                    add_table(item_child, item_path, item_num, ())
                elif item_tag == "List":
                    _add_list_units(units, item_child, item_path, paragraph_num, item_num, ())
        elif tag == "TableStruct":
            add_table(child, base_path, 0, ())
        elif tag == "List":
            _add_list_units(units, child, base_path, paragraph_num, 0, ())
    return units


def _parse_article(node: Dict[str, Any], kind: str, suppl_index: Optional[int]) -> Article:
    raw_num = str(node.get("attr", {}).get("Num", ""))
    num, branch = parse_article_num(raw_num)
    paragraphs: List[Paragraph] = []
    for index, paragraph_node in enumerate(_direct_children(node, "Paragraph"), 1):
        # JSONのNumが欠けていても条文順に項番号を付ける。
        paragraph_num_raw = str(paragraph_node.get("attr", {}).get("Num", ""))
        try:
            paragraph_num = int(paragraph_num_raw) if paragraph_num_raw else index
        except ValueError:
            paragraph_num = index
        items = _direct_children(paragraph_node, "Item")
        article_label = raw_num or article_key(num, branch)
        paragraphs.append(
            Paragraph(
                num=paragraph_num,
                text=text_of(paragraph_node),
                item_count=len(items),
                units=_parse_structural_units(paragraph_node, article_label, paragraph_num),
            )
        )
    return Article(
        num=num,
        branch=branch,
        paragraphs=paragraphs,
        kind=kind,
        raw_num=raw_num,
        suppl_index=suppl_index,
    )


def parse_law(data: Dict[str, Any]) -> LawStructure:
    """法令APIのJSON全体を解析し、本則と附則ブロックを分けて返す。"""
    root = data.get("law_full_text", data)
    articles: List[Article] = []
    supplements: List[SupplementBlock] = []

    def walk(node: Any, supplement: Optional[SupplementBlock] = None) -> None:
        if not isinstance(node, dict):
            return
        tag = node.get("tag")
        if tag == "SupplProvision":
            attr = node.get("attr", {}) or {}
            block = SupplementBlock(
                index=len(supplements) + 1,
                label=text_of(_direct_children(node, "SupplProvisionTitle")),
                law_num=str(attr.get("AmendLawNum", attr.get("Num", ""))),
            )
            supplements.append(block)
            for child in _children(node):
                walk(child, block)
            return
        if tag == "Article":
            kind = "suppl" if supplement is not None else "main"
            article = _parse_article(
                node,
                kind=kind,
                suppl_index=supplement.index if supplement is not None else None,
            )
            articles.append(article)
            if supplement is not None:
                supplement.articles.append(article)
            return
        for child in _children(node):
            walk(child, supplement)

    walk(root)

    revision = data.get("revision_info", {}) or {}
    law_info = data.get("law_info", {}) or {}
    return LawStructure(
        articles=articles,
        main_articles=[article for article in articles if article.kind == "main"],
        supplements=supplements,
        title=str(revision.get("law_title", "")),
        law_id=str(law_info.get("law_id", "")),
        revision_id=str(revision.get("law_revision_id", "")),
    )


@dataclass
class ExternalLaw:
    name: str
    law_id: str
    law_num: str
    articles: Dict[Tuple[int, int], List[int]]
    source_name: str = ""

    @property
    def article_keys(self) -> List[Tuple[int, int]]:
        return list(self.articles.keys())

    @property
    def para_counts(self) -> Dict[Tuple[int, int], int]:
        return {key: len(paras) for key, paras in self.articles.items()}

    @property
    def item_counts(self) -> Dict[Tuple[int, int, int], int]:
        counts: Dict[Tuple[int, int, int], int] = {}
        for (num, branch), paras in self.articles.items():
            for para_index, item_count in enumerate(paras, 1):
                counts[(num, branch, para_index)] = item_count
        return counts


def parse_external_law(data: Dict[str, Any], source_name: str = "") -> ExternalLaw:
    """外部参照確認用の簡略構造JSONを読み込む。"""
    articles: Dict[Tuple[int, int], List[int]] = {}
    for entry in data.get("articles", []) or []:
        num, branch = parse_article_num(entry.get("num", ""))
        paras = [int(count) for count in entry.get("paras", []) or []]
        articles.setdefault((num, branch), paras)
    return ExternalLaw(
        name=str(data.get("title", "")),
        law_id=str(data.get("law_id", "")),
        law_num=str(data.get("law_num", "")),
        articles=articles,
        source_name=source_name,
    )
