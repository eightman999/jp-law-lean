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
ARTICLE_SUFFIX_RE = rf"((?:[のノ]{NUM})*)"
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
DOCUMENT_SUFFIX_RE = r"(?:規程|基準|細則|要領|指針|規約|内規|訓令|命令|条例)"
FULL_LAW_CITE_RE = re.compile(
    rf"([{FULL_NAME_CHARS}]{{1,60}}法律|[{LAW_CHARS}]{{1,40}}法|[{LAW_CHARS}]{{1,40}}規則|[{FULL_NAME_CHARS}]{{2,60}}{DOCUMENT_SUFFIX_RE})（[^）]*(?:法律|政令|府令|省令|規則)第[^）]*号[^）]*）"
)
BARE_LAW_CITE_RE = re.compile(rf"([{LAW_CHARS}]{{1,40}}法)(?=(?:附則)?第)")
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
    if re.search(r"第|条|項|号|編|章|節", raw_name) and not raw_name.endswith("条例"):
        return ""  # 列挙の断片を取り込んだものは法名ではない
    if re.match(r"^(明治|大正|昭和|平成|令和)[〇零一二三四五六七八九十百千0-9元]+年(?:法律|政令|府令|省令|庁令|規則|命令|条例)$", raw_name):
        return ""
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
    for match in re.finditer(rf"([{FULL_NAME_CHARS}]{{2,60}}法律)(?=(?:附則)?第)", sentence):
        name = _canonical_law_name(match.group(1), known_names)
        if name and (not known_names or name in known_names):
            candidates.append((match.start(1), match.end(1), name, match.end(1)))
    for match in re.finditer(rf"([{LAW_CHARS}]{{2,40}}規則)(?=(?:附則)?第)", sentence):
        name = _canonical_law_name(match.group(1), known_names)
        if name and (not known_names or name in known_names):
            candidates.append((match.start(1), match.end(1), name, match.end(1)))
    for match in re.finditer(rf"([{FULL_NAME_CHARS}]{{2,60}}{DOCUMENT_SUFFIX_RE})(?=(?:附則)?第)", sentence):
        name = _canonical_law_name(match.group(1), known_names)
        if name and name not in IGNORED_LAW_NAMES:
            candidates.append((match.start(1), match.end(1), name, match.end(1)))
    for match in re.finditer(
        rf"([{FULL_NAME_CHARS}]{{1,60}}法律|[{LAW_CHARS}]{{1,40}}法)（[^（）]*以下「.{{1,24}}」という[^）]*）(?=(?:附則)?第)",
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
        for match in re.finditer(rf"{re.escape(alias)}(?=(?:附則)?第)", sentence):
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
    for match in re.finditer(r"(同法|同令)(?=(?:附則)?第)", sentence):
        if any(_overlaps(match.start(), match.end(), span) for span in occupied):
            continue
        scopes.append((match.end(), match.group(1)))

    scopes = sorted(set(scopes), key=lambda item: item[0])
    return scopes

ALIAS_DEF_RE = re.compile(r"以下「([^」]{1,24})」という")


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


_CONNECTOR_WORDS = ["並びに", "若しくは", "もしくは", "及び", "及ビ", "及ヒ", "又は", "或は", "乃至", "若ハ", "又ハ", "或ハ", "並ニ", "及", "から", "まで", "の規定", "附則"]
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
    for word in _CONNECTOR_WORDS:
        rest = rest.replace(word, "")
    rest = re.sub(r"[イロハニホヘトチリヌルヲワカヨタレソツネナラムウヰノオクヤマケフコエテアサキユメミシヱヒモセスン]", "", rest)
    rest = re.sub(r"[、・\s]", "", rest)
    return rest == ""


def _is_omitted_item_gap(gap: str) -> bool:
    rest = _strip_parens(gap)
    if re.search(r"第|各|[項号編章節款目]", rest):
        return False
    for word in _CONNECTOR_WORDS:
        rest = rest.replace(word, "")
    rest = re.sub(r"[イロハニホヘトチリヌルヲワカヨタレソツネナラムウヰノオクヤマケフコエテアサキユメミシヱヒモセスン]", "", rest)
    rest = re.sub(r"[、・\s]", "", rest)
    return rest == ""


def _context(sentence: str, start: int, end: int) -> str:
    return sentence[max(0, start - 20) : end + 5]


def _has_law_name_prefix(sentence: str, start: int) -> bool:
    """参照直前が法令名・法令略称で終わるかを返す。

    読替表の列スコープは bare reference にだけ伝播し、`この法律第…` や
    `○○規則第…` のような名前つき参照を列の基準法令へ移さないために使う。
    """
    prefix = sentence[max(0, start - 160):start].rstrip()
    while prefix.endswith("）"):
        depth = 0
        open_index = -1
        for index in range(len(prefix) - 1, -1, -1):
            char = prefix[index]
            if char == "）":
                depth += 1
            elif char == "（":
                depth -= 1
                if depth == 0:
                    open_index = index
                    break
        if open_index < 0:
            break
        prefix = prefix[:open_index].rstrip()
    return bool(re.search(r"(?:法律|法|令|規則|規程|基準|細則|要領|指針|規約|内規|訓令|命令|条例|憲法)[\s　]*$", prefix))


_ERA = r"(?:明治|大正|昭和|平成|令和)"
_JNUM = r"[〇零一二三四五六七八九十百千0-9]+"


def _supplement_qualifier(before_marker: str) -> str:
    """`附則` 直前から、附則ブロック特定に使える末尾 qualifier を取り出す。"""
    before = before_marker.rstrip()
    if not before:
        return ""
    patterns = [
        rf"({_ERA}{_JNUM}年(?:{_JNUM}月{_JNUM}日)?(?:法律|政令|府令|省令|庁令|規則|命令)?第{_JNUM}号)$",
        rf"({_ERA}{_JNUM}年[^、。；：\s（）()]{{0,30}}?(?:法律|法|政令|令|省令|規則))$",
        r"(同法|同令|この法律|施行令|規則|法|令)$",
        rf"([{LAW_CHARS}]{{2,48}}(?:法律|法|政令|令|省令|規則))$",
    ]
    for pattern in patterns:
        match = re.search(pattern, before)
        if match:
            return match.group(1)
    return ""


def _supplement_marker_before(sentence: str, start: int) -> Optional[Dict[str, str]]:
    """参照が `附則第X条` 形かを返す。 qualifier は附則選択の手がかり。"""
    prefix = sentence[:start]
    match = re.search(r"附則(?:（[^）]*）)?\s*$", prefix)
    if not match:
        return None
    before = prefix[:match.start()]
    return {
        "marker": match.group(0).strip(),
        "qualifier": _supplement_qualifier(before),
    }


_VERSIONED_PREFIX_RE = re.compile(
    rf"((?:旧法|旧[^、。；：\s（）()「」]{{1,32}}(?:法律|政令|省令|規則|法|令)"
    rf"|改正前(?:の|ノ)?[^、。；：\s（）()「」]{{1,40}}(?:法律|政令|省令|規則|法|令)"
    rf"|改正前(?:の|ノ)法|改正前(?:の|ノ)"
    rf"|従前の例(?:による|により)(?:こととされた)?(?:旧法|法|令|[^、。；：\s（）()「」]{{1,40}}(?:法律|政令|省令|規則|法|令))?))$"
)


def _versioned_marker_before(sentence: str, start: int) -> Optional[str]:
    """参照直前が旧法・改正前法・従前の例による版依存指定かを返す。"""
    prefix = sentence[:start].rstrip()
    supplement = re.search(r"附則(?:（[^）]*）)?\s*$", prefix)
    if supplement:
        prefix = prefix[:supplement.start()].rstrip()
    alias_paren = re.search(r"（([^（）]*以下「[^」]+」という[^（）]*)）$", prefix)
    forced = None
    if alias_paren:
        alias_body = alias_paren.group(1)
        alias_match = re.search(r"以下「([^」]+)」という", alias_body)
        alias_label = alias_match.group(1) if alias_match else ""
        if "旧" in alias_label:
            forced = "旧法"
        elif "改正前" in alias_label:
            forced = "改正前"
        elif "従前の例" in alias_label:
            forced = "従前の例"
        prefix = prefix[:alias_paren.start()].rstrip()
    match = _VERSIONED_PREFIX_RE.search(prefix)
    if not match and forced:
        return forced
    if not match:
        return None
    text = match.group(1)
    if "旧" in text:
        return "旧法"
    if "改正前" in text:
        return "改正前"
    return "従前の例"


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
        "src_namespace": getattr(article, "kind", "main"),
        "dst_namespace": "main",
    }
    if getattr(article, "suppl_index", None) is not None:
        record["src_suppl_index"] = article.suppl_index
    supplement = _supplement_marker_before(sentence, match.start())
    if supplement:
        record["dst_namespace"] = "suppl"
        record["suppl_qualifier"] = supplement["qualifier"]
    versioned = _versioned_marker_before(sentence, match.start())
    if versioned:
        record["versioned_outdated"] = True
        record["versioned_marker"] = versioned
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
    inherited_ext: Optional[str] = None,
    inherited_scope_source: str = "",
) -> Tuple[List[Dict[str, object]], List[Dict[str, object]], List[Dict[str, object]], Dict[str, object]]:
    """1文から明示参照・外部参照・相対参照を抽出する。

    state は段落内で直前に言及・解決された条・項 (同条・同項の先行詞) で、
    文をまたいで引き継ぐ。相対参照の解決規則は _resolve_relative を参照。
    """
    if state is None:
        state = {"key": article.key, "ext": None, "article_set": False,
                 "pair_key": article.key, "pair_ext": None,
                 "pair_para": para_num, "pair_set": False,
                 "namespace": "main", "pair_namespace": "main",
                 "suppl_qualifier": "", "pair_suppl_qualifier": ""}
    # ordered keys は呼び出し側で 1 回だけ正規化する。文ごとに全外部法令の
    # key を再構成すると、外部法令数×文数の二重ループになり非常に遅い。
    scopes = _external_scopes(sentence, known_external_names, alias_map)
    quote_spans: List[Tuple[int, int]] = []
    q_start: Optional[int] = None
    for idx, ch in enumerate(sentence):
        if ch == "「" and q_start is None:
            q_start = idx
        elif ch == "」" and q_start is not None:
            quote_spans.append((q_start, idx))
            q_start = None

    def _position_in_quote(pos: int) -> bool:
        return any(start <= pos <= end for start, end in quote_spans)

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
                if not _position_in_quote(pos):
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
            "src_namespace": getattr(article, "kind", "main"),
            "dst_namespace": "main",
        }
        supplement = _supplement_marker_before(sentence, range_match.start())
        if supplement:
            payload["dst_namespace"] = "suppl"
            payload["suppl_qualifier"] = supplement["qualifier"]
        versioned = _versioned_marker_before(sentence, range_match.start())
        if versioned:
            payload["versioned_outdated"] = True
            payload["versioned_marker"] = versioned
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
            "src_namespace": getattr(article, "kind", "main"),
        }
        versioned = _versioned_marker_before(sentence, match.start())
        if versioned:
            raw["versioned_outdated"] = True
            raw["versioned_marker"] = versioned
        _put_article_key(raw, "src", article.key)
        events.append((match.start(), order_counter, match.end(), "relative", raw))
        order_counter += 1

    explicit_events = sorted(
        (event for event in events if event[3] == "explicit"),
        key=lambda event: event[2],
    )
    for match in re.finditer(rf"第({NUM})号", sentence):
        if any(covered[index] for index in range(match.start(), match.end())):
            continue
        if any(start <= match.start() < end for start, end in rel_spans):
            continue
        candidates = [event for event in explicit_events if event[2] <= match.start()]
        if not candidates:
            continue
        _start, _order, previous_end, _kind, source_record = candidates[-1]
        if int(source_record.get("item", 0) or 0) <= 0:
            continue
        if not _is_omitted_item_gap(sentence[previous_end:match.start()]):
            continue
        record = dict(source_record)
        record["item"] = kanji_num(match.group(1))
        record["ctx"] = _context(sentence, match.start(), match.end())
        record["omitted_item_expansion"] = True
        record["omitted_item_anchor_item"] = int(source_record.get("item", 0) or 0)
        record.pop("scope_source", None)
        events.append((match.start(), order_counter, match.end(), "explicit", record))
        order_counter += 1
        explicit_events.append((match.start(), order_counter, match.end(), "explicit", record))
        explicit_events.sort(key=lambda event: event[2])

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
    active_suppl: Optional[Dict[str, object]] = None
    active_versioned: Optional[str] = None
    reference_chain_end = 0

    def _apply_reference_context(record: Dict[str, object], position: int) -> None:
        nonlocal active_suppl, active_versioned
        continuation = bool(
            reference_chain_end
            and position >= reference_chain_end
            and _is_connector_gap(sentence[reference_chain_end:position])
        )
        if record.get("dst_namespace") == "suppl":
            active_suppl = {"qualifier": str(record.get("suppl_qualifier") or "")}
        elif active_suppl is not None and continuation:
            record["dst_namespace"] = "suppl"
            record["suppl_qualifier"] = str(active_suppl.get("qualifier") or "")
            record["suppl_scope"] = "continuation"
        else:
            active_suppl = None
            record.setdefault("dst_namespace", "main")

        if record.get("versioned_outdated"):
            active_versioned = str(record.get("versioned_marker") or "版依存")
        elif active_versioned is not None and continuation:
            record["versioned_outdated"] = True
            record["versioned_marker"] = active_versioned
            record["versioned_scope"] = "continuation"
        else:
            active_versioned = None

    def _in_quote(pos: int) -> bool:
        return _position_in_quote(pos)

    quote_frame: Optional[Dict[str, object]] = None
    quote_state: Optional[Dict[str, object]] = None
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
        if (
            not external_name
            and inherited_ext
            and not record.get("law_name_prefix")
        ):
            external_name = inherited_ext
            if inherited_scope_source:
                record["scope_source"] = inherited_scope_source
        if not external_name and structural_scope and structural_scope.get("mode") == "after_preparation":
            token_position = sentence.rfind("準用する", 0, position)
            if token_position >= 0:
                external_name = str(structural_scope.get("ext") or "") or None
                if external_name:
                    record["scope_source"] = "reading_table_replacement_after_junyo"
        return external_name

    def _reference_state_update(
        base_state: Dict[str, object],
        record: Dict[str, object],
        external_name: Optional[str],
    ) -> Dict[str, object]:
        dst_key = _record_article_key(record, "dst")
        dst_namespace = str(record.get("dst_namespace") or "main")
        suppl_qualifier = str(record.get("suppl_qualifier") or "")
        updated = {**base_state,
                   "key": dst_key,
                   "ext": external_name, "article_set": True,
                   "namespace": dst_namespace,
                   "suppl_qualifier": suppl_qualifier}
        if int(record["para"]) > 0:
            updated = {**updated,
                       "pair_key": dst_key,
                       "pair_ext": external_name,
                       "pair_para": int(record["para"]), "pair_set": True,
                       "pair_namespace": dst_namespace,
                       "pair_suppl_qualifier": suppl_qualifier}
        return updated

    def _store_explicit(record: Dict[str, object], external_name: Optional[str], in_q: bool) -> None:
        nonlocal state, quote_state
        if external_name:
            record["ext"] = external_name
            external_refs.append(record)
        else:
            internal_refs.append(record)
        if in_q:
            # 引用文の内部では、引用された条文どうしの照応関係を追う。
            # ただし引用を抜けた後の引用元側 state には反映しない。
            if quote_state is not None:
                quote_state = _reference_state_update(quote_state, record, external_name)
        else:
            state = _reference_state_update(state, record, external_name)

    for position, _, end, kind, payload in sorted(events, key=lambda item: (item[0], item[1])):
        in_q = _in_quote(position)
        if in_q and not was_in_quote:
            quote_frame = dict(state)  # type: ignore[arg-type]
            quote_state = dict(state)
        elif not in_q and was_in_quote:
            quote_state = None
        was_in_quote = in_q
        if kind == "explicit":
            record = payload  # type: ignore[assignment]
            _apply_reference_context(record, position)
            external_name = _external_name_at(position, record)
            _store_explicit(record, external_name, in_q)
            prev_end = end
            reference_chain_end = end
        elif kind == "range":
            range_payload = payload  # type: ignore[assignment]
            _apply_reference_context(range_payload, position)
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
                    "src_namespace": range_payload.get("src_namespace", "main"),
                    "dst_namespace": range_payload.get("dst_namespace", "main"),
                }
                for contextual_key in ("suppl_qualifier", "suppl_scope", "versioned_outdated", "versioned_marker", "versioned_scope"):
                    if contextual_key in range_payload:
                        record[contextual_key] = range_payload[contextual_key]
                if "scope_source" in probe:
                    record["scope_source"] = probe["scope_source"]
                _put_article_key(record, "src", article.key)
                _put_article_key(record, "dst", key)
                _store_explicit(record, external_name, in_q)
            prev_end = end
            reference_chain_end = end
        elif kind == "para_mention":
            # 素の「第X項」は自条のその項を指すものとして pair を自条に置く。
            # 引用文内では quote-local state だけを更新する。
            target_state = quote_state if in_q and quote_state is not None else state
            if in_q:
                pair_key = target_state.get("key", src_key)
                pair_ext = target_state.get("ext")
                pair_namespace = str(target_state.get("namespace") or getattr(article, "kind", "main"))
                pair_qualifier = str(target_state.get("suppl_qualifier") or "")
            else:
                pair_key = src_key
                pair_ext = None
                pair_namespace = getattr(article, "kind", "main")
                pair_qualifier = ""
            updated_pair_state = {**target_state, "pair_key": pair_key, "pair_ext": pair_ext,
                                  "pair_para": int(payload), "pair_set": True,
                                  "pair_namespace": pair_namespace,
                                  "pair_suppl_qualifier": pair_qualifier}  # type: ignore[arg-type]
            if in_q and quote_state is not None:
                quote_state = updated_pair_state
            elif not in_q:
                state = updated_pair_state
        elif kind == "relative":
            raw = payload  # type: ignore[assignment]
            _apply_reference_context(raw, position)
            relative_base_state = quote_state if in_q and quote_state is not None else state
            resolved, relative_new_state = _resolve_relative(
                raw, relative_base_state, src_key, para_num, in_q, quote_frame, own_order, external_orders, unit
            )
            if in_q and quote_state is not None:
                quote_state = relative_new_state
            else:
                state = relative_new_state
            # 同条/同項を含む relative の internal/external 振り分けはここに一元化する。
            # ext が付いた relative は internal relative ではなく external reference として検証する。
            if resolved.get("ext"):
                external_refs.append(resolved)
            else:
                relative_refs.append(resolved)
            reference_chain_end = end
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


def _resolve_relative(raw, state, src_key, src_para, in_quote, quote_frame, own_order, external_orders, unit=None):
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
    src_namespace = str(raw.get("src_namespace") or "main")
    dst_namespace = src_namespace
    dst_suppl_qualifier = ""
    para = 0
    unresolvable = False
    ambiguous_structural = False
    missing_target = False
    ambiguity_reason = ""
    new_state = dict(state)
    if ref_type == "同条":
        if state.get("article_set"):
            dst_key, dst_ext = state["key"], state["ext"]
            dst_namespace = str(state.get("namespace") or src_namespace)
            dst_suppl_qualifier = str(state.get("suppl_qualifier") or "")
        else:
            ambiguous_structural = True
            ambiguity_reason = "no-article-antecedent-in-extraction-unit"
        para = para_spec
        new_state = {**state, "key": dst_key, "ext": dst_ext, "article_set": True,
                     "namespace": dst_namespace, "suppl_qualifier": dst_suppl_qualifier}
        if para_spec > 0:
            new_state.update({"pair_key": dst_key, "pair_ext": dst_ext, "pair_para": para_spec, "pair_set": True,
                              "pair_namespace": dst_namespace, "pair_suppl_qualifier": dst_suppl_qualifier})
    elif ref_type == "同項":
        if state.get("pair_set"):
            dst_key, dst_ext, para = state["pair_key"], state["pair_ext"], state["pair_para"]
            dst_namespace = str(state.get("pair_namespace") or src_namespace)
            dst_suppl_qualifier = str(state.get("pair_suppl_qualifier") or "")
        else:
            ambiguous_structural = True
            ambiguity_reason = "no-paragraph-antecedent-in-extraction-unit"
            para = 0
    elif ref_type == "前項":
        quote_lacks_paragraph_frame = False
        if in_quote and quote_frame is not None:
            base_key, base_ext = quote_frame["key"], quote_frame["ext"]
            if quote_frame.get("pair_set"):
                base_para = quote_frame["pair_para"]
            else:
                # 引用元が条だけでは「前項」の項を一意に決められない。
                # 引用元法令名は frame に残しつつ、caller の項番号へ fallback しない。
                base_para = 0
                quote_lacks_paragraph_frame = True
            base_namespace = str(quote_frame.get("namespace") or src_namespace)
            base_qualifier = str(quote_frame.get("suppl_qualifier") or "")
        else:
            base_key, base_ext, base_para = src_key, None, src_para
            base_namespace = src_namespace
            base_qualifier = ""
        dst_key, dst_ext = base_key, base_ext
        dst_namespace = base_namespace
        dst_suppl_qualifier = base_qualifier
        para = base_para - 1
        if quote_lacks_paragraph_frame:
            ambiguous_structural = True
            ambiguity_reason = "quote-frame-has-article-but-no-unique-paragraph"
            para = 0
        elif para < 1:
            unit_type = str(getattr(unit, "unit_type", "") or "") if unit is not None else ""
            # 先頭項の Item/号・附則片などでは「前項」が parent paragraph を
            # 指すのか同項内の直前部分を指すのか構造だけでは一意に決まらない。
            # caller paragraph への不確実な fallback はせず、fault にもしない。
            ambiguous_structural = True
            ambiguity_reason = "non-unique-zenko-in-structural-unit"
        new_state = {**state, "pair_key": dst_key, "pair_ext": dst_ext, "pair_para": para, "pair_set": True,
                     "pair_namespace": dst_namespace, "pair_suppl_qualifier": dst_suppl_qualifier}
    elif ref_type in ("前条", "次条"):
        delta = -1 if ref_type == "前条" else 1
        if in_quote and quote_frame is not None:
            base_key, base_ext = quote_frame["key"], quote_frame["ext"]
            base_namespace = str(quote_frame.get("namespace") or src_namespace)
            base_qualifier = str(quote_frame.get("suppl_qualifier") or "")
        else:
            base_key, base_ext = src_key, None
            base_namespace = src_namespace
            base_qualifier = ""
        order = own_order if base_ext is None else external_orders.get(str(base_ext), [])
        ordered_keys = list(order)
        target = _prev_next(ordered_keys, base_key, delta)
        if target is None:
            # 前条/次条の方向自体は一意なので、基準条が ordered keys にあり
            # 端で隣条が無い場合は「解決不能」ではなく target missing として
            # 検証する。逆に基準条自体が外部/構造 order に無い場合は、
            # 引用元や表の frame が不確実なので ambiguous-structural に落とす。
            if base_key not in ordered_keys:
                ambiguous_structural = True
                ambiguity_reason = "no-neighbor-frame-in-extraction-unit"
            else:
                missing_target = True
        else:
            dst_key = target
        dst_ext = base_ext
        dst_namespace = base_namespace
        dst_suppl_qualifier = base_qualifier
        para = para_spec
        new_state = {**state, "key": dst_key, "ext": dst_ext, "article_set": True,
                     "namespace": dst_namespace, "suppl_qualifier": dst_suppl_qualifier}
        if para_spec > 0:
            new_state.update({"pair_key": dst_key, "pair_ext": dst_ext, "pair_para": para_spec, "pair_set": True,
                              "pair_namespace": dst_namespace, "pair_suppl_qualifier": dst_suppl_qualifier})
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
        "src_namespace": src_namespace,
        "dst_namespace": dst_namespace,
    }
    if dst_suppl_qualifier:
        record["suppl_qualifier"] = dst_suppl_qualifier
    for contextual_key in ("suppl_scope", "versioned_outdated", "versioned_marker", "versioned_scope"):
        if contextual_key in raw:
            record[contextual_key] = raw[contextual_key]
    if "src_path" in raw:
        _put_article_key(record, "src", normalize_article_key(raw["src_path"]))
    else:
        _put_article_key(record, "src", normalize_article_key((int(raw["src"]), int(raw.get("src_branch", 0)))))
    unresolved_key = unresolvable or ambiguous_structural or missing_target
    _put_article_key(record, "dst", normalize_article_key(dst_key) if not unresolved_key else (0,))
    if unresolvable:
        record["unresolvable"] = True
    if missing_target:
        record["target_missing"] = True
    if ambiguous_structural:
        record["ambiguous_structural"] = True
        record["ambiguity_reason"] = ambiguity_reason or "ambiguous-structural"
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
    for pattern in (r"について準用する", r"を準用する場合", r"に準用する", r"と読み替える"):
        positions.extend(match.start() for match in re.finditer(pattern, lead_text))
    for position in positions:
        window_start = max(0, position - 240)
        window = lead_text[window_start:position]
        target = _nearest_prior_law(window, len(window), known_names)
        if target:
            candidates.append((position, target))
        if alias_map:
            alias_hits: List[Tuple[int, str]] = []
            for alias, alias_target in alias_map.items():
                if not alias or alias in {"同法", "同令"}:
                    continue
                for alias_match in re.finditer(rf"(?<![一-龥ァ-ヶー]){re.escape(alias)}(?=第)", window):
                    alias_hits.append((alias_match.start(), alias_target))
            if alias_hits:
                candidates.append((position, max(alias_hits, key=lambda item: item[0])[1]))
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
            column_item_states: Dict[Tuple[int, ...], Dict[str, object]] = {}

            def fresh_unit_frame() -> Dict[str, object]:
                return {
                    "key": article.key,
                    "ext": None,
                    "article_set": False,
                    "pair_key": article.key,
                    "pair_ext": None,
                    "pair_para": paragraph.num,
                    "pair_set": False,
                    "namespace": getattr(article, "kind", "main"),
                    "pair_namespace": getattr(article, "kind", "main"),
                    "suppl_qualifier": "",
                    "pair_suppl_qualifier": "",
                }

            for unit in units:
                # 先行詞 state は extraction unit ごとに独立させる。表セルや Item が
                # 構造上分離された以上、直前セル/別号の言及を無条件に跨がない。
                frame = fresh_unit_frame()
                column_key = article.key + (paragraph.num, unit.item_num) + tuple(unit.subitem_nums)
                if (
                    structural
                    and unit.unit_type == "Column"
                    and unit.item_num
                    and unit.column_index > 1
                    and column_key in column_item_states
                ):
                    # ItemSentence の Column は条件列と結果列の対で一つの号を構成する。
                    # 別号や表セルには持ち越さず、同じ号の後続列だけに限り先行詞を継ぐ。
                    frame = dict(column_item_states[column_key])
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
                        inherited_ext=inherited_ext if structural else None,
                        inherited_scope_source=scope_source,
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
                if structural and unit.unit_type == "Column" and unit.item_num:
                    column_item_states[column_key] = dict(frame)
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


def _omitted_item_cascade_suppressed(
    record: Dict[str, object],
    para_counts: Dict[ArticleKey, int],
    item_counts: Dict[Tuple[int, ...], int],
) -> bool:
    if not record.get("omitted_item_expansion"):
        return False
    anchor_item = int(record.get("omitted_item_anchor_item") or 0)
    if anchor_item <= 0 or anchor_item == int(record.get("item") or 0):
        return False
    anchor = existence_for_ref(
        _record_article_key(record, "dst"),
        int(record["para"]),
        anchor_item,
        para_counts,
        item_counts,
    )
    return not anchor["exists"]


def _compact_legal_text(text: str) -> str:
    return re.sub(r"[\s　（）()]", "", str(text or ""))


def _japanese_numeric_value(text: str) -> int:
    value = str(text).strip()
    if value == "元":
        return 1
    if not value:
        return 0
    if any(unit in value for unit in "十百千"):
        return kanji_num(value)
    digits: List[str] = []
    for char in value:
        if char.isdigit():
            digits.append(char)
        else:
            digits.append(str(kanji_num(char)))
    return int("".join(digits) or "0")


def _law_num_keys(text: str) -> List[Tuple[str, int, str, int]]:
    """元号つき法令番号から (元号, 年, 種別, 番号) を抽出する。"""
    keys: List[Tuple[str, int, str, int]] = []
    pattern = re.compile(
        rf"({_ERA})({_JNUM})年(?:{_JNUM}月{_JNUM}日)?"
        rf"((?:[一-龥]{{0,12}}?(?:法律|政令|府令|省令|庁令|規則|命令|条例|勅令|布告)))?第({_JNUM})号"
    )
    for match in pattern.finditer(str(text or "")):
        try:
            keys.append((
                match.group(1),
                _japanese_numeric_value(match.group(2)),
                match.group(3) or "",
                _japanese_numeric_value(match.group(4)),
            ))
        except (ValueError, TypeError):
            continue
    return keys


def _era_year_keys(text: str) -> List[Tuple[str, int]]:
    keys: List[Tuple[str, int]] = []
    for match in re.finditer(rf"({_ERA})({_JNUM})年", str(text or "")):
        try:
            keys.append((match.group(1), _japanese_numeric_value(match.group(2))))
        except (ValueError, TypeError):
            continue
    return keys


def _supplement_owner_parts(owner: object) -> Tuple[List[object], str, str]:
    return (
        list(getattr(owner, "supplements", []) or []),
        str(getattr(owner, "title", getattr(owner, "name", "")) or ""),
        str(getattr(owner, "law_num", "") or ""),
    )


def _select_supplement_block(record: Dict[str, object], owner: object) -> Tuple[Optional[object], str]:
    """文脈 qualifier と AmendLawNum から一意な附則ブロックだけを選ぶ。"""
    blocks, owner_title, owner_law_num = _supplement_owner_parts(owner)
    if not blocks:
        return None, "no-supplement-structure"
    if len(blocks) == 1:
        return blocks[0], "single-supplement"

    qualifier = str(record.get("suppl_qualifier") or "")
    if qualifier:
        qualifier_num_keys = _law_num_keys(qualifier)
        if qualifier_num_keys:
            matches = [
                block for block in blocks
                if any(key in _law_num_keys(str(getattr(block, "law_num", ""))) for key in qualifier_num_keys)
            ]
            if len(matches) == 1:
                return matches[0], "amendment-law-num"

        compact_qualifier = _compact_legal_text(qualifier)
        if compact_qualifier and (_law_num_keys(qualifier) or _era_year_keys(qualifier)):
            exact_matches = [
                block for block in blocks
                if _compact_legal_text(str(getattr(block, "law_num", "")))
                and (
                    compact_qualifier in _compact_legal_text(str(getattr(block, "law_num", "")))
                    or _compact_legal_text(str(getattr(block, "law_num", ""))) in compact_qualifier
                )
            ]
            if len(exact_matches) == 1:
                return exact_matches[0], "amendment-law-num-text"

        qualifier_years = set(_era_year_keys(qualifier))
        if qualifier_years:
            year_matches = [
                block for block in blocks
                if qualifier_years & set(_era_year_keys(str(getattr(block, "law_num", ""))))
            ]
            if len(year_matches) == 1:
                return year_matches[0], "amendment-era-year"

        label_matches = [
            block for block in blocks
            if _compact_legal_text(str(getattr(block, "label", ""))) not in {"", "附則"}
            and (
                _compact_legal_text(str(getattr(block, "label", ""))) in compact_qualifier
                or compact_qualifier in _compact_legal_text(str(getattr(block, "label", "")))
            )
        ]
        if len(label_matches) == 1:
            return label_matches[0], "supplement-label"

    owner_num_keys = _law_num_keys(owner_law_num)
    if re.search(r"改正する法律$", owner_title):
        owner_matches = []
        if owner_num_keys:
            owner_matches = [
                block for block in blocks
                if any(key in _law_num_keys(str(getattr(block, "law_num", ""))) for key in owner_num_keys)
            ]
        if len(owner_matches) == 1:
            return owner_matches[0], "amendment-act-own-supplement"
        empty_law_num_matches = [
            block for block in blocks
            if not str(getattr(block, "law_num", "") or "")
        ]
        if len(empty_law_num_matches) == 1:
            return empty_law_num_matches[0], "amendment-act-own-supplement"

    return None, "ambiguous-supplement"


def _unverified_record(record: Dict[str, object]) -> Dict[str, object]:
    record.update(
        {
            "checked": False,
            "exists": None,
            "article_exists": None,
            "paragraph_exists": None,
            "item_exists": None,
        }
    )
    return record


def _as_versioned(record: Dict[str, object]) -> Dict[str, object]:
    record = dict(record)
    record["classification"] = "versioned-outdated-candidate"
    record["versioned_reason"] = "historical-version-reference"
    return _unverified_record(record)


def _as_unchecked_structural(record: Dict[str, object], reason: str) -> Dict[str, object]:
    record = dict(record)
    record["classification"] = "unchecked-structural"
    record["unchecked_reason"] = reason
    if record.get("dst_namespace") == "suppl":
        record["suppl_resolution"] = reason
    return _unverified_record(record)


def _attach_supplement_existence(
    record: Dict[str, object],
    owner: object,
) -> Tuple[Optional[Dict[str, object]], Optional[Dict[str, object]]]:
    """附則参照を一意な附則ブロックへ照合する。未一意なら unchecked を返す。"""
    block, resolution = _select_supplement_block(record, owner)
    if block is None:
        return None, _as_unchecked_structural(record, resolution)
    checked = dict(record)
    checked["dst_suppl_index"] = getattr(block, "index", 0)
    checked["dst_suppl_law_num"] = str(getattr(block, "law_num", ""))
    checked["dst_suppl_label"] = str(getattr(block, "label", ""))
    checked["suppl_resolution"] = resolution
    key = _record_article_key(checked, "dst")
    para_counts = getattr(block, "para_counts")
    item_counts = getattr(block, "item_counts")
    if getattr(block, "extract", False) and key not in para_counts:
        return None, _as_unchecked_structural(checked, "partial-supplement-extract")
    if _omitted_item_cascade_suppressed(checked, para_counts, item_counts):
        return None, None
    checked.update(
        existence_for_ref(
            key,
            int(checked["para"]),
            int(checked["item"]),
            para_counts,
            item_counts,
        )
    )
    checked["checked"] = True
    return checked, None


def classify_internal_references(
    refs: List[Dict[str, object]],
    structure: LawStructure,
) -> Tuple[List[Dict[str, object]], List[Dict[str, object]], List[Dict[str, object]]]:
    """内部参照を main 検証済み・附則未検証・版依存候補へ分ける。"""
    checked_refs: List[Dict[str, object]] = []
    unchecked: List[Dict[str, object]] = []
    versioned: List[Dict[str, object]] = []
    for ref in refs:
        if ref.get("versioned_outdated"):
            versioned.append(_as_versioned(ref))
            continue
        if ref.get("ambiguous_structural"):
            unchecked.append(_as_unchecked_structural(dict(ref), "ambiguous-structural"))
            continue
        if str(ref.get("dst_namespace") or "main") == "suppl":
            qualifier = str(ref.get("suppl_qualifier") or "")
            if qualifier and qualifier != "この法律" and not _law_num_keys(qualifier):
                unchecked.append(_as_unchecked_structural(dict(ref), "unresolved-qualified-supplement"))
                continue
            checked, unchecked_record = _attach_supplement_existence(dict(ref), structure)
            if checked is not None:
                checked_refs.append(checked)
            elif unchecked_record is not None:
                unchecked.append(unchecked_record)
            continue
        record = dict(ref)
        if _omitted_item_cascade_suppressed(record, structure.para_counts, structure.item_counts):
            continue
        record.update(
            existence_for_ref(
                _record_article_key(record, "dst"),
                int(record["para"]),
                int(record["item"]),
                structure.para_counts,
                structure.item_counts,
            )
        )
        checked_refs.append(record)
    return checked_refs, unchecked, versioned


def classify_external_references(
    refs: List[Dict[str, object]],
    external_laws: Dict[str, ExternalLaw],
) -> Tuple[List[Dict[str, object]], List[Dict[str, object]], List[Dict[str, object]]]:
    """外部参照を main 検証済み/unchecked・附則未検証・版依存候補へ分ける。"""
    checked_refs: List[Dict[str, object]] = []
    unchecked: List[Dict[str, object]] = []
    versioned: List[Dict[str, object]] = []
    structure_cache: Dict[str, Tuple[Dict[ArticleKey, int], Dict[Tuple[int, ...], int]]] = {}
    for ref in refs:
        if ref.get("versioned_outdated"):
            versioned.append(_as_versioned(ref))
            continue
        if ref.get("ambiguous_structural"):
            unchecked.append(_as_unchecked_structural(dict(ref), "ambiguous-structural"))
            continue
        record = dict(ref)
        law = external_laws.get(str(record.get("ext") or ""))
        namespace = str(record.get("dst_namespace") or "main")
        if law is None:
            if namespace == "suppl":
                unchecked.append(_as_unchecked_structural(record, "target-law-structure-unavailable"))
            else:
                checked_refs.append(_unverified_record(record))
            continue
        if namespace == "suppl":
            checked, unchecked_record = _attach_supplement_existence(record, law)
            if checked is not None:
                checked_refs.append(checked)
            elif unchecked_record is not None:
                unchecked.append(unchecked_record)
            continue
        law_name = str(record.get("ext") or "")
        if law_name not in structure_cache:
            structure_cache[law_name] = (law.para_counts, law.item_counts)
        para_counts, item_counts = structure_cache[law_name]
        if _omitted_item_cascade_suppressed(record, para_counts, item_counts):
            continue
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
        checked_refs.append(record)
    return checked_refs, unchecked, versioned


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
        "extract": block.extract,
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
    """本則 main namespace を検証し、一意な附則参照だけを附則構造へ照合する。"""
    external_laws = external_laws or {}
    # external_laws には backward compatibility のため略称 key も登録される。
    # 語彙マッチと出力は正式名に正規化し、略称は局所略称定義の解決だけに使う。
    known_names = sorted({law.name for law in external_laws.values()})
    extraction = extract_from_articles(structure.main_articles, known_names, external_laws, extraction_mode=extraction_mode)
    refs, unchecked_internal, versioned_internal = classify_internal_references(
        extraction["internal_refs"], structure
    )
    externals, unchecked_external, versioned_external = classify_external_references(
        extraction["external_refs"], external_laws
    )
    relative_refs, unchecked_relative, versioned_relative = classify_internal_references(
        extraction["relative_refs"], structure
    )
    unchecked_structural_refs = unchecked_internal + unchecked_external + unchecked_relative
    versioned_refs = versioned_internal + versioned_external + versioned_relative
    supplements = [
        summarize_supplement(block, known_names, extraction_mode=extraction_mode)
        for block in structure.supplements
    ]
    supplement_ref_count = sum(
        1
        for ref in refs + externals + relative_refs + unchecked_structural_refs
        if str(ref.get("dst_namespace") or "main") == "suppl"
    )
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
        "unchecked_structural_refs": unchecked_structural_refs,
        "versioned_refs": versioned_refs,
        "relative_counts": _relative_counts(relative_refs),
        "relative_dangling": _dangling(relative_refs),
        "dangling": _dangling(refs),
        "supplements": supplements,
        "counts": {
            "internal_refs": len(refs),
            "external_refs": len(externals),
            "relative_refs": len(relative_refs),
            "supplement_blocks": len(supplements),
            "supplement_refs": supplement_ref_count,
            "unchecked_structural_refs": len(unchecked_structural_refs),
            "versioned_outdated_refs": len(versioned_refs),
        },
    }
    if "extraction_units" in extraction:
        report["extraction_units"] = extraction["extraction_units"]
    return report
