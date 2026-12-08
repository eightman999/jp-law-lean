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


if __name__ == "__main__":
    unittest.main()
