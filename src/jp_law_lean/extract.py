"""条文テキストから内部・外部・相対参照を抽出し、存在確認を行う。"""

from __future__ import annotations

from collections import Counter
from functools import lru_cache
import re
from typing import Dict, Iterable, List, Optional, Sequence, Tuple

from .parse import (
    ArticleKey,
    ExternalLaw,
    ExtractionUnit,
    LawStructure,
    SupplementBlock,
    article_key,
    kanji_num,
    legacy_article_pair,
    normalize_article_key,
)


NUM = r"[〇零一二三四五六七八九十百千0-9]+"
ARTICLE_SUFFIX_RE = rf"((?:の{NUM})*)"
REF_RE = re.compile(
    rf"第({NUM})条{ARTICLE_SUFFIX_RE}(?:第({NUM})項)?(?:第({NUM})号)?"
)
RANGE_RE = re.compile(
    rf"第({NUM})条{ARTICLE_SUFFIX_RE}から第({NUM})条{ARTICLE_SUFFIX_RE}まで"
)


def _reference_article_key(base_text: str, suffix_text: Optional[str]) -> ArticleKey:
    parts = [kanji_num(base_text)]
    if suffix_text:
        parts.extend(kanji_num(part) for part in re.findall(NUM, suffix_text))
    return tuple(parts)


def _put_article_key(record: Dict[str, object], prefix: str, key: ArticleKey) -> None:
    """canonical path と旧 `(num, branch)` 投影の両方を参照レコードへ書く。"""
    canonical = normalize_article_key(key)
    num, branch = legacy_article_pair(canonical)
    record[prefix] = num
    record[f"{prefix}_branch"] = branch
    record[f"{prefix}_path"] = list(canonical)
    record[f"{prefix}_key"] = article_key(canonical)


def _record_article_key(record: Dict[str, object], prefix: str) -> ArticleKey:
    path = record.get(f"{prefix}_path")
    if path:
        return normalize_article_key(path)
    return normalize_article_key((int(record[prefix]), int(record.get(f"{prefix}_branch", 0))))
RELATIVE_RE = re.compile(
    rf"(前条|前項|同条|同項|次条)(?:第({NUM})項)?(?:第({NUM})号)?"
)
LAW_CHARS = r"一-龥ァ-ヶー"
# 法令番号の括弧書きを伴う引用は、法名が「法律」で終わる形 (…に関する法律) も多い。
# その場合は名前にひらがな (による、に関する等) が入るため、文字種を広げて受ける。
FULL_NAME_CHARS = r"一-龥ァ-ヶーぁ-ん"
FULL_LAW_CITE_RE = re.compile(
    rf"([{FULL_NAME_CHARS}]{{1,60}}法律|[{LAW_CHARS}]{{1,40}}法|[{LAW_CHARS}]{{1,40}}規則)（[^）]*(?:法律|政令|府令|省令|規則)第[^）]*号[^）]*）"
)
BARE_LAW_CITE_RE = re.compile(rf"([{LAW_CHARS}]{{1,40}}法)(?=第)")
IGNORED_LAW_NAMES = {"法", "法律", "この法律"}


@lru_cache(maxsize=512)
def _compiled_vocabulary_pattern(names: Tuple[str, ...]):
    ordered = sorted(names, key=len, reverse=True)
    return re.compile("|".join(re.escape(name) for name in ordered))


def _canonical_law_name(raw_name: str, known_names: Sequence[str]) -> str:
    """既知の法名に合わせ、前方に取り込んだ余分な漢字を落とす。"""
    if raw_name in IGNORED_LAW_NAMES:
        return raw_name
    for name in sorted(known_names, key=len, reverse=True):
        if raw_name == name or raw_name.endswith(name):
            return name
    if re.search(r"第|条|項|号|編|章|節", raw_name):
        return ""  # 列挙の断片を取り込んだものは法名ではない
    return raw_name


def _overlaps(start: int, end: int, span: Tuple[int, int, str, int]) -> bool:
    return start < span[1] and span[0] < end


def _select_non_overlapping(
    candidates: Iterable[Tuple[int, int, str, int]],
) -> List[Tuple[int, int, str, int]]:
    """(start, end, name, scope_pos) から長い一致を優先して選ぶ。"""
    selected: List[Tuple[int, int, str, int]] = []
    for candidate in sorted(
        candidates,
        key=lambda item: (-(item[1] - item[0]), item[0], item[2]),
    ):
        if any(_overlaps(candidate[0], candidate[1], span) for span in selected):
            continue
        selected.append(candidate)
    return sorted(selected, key=lambda item: item[0])


def _parenthetical_end(sentence: str, end: int) -> int:
    """法名直後の閉じた括弧書きまでを引用の一部として扱う。"""
    if end >= len(sentence) or sentence[end] != "（":
        return end
    depth = 0
    for index in range(end, len(sentence)):
        char = sentence[index]
        if char == "（":
            depth += 1
        elif char == "）":
            depth -= 1
            if depth == 0:
                return index + 1
    return end


def _has_law_name_continuation(sentence: str, end: int, name: str) -> bool:
    """既知名が未知の長い法令名の接頭辞に過ぎない場合を除外する。"""
    tail = sentence[end:end + 12]
    if not tail:
        return False
    if name.endswith(("法", "法律")):
        return bool(re.match(r"(?:施行|実施|の施行|の一部|の特例|に関する|に基づく)", tail))
    return False


def _vocabulary_law_spans(
    sentence: str,
    known_names: Sequence[str],
) -> List[Tuple[int, int, str, int]]:
    """コーパス語彙の正式名称を最長一致で探す。"""
    candidates: List[Tuple[int, int, str, int]] = []
    names = tuple(sorted(
        {
            str(name)
            for name in known_names
            if name and str(name) not in IGNORED_LAW_NAMES and str(name) not in {"同法", "同令"}
        },
        key=len,
        reverse=True,
    ))
    if not names:
        return []
    for match in _compiled_vocabulary_pattern(names).finditer(sentence):
        name = match.group(0)
        end = match.end()
        if not _has_law_name_continuation(sentence, end, name):
            scope_pos = _parenthetical_end(sentence, end)
            candidates.append((match.start(), scope_pos, name, scope_pos))
    return _select_non_overlapping(candidates)


def _legacy_law_spans(
    sentence: str,
    known_names: Sequence[str],
) -> List[Tuple[int, int, str, int]]:
    """語彙が無いときの従来 suffix regex による fallback。"""
    candidates: List[Tuple[int, int, str, int]] = []
    for match in FULL_LAW_CITE_RE.finditer(sentence):
        name = _canonical_law_name(match.group(1), known_names)
        if name and name not in IGNORED_LAW_NAMES:
            candidates.append((match.start(1), match.end(), name, match.end()))
    for match in BARE_LAW_CITE_RE.finditer(sentence):
        name = _canonical_law_name(match.group(1), known_names)
        if name and name not in IGNORED_LAW_NAMES:
            candidates.append((match.start(1), match.end(1), name, match.end(1)))
    for match in re.finditer(rf"([{FULL_NAME_CHARS}]{{2,60}}法律)(?=第)", sentence):
        name = _canonical_law_name(match.group(1), known_names)
        if name and (not known_names or name in known_names):
            candidates.append((match.start(1), match.end(1), name, match.end(1)))
    for match in re.finditer(rf"([{LAW_CHARS}]{{2,40}}規則)(?=第)", sentence):
        name = _canonical_law_name(match.group(1), known_names)
        if name and (not known_names or name in known_names):
            candidates.append((match.start(1), match.end(1), name, match.end(1)))
    for match in re.finditer(
        rf"([{FULL_NAME_CHARS}]{{1,60}}法律|[{LAW_CHARS}]{{1,40}}法)（[^（）]*以下「.{{1,8}}」という[^）]*）(?=第)",
        sentence,
    ):
        name = _canonical_law_name(match.group(1), known_names)
        if name and name not in IGNORED_LAW_NAMES and (name in known_names or not known_names or name.endswith("法律")):
            candidates.append((match.start(1), match.end(), name, match.end()))
    return _select_non_overlapping(candidates)


def _external_scopes(
    sentence: str,
    known_names: Sequence[str],
    alias_map: Optional[Dict[str, str]] = None,
) -> List[Tuple[int, str]]:
    """文の中で外部法令スコープが始まる位置と法名を返す。"""
    vocabulary_spans: List[Tuple[int, int, str, int]] = []
    if known_names:
        vocabulary_spans = _vocabulary_law_spans(sentence, known_names)
    legacy_spans = _legacy_law_spans(sentence, known_names)
    law_spans = list(vocabulary_spans)
    # コーパス外の最高裁判所規則などは語彙に載らないため、従来 regex で
    # unchecked の外部候補として残す。語彙に載る正式名称との重複は除外する。
    for span in legacy_spans:
        if not any(_overlaps(span[0], span[1], known_span) for known_span in vocabulary_spans):
            law_spans.append(span)
    law_spans.sort(key=lambda item: item[0])

    # 「以下「法」という」と定義された略称による引用 (政令・省令で多用される)。
    # 語彙に載る正式名称の内部では発火させない。語彙外の fallback 候補と競合したときは、
    # 従来どおり局所略称を優先し、長い漢字列の一部らしい場合だけ略称を抑止する。
    numeral_chars = set("一二三四五六七八九十百千")
    alias_candidates: List[Tuple[int, int, str, int]] = []
    for alias, target in sorted((alias_map or {}).items(), key=lambda item: len(item[0]), reverse=True):
        if not alias or alias in {"同法", "同令"}:
            continue
        for match in re.finditer(rf"{re.escape(alias)}(?=第)", sentence):
            start = match.start()
            if start > 0 and sentence[start - 1] == "同":
                continue
            if any(_overlaps(start, match.end(), span) for span in vocabulary_spans):
                continue
            run_start = start
            while run_start > 0 and re.match(rf"[{LAW_CHARS}]", sentence[run_start - 1]):
                run_start -= 1
            run = sentence[run_start:start]
            if run == "同":
                continue  # 同法・同条などの一部
            elif run and all(char in numeral_chars for char in run):
                pass
            elif not run:
                pass
            elif _canonical_law_name(run + alias, known_names) in known_names:
                continue
            elif re.search(r"第|項|号", run):
                pass  # 前の参照の続き (同条第一項ハ法第…) の断片
            elif run and run[-1] in numeral_chars:
                pass  # 見出し語+号符号の末尾 (縦覧等四十九法第…)
            elif len(run) <= 3:
                pass
            else:
                continue
            alias_candidates.append((start, match.end(), target, match.end()))
    selected_aliases = _select_non_overlapping(alias_candidates)
    if selected_aliases:
        law_spans = [
            span
            for span in law_spans
            if span in vocabulary_spans
            or not any(_overlaps(span[0], span[1], alias_span) for alias_span in selected_aliases)
        ]

    scopes: List[Tuple[int, str]] = [(scope_pos, name) for _s, _e, name, scope_pos in law_spans]
    for _start, _end, target, scope_pos in selected_aliases:
        scopes.append((scope_pos, target))

    occupied = law_spans + selected_aliases
    for match in re.finditer(r"(同法|同令)(?=第)", sentence):
        if any(_overlaps(match.start(), match.end(), span) for span in occupied):
            continue
        scopes.append((match.end(), match.group(1)))

    scopes = sorted(set(scopes), key=lambda item: item[0])
    return scopes

ALIAS_DEF_RE = re.compile(r"以下「(.{1,8})」という")


def _alias_name_spans(
    window: str,
    known_names: Sequence[str],
) -> List[Tuple[int, int, str, int]]:
    vocabulary_spans = _vocabulary_law_spans(window, known_names) if known_names else []
    candidates: List[Tuple[int, int, str, int]] = []
    # 廃止済みの親法などコーパス語彙に無い法令も、略称定義の宛先としては
    # unchecked のまま残す。正式名称が語彙にあればそちらを優先する。
    for cand_match in re.finditer(
        rf"([{FULL_NAME_CHARS}]{{2,80}}法律|[{FULL_NAME_CHARS}]{{2,80}}施行令|[{FULL_NAME_CHARS}]{{2,80}}政令|[{FULL_NAME_CHARS}]{{2,80}}省令|[{FULL_NAME_CHARS}]{{2,80}}規則|[{FULL_NAME_CHARS}]{{2,80}}令|[{FULL_NAME_CHARS}]{{2,80}}法)",
        window,
    ):
        cand = _canonical_law_name(cand_match.group(1), known_names)
        if cand and re.match(r"^(明治|大正|昭和|平成|令和)[〇零一二三四五六七八九十元]+年(?:法律|政令|省令|令)$", cand):
            cand = None
        if cand and re.match(r"^[〇零一二三四五六七八九十百千0-9]+法$", cand):
            cand = None
        if cand and cand not in IGNORED_LAW_NAMES:
            candidates.append((cand_match.start(1), cand_match.end(1), cand, cand_match.end(1)))
    legacy_spans = _select_non_overlapping(candidates)
    spans = list(vocabulary_spans)
    for span in legacy_spans:
        if not any(_overlaps(span[0], span[1], known_span) for known_span in vocabulary_spans):
            spans.append(span)
    return sorted(spans, key=lambda item: item[0])


def alias_definitions_in_text(text: str, known_names: Sequence[str] = ()) -> Dict[str, str]:
    """1つの構造単位内にある略称定義を抽出する。"""
    result: Dict[str, str] = {}
    for match in ALIAS_DEF_RE.finditer(text):
        alias = match.group(1)
        window = text[max(0, match.start() - 100):match.start()]
        spans = _alias_name_spans(window, known_names)
        if not spans:
            continue
        # 略称マーカにいちばん近い正式名称を採る。同位置なら長い名称を優先する。
        start, end, name, _scope_pos = max(
            spans,
            key=lambda span: (span[1], span[1] - span[0]),
        )
        if name and name not in IGNORED_LAW_NAMES:
            result[alias] = name
    return result


def find_alias_definitions(
    articles: Iterable,
    known_names: Sequence[str] = (),
    structured: bool = False,
) -> Dict[str, str]:
    """「X法（以下「法」という。）」型の略称定義を文書全体から集める。"""
    alias_map: Dict[str, str] = {}
    for article in articles:
        for paragraph in article.paragraphs:
            if structured and getattr(paragraph, "units", None):
                texts = [unit.text for unit in paragraph.units]
            else:
                texts = [paragraph.text]
            for text in texts:
                for alias, name in alias_definitions_in_text(text, known_names).items():
                    alias_map.setdefault(alias, name)
    return alias_map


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
_PARA_CONT_RE = re.compile(rf"第{NUM}[項号編章節款目][イロハニホヘトチリヌルヲワカヨタレソツネナラムウヰノオクヤマケフコエテアサキユメミシヱヒモセスン]?(?:\({NUM}\))?|各[項号]")


def _is_connector_gap(gap: str) -> bool:
    """2つの参照の間が、列挙の接続表現だけでできているかを返す。"""
    # 閉じていない括弧の中の句点は文の区切り (新しい節) なのでスコープは切れる。
    # 閉じた括弧の中の句点は _strip_parens で落ちるので問題ない。
    if gap.count("（") > gap.count("）"):
        depth = 0
        for char in gap:
            if char == "（":
                depth += 1
            elif char == "）":
                depth = max(0, depth - 1)
            elif char == "。" and depth > 0:
                return False
    rest = _strip_parens(gap)
    rest = _PARA_CONT_RE.sub("", rest)
    rest = re.sub(r"[イロハニホヘトチリヌルヲワカヨタレソツネナラムウヰノオクヤマケフコエテアサキユメミシヱヒモセスン]", "", rest)
    for word in _CONNECTOR_WORDS:
        rest = rest.replace(word, "")
    rest = re.sub(r"[、・\s]", "", rest)
    return rest == ""


def _context(sentence: str, start: int, end: int) -> str:
    return sentence[max(0, start - 20) : end + 5]


def _has_law_name_prefix(sentence: str, start: int) -> bool:
    """参照直前が法令名・法令略称で終わるかを返す。

    読替表の列スコープは bare reference にだけ伝播し、`この法律第…` や
    `○○規則第…` のような名前つき参照を列の基準法令へ移さないために使う。
    """
    prefix = sentence[max(0, start - 160):start]
    return bool(re.search(r"(?:法律|法|令|規則|命令|条例|憲法)[\s　]*$", prefix))


def _reference_record(
    article,
    para_num: int,
    match: re.Match,
    sentence: str,
    kind: str,
) -> Dict[str, object]:
    para_text = match.group(3)
    item_text = match.group(4)
    record: Dict[str, object] = {
        "para_src": para_num,
        "para": kanji_num(para_text) if para_text else 0,
        "item": kanji_num(item_text) if item_text else 0,
        "ext": None,
        "kind": kind,
        "ctx": _context(sentence, match.start(), match.end()),
        "law_name_prefix": _has_law_name_prefix(sentence, match.start()),
    }
    _put_article_key(record, "src", article.key)
    _put_article_key(record, "dst", _reference_article_key(match.group(1), match.group(2)))
    return record


def _prev_next(order, key, delta):
    if key not in order:
        return None
    idx = order.index(key) + delta
    if 0 <= idx < len(order):
        return order[idx]
    return None


def _ordered_range_keys(
    order: Sequence[ArticleKey],
    start_key: ArticleKey,
    end_key: ArticleKey,
) -> List[ArticleKey]:
    """ordered article keys 上で range を展開する。

    両端が見つかれば文書順の両端-inclusive を返すため、欠番は生成されず、
    枝番・孫枝番は対象法令に実在するものだけが含まれる。端が欠けている、
    逆順、または構造が無い場合は検証可能な両端だけを返す。
    """
    start_key = normalize_article_key(start_key)
    end_key = normalize_article_key(end_key)
    unique: List[ArticleKey] = []
    positions: Dict[ArticleKey, int] = {}
    for key in order:
        canonical = normalize_article_key(key)
        if canonical not in positions:
            positions[canonical] = len(unique)
            unique.append(canonical)
    if start_key in positions and end_key in positions:
        start_index = positions[start_key]
        end_index = positions[end_key]
        if start_index <= end_index:
            return unique[start_index:end_index + 1]
    endpoints: List[ArticleKey] = []
    for key in (start_key, end_key):
        if key not in endpoints:
            endpoints.append(key)
    return endpoints


def extract_sentence(
    sentence: str,
    article,
    para_num: int,
    known_external_names: Sequence[str],
    state: Optional[Dict[str, object]] = None,
    own_order: Sequence[ArticleKey] = (),
    external_orders: Optional[Dict[str, List[ArticleKey]]] = None,
    alias_last: Optional[Dict[str, object]] = None,
    alias_map: Optional[Dict[str, str]] = None,
    unit: Optional[ExtractionUnit] = None,
    structural_scope: Optional[Dict[str, object]] = None,
) -> Tuple[List[Dict[str, object]], List[Dict[str, object]], List[Dict[str, object]], Dict[str, object]]:
    """1文から明示参照・外部参照・相対参照を抽出する。

    state は段落内で直前に言及・解決された条・項 (同条・同項の先行詞) で、
    文をまたいで引き継ぐ。相対参照の解決規則は _resolve_relative を参照。
    """
    if state is None:
        state = {"key": article.key, "ext": None, "article_set": False,
                 "pair_key": article.key, "pair_ext": None,
                 "pair_para": para_num, "pair_set": False}
    # ordered keys は呼び出し側で 1 回だけ正規化する。文ごとに全外部法令の
    # key を再構成すると、外部法令数×文数の二重ループになり非常に遅い。
    scopes = _external_scopes(sentence, known_external_names, alias_map)
    # 「同法」「同令」は、同じ条の中で直前に名前が出た法令を指す。
    # 直前の名前が無いときは、定義済みの「法」「令」略称を既定の先行詞にする。
    if alias_last is not None:
        resolved_scopes = []
        current_last = alias_last.get("last")
        for pos, name in scopes:
            if name in {"同法", "同令"}:
                fallback = None
                if alias_map:
                    if name == "同法":
                        fallback = alias_map.get("法")
                    else:
                        fallback = alias_map.get("令") or alias_map.get("施行令")
                target = current_last or fallback
                resolved_scopes.append((pos, str(target) if target else name))
            else:
                resolved_scopes.append((pos, name))
                current_last = name
        if current_last is not None:
            alias_last["last"] = current_last
        scopes = resolved_scopes
    covered = [False] * len(sentence)
    # events: (position, order, end, kind, payload)
    events: List[Tuple[int, int, int, str, object]] = []
    order_counter = 0

    for range_match in RANGE_RE.finditer(sentence):
        start_key = _reference_article_key(range_match.group(1), range_match.group(2))
        end_key = _reference_article_key(range_match.group(3), range_match.group(4))
        for index in range(range_match.start(), range_match.end()):
            covered[index] = True
        payload = {
            "start_key": start_key,
            "end_key": end_key,
            "ctx": _context(sentence, range_match.start(), range_match.end()),
            "law_name_prefix": _has_law_name_prefix(sentence, range_match.start()),
        }
        events.append((range_match.start(), order_counter, range_match.end(), "range", payload))
        order_counter += 1

    for match in REF_RE.finditer(sentence):
        if any(covered[index] for index in range(match.start(), match.end())):
            continue
        for index in range(match.start(), match.end()):
            covered[index] = True
        record = _reference_record(article, para_num, match, sentence, "explicit")
        events.append((match.start(), order_counter, match.end(), "explicit", record))
        order_counter += 1

    rel_spans: List[Tuple[int, int]] = []
    for match in RELATIVE_RE.finditer(sentence):
        rel_spans.append((match.start(), match.end()))
        raw = {
            "para_src": para_num,
            "type": match.group(1),
            "para_spec": kanji_num(match.group(2)) if match.group(2) else 0,
            "item_spec": kanji_num(match.group(3)) if match.group(3) else 0,
            "ctx": _context(sentence, match.start(), match.end()),
        }
        _put_article_key(raw, "src", article.key)
        events.append((match.start(), order_counter, match.end(), "relative", raw))
        order_counter += 1

    for match in re.finditer(rf"第({NUM})項", sentence):
        if any(covered[index] for index in range(match.start(), match.end())):
            continue
        if any(start <= match.start() < end for start, end in rel_spans):
            continue
        events.append((match.start(), order_counter, match.end(), "para_mention", kanji_num(match.group(1))))
        order_counter += 1

    internal_refs: List[Dict[str, object]] = []
    external_refs: List[Dict[str, object]] = []
    relative_refs: List[Dict[str, object]] = []
    # 外部スコープは「列挙が続いている間」だけ有効とする (刑訴479条の2型の誤分類防止)。
    active_scope: Optional[Tuple[int, str]] = None
    scope_cursor = 0
    prev_end = 0
    # 「」の引用範囲。引用文中の相対参照は引用直前の言及が基準になる。
    quote_spans: List[Tuple[int, int]] = []
    q_start: Optional[int] = None
    for idx, ch in enumerate(sentence):
        if ch == "「" and q_start is None:
            q_start = idx
        elif ch == "」" and q_start is not None:
            quote_spans.append((q_start, idx))
            q_start = None

    def _in_quote(pos: int) -> bool:
        return any(s <= pos <= e for s, e in quote_spans)

    quote_frame: Optional[Dict[str, object]] = None
    was_in_quote = False
    src_key = article.key

    def _external_name_at(position: int, record: Dict[str, object]) -> Optional[str]:
        nonlocal active_scope, scope_cursor, prev_end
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
        if not external_name and structural_scope and structural_scope.get("mode") == "after_preparation":
            token_position = sentence.rfind("準用する", 0, position)
            if token_position >= 0:
                external_name = str(structural_scope.get("ext") or "") or None
                if external_name:
                    record["scope_source"] = "reading_table_replacement_after_junyo"
        return external_name

    def _store_explicit(record: Dict[str, object], external_name: Optional[str], in_q: bool) -> None:
        nonlocal state
        if external_name:
            record["ext"] = external_name
            external_refs.append(record)
        else:
            internal_refs.append(record)
        if not in_q:
            # 引用文中の言及は引用される側の法の言葉なので、先行詞にしない
            dst_key = _record_article_key(record, "dst")
            state = {**state,
                     "key": dst_key,
                     "ext": external_name, "article_set": True}
            if int(record["para"]) > 0:
                state = {**state,
                         "pair_key": dst_key,
                         "pair_ext": external_name,
                         "pair_para": int(record["para"]), "pair_set": True}

    for position, _, end, kind, payload in sorted(events, key=lambda item: (item[0], item[1])):
        in_q = _in_quote(position)
        if in_q and not was_in_quote:
            quote_frame = dict(state)  # type: ignore[arg-type]
        was_in_quote = in_q
        if kind == "explicit":
            record = payload  # type: ignore[assignment]
            external_name = _external_name_at(position, record)
            _store_explicit(record, external_name, in_q)
            prev_end = end
        elif kind == "range":
            range_payload = payload  # type: ignore[assignment]
            probe: Dict[str, object] = {}
            external_name = _external_name_at(position, probe)
            if external_name:
                order = external_orders.get(str(external_name), [])
            else:
                order = own_order
            keys = _ordered_range_keys(
                order,
                range_payload["start_key"],  # type: ignore[index]
                range_payload["end_key"],  # type: ignore[index]
            )
            for key in keys:
                record = {
                    "para_src": para_num,
                    "para": 0,
                    "item": 0,
                    "ext": None,
                    "kind": "range",
                    "ctx": range_payload["ctx"],  # type: ignore[index]
                    "law_name_prefix": range_payload["law_name_prefix"],  # type: ignore[index]
                    "range_start_key": article_key(range_payload["start_key"]),  # type: ignore[arg-type,index]
                    "range_end_key": article_key(range_payload["end_key"]),  # type: ignore[arg-type,index]
                }
                if "scope_source" in probe:
                    record["scope_source"] = probe["scope_source"]
                _put_article_key(record, "src", article.key)
                _put_article_key(record, "dst", key)
                _store_explicit(record, external_name, in_q)
            prev_end = end
        elif kind == "para_mention":
            if not in_q:
                # 素の「第X項」は自条のその項を指すものとして pair を自条に置く
                state = {**state, "pair_key": src_key, "pair_ext": None,
                         "pair_para": int(payload), "pair_set": True}  # type: ignore[arg-type]
        elif kind == "relative":
            raw = payload  # type: ignore[assignment]
            resolved, state = _resolve_relative(
                raw, state, src_key, para_num, in_q, quote_frame, own_order, external_orders
            )
            if resolved.get("ext"):
                external_refs.append(resolved)
            else:
                relative_refs.append(resolved)
    if unit is not None:
        metadata = {
            "unit_type": unit.unit_type,
            "structural_path": unit.structural_path,
            "table_index": unit.table_index,
            "table_row": unit.table_row,
            "table_column": unit.table_column,
            "column_index": unit.column_index,
            "table_role": unit.table_role,
        }
        if unit.item_num:
            metadata["item_num"] = unit.item_num
        if unit.subitem_nums:
            metadata["subitem_nums"] = list(unit.subitem_nums)
        for refs in (internal_refs, external_refs, relative_refs):
            for ref in refs:
                ref.update(metadata)
    return internal_refs, external_refs, relative_refs, state


def _resolve_relative(raw, state, src_key, src_para, in_quote, quote_frame, own_order, external_orders):
    """相対参照を解決する。

    先行詞の状態は2つに分けて持つ: article 状態 (同条の先行詞。明示参照と
    前条・次条の解決で更新) と pair 状態 (同項の先行詞。(条,項) の組で、
    項まで指定した明示参照・前条/同条の解決・素の「第X項」言及で更新される。
    素の「第X項」は自条の項を指すものとして pair を自条に置く)。
    前項・前条・次条は原則として自位置相対で、「」の引用文中だけ
    引用直前の言及 (quote_frame) が基準になる。
    """
    ref_type = str(raw["type"])
    para_spec = int(raw.get("para_spec", 0))
    item_spec = int(raw.get("item_spec", 0))
    dst_key = src_key
    dst_ext = None
    para = 0
    unresolvable = False
    new_state = dict(state)
    if ref_type == "同条":
        if state.get("article_set"):
            dst_key, dst_ext = state["key"], state["ext"]
        para = para_spec
        new_state = {**state, "key": dst_key, "ext": dst_ext, "article_set": True}
        if para_spec > 0:
            new_state.update({"pair_key": dst_key, "pair_ext": dst_ext, "pair_para": para_spec, "pair_set": True})
    elif ref_type == "同項":
        if state.get("pair_set"):
            dst_key, dst_ext, para = state["pair_key"], state["pair_ext"], state["pair_para"]
        else:
            para = src_para
    elif ref_type == "前項":
        if in_quote and quote_frame is not None:
            base_key, base_ext = quote_frame["key"], quote_frame["ext"]
            base_para = quote_frame["pair_para"] if quote_frame.get("pair_set") else src_para
        else:
            base_key, base_ext, base_para = src_key, None, src_para
        dst_key, dst_ext = base_key, base_ext
        para = base_para - 1
        if para < 1:
            unresolvable = True
        if not in_quote:
            new_state = {**state, "pair_key": dst_key, "pair_ext": dst_ext, "pair_para": para, "pair_set": True}
    elif ref_type in ("前条", "次条"):
        delta = -1 if ref_type == "前条" else 1
        if in_quote and quote_frame is not None:
            base_key, base_ext = quote_frame["key"], quote_frame["ext"]
        else:
            base_key, base_ext = src_key, None
        order = own_order if base_ext is None else external_orders.get(str(base_ext), [])
        target = _prev_next(list(order), base_key, delta)
        if target is None:
            unresolvable = True
        else:
            dst_key = target
        dst_ext = base_ext
        para = para_spec
        if not in_quote:
            new_state = {**state, "key": dst_key, "ext": dst_ext, "article_set": True}
            if para_spec > 0:
                new_state.update({"pair_key": dst_key, "pair_ext": dst_ext, "pair_para": para_spec, "pair_set": True})
    record = {
        "para_src": raw["para_src"],
        "type": ref_type,
        "para_spec": para_spec,
        "item_spec": item_spec,
        "para": para if para >= 0 else 0,
        "item": item_spec,
        "ext": dst_ext,
        "kind": "relative",
        "ctx": raw["ctx"],
    }
    if "src_path" in raw:
        _put_article_key(record, "src", normalize_article_key(raw["src_path"]))
    else:
        _put_article_key(record, "src", normalize_article_key((int(raw["src"]), int(raw.get("src_branch", 0)))))
    _put_article_key(record, "dst", normalize_article_key(dst_key) if not unresolvable else (0,))
    if unresolvable:
        record["unresolvable"] = True
    return record, new_state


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


def _law_category_matches(name: str, category: str) -> bool:
    if category in {"法", "法律"}:
        return name.endswith(("法", "法律"))
    if category in {"令", "政令", "省令", "施行令"}:
        return name.endswith("令")
    if category == "規則":
        return name.endswith("規則")
    return name.endswith(category)


def _nearest_prior_law(
    text: str,
    position: int,
    known_names: Sequence[str],
    category: str = "",
) -> Optional[str]:
    """位置より前にある最後の既知法令名を返す。同法/同規則の限定解決用。"""
    spans = _vocabulary_law_spans(text[:position], known_names) if known_names else []
    if not spans:
        spans = _legacy_law_spans(text[:position], known_names)
    candidates = [span for span in spans if not category or _law_category_matches(span[2], category)]
    if not candidates:
        return None
    return max(candidates, key=lambda span: (span[1], span[1] - span[0]))[2]


def reading_table_target_law(
    lead_text: str,
    known_names: Sequence[str],
) -> Optional[str]:
    """読替表の上欄が外部法令の規定だと本文で明示されている場合だけその法令名を返す。

    `上欄に掲げる規定` のように限定語が無い表は対象外にする。これにより、
    内部規定を読み替える表まで外部スコープへ推測伝播させない。
    """
    matches = list(re.finditer(r"上欄に掲げる([^。、]{0,30}?)の規定", lead_text))
    if not matches:
        return None
    match = matches[-1]
    modifier = (match.group(1) or "").strip()
    if not modifier:
        return None
    if modifier.startswith("同"):
        category = modifier[1:]
        return _nearest_prior_law(lead_text, match.start(), known_names, category)
    spans = _vocabulary_law_spans(modifier, known_names) if known_names else []
    if spans:
        return max(spans, key=lambda span: (span[1], span[1] - span[0]))[2]
    if modifier in known_names:
        return modifier
    return None


def reading_table_application_law(
    lead_text: str,
    known_names: Sequence[str],
    alias_map: Optional[Dict[str, str]] = None,
) -> Optional[str]:
    """準用対象として本文に明示された外部法令を、読替表の中欄用に返す。

    `X法第…について準用する` / `X法…の規定を準用する場合` の直前にある
    既知法令名、または `法` / `令` など定義済み略称だけを使う。本文に
    名前も略称も無い表には伝播しない。
    """
    candidates: List[Tuple[int, str]] = []
    for match in re.finditer(r"([一-龥ァ-ヶー]{1,24})の規定を準用する場合", lead_text):
        token = match.group(1)
        target: Optional[str] = None
        if alias_map and token in alias_map:
            target = alias_map[token]
        elif token in known_names:
            target = token
        elif token.startswith("同"):
            target = _nearest_prior_law(lead_text, match.start(), known_names, token[1:])
        if target:
            candidates.append((match.start(), target))

    positions: List[int] = []
    for pattern in (r"について準用する", r"を準用する場合"):
        positions.extend(match.start() for match in re.finditer(pattern, lead_text))
    for position in positions:
        window_start = max(0, position - 240)
        window = lead_text[window_start:position]
        target = _nearest_prior_law(window, len(window), known_names)
        if target:
            candidates.append((position, target))
    if not candidates:
        return None
    return max(candidates, key=lambda item: item[0])[1]


def reading_table_header_target_law(
    header_text: str,
    known_names: Sequence[str],
    alias_map: Optional[Dict[str, str]] = None,
) -> Optional[str]:
    """`読み替える法の規定` 型の表頭から対象法令を厳密に読み取る。"""
    match = re.search(r"読み替える([一-龥ァ-ヶー]{1,24})の規定", header_text)
    if not match:
        return None
    token = match.group(1)
    if alias_map and token in alias_map:
        return alias_map[token]
    if token in known_names:
        return token
    if token.startswith("同"):
        return None  # 表頭だけでは同法の先行詞を確定できない
    return None


def _apply_inherited_external_scope(
    internal_refs: List[Dict[str, object]],
    external_refs: List[Dict[str, object]],
    inherited_ext: Optional[str],
    scope_source: str,
) -> None:
    """構造的に確定した外部スコープを、bare 参照だけへ限定適用する。

    同じ文に明示外部参照がある場合はスコープ境界が曖昧になるため移動しない。
    """
    if not inherited_ext or not internal_refs or external_refs:
        return
    movable = [ref for ref in internal_refs if not ref.get("law_name_prefix")]
    if not movable:
        return
    movable_ids = {id(ref) for ref in movable}
    for ref in movable:
        ref["ext"] = inherited_ext
        ref["scope_source"] = scope_source
    external_refs.extend(movable)
    internal_refs[:] = [ref for ref in internal_refs if id(ref) not in movable_ids]


def extract_from_articles(
    articles: Iterable,
    known_external_names: Sequence[str] = (),
    external_laws: Optional[Dict[str, ExternalLaw]] = None,
    extraction_mode: str = "structural",
) -> Dict[str, object]:
    """条のリストから参照を抽出する。検証は呼び出し側で行う。

    extraction_mode="legacy" は従来どおり項以下を平坦化した文字列を使う。
    "structural" は ParagraphSentence / Item / Subitem / TableColumn / Column
    ごとに文を切り、unit metadata を参照レコードへ残す。
    """
    if extraction_mode not in {"legacy", "structural"}:
        raise ValueError(f"unsupported extraction_mode: {extraction_mode}")
    articles = list(articles)
    structural = extraction_mode == "structural"
    alias_map = find_alias_definitions(articles, known_external_names, structured=structural)
    own_order = [normalize_article_key(a.key) for a in articles if not getattr(a, "deleted", False)]
    external_orders: Dict[str, List[ArticleKey]] = {}
    if external_laws:
        for name, law in external_laws.items():
            external_orders[name] = [normalize_article_key(key) for key in law.articles.keys()]
    internal_refs: List[Dict[str, object]] = []
    external_refs: List[Dict[str, object]] = []
    relative_refs: List[Dict[str, object]] = []
    extraction_units: List[Dict[str, object]] = []
    for article in articles:
        alias_last: Dict[str, object] = {"last": None}
        article_label = getattr(article, "raw_num", "") or article_key(article.key)
        for paragraph in article.paragraphs:
            frame: Dict[str, object] = {
                "key": article.key,
                "ext": None,
                "article_set": False,
                "pair_key": article.key,
                "pair_ext": None,
                "pair_para": paragraph.num,
                "pair_set": False,
            }
            if structural and getattr(paragraph, "units", None):
                units = list(paragraph.units)
            else:
                units = [
                    ExtractionUnit(
                        text=paragraph.text,
                        unit_type="Paragraph",
                        structural_path=f"条{article_label}/項{paragraph.num}",
                        paragraph_num=paragraph.num,
                    )
                ]
            lead_text = "".join(
                unit.text for unit in units if unit.unit_type == "ParagraphSentence"
            )
            reading_target_law = (
                reading_table_target_law(lead_text, known_external_names)
                if structural else None
            )
            reading_base_law = (
                reading_target_law
                or (reading_table_application_law(lead_text, known_external_names, alias_map) if structural else None)
            )
            header_target_laws: Dict[int, str] = {}
            if structural:
                for unit in units:
                    if (
                        unit.unit_type == "TableColumn"
                        and unit.table_row == 1
                        and unit.table_column == 1
                        and unit.table_role == "読替対象"
                    ):
                        target = reading_table_header_target_law(
                            unit.text, known_external_names, alias_map
                        )
                        if target:
                            header_target_laws[unit.table_index] = target
            table_aliases: Dict[Tuple[int, int, int, int], Dict[str, str]] = {}
            for unit in units:
                if structural:
                    extraction_units.append(unit.as_dict())
                effective_alias_map = alias_map
                if structural and unit.table_index:
                    table_key = article.key + (paragraph.num, unit.table_index)
                    local_aliases = table_aliases.setdefault(table_key, {})
                    # 表内で定義される略称は同じ表の後続セルにだけ局所適用し、
                    # 条文冒頭の全局略称を表の外まで上書きしない。
                    local_aliases.update(alias_definitions_in_text(unit.text, known_external_names))
                    effective_alias_map = {**alias_map, **local_aliases}
                inherited_ext = None
                scope_source = "reading_table_target_column"
                structural_scope = None
                if structural and unit.table_role == "読替対象":
                    inherited_ext = header_target_laws.get(unit.table_index) or reading_target_law
                elif structural and unit.table_role == "準用元法令":
                    inherited_ext = reading_base_law
                    scope_source = "reading_table_source_column"
                elif structural and unit.table_role == "準用先":
                    inherited_ext = reading_base_law
                    scope_source = "reading_table_replacement_column"
                    if reading_base_law:
                        structural_scope = {
                            "ext": reading_base_law,
                            "mode": "after_preparation",
                        }
                for sentence in _split_sentences(unit.text):
                    if not sentence:
                        continue
                    internal, external, relative, frame = extract_sentence(
                        sentence,
                        article,
                        paragraph.num,
                        known_external_names,
                        state=frame,
                        own_order=own_order,
                        external_orders=external_orders,
                        alias_last=alias_last,
                        alias_map=effective_alias_map,
                        unit=unit if structural else None,
                        structural_scope=structural_scope,
                    )
                    _apply_inherited_external_scope(
                        internal,
                        external,
                        inherited_ext,
                        scope_source,
                    )
                    internal_refs.extend(internal)
                    external_refs.extend(external)
                    relative_refs.extend(relative)
    result: Dict[str, object] = {
        "internal_refs": internal_refs,
        "external_refs": external_refs,
        "relative_refs": relative_refs,
    }
    if structural:
        result["extraction_units"] = extraction_units
    return result


def existence_for_ref(
    dst_key: ArticleKey,
    para: int,
    item: int,
    para_counts: Dict[ArticleKey, int],
    item_counts: Dict[Tuple[int, ...], int],
) -> Dict[str, bool]:
    """条・項・号の存在確認結果を返す。項なしの号はいずれかの項で確認する。"""
    key = normalize_article_key(dst_key)
    article_exists = key in para_counts
    para_count = para_counts.get(key, 0)
    paragraph_exists = article_exists and (para == 0 or para <= para_count)
    if item == 0:
        item_exists = True
    elif not article_exists:
        item_exists = False
    elif para != 0:
        item_exists = item_counts.get(key + (para,), 0) >= item
    else:
        item_exists = any(
            count >= item
            for item_key, count in item_counts.items()
            if item_key[:-1] == key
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
    para_counts = structure.para_counts
    item_counts = structure.item_counts
    for ref in refs:
        record = dict(ref)
        record.update(
            existence_for_ref(
                _record_article_key(record, "dst"),
                int(record["para"]),
                int(record["item"]),
                para_counts,
                item_counts,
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
    structure_cache: Dict[str, Tuple[Dict[ArticleKey, int], Dict[Tuple[int, ...], int]]] = {}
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
            law_name = str(record.get("ext") or "")
            if law_name not in structure_cache:
                structure_cache[law_name] = (law.para_counts, law.item_counts)
            para_counts, item_counts = structure_cache[law_name]
            record.update(
                existence_for_ref(
                    _record_article_key(record, "dst"),
                    int(record["para"]),
                    int(record["item"]),
                    para_counts,
                    item_counts,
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
    extraction_mode: str = "structural",
) -> Dict[str, object]:
    """附則ブロックの構造と参照数を集計する。証明対象にはしない。"""
    extraction = extract_from_articles(block.articles, known_external_names, extraction_mode=extraction_mode)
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
    extraction_mode: str = "structural",
) -> Dict[str, object]:
    """本則を検証対象、附則を集計対象として参照レポートを作る。"""
    external_laws = external_laws or {}
    # external_laws には backward compatibility のため略称 key も登録される。
    # 語彙マッチと出力は正式名に正規化し、略称は局所略称定義の解決だけに使う。
    known_names = sorted({law.name for law in external_laws.values()})
    extraction = extract_from_articles(structure.main_articles, known_names, external_laws, extraction_mode=extraction_mode)
    refs = attach_internal_existence(extraction["internal_refs"], structure)
    externals = attach_external_existence(extraction["external_refs"], external_laws)
    relative_refs = attach_internal_existence(extraction["relative_refs"], structure)
    supplements = [
        summarize_supplement(block, known_names, extraction_mode=extraction_mode)
        for block in structure.supplements
    ]
    report: Dict[str, object] = {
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
        "relative_dangling": _dangling(relative_refs),
        "dangling": _dangling(refs),
        "supplements": supplements,
        "counts": {
            "internal_refs": len(refs),
            "external_refs": len(externals),
            "relative_refs": len(relative_refs),
            "supplement_blocks": len(supplements),
        },
    }
    if "extraction_units" in extraction:
        report["extraction_units"] = extraction["extraction_units"]
    return report
