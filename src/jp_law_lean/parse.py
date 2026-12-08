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


@dataclass
class Paragraph:
    num: int
    text: str
    item_count: int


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
        paragraphs.append(
            Paragraph(
                num=paragraph_num,
                text=text_of(paragraph_node),
                item_count=len(items),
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
