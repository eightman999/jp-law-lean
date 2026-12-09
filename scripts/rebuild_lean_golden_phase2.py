"""Phase 2 時点の generated Lean から ArticleId golden を再構築する。

旧 `(num, branch)` 形式を canonical path `[num]` / `[num, branch]` へ写像する。
空の `List Ref` を正しく parse する修正版なので、Phase 3 作業中に凍結した
初期 golden より空 list の帰属が正確である。
"""
from __future__ import annotations

import json
from pathlib import Path
import re
import subprocess

ROOT = Path(__file__).resolve().parents[1]
COMMIT = "2368af2"
FILES = [
    "DenshiShomei.lean",
    "lean/Kenpo.lean",
    "lean/Minpo.lean",
    "lean/Shoho.lean",
    "lean/Keiho.lean",
    "lean/Minso.lean",
    "lean/Keiso.lean",
    "lean/KaishahoSeirei.lean",
    "lean/KaishahoKisoku.lean",
]


def path(num: str | int, branch: str | int) -> list[int]:
    num = int(num)
    branch = int(branch)
    return [num] if branch == 0 else [num, branch]


def parse_old_lean(text: str) -> dict:
    out = {"article_tables": {}, "para_tables": {}, "item_tables": {}, "ref_lists": {}}
    for match in re.finditer(r"^def (\w*[Aa]rticles) : List ArticleId := \[(.*?)\]$", text, re.M):
        out["article_tables"][match.group(1)] = [
            path(num, branch) for num, branch in re.findall(r"aid (\d+) (\d+)", match.group(2))
        ]
    for match in re.finditer(r"^def (\w*[Pp]araCounts) : List ParaCount := \[(.*?)\]$", text, re.M):
        entries = []
        for num, branch, count in re.findall(r"pc (\d+) (\d+) (\d+)", match.group(2)):
            entries.append({"article": path(num, branch), "count": int(count)})
        out["para_tables"][match.group(1)] = entries
    for match in re.finditer(r"^def (\w*[Ii]temCounts) : List ItemCount := \[(.*?)\]$", text, re.M):
        entries = []
        for num, branch, para, count in re.findall(r"ic (\d+) (\d+) (\d+) (\d+)", match.group(2)):
            entries.append({"article": path(num, branch), "para": int(para), "count": int(count)})
        out["item_tables"][match.group(1)] = entries
    for match in re.finditer(r"^def (\w+) : List Ref := \[\n(.*?)^\]$", text, re.M | re.S):
        entries = []
        pattern = r"mkRef (\d+) (\d+) (\d+) (\d+) (\d+) (\d+) (\d+)"
        for src_num, src_branch, src_para, dst_num, dst_branch, dst_para, dst_item in re.findall(pattern, match.group(2)):
            entries.append({
                "src": path(src_num, src_branch),
                "srcPara": int(src_para),
                "dst": path(dst_num, dst_branch),
                "dstPara": int(dst_para),
                "dstItem": int(dst_item),
            })
        out["ref_lists"][match.group(1)] = entries
    return out


def main() -> int:
    files = {}
    for name in FILES:
        text = subprocess.check_output(["git", "show", f"{COMMIT}:{name}"], cwd=ROOT, text=True)
        files[name] = parse_old_lean(text)
    payload = {
        "format": "phase2-lean-semantics-v2",
        "source_commit": COMMIT,
        "description": "Phase 2 generated Lean の意味的内容。旧 aid num branch を canonical path へ正規化し、空 List Ref を正しく帰属させた修正版。",
        "files": files,
    }
    out = ROOT / "consult" / "lean-golden-phase2-articleid.json"
    out.write_text(json.dumps(payload, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
    x = files["DenshiShomei.lean"]["ref_lists"]
    print({name: len(entries) for name, entries in x.items()})
    print(f"written: {out}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
