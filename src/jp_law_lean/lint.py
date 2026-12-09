"""法案 (一部改正法案) の改正指示を、改正前の現行法に対して検証するリント。

改正法案の指示文は定型化されている:
  - 置換: 「(範囲)中「A」を「B」に改める」  → A が範囲の現行文に存在すること
  - 追加: 「(範囲)に次のN項を加える」「(範囲)の次に次の一条を加える」 → 錨が存在すること
  - 削除: 「(範囲)を削る」 → 対象が存在すること
  - 見出し: 「第X条の見出しを「…」に改める」 → 条が存在すること
範囲の 同条・同項 は、指示の流れの中で直前に言及された条・項を指す。
"""

from __future__ import annotations

import html as html_module
import re
from dataclasses import dataclass, field
from typing import Dict, List, Optional, Tuple

from .extract import NUM
from .parse import ArticleKey, LawStructure, kanji_num

SCOPE = rf"(?:目次|第({NUM})条(?:の({NUM}))?(?:第({NUM})項)?|同条(?:第({NUM})項)?|同項)"
SUBST_RE = re.compile(rf"{SCOPE}中(?:「[^」]+」を「[^」]*」に、?)+改め")
SUBST_PAIR_RE = re.compile(r"「([^」]+)」を「([^」]*)」に")
SUBST_CHAIN_RE = re.compile(rf"「([^」]+)」を「([^」]*)」に改め")
DELETE_TEXT_RE = re.compile(rf"{SCOPE}中「([^」]+)」を削る")
ADD_RE = re.compile(
    rf"{SCOPE}(?:の次)?に次の({NUM})(項|条|号)を加える"
)
ADD_AFTER_ARTICLE_RE = re.compile(rf"第({NUM})条(?:の({NUM}))?の次に次の({NUM})条を加える")
DELETE_RE = re.compile(rf"{SCOPE}を削る")
HEADING_RE = re.compile(rf"第({NUM})条(?:の({NUM}))?の見出しを「([^」]*)」に改める")
ARTICLE_MENTION_RE = re.compile(rf"第({NUM})条(?:の({NUM}))?")


def extract_toc_text(law_json) -> str:
    """e-Gov 法令JSONから目次 (TOC) の文字列を連結して返す。"""
    chunks = []

    def collect(node):
        if isinstance(node, str):
            chunks.append(node)
        elif isinstance(node, dict):
            # tag や attr の値は本文ではないので children だけをたどる
            if "children" in node:
                collect(node["children"])
        elif isinstance(node, list):
            for value in node:
                collect(value)

    def find_toc(node) -> bool:
        if isinstance(node, dict):
            if node.get("tag") == "TOC":
                collect(node)
                return True
            return any(find_toc(value) for value in node.values())
        if isinstance(node, list):
            return any(find_toc(value) for value in node)
        return False

    find_toc(law_json)
    text = "".join(chunks)
    text = re.sub(r"\s+", "", text)
    return text.replace("―", "−")


def bill_html_to_text(raw_html: str) -> str:
    text = re.sub(r"<[^>]+>", "", raw_html)
    text = html_module.unescape(text)
    return re.sub(r"\s+", "", text)


def extract_part(text: str, header_pattern: str, next_headers: List[str]) -> str:
    """法案本文から、特定の法令の改正部分 (第X条) を切り出す。"""
    match = re.search(header_pattern, text)
    if not match:
        return ""
    start = match.start()
    end = len(text)
    for header in next_headers:
        idx = text.find(header, match.end())
        if idx != -1:
            end = min(end, idx)
    return text[start:end]


@dataclass
class LintFailure:
    kind: str
    instruction: str
    reason: str


@dataclass
class LintResult:
    total: int = 0
    by_kind: Dict[str, int] = field(default_factory=dict)
    failures: List[LintFailure] = field(default_factory=list)

    def record(self, kind: str, ok: bool, instruction: str, reason: str = "") -> None:
        self.total += 1
        self.by_kind[kind] = self.by_kind.get(kind, 0) + 1
        if not ok:
            self.failures.append(LintFailure(kind, instruction, reason))


def _num(text: Optional[str]) -> int:
    return kanji_num(text) if text else 0


class BillLinter:
    def __init__(self, base: LawStructure, toc_text: str = ""):
        self.base = base
        self.toc_text = toc_text
        self.article_texts: Dict[ArticleKey, str] = {}
        self.para_texts: Dict[Tuple[int, ...], str] = {}
        for article in base.main_articles:
            self.article_texts[article.key] = "".join(p.text for p in article.paragraphs)
            for paragraph in article.paragraphs:
                self.para_texts[article.key + (paragraph.num,)] = paragraph.text
        self.full_text = "".join(self.article_texts.values())
        self.last_article: Optional[ArticleKey] = None
        self.last_para: Optional[Tuple[ArticleKey, int]] = None

    def _resolve_scope(self, groups: Tuple[Optional[str], ...]) -> Optional[Tuple[ArticleKey, int]]:
        """SCOPE のキャプチャを (canonical article key, 項) に解決する。項なしは0。"""
        art_num, art_branch, para_in_art, para_in_dojo = groups
        if art_num:
            num = _num(art_num)
            branch = _num(art_branch)
            key: ArticleKey = (num,) if branch == 0 else (num, branch)
            para = _num(para_in_art)
            self.last_article = key
            if para:
                self.last_para = (key, para)
            return (key, para)
        # 同条 / 同項
        if self.last_article is None:
            return None
        para = _num(para_in_dojo)
        if para:
            return (self.last_article, para)
        if self.last_para and self.last_para[0] == self.last_article:
            return self.last_para
        return (self.last_article, 0)

    def _scope_text(self, scope: Optional[Tuple[ArticleKey, int]], is_mokuji: bool) -> Optional[str]:
        if is_mokuji:
            return self.toc_text if self.toc_text else None
        if scope is None:
            return None
        key, para = scope
        if para:
            return self.para_texts.get(key + (para,))
        return self.article_texts.get(key)

    def lint_part(self, part_text: str) -> LintResult:
        result = LintResult()
        # 指示は文単位で現れる。まず明示的な条言及で先行詞を追うため、
        # マッチを位置順に処理する。
        events = []
        for regex, kind in [
            (SUBST_RE, "subst"),
            (DELETE_TEXT_RE, "delete_text"),
            (ADD_RE, "add"),
            (ADD_AFTER_ARTICLE_RE, "add_after"),
            (DELETE_RE, "delete"),
            (HEADING_RE, "heading"),
        ]:
            for match in regex.finditer(part_text):
                events.append((match.start(), kind, match))
        events.sort(key=lambda item: item[0])

        for _, kind, match in events:
            instruction = match.group(0)
            if kind == "subst":
                groups = match.groups()
                scope = self._resolve_scope(groups[:4])
                is_mokuji = instruction.startswith("目次")
                text = self._scope_text(scope, is_mokuji)
                pairs = SUBST_PAIR_RE.findall(instruction)
                if not pairs:
                    pairs = [("", "")]
                for old_text, _new_text in pairs:
                    ok = text is not None and old_text in text
                    result.record("subst", ok, instruction,
                                  "" if ok else "置換元の文言が現行法の範囲内に見つからない")
            elif kind == "delete_text":
                groups = match.groups()
                scope = self._resolve_scope(groups[:4])
                old_text = groups[4]
                text = self._scope_text(scope, False)
                ok = text is not None and old_text in text
                result.record("delete_text", ok, instruction,
                              "" if ok else "削除対象の文言が現行法の範囲内に見つからない")
            elif kind == "add":
                groups = match.groups()
                scope = self._resolve_scope(groups[:4])
                text = self._scope_text(scope, False)
                ok = text is not None
                result.record("add", ok, instruction,
                              "" if ok else "追加の錨となる条・項が現行法に見つからない")
            elif kind == "add_after":
                key = (_num(match.group(1)),) if _num(match.group(2)) == 0 else (_num(match.group(1)), _num(match.group(2)))
                self.last_article = key
                ok = key in self.article_texts
                result.record("add", ok, instruction,
                              "" if ok else "追加の錨となる条が現行法に見つからない")
            elif kind == "delete":
                groups = match.groups()
                scope = self._resolve_scope(groups[:4])
                text = self._scope_text(scope, False)
                ok = text is not None
                result.record("delete", ok, instruction,
                              "" if ok else "削除対象の条・項が現行法に見つからない")
            elif kind == "heading":
                key = (_num(match.group(1)),) if _num(match.group(2)) == 0 else (_num(match.group(1)), _num(match.group(2)))
                self.last_article = key
                ok = key in self.article_texts
                result.record("heading", ok, instruction,
                              "" if ok else "見出しを改める条が現行法に見つからない")
        return result
