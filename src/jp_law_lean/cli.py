"""jp-law-lean のコマンドラインインターフェース。"""

from __future__ import annotations

import argparse
import json
from pathlib import Path
import sys
from typing import Dict, List, Optional

from .extract import analyze_structure
from .lean_gen import generate_lean
from .lint import BillLinter, bill_html_to_text, extract_toc_text
from .parse import ExternalLaw, parse_external_law, parse_law


def _read_json(path: Path) -> dict:
    with path.open("r", encoding="utf-8") as file:
        return json.load(file)


def _external_source_name(path: Path) -> str:
    stem = path.stem
    if stem.startswith("external-"):
        stem = stem[len("external-") :]
    return stem


def load_external_laws(paths: List[Path]) -> Dict[str, ExternalLaw]:
    """外部法令の構造JSONを法名をキーに読み込む。"""
    laws: Dict[str, ExternalLaw] = {}
    for path in paths:
        data = _read_json(path)
        law = parse_external_law(data, source_name=_external_source_name(path))
        if not law.name:
            law.name = path.stem
        laws[law.name] = law
        # 略称 (入管法など) でも引けるようにする
        for alias in data.get("aliases", []) or []:
            laws[str(alias)] = law
    return laws


def default_external_paths(law_path: Path) -> List[Path]:
    """対象法令と同じ data ディレクトリにある external-*.json を既定で使う。"""
    directory = law_path.parent
    return sorted(directory.glob("external-*.json"))


def cmd_generate(args: argparse.Namespace) -> int:
    law_path = Path(args.law)
    out_path = Path(args.out)
    law_data = _read_json(law_path)
    structure = parse_law(law_data)

    external_paths = [] if args.no_default_externals else default_external_paths(law_path)
    external_paths.extend(Path(path) for path in args.external)
    external_paths = list(dict.fromkeys(external_paths))
    external_laws = load_external_laws(external_paths)

    report = analyze_structure(structure, external_laws, extraction_mode=args.extraction_mode)
    lean_text = generate_lean(structure, report, external_laws)
    out_path.parent.mkdir(parents=True, exist_ok=True)
    out_path.write_text(lean_text, encoding="utf-8")

    if args.report:
        report_path = Path(args.report)
        report_path.parent.mkdir(parents=True, exist_ok=True)
        with report_path.open("w", encoding="utf-8") as file:
            json.dump(report, file, ensure_ascii=False, indent=1)
            file.write("\n")

    counts = report["counts"]
    dangling = report["dangling"]
    print(f"written: {out_path}")
    print(f"main articles: {report['law']['main_articles']}")
    print(f"internal refs: {counts['internal_refs']} (dangling: {dangling['count']})")
    print(f"external refs: {counts['external_refs']}")
    print(
        f"relative refs: {counts['relative_refs']} {report['relative_counts']} "
        f"(resolved, dangling: {report['relative_dangling']['count']})"
    )
    print(f"supplement blocks: {counts['supplement_blocks']}")
    for block in report["supplements"]:
        print(
            "supplement {index}: articles={articles}, paragraphs={paragraphs}, "
            "items={items}, internal_refs={internal_refs}, "
            "external_refs={external_refs}, relative_refs={relative_refs}".format(**block)
        )
    return 0 if dangling["count"] == 0 else 1


def cmd_lint(args: argparse.Namespace) -> int:
    """一部改正法案の改正指示を、改正前の現行法に対して検証する。"""
    import re as _re

    bill_text = bill_html_to_text(Path(args.bill).read_text(encoding="utf-8"))
    header_pattern = rf"（{_re.escape(args.law_title)}の一部改正）"
    headers = [m.start() for m in _re.finditer(r"（[^）]{2,30}の一部改正）", bill_text)]
    start = None
    for idx, pos in enumerate(headers):
        if bill_text[pos:pos + len(args.law_title) + 8].startswith(f"（{args.law_title}"):
            start = pos
            end = headers[idx + 1] if idx + 1 < len(headers) else len(bill_text)
            break
    if start is None:
        print(f"part not found for law title: {args.law_title}")
        return 2
    part = bill_text[start:end]

    law_data = _read_json(Path(args.base))
    structure = parse_law(law_data)
    linter = BillLinter(structure, toc_text=extract_toc_text(law_data))
    result = linter.lint_part(part)

    report = {
        "bill": args.bill,
        "base_revision": law_data.get("revision_info", {}).get("law_revision_id", ""),
        "law_title": args.law_title,
        "total_checks": result.total,
        "by_kind": result.by_kind,
        "failures": [
            {"kind": f.kind, "instruction": f.instruction, "reason": f.reason}
            for f in result.failures
        ],
    }
    if args.report:
        report_path = Path(args.report)
        report_path.parent.mkdir(parents=True, exist_ok=True)
        with report_path.open("w", encoding="utf-8") as file:
            json.dump(report, file, ensure_ascii=False, indent=1)
            file.write("\n")
    print(f"instructions checked: {result.total} {result.by_kind}")
    print(f"failures: {len(result.failures)}")
    for failure in result.failures:
        print(f"  FAIL [{failure.kind}] {failure.instruction[:80]} -- {failure.reason}")
    return 0 if not result.failures else 1


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        prog="jp_law_lean",
        description="日本の法令JSONから条文参照を抽出し、Lean 4 の存在証明を生成する",
    )
    subparsers = parser.add_subparsers(dest="command", required=True)
    generate = subparsers.add_parser("generate", help="Leanファイルを生成する")
    generate.add_argument("--law", default="data/law.json", help="法令API v2 JSON")
    generate.add_argument("--out", default="DenshiShomei.lean", help="出力するLeanファイル")
    generate.add_argument("--report", default=None, help="抽出レポートJSONの出力先")
    generate.add_argument(
        "--external",
        action="append",
        default=[],
        help="外部法令構造JSON。複数指定可。既定では external-*.json を自動読込",
    )
    generate.add_argument(
        "--no-default-externals",
        action="store_true",
        help="external-*.json の自動読込を無効化する",
    )
    generate.add_argument(
        "--extraction-mode",
        choices=("legacy", "structural"),
        default="structural",
        help="参照抽出モード (既定: structural)",
    )
    generate.set_defaults(func=cmd_generate)

    lint = subparsers.add_parser("lint", help="一部改正法案の改正指示を検証する")
    lint.add_argument("--bill", required=True, help="衆議院の法案本文HTML")
    lint.add_argument("--base", required=True, help="改正前の現行法の法令API v2 JSON")
    lint.add_argument("--law-title", required=True, help="改正対象の法令名 (例: 刑事訴訟法)")
    lint.add_argument("--report", default=None, help="リント結果JSONの出力先")
    lint.set_defaults(func=cmd_lint)
    return parser


def main(argv: Optional[List[str]] = None) -> int:
    parser = build_parser()
    args = parser.parse_args(argv)
    return int(args.func(args))


if __name__ == "__main__":
    sys.exit(main())
