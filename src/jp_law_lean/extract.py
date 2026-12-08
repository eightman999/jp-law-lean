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
    if re.search(r"第|条|項|号|編|章|節", raw_name):
        return ""  # 列挙の断片を取り込んだものは法名ではない
    
    for name in sorted(known_names, key=len, reverse=True):
        if raw_name == name or raw_name.endswith(name):
            return name
    return raw_name


def _external_scopes(
    sentence: str,
    known_names: Sequence[str],
    alias_map: Optional[Dict[str, str]] = None,
) -> List[Tuple[int, str]]:
    """文の中で外部法令スコープが始まる位置と法名を返す。"""
    scopes: List[Tuple[int, str]] = []
    for match in FULL_LAW_CITE_RE.finditer(sentence):
        name = _canonical_law_name(match.group(1), known_names)
        if name and name not in IGNORED_LAW_NAMES:
            scopes.append((match.end(), name))
    for match in BARE_LAW_CITE_RE.finditer(sentence):
        name = _canonical_law_name(match.group(1), known_names)
        if name and name not in IGNORED_LAW_NAMES:
            scopes.append((match.end(1), name))
    # 既知の「…法律」名の素の引用 (番号括弧を伴わないもの)
    for match in re.finditer(rf"([{FULL_NAME_CHARS}]{{2,60}}法律)(?=第)", sentence):
        name = _canonical_law_name(match.group(1), known_names)
        if name and name in known_names:
            scopes.append((match.end(1), name))
    # 既知の規則名 (会社計算規則など) の素の引用
    for match in re.finditer(rf"([{LAW_CHARS}]{{2,40}}規則)(?=第)", sentence):
        name = _canonical_law_name(match.group(1), known_names)
        if name and name in known_names:
            scopes.append((match.end(1), name))
    # 定義文そのものの引用: 「会社法（以下「法」という。）第二条…」「会社法（…号。以下「法」という。）第二条…」
    for match in re.finditer(
        rf"([{FULL_NAME_CHARS}]{{1,60}}法律|[{LAW_CHARS}]{{1,40}}法)（[^（）]*以下「.{{1,8}}」という[^）]*）(?=第)",
        sentence,
    ):
        name = _canonical_law_name(match.group(1), known_names)
        if name and name not in IGNORED_LAW_NAMES and (name in known_names or name.endswith("法律")):
            scopes.append((match.end(), name))
    # 「以下「法」という」と定義された略称による引用 (政令・省令で多用される)
    numeral_chars = set("一二三四五六七八九十百千")
    for alias, target in (alias_map or {}).items():
        for match in re.finditer(rf"{re.escape(alias)}(?=第)", sentence):
            # 法令名の末尾の「法」などを略称と誤認しないための判定:
            # 直前の漢字列が (a) 空、(b) 漢数字だけ (号の符号)、(c) 2文字までの
            # 一般語 (場合・事項など) なら略称。既知の法名の一部なら対象外。
            start = match.start()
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
            scopes.append((match.end(), target))
    scopes.sort(key=lambda item: item[0])
    return scopes


ALIAS_DEF_RE = re.compile(r"以下「(.{1,8})」という")


def find_alias_definitions(
    articles: Iterable,
    known_names: Sequence[str] = (),
) -> Dict[str, str]:
    """「X法（以下「法」という。）」型の略称定義を文書全体から集める。"""
    alias_map: Dict[str, str] = {}
    for article in articles:
        for paragraph in article.paragraphs:
            text = paragraph.text
            for match in ALIAS_DEF_RE.finditer(text):
                alias = match.group(1)
                window = text[max(0, match.start() - 80):match.start()]
                # 窓の中の法名候補を全部集め、既知の法名のうち最長のものを採る
                candidates = []
                for cand_match in re.finditer(
                    rf"([{FULL_NAME_CHARS}]{{2,60}}法律|[{FULL_NAME_CHARS}]{{2,60}}法|[{LAW_CHARS}]{{2,40}}規則)",
                    window,
                ):
                    cand = _canonical_law_name(cand_match.group(1), known_names)
                    if cand:
                        candidates.append(cand)
                known_candidates = [c for c in candidates if c in known_names]
                if known_candidates:
                    name = max(known_candidates, key=len)
                elif candidates:
                    name = max(candidates, key=len)
                else:
                    name = None
                if name and name not in IGNORED_LAW_NAMES:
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


def _prev_next(order, key, delta):
    if key not in order:
        return None
    idx = order.index(key) + delta
    if 0 <= idx < len(order):
        return order[idx]
    return None


def extract_sentence(
    sentence: str,
    article,
    para_num: int,
    known_external_names: Sequence[str],
    state: Optional[Dict[str, object]] = None,
    own_order: Sequence[Tuple[int, int]] = (),
    external_orders: Optional[Dict[str, List[Tuple[int, int]]]] = None,
    alias_last: Optional[Dict[str, object]] = None,
    alias_map: Optional[Dict[str, str]] = None,
) -> Tuple[List[Dict[str, object]], List[Dict[str, object]], List[Dict[str, object]], Dict[str, object]]:
    """1文から明示参照・外部参照・相対参照を抽出する。

    state は段落内で直前に言及・解決された条・項 (同条・同項の先行詞) で、
    文をまたいで引き継ぐ。相対参照の解決規則は _resolve_relative を参照。
    """
    if state is None:
        state = {"key": (article.num, article.branch), "ext": None, "article_set": False,
                 "pair_key": (article.num, article.branch), "pair_ext": None,
                 "pair_para": para_num, "pair_set": False}
    external_orders = external_orders or {}
    scopes = _external_scopes(sentence, known_external_names, alias_map)
    # 「同法」は、同じ条の中で直前に名前が出た法令を指す
    if alias_last is not None:
        resolved_scopes = []
        for pos, name in scopes:
            if name == "同法" and alias_last.get("last"):
                resolved_scopes.append((pos, str(alias_last["last"])))
            else:
                resolved_scopes.append((pos, name))
                if name != "同法":
                    alias_last["last"] = name
        scopes = resolved_scopes
    covered = [False] * len(sentence)
    # events: (position, order, end, kind, payload)
    events: List[Tuple[int, int, int, str, object]] = []
    order_counter = 0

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
            events.append((range_match.start(), order_counter, range_match.end(), "explicit", record))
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
            "src": article.num,
            "src_branch": article.branch,
            "para_src": para_num,
            "type": match.group(1),
            "para_spec": kanji_num(match.group(2)) if match.group(2) else 0,
            "item_spec": kanji_num(match.group(3)) if match.group(3) else 0,
            "ctx": _context(sentence, match.start(), match.end()),
        }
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
    src_key = (article.num, article.branch)

    for position, _, end, kind, payload in sorted(events, key=lambda item: (item[0], item[1])):
        in_q = _in_quote(position)
        if in_q and not was_in_quote:
            quote_frame = dict(state)  # type: ignore[arg-type]
        was_in_quote = in_q
        if kind == "explicit":
            record = payload  # type: ignore[assignment]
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
            if not in_q:
                # 引用文中の言及は引用される側の法の言葉なので、先行詞にしない
                state = {**state,
                         "key": (int(record["dst"]), int(record.get("dst_branch", 0))),
                         "ext": external_name, "article_set": True}
                if int(record["para"]) > 0:
                    state = {**state,
                             "pair_key": (int(record["dst"]), int(record.get("dst_branch", 0))),
                             "pair_ext": external_name,
                             "pair_para": int(record["para"]), "pair_set": True}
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
        "src": raw["src"],
        "src_branch": raw["src_branch"],
        "para_src": raw["para_src"],
        "type": ref_type,
        "para_spec": para_spec,
        "item_spec": item_spec,
        "dst": dst_key[0] if not unresolvable else 0,
        "dst_branch": dst_key[1] if not unresolvable else 0,
        "para": para if para >= 0 else 0,
        "item": item_spec,
        "ext": dst_ext,
        "kind": "relative",
        "ctx": raw["ctx"],
    }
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


def extract_from_articles(
    articles: Iterable,
    known_external_names: Sequence[str] = (),
    external_laws: Optional[Dict[str, ExternalLaw]] = None,
) -> Dict[str, object]:
    """条のリストから参照を抽出する。検証は呼び出し側で行う。"""
    articles = list(articles)
    alias_map = find_alias_definitions(articles, known_external_names)
    own_order = [(a.num, a.branch) for a in articles]
    external_orders: Dict[str, List[Tuple[int, int]]] = {}
    if external_laws:
        for name, law in external_laws.items():
            external_orders[name] = sorted(law.articles.keys())
    internal_refs: List[Dict[str, object]] = []
    external_refs: List[Dict[str, object]] = []
    relative_refs: List[Dict[str, object]] = []
    for article in articles:
        alias_last: Dict[str, object] = {"last": None}
        for paragraph in article.paragraphs:
            frame: Dict[str, object] = {
                "key": (article.num, article.branch),
                "ext": None,
                "article_set": False,
                "pair_key": (article.num, article.branch),
                "pair_ext": None,
                "pair_para": paragraph.num,
                "pair_set": False,
            }
            for sentence in _split_sentences(paragraph.text):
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
                    alias_map=alias_map,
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
    extraction = extract_from_articles(structure.main_articles, known_names, external_laws)
    refs = attach_internal_existence(extraction["internal_refs"], structure)
    externals = attach_external_existence(extraction["external_refs"], external_laws)
    relative_refs = attach_internal_existence(extraction["relative_refs"], structure)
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
