"""旧スクリプトとの互換ラッパ。実装は src/jp_law_lean にある。"""

from jp_law_lean.cli import main


if __name__ == "__main__":
    raise SystemExit(main(["generate"]))
