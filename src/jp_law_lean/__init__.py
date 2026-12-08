"""日本の法令JSONから条文参照を抽出し、Lean 4 の存在証明を生成する。"""

from .extract import analyze_structure, extract_from_articles
from .lean_gen import generate_lean
from .parse import kanji_num, parse_article_num, parse_external_law, parse_law

__all__ = [
    "analyze_structure",
    "extract_from_articles",
    "generate_lean",
    "kanji_num",
    "parse_article_num",
    "parse_external_law",
    "parse_law",
]
