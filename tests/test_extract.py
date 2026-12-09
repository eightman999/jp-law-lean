import json
from pathlib import Path
import sys
import unittest
from collections import Counter


ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))

from jp_law_lean.cli import load_external_laws
from jp_law_lean.extract import analyze_structure
from jp_law_lean.parse import parse_article_num, parse_external_law, parse_law


class DenshiShomeiExtractionTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        with (ROOT / "data" / "law.json").open("r", encoding="utf-8") as file:
            law_data = json.load(file)
        cls.structure = parse_law(law_data)
        external_paths = sorted((ROOT / "data").glob("external-*.json"))
        cls.external_laws = load_external_laws(external_paths)
        cls.report = analyze_structure(cls.structure, cls.external_laws)

    def test_main_has_47_articles(self):
        self.assertEqual(len(self.structure.main_articles), 47)
        self.assertEqual(self.report["law"]["main_articles"], 47)

    def test_internal_refs_have_no_dangling_targets(self):
        dangling = self.report["dangling"]
        self.assertEqual(dangling["article"], [])
        self.assertEqual(dangling["paragraph"], [])
        self.assertEqual(dangling["item"], [])
        self.assertEqual(dangling["count"], 0)

    def test_external_refs_are_separated_and_exist_in_target_laws(self):
        externals = self.report["externals"]
        counts = Counter(ref["ext"] for ref in externals)
        self.assertEqual(counts["行政不服審査法"], 3)
        self.assertEqual(counts["刑法"], 1)
        self.assertEqual(len(externals), 4)
        self.assertTrue(all(ref["checked"] for ref in externals))
        self.assertTrue(all(ref["exists"] for ref in externals))

    def test_article_range_is_expanded(self):
        refs = self.report["refs"]
        self.assertTrue(
            any(
                ref["src"] == 15
                and ref["para_src"] == 2
                and ref["dst"] == 6
                and ref["dst_branch"] == 0
                and ref["kind"] == "range"
                for ref in refs
            )
        )

    def test_relative_refs_are_counted_separately(self):
        counts = Counter(ref["type"] for ref in self.report["relative_refs"])
        self.assertGreater(counts["前条"], 0)
        self.assertFalse(any(ref["ctx"] == "前条" for ref in self.report["refs"]))

    def test_branch_article_number_representation(self):
        self.assertEqual(parse_article_num("5_2"), (5, 2))
        self.assertEqual(parse_article_num("5"), (5,))


class ScopeRegressionTest(unittest.TestCase):
    """六法で踏んだ外部スコープ判定の回帰テスト。"""

    def _refs(self, text):
        from jp_law_lean.extract import extract_sentence
        from jp_law_lean.parse import Article, Paragraph

        article = Article(num=1, branch=0, paragraphs=[Paragraph(num=1, text=text, item_count=0)])
        internal, external, relative, _frame = extract_sentence(
            text, article, 1, ["民法", "刑法", "刑事訴訟法", "保険法", "民間事業者による信書の送達に関する法律"]
        )
        return internal, external, relative

    def test_law_name_ending_in_horitsu_is_external(self):
        # 「…に関する法律（…法律第…号）」型の引用は外部参照として切り分ける
        text = "民間事業者による信書の送達に関する法律（平成十四年法律第九十九号）第二条第三項に規定する信書便物"
        internal, external, _ = self._refs(text)
        self.assertEqual(internal, [])
        self.assertEqual(len(external), 1)
        self.assertEqual(external[0]["dst"], 2)

    def test_paren_period_does_not_break_scope(self):
        # 括弧内の「に限る。」で文が切れても、後続の列挙は同じ法のスコープに残る
        text = "保険法第二十八条第二項（第一号に係る部分に限る。）及び第四項並びに第三十一条第二項の規定を準用する"
        internal, external, _ = self._refs(text)
        self.assertEqual(internal, [])
        self.assertEqual([ref["dst"] for ref in external], [28, 31])

    def test_scope_ends_when_clause_intervenes(self):
        # 法名の後、別の文節を挟んだ素の「第X条」は自法への参照に戻る
        text = "刑法第十一条第二項の規定による拘置が開始されたときは、第三百四十二条の二の規定は、適用しない"
        internal, external, _ = self._refs(text)
        self.assertEqual([ref["dst"] for ref in external], [11])
        self.assertEqual([ref["dst"] for ref in internal], [342])

    def test_dojo_refers_to_last_enumerated_article(self):
        # 民訴73条2項型: 列挙の最後の条が「同条」の先行詞になり、間の「前項」に潰されない
        from jp_law_lean.extract import extract_sentence
        from jp_law_lean.parse import Article, Paragraph

        text = "第六十一条から第六十六条まで及び第七十一条第八項の規定は前項の申立てについて、同条第二項の規定は前項の申立てについて準用する"
        article = Article(num=73, branch=0, paragraphs=[Paragraph(num=2, text=text, item_count=0)])
        _, _, relative, _ = extract_sentence(text, article, 2, [])
        dojo = [ref for ref in relative if ref["type"] == "同条"]
        self.assertEqual([(ref["dst"], ref["para"]) for ref in dojo], [(71, 2)])

    def test_doko_follows_zenko_resolution(self):
        # 商法23条2項型: 「前項の規定に違反して同項第二号」の同項は前項を指す
        from jp_law_lean.extract import extract_sentence
        from jp_law_lean.parse import Article, Paragraph

        text = "支配人が前項の規定に違反して同項第二号に掲げる行為をしたときは"
        article = Article(num=23, branch=0, paragraphs=[Paragraph(num=2, text=text, item_count=0)])
        _, _, relative, _ = extract_sentence(text, article, 2, [])
        doko = [ref for ref in relative if ref["type"] == "同項"]
        self.assertEqual([(ref["dst"], ref["para"], ref["item"]) for ref in doko], [(23, 1, 2)])

    def test_relative_in_quote_uses_quote_frame(self):
        # 刑訴224条型: 「第207条の2第2項中『前条第五項』」の前条は207条を指す
        from jp_law_lean.extract import extract_sentence
        from jp_law_lean.parse import Article, Paragraph

        text = "第二百七条の二第二項中「前条第五項本文の規定に違反して」とあるのは"
        article = Article(num=224, branch=0, paragraphs=[Paragraph(num=3, text=text, item_count=0)])
        order = [(207,), (207, 2), (224,)]
        _, _, relative, _ = extract_sentence(text, article, 3, [], own_order=order)
        zenjo = [ref for ref in relative if ref["type"] == "前条"]
        self.assertEqual([(ref["dst"], ref["para"]) for ref in zenjo], [(207, 5)])


class MultiStageArticleKeyTest(unittest.TestCase):
    """P3: 多段枝番 key と ordered keys 上の範囲展開。"""

    def test_parse_article_num_returns_immutable_branch_path(self):
        from jp_law_lean.parse import article_key, normalize_article_key

        self.assertEqual(parse_article_num("5"), (5,))
        self.assertEqual(parse_article_num("5_2"), (5, 2))
        self.assertEqual(parse_article_num("2_25_2"), (2, 25, 2))
        self.assertEqual(article_key((2, 25, 2)), "2_25_2")
        self.assertEqual(normalize_article_key((2, 0)), (2,))

    def test_structure_and_reference_resolve_to_same_multistage_key(self):
        law_data = {
            "law_info": {"law_id": "multi"},
            "revision_info": {"law_title": "多段枝番テスト法", "law_revision_id": "multi"},
            "law_full_text": {
                "tag": "Law",
                "attr": {},
                "children": [{
                    "tag": "LawBody",
                    "attr": {},
                    "children": [{
                        "tag": "MainProvision",
                        "attr": {},
                        "children": [
                            _article_node("1", [_paragraph_node(1, "第七条の二の二第一項を参照する。")]),
                            _article_node("7_2_2", [_paragraph_node(1, "対象条。")]),
                        ],
                    }],
                }],
            },
        }
        structure = parse_law(law_data)
        target = next(article for article in structure.main_articles if article.raw_num == "7_2_2")
        self.assertEqual(target.key, (7, 2, 2))
        report = analyze_structure(structure, {})
        self.assertEqual(report["dangling"]["count"], 0)
        self.assertEqual(report["refs"][0]["dst_path"], [7, 2, 2])
        self.assertEqual(report["refs"][0]["dst_key"], "7_2_2")
        # 旧式フィールドは先頭枝番への投影に過ぎず、canonical key は path/key 側である。
        self.assertEqual((report["refs"][0]["dst"], report["refs"][0]["dst_branch"]), (7, 2))

    def test_range_expands_on_ordered_keys_and_skips_missing_numbers(self):
        from jp_law_lean.extract import extract_sentence

        article = Article(num=99, branch=0, paragraphs=[])
        order = [(2,), (2, 25), (2, 25, 2), (2, 25, 4), (3,), (4,)]
        internal, _, _, _ = extract_sentence(
            "第二条から第四条までを参照する。",
            article,
            1,
            [],
            own_order=order,
        )
        self.assertEqual(
            [ref["dst_path"] for ref in internal],
            [[2], [2, 25], [2, 25, 2], [2, 25, 4], [3], [4]],
        )
        self.assertNotIn([2, 25, 3], [ref["dst_path"] for ref in internal])

    def test_branch_range_expands_multistage_keys_without_false_positive_holes(self):
        from jp_law_lean.extract import extract_sentence

        article = Article(num=99, branch=0, paragraphs=[])
        order = [(2, 25, 2), (2, 25, 4)]
        internal, _, _, _ = extract_sentence(
            "第二条の二十五の二から第二条の二十五の四までを参照する。",
            article,
            1,
            [],
            own_order=order,
        )
        self.assertEqual([ref["dst_path"] for ref in internal], [[2, 25, 2], [2, 25, 4]])

    def test_range_with_missing_endpoint_checks_endpoint_but_not_integer_holes(self):
        from jp_law_lean.extract import extract_sentence

        article = Article(num=99, branch=0, paragraphs=[])
        order = [(10,), (13,)]
        internal, _, _, _ = extract_sentence(
            "第十条から第十二条までを参照する。",
            article,
            1,
            [],
            own_order=order,
        )
        self.assertEqual([ref["dst_path"] for ref in internal], [[10], [12]])

    def test_external_existence_uses_full_multistage_key(self):
        from jp_law_lean.extract import existence_for_ref
        from jp_law_lean.parse import ExternalLaw

        law = ExternalLaw("外部テスト法", "x", "", {(7, 2, 2): [1], (7, 2, 3): [0]})
        self.assertTrue(existence_for_ref((7, 2, 2), 1, 0, law.para_counts, law.item_counts)["exists"])
        self.assertFalse(existence_for_ref((7, 2), 0, 0, law.para_counts, law.item_counts)["article_exists"])

    def test_deleted_articles_are_not_ordered_or_existing_keys(self):
        law_data = {
            "law_info": {"law_id": "deleted"},
            "revision_info": {"law_title": "削除条テスト法", "law_revision_id": "deleted"},
            "law_full_text": {
                "tag": "Law",
                "attr": {},
                "children": [{
                    "tag": "LawBody",
                    "attr": {},
                    "children": [{
                        "tag": "MainProvision",
                        "attr": {},
                        "children": [
                            _article_node("1", [_paragraph_node(1, "第二条から第四条までを参照する。")]),
                            _article_node("2", [_paragraph_node(1, "現行条。")]),
                            _article_node("3", [_paragraph_node(1, "削除")]),
                            _article_node("4", [_paragraph_node(1, "現行条。")]),
                        ],
                    }],
                }],
            },
        }
        structure = parse_law(law_data)
        self.assertEqual(len(structure.main_articles), 4)
        self.assertEqual(structure.article_keys, [(1,), (2,), (4,)])
        self.assertNotIn((3,), structure.para_counts)
        report = analyze_structure(structure, {})
        self.assertEqual([ref["dst_path"] for ref in report["refs"]], [[2], [4]])
        self.assertEqual(report["dangling"]["count"], 0)

    def test_external_colon_range_placeholder_is_not_existing_article(self):
        law = parse_external_law({
            "title": "削除範囲テスト法",
            "law_id": "x",
            "law_num": "",
            "articles": [
                {"num": "32:500", "paras": [0]},
                {"num": "501", "paras": [0]},
            ],
        })
        self.assertNotIn((32,), law.articles)
        self.assertIn((501,), law.articles)

    def test_external_range_uses_target_law_ordered_keys(self):
        from jp_law_lean.extract import extract_sentence

        article = Article(num=99, branch=0, paragraphs=[])
        internal, external, _, _ = extract_sentence(
            "テスト法第二条の二十五の二から第二条の二十五の四までを参照する。",
            article,
            1,
            ["テスト法"],
            own_order=[(2,)],
            external_orders={"テスト法": [(2, 25, 2), (2, 25, 3), (2, 25, 4)]},
        )
        self.assertEqual(internal, [])
        self.assertEqual(
            [(ref["ext"], ref["dst_path"]) for ref in external],
            [("テスト法", [2, 25, 2]), ("テスト法", [2, 25, 3]), ("テスト法", [2, 25, 4])],
        )


if __name__ == "__main__":
    unittest.main()


from jp_law_lean.parse import Article, Paragraph


class AliasAndLintTest(unittest.TestCase):
    """政令等の略称 (法) と法案リントの回帰テスト。"""

    def test_alias_reference_becomes_external(self):
        from jp_law_lean.extract import extract_sentence
        article = Article(num=1, branch=0, paragraphs=[])
        internal, external, relative, _ = extract_sentence(
            "法第五十九条第四項の規定によるものとする。",
            article, 1, ["会社法"], alias_map={"法": "会社法"},
        )
        self.assertEqual(internal, [])
        self.assertEqual(len(external), 1)
        self.assertEqual(external[0]["ext"], "会社法")
        self.assertEqual(external[0]["dst"], 59)
        self.assertEqual(external[0]["para"], 4)

    def test_alias_not_fired_inside_law_name(self):
        from jp_law_lean.extract import extract_sentence
        article = Article(num=1, branch=0, paragraphs=[])
        internal, external, relative, _ = extract_sentence(
            "金融商品取引法第二十五条第一項に規定する届出書とする。",
            article, 1, ["会社法", "金融商品取引法"], alias_map={"法": "会社法"},
        )
        self.assertEqual(len(external), 1)
        self.assertEqual(external[0]["ext"], "金融商品取引法")

    def test_alias_definition_detection(self):
        from jp_law_lean.extract import find_alias_definitions
        article = Article(num=1, branch=0, paragraphs=[
            Paragraph(num=1, text="会社法（平成十七年法律第八十六号。以下「法」という。）第二条に規定する。", item_count=0),
        ])
        alias_map = find_alias_definitions([article], ["会社法"])
        self.assertEqual(alias_map.get("法"), "会社法")

    def test_bill_lint_subst_and_add(self):
        from jp_law_lean.lint import BillLinter
        from jp_law_lean.parse import LawStructure
        base_article = Article(num=93, branch=0, paragraphs=[
            Paragraph(num=1, text="その他テスト文である。", item_count=0),
            Paragraph(num=2, text="第二項の文。", item_count=0),
            Paragraph(num=3, text="その他を含む第三項。", item_count=0),
        ])
        structure = LawStructure(
            articles=[base_article],
            main_articles=[base_article], supplements=[],
            title="テスト法", law_id="x",
        )
        linter = BillLinter(structure)
        result = linter.lint_part(
            "第九十三条第三項中「その他」を「、その他」に改め、同条に次の二項を加える。"
        )
        self.assertEqual(result.failures, [])
        self.assertEqual(result.total, 2)
        bad = linter.lint_part("第九十三条第三項中「存在しない文言」を「x」に改める。")
        self.assertEqual(len(bad.failures), 1)


class Phase0BaselineFreezeTest(unittest.TestCase):
    """Phase 0 で固定した全件 baseline が意図した値を保持していること。"""

    def test_baseline_totals_and_failure_levels(self):
        baseline = json.loads((ROOT / "tests" / "golden" / "baseline-phase0.json").read_text(encoding="utf-8"))
        self.assertEqual(baseline["summary"]["laws"], 9582)
        self.assertEqual(baseline["summary"]["articles"], 248573)
        self.assertEqual(baseline["faults"]["total"], 145117)
        self.assertEqual(baseline["faults"]["by_kind"]["internal-dangling"], 90608)
        self.assertEqual(baseline["faults"]["by_kind"]["relative-dangling"], 15570)
        self.assertEqual(baseline["faults"]["by_kind"]["external-bad"], 38939)
        levels = baseline["faults"]["by_kind_and_failure_level"]
        self.assertEqual(levels["internal-dangling"]["article"], 72610)
        self.assertEqual(levels["relative-dangling"]["article"], 6644)
        self.assertEqual(levels["external-bad"]["article"], 22780)


class LawVocabularyResolutionTest(unittest.TestCase):
    """P1: 法令名を suffix ではなくコーパス語彙で解決する最小テスト。"""

    def _extract(self, text, known_names, alias_map=None):
        from jp_law_lean.extract import extract_sentence

        article = Article(num=1, branch=0, paragraphs=[Paragraph(num=1, text=text, item_count=0)])
        return extract_sentence(text, article, 1, known_names, alias_last={"last": None}, alias_map=alias_map)

    def test_full_cabinet_order_name_is_external_order(self):
        text = "所得税法施行令（昭和四十年政令第九十六号）第四条第一項に規定する所得とする。"
        internal, external, _, _ = self._extract(text, ["所得税法", "所得税法施行令"])
        self.assertEqual(internal, [])
        self.assertEqual(len(external), 1)
        self.assertEqual(external[0]["ext"], "所得税法施行令")
        self.assertEqual(external[0]["dst"], 4)

    def test_bare_cabinet_order_name_is_external_order(self):
        text = "関税法施行令第九条の二第一項に規定する貨物とする。"
        internal, external, _, _ = self._extract(text, ["関税法", "関税法施行令"])
        self.assertEqual(internal, [])
        self.assertEqual(len(external), 1)
        self.assertEqual(external[0]["ext"], "関税法施行令")
        self.assertEqual((external[0]["dst"], external[0]["dst_branch"]), (9, 2))

    def test_alias_rei_resolves_to_order_not_parent_law(self):
        from jp_law_lean.extract import find_alias_definitions

        definition = "社会福祉法施行令（以下「令」という。）第二条に規定するものとする。"
        article = Article(num=1, branch=0, paragraphs=[Paragraph(num=1, text=definition, item_count=0)])
        alias_map = find_alias_definitions([article], ["社会福祉法", "社会福祉法施行令"])
        self.assertEqual(alias_map.get("令"), "社会福祉法施行令")

        internal, external, _, _ = self._extract(
            "令第二条に規定するものとする。",
            ["社会福祉法", "社会福祉法施行令"],
            alias_map=alias_map,
        )
        self.assertEqual(internal, [])
        self.assertEqual(len(external), 1)
        self.assertEqual(external[0]["ext"], "社会福祉法施行令")

    def test_dorei_resolves_to_preceding_order(self):
        text = "所得税法施行令第四条及び同令第五条に規定するものとする。"
        internal, external, _, _ = self._extract(text, ["所得税法", "所得税法施行令"])
        self.assertEqual(internal, [])
        self.assertEqual([(ref["ext"], ref["dst"]) for ref in external], [("所得税法施行令", 4), ("所得税法施行令", 5)])

    def test_alias_key_in_external_laws_still_outputs_canonical_name(self):
        from jp_law_lean.extract import analyze_structure
        from jp_law_lean.parse import ExternalLaw, LawStructure

        definition = "出入国管理及び難民認定法（以下「入管法」という。）第四十条"
        reference = "入管法第十条"
        article = Article(num=1, branch=0, paragraphs=[Paragraph(num=1, text=definition + "。" + reference, item_count=0)])
        structure = LawStructure(articles=[article], main_articles=[article], supplements=[], title="テスト法", law_id="test", revision_id="test")
        target = ExternalLaw(name="出入国管理及び難民認定法", law_id="target", law_num="", articles={(10, 0): [0]})
        external_laws = {"出入国管理及び難民認定法": target, "入管法": target}
        report = analyze_structure(structure, external_laws)
        self.assertEqual(report["externals"][0]["ext"], "出入国管理及び難民認定法")

    def test_alias_definition_keeps_law_target_absent_from_corpus(self):
        from jp_law_lean.extract import find_alias_definitions

        definition = "農業災害補償法（昭和二十二年法律第百八十五号。以下「法」という。）及び農業災害補償法施行令（以下「令」という。）において使用する用語の例による。"
        article = Article(num=1, branch=0, paragraphs=[Paragraph(num=1, text=definition, item_count=0)])
        alias_map = find_alias_definitions([article], ["農業災害補償法施行令"])
        self.assertEqual(alias_map.get("法"), "農業災害補償法")
        self.assertEqual(alias_map.get("令"), "農業災害補償法施行令")

    def test_dorei_falls_back_to_shireirei_alias(self):
        internal, external, _, _ = self._extract(
            "同令第五条に規定するものとする。",
            ["所得税法施行令"],
            alias_map={"施行令": "所得税法施行令"},
        )
        self.assertEqual(internal, [])
        self.assertEqual(len(external), 1)
        self.assertEqual(external[0]["ext"], "所得税法施行令")
        self.assertEqual(external[0]["dst"], 5)

    def test_punctuated_law_name_uses_full_vocabulary_name(self):
        text = "社債、株式等の振替に関する法律第五十八条第一項に規定する者とする。"
        internal, external, _, _ = self._extract(text, ["社債、株式等の振替に関する法律"])
        self.assertEqual(internal, [])
        self.assertEqual(len(external), 1)
        self.assertEqual(external[0]["ext"], "社債、株式等の振替に関する法律")
        self.assertEqual(external[0]["dst"], 58)


def _sentence_node(text):
    return {"tag": "Sentence", "attr": {}, "children": [text]}


def _paragraph_node(num, lead, extra_children=None):
    return {
        "tag": "Paragraph",
        "attr": {"Num": str(num)},
        "children": [
            {"tag": "ParagraphNum", "attr": {}, "children": [str(num)]},
            {"tag": "ParagraphSentence", "attr": {}, "children": [_sentence_node(lead)]},
            *(extra_children or []),
        ],
    }


def _article_node(num, paragraphs):
    return {
        "tag": "Article",
        "attr": {"Num": str(num)},
        "children": paragraphs,
    }


def _table_cell(text):
    return {"tag": "TableColumn", "attr": {}, "children": [_sentence_node(text)]}


def _table_row(texts):
    return {"tag": "TableRow", "attr": {}, "children": [_table_cell(text) for text in texts]}


def _reading_table_fixture():
    table = {
        "tag": "TableStruct",
        "attr": {},
        "children": [
            {
                "tag": "Table",
                "attr": {},
                "children": [
                    _table_row(["読み替える規定", "読み替えられる字句", "読み替える字句"]),
                    _table_row([
                        "第一条第三号",
                        "不動産登記法（以下「法」という。）",
                        "事業性融資の推進等に関する法律第二百二十三条において読み替えて準用する不動産登記法",
                    ]),
                    _table_row([
                        "第一条第四号",
                        "法第十八条第二号",
                        "準用不動産登記法第十八条第二号",
                    ]),
                    _table_row(["第九十五条の三", "地方自治法第七十四条", "広域連合"]),
                    _table_row(["第二条", "法第二条", "構造単位テスト令第七条"]),
                ],
            }
        ],
    }
    lead = (
        "不動産登記規則第一条の規定は、企業価値担保権に関する登記について準用する。"
        "この場合において、次の表の上欄に掲げる同規則の規定中同表の中欄に掲げる字句は、"
        "それぞれ同表の下欄に掲げる字句に読み替えるものとする。"
    )
    return {
        "law_info": {"law_id": "fixture"},
        "revision_info": {"law_title": "構造単位テスト令", "law_revision_id": "fixture"},
        "law_full_text": {
            "tag": "Law",
            "attr": {},
            "children": [
                {
                    "tag": "LawBody",
                    "attr": {},
                    "children": [
                        {
                            "tag": "MainProvision",
                            "attr": {},
                            "children": [
                                _article_node(1, [_paragraph_node(1, "事業性融資の推進等に関する法律（以下「法」という。）第二条に規定する。")]),
                                _article_node(13, [_paragraph_node(1, lead, [table])]),
                            ],
                        }
                    ],
                }
            ],
        },
    }


class StructuralExtractionTest(unittest.TestCase):
    """P2: ParagraphSentence / Item / Subitem / TableColumn / Column の構造単位。"""

    @classmethod
    def setUpClass(cls):
        from jp_law_lean.parse import ExternalLaw

        cls.structure = parse_law(_reading_table_fixture())
        cls.external_laws = {
            "不動産登記規則": ExternalLaw("不動産登記規則", "x1", "", {(1, 0): [5], (2, 0): [5]}),
            "不動産登記法": ExternalLaw("不動産登記法", "x2", "", {(18, 0): [5]}),
            "事業性融資の推進等に関する法律": ExternalLaw("事業性融資の推進等に関する法律", "x3", "", {(223, 0): [0]}),
        }
        cls.report = analyze_structure(cls.structure, cls.external_laws, extraction_mode="structural")
        cls.legacy_report = analyze_structure(cls.structure, cls.external_laws, extraction_mode="legacy")

    def test_table_cells_are_separate_units_and_not_concatenated(self):
        article13 = next(article for article in self.structure.main_articles if article.num == 13)
        paragraph = article13.paragraphs[0]
        table_units = [unit for unit in paragraph.units if unit.unit_type == "TableColumn"]
        self.assertGreaterEqual(len(table_units), 10)
        self.assertTrue(any(unit.table_row == 4 and unit.table_column == 1 for unit in table_units))
        self.assertIn("第九十五条の三地方自治法", paragraph.text)
        self.assertFalse(any("第九十五条の三地方自治法" in unit.text for unit in paragraph.units))

    def test_reading_table_roles_have_row_and_column(self):
        units = self.report["extraction_units"]
        by_text = {unit["text"]: unit for unit in units}
        source = by_text["不動産登記法（以下「法」という。）"]
        replacement = by_text["事業性融資の推進等に関する法律第二百二十三条において読み替えて準用する不動産登記法"]
        self.assertEqual((source["table_row"], source["table_column"], source["table_role"]), (2, 2, "準用元法令"))
        self.assertEqual((replacement["table_row"], replacement["table_column"], replacement["table_role"]), (2, 3, "準用先"))
        self.assertIn("条13/項1/表1/行2/列2", source["structural_path"])

    def test_reading_target_column_uses_explicit_external_base_law(self):
        refs = [
            ref for ref in self.report["externals"]
            if ref.get("structural_path") == "条13/項1/表1/行2/列1"
        ]
        self.assertEqual(len(refs), 1)
        self.assertEqual(refs[0]["ext"], "不動産登記規則")
        self.assertEqual(refs[0]["scope_source"], "reading_table_target_column")
        self.assertEqual((refs[0]["dst"], refs[0]["item"]), (1, 3))
        self.assertTrue(refs[0]["exists"])

    def test_table_local_alias_overrides_global_alias_inside_table(self):
        refs = [
            ref for ref in self.report["externals"]
            if ref.get("structural_path") == "条13/項1/表1/行3/列2"
        ]
        self.assertEqual(len(refs), 1)
        self.assertEqual(refs[0]["ctx"].strip("。"), "法第十八条第二号")
        self.assertEqual(refs[0]["ext"], "不動産登記法")
        self.assertEqual((refs[0]["dst"], refs[0]["item"]), (18, 2))

    def test_legacy_mode_remains_available_for_parallel_diff(self):
        target_refs = [
            ref for ref in self.legacy_report["refs"]
            if ref["src"] == 13 and ref["dst"] == 1
        ]
        self.assertTrue(target_refs)
        structural_internal = [
            ref for ref in self.report["refs"]
            if ref.get("structural_path") == "条13/項1/表1/行2/列1"
        ]
        self.assertEqual(structural_internal, [])

    def test_named_self_reference_is_not_propagated_to_replacement_base_law(self):
        refs = [
            ref for ref in self.report["refs"]
            if ref.get("structural_path") == "条13/項1/表1/行5/列3"
        ]
        self.assertEqual(len(refs), 1)
        self.assertIsNone(refs[0]["ext"])
        self.assertEqual(refs[0]["dst"], 7)
        self.assertTrue(refs[0]["law_name_prefix"])
        self.assertNotIn("scope_source", refs[0])

    def test_references_carry_structural_path(self):
        refs = [ref for ref in self.report["refs"] + self.report["externals"] + self.report["relative_refs"]]
        table_refs = [ref for ref in refs if ref.get("unit_type") == "TableColumn"]
        self.assertTrue(table_refs)
        self.assertTrue(all(ref.get("structural_path") for ref in table_refs))


def _supplement_node(law_num, children, label="附　則", extract=False):
    attr = {"AmendLawNum": law_num}
    if extract:
        attr["Extract"] = "true"
    return {
        "tag": "SupplProvision",
        "attr": attr,
        "children": [
            {"tag": "SupplProvisionLabel", "attr": {}, "children": [label]},
            *children,
        ],
    }


def _phase4_law_fixture(main_text, supplement_nodes):
    return {
        "law_info": {"law_id": "phase4", "law_num": "令和元年法律第一号"},
        "revision_info": {"law_title": "附則テスト法", "law_revision_id": "phase4"},
        "law_full_text": {
            "tag": "Law",
            "attr": {},
            "children": [{
                "tag": "LawBody",
                "attr": {},
                "children": [
                    {"tag": "MainProvision", "attr": {}, "children": [
                        _article_node("1", [_paragraph_node(1, main_text)]),
                    ]},
                    *supplement_nodes,
                ],
            }],
        },
    }


class SupplementNamespaceTest(unittest.TestCase):
    """P4: 附則 namespace と版依存参照の分離。"""

    def _structure(self, main_text, supplement_nodes):
        return parse_law(_phase4_law_fixture(main_text, supplement_nodes))

    def test_supplement_label_law_num_and_extract_flag_are_parsed(self):
        structure = self._structure("附則第二条を参照する。", [
            _supplement_node("平成二十五年法律第六十三号", [
                _article_node("2", [_paragraph_node(1, "附則の条。")])
            ], extract=True),
        ])
        block = structure.supplements[0]
        self.assertEqual(block.label, "附　則")
        self.assertEqual(block.law_num, "平成二十五年法律第六十三号")
        self.assertTrue(block.extract)

    def test_unique_supplement_reference_is_validated_in_supplement_namespace(self):
        structure = self._structure("附則第二条第一項を参照する。", [
            _supplement_node("平成二十五年法律第六十三号", [
                _article_node("2", [_paragraph_node(1, "附則の条。")])
            ]),
        ])
        report = analyze_structure(structure, {})
        self.assertEqual(report["dangling"]["count"], 0)
        self.assertEqual(len(report["refs"]), 1)
        ref = report["refs"][0]
        self.assertEqual(ref["dst_namespace"], "suppl")
        self.assertEqual(ref["dst_suppl_law_num"], "平成二十五年法律第六十三号")
        self.assertTrue(ref["exists"])
        self.assertEqual(report["counts"]["unchecked_structural_refs"], 0)

    def test_supplement_reference_is_not_reported_as_main_article(self):
        structure = self._structure("附則第二条を参照する。", [
            _supplement_node("平成二十五年法律第六十三号", [
                _article_node("2", [_paragraph_node(1, "附則の条。")])
            ]),
        ])
        report = analyze_structure(structure, {})
        self.assertTrue(report["refs"])
        self.assertFalse(any(
            ref["dst_key"] == "2" and ref.get("dst_namespace", "main") == "main" and "附則" in str(ref.get("ctx"))
            for ref in report["refs"]
        ))

    def test_ambiguous_multiple_supplements_are_unchecked_structural_not_fault(self):
        structure = self._structure("附則第二条を参照する。", [
            _supplement_node("平成二十五年法律第六十三号", [
                _article_node("2", [_paragraph_node(1, "附則の条。")])
            ]),
            _supplement_node("令和元年法律第二号", [
                _article_node("2", [_paragraph_node(1, "別の附則の条。")])
            ]),
        ])
        report = analyze_structure(structure, {})
        self.assertEqual(report["refs"], [])
        self.assertEqual(report["dangling"]["count"], 0)
        self.assertEqual(len(report["unchecked_structural_refs"]), 1)
        ref = report["unchecked_structural_refs"][0]
        self.assertEqual(ref["classification"], "unchecked-structural")
        self.assertEqual(ref["dst_namespace"], "suppl")
        self.assertEqual(ref["suppl_resolution"], "ambiguous-supplement")

    def test_amendment_law_number_uniquely_selects_supplement(self):
        structure = self._structure("平成二十五年法律第六十三号附則第二条を参照する。", [
            _supplement_node("平成二五年法律第六三号", [
                _article_node("2", [_paragraph_node(1, "附則の条。")])
            ]),
            _supplement_node("令和元年法律第二号", [
                _article_node("2", [_paragraph_node(1, "別の附則の条。")])
            ]),
        ])
        report = analyze_structure(structure, {})
        self.assertEqual(len(report["refs"]), 1)
        ref = report["refs"][0]
        self.assertEqual(ref["dst_namespace"], "suppl")
        self.assertEqual(ref["dst_suppl_index"], 1)
        self.assertTrue(ref["exists"])

    def test_supplement_namespace_continues_across_connector_enumeration(self):
        structure = self._structure("附則第二条及び第三条を参照する。", [
            _supplement_node("平成二十五年法律第六十三号", [
                _article_node("2", [_paragraph_node(1, "附則の条。")]),
                _article_node("3", [_paragraph_node(1, "附則の次条。")]),
            ]),
        ])
        report = analyze_structure(structure, {})
        self.assertEqual(len(report["refs"]), 2)
        self.assertEqual([ref["dst"] for ref in report["refs"]], [2, 3])
        self.assertEqual([ref["dst_namespace"] for ref in report["refs"]], ["suppl", "suppl"])

    def test_alias_law_supplement_is_external_supplement_reference(self):
        from jp_law_lean.extract import extract_sentence
        from jp_law_lean.parse import ExternalLaw, ExternalSupplement

        target = ExternalLaw(
            "外部テスト法", "x", "令和元年法律第二号", {(5,): [0]},
            supplements=[
                ExternalSupplement(1, {(2,): [0]}, law_num="令和元年法律第二号")
            ],
        )
        article = Article(num=1, branch=0, paragraphs=[])
        internal, external, _, _ = extract_sentence(
            "法附則第二条を参照する。",
            article,
            1,
            ["外部テスト法"],
            alias_map={"法": "外部テスト法"},
        )
        self.assertEqual(internal, [])
        self.assertEqual(len(external), 1)
        self.assertEqual(external[0]["ext"], "外部テスト法")
        self.assertEqual(external[0]["dst_namespace"], "suppl")

    def test_dono_law_supplement_gets_supplement_namespace(self):
        from jp_law_lean.extract import extract_sentence

        article = Article(num=1, branch=0, paragraphs=[])
        internal, external, _, _ = extract_sentence(
            "外部テスト法第五条及び同法附則第二条を参照する。",
            article,
            1,
            ["外部テスト法"],
            alias_last={"last": None},
        )
        self.assertEqual(internal, [])
        self.assertEqual([(ref["dst"], ref.get("dst_namespace")) for ref in external], [(5, "main"), (2, "suppl")])
        self.assertTrue(all(ref["ext"] == "外部テスト法" for ref in external))


    def test_external_supplement_reference_is_validated_against_supplement_structure(self):
        from jp_law_lean.parse import ExternalLaw, ExternalSupplement

        structure = self._structure(
            "外部テスト法（以下「法」という。）第五条に規定する。法附則第二条を参照する。",
            [],
        )
        target = ExternalLaw(
            "外部テスト法", "x", "令和元年法律第二号", {(5,): [0]},
            supplements=[
                ExternalSupplement(1, {(2,): [0]}, law_num="令和元年法律第二号")
            ],
        )
        report = analyze_structure(structure, {"外部テスト法": target})
        supplement_refs = [
            ref for ref in report["externals"]
            if ref.get("dst_namespace") == "suppl"
        ]
        self.assertEqual(len(supplement_refs), 1)
        self.assertTrue(supplement_refs[0]["exists"])
        self.assertEqual(supplement_refs[0]["dst_suppl_law_num"], "令和元年法律第二号")
        self.assertEqual(report["counts"]["unchecked_structural_refs"], 0)

    def test_amendment_act_empty_law_num_supplement_is_own_supplement(self):
        from jp_law_lean.parse import ExternalLaw, ExternalSupplement

        structure = self._structure(
            "外部テスト法の一部を改正する法律（以下「法」という。）第五条に規定する。法附則第二条を参照する。",
            [],
        )
        target = ExternalLaw(
            "外部テスト法の一部を改正する法律", "x", "平成二十五年法律第六十三号", {(5,): [0]},
            supplements=[
                ExternalSupplement(1, {(2,): [0]}, law_num=""),
                ExternalSupplement(2, {(2,): [0]}, law_num="令和元年法律第二号"),
            ],
        )
        report = analyze_structure(structure, {"外部テスト法の一部を改正する法律": target})
        supplement_refs = [
            ref for ref in report["externals"]
            if ref.get("dst_namespace") == "suppl"
        ]
        self.assertEqual(len(supplement_refs), 1)
        self.assertEqual(supplement_refs[0]["dst_suppl_index"], 1)
        self.assertEqual(supplement_refs[0]["suppl_resolution"], "amendment-act-own-supplement")

    def test_versioned_supplement_reference_is_separated(self):
        structure = self._structure("改正前の法附則第五条を参照する。", [])
        report = analyze_structure(structure, {})
        self.assertEqual(report["refs"], [])
        self.assertEqual(report["unchecked_structural_refs"], [])
        self.assertEqual(len(report["versioned_refs"]), 1)
        self.assertEqual(report["versioned_refs"][0]["versioned_marker"], "改正前")
        self.assertEqual(report["versioned_refs"][0]["dst_namespace"], "suppl")

    def test_old_orthography_versioned_reference_is_separated(self):
        structure = self._structure("改正前ノ刑法第十三条を参照する。", [])
        report = analyze_structure(structure, {})
        self.assertEqual(report["refs"], [])
        self.assertEqual(len(report["versioned_refs"]), 1)
        self.assertEqual(report["versioned_refs"][0]["versioned_marker"], "改正前")

    def test_old_connector_continues_supplement_namespace(self):
        structure = self._structure("附則第二条乃至第三条若ハ第四条を参照する。", [
            _supplement_node("平成二十五年法律第六十三号", [
                _article_node("2", [_paragraph_node(1, "附則の条。")]),
                _article_node("3", [_paragraph_node(1, "附則の次条。")]),
                _article_node("4", [_paragraph_node(1, "附則のさらに次条。")]),
            ]),
        ])
        report = analyze_structure(structure, {})
        self.assertTrue(report["refs"])
        self.assertTrue(all(ref["dst_namespace"] == "suppl" for ref in report["refs"]))

    def test_alias_parenthetical_versioned_reference_is_separated(self):
        structure = self._structure("改正前のこの法律（以下「旧法」という。）第五条を参照する。", [])
        report = analyze_structure(structure, {})
        self.assertEqual(report["refs"], [])
        self.assertEqual(len(report["versioned_refs"]), 1)
        self.assertEqual(report["versioned_refs"][0]["versioned_marker"], "改正前")

    def test_versioned_old_law_references_are_separated(self):
        structure = self._structure(
            "旧法第三条、改正前外部テスト法第四条及び従前の例による外部テスト法第五条を参照する。",
            [],
        )
        report = analyze_structure(structure, {})
        self.assertEqual(report["refs"], [])
        self.assertEqual(report["externals"], [])
        self.assertEqual(report["dangling"]["count"], 0)
        self.assertGreaterEqual(len(report["versioned_refs"]), 1)
        self.assertTrue(all(
            ref["classification"] == "versioned-outdated-candidate"
            for ref in report["versioned_refs"]
        ))
