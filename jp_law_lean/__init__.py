"""srcレイアウトの実装へ委譲するためのローカル起動用パッケージ。

依存インストールなしで `python3 -m jp_law_lean` を動かすため、
サブモジュール検索先だけを src/jp_law_lean に向ける。
"""

from pathlib import Path

_src_package = Path(__file__).resolve().parent.parent / "src" / "jp_law_lean"
__path__ = [str(_src_package)]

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
