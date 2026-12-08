import json
from pathlib import Path
import sys
import unittest
from collections import Counter


ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "src"))

from jp_law_lean.cli import load_external_laws
from jp_law_lean.extract import analyze_structure
from jp_law_lean.parse import parse_article_num, parse_law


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
        self.assertEqual(parse_article_num("5"), (5, 0))


class ScopeRegressionTest(unittest.TestCase):
    """六法で踏んだ外部スコープ判定の回帰テスト。"""

    def _refs(self, text):
        from jp_law_lean.extract import extract_sentence
        from jp_law_lean.parse import Article, Paragraph

        article = Article(num=1, branch=0, paragraphs=[Paragraph(num=1, text=text, item_count=0)])
        return extract_sentence(text, article, 1, ["民法", "刑法", "刑事訴訟法"])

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


if __name__ == "__main__":
    unittest.main()
