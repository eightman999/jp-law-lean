"""e-Gov 法令API v2 の収録法令を全件列挙し、現行施行版を一括取得する。

再開可能: 既に data/corpus/{law_id}.json がある法令はスキップする。
API への負荷を抑えるため逐次取得し、429 を受けたら即座に停止する。

使い方:
  python3 scripts/fetch_corpus.py [--limit N] [--out data/corpus]
"""
from __future__ import annotations

import argparse
import json
import sys
import time
import urllib.error
import urllib.request
from pathlib import Path

API = "https://laws.e-gov.go.jp/api/2"


def get_json(url: str, retries: int = 3):
    last = None
    for attempt in range(retries):
        try:
            req = urllib.request.Request(url, headers={"User-Agent": "jp-law-lean-corpus/1.0"})
            with urllib.request.urlopen(req, timeout=120) as r:
                return json.load(r)
        except urllib.error.HTTPError as e:
            if e.code == 429:
                print("RATE LIMITED (429): stopping. rerun later to resume.", flush=True)
                sys.exit(3)
            last = e
            time.sleep(2 * (attempt + 1))
        except Exception as e:  # network hiccup
            last = e
            time.sleep(2 * (attempt + 1))
    raise RuntimeError(f"failed: {url}: {last}")


def enumerate_laws() -> list:
    laws = []
    offset = 0
    while True:
        data = get_json(f"{API}/laws?offset={offset}")
        batch = data.get("laws", [])
        if not batch:
            break
        for item in batch:
            info = item.get("law_info", {})
            rev = item.get("revision_info", {})
            laws.append({
                "law_id": info.get("law_id", ""),
                "law_title": rev.get("law_title", ""),
                "law_num": info.get("law_num", ""),
                "law_type": info.get("law_type", ""),
            })
        offset += len(batch)
        if offset >= data.get("total_count", 0):
            break
        time.sleep(0.2)
    return laws


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--limit", type=int, default=0, help="先頭 N 件だけ取得 (パイロット用)")
    ap.add_argument("--out", default="data/corpus")
    ap.add_argument("--delay", type=float, default=0.35)
    ap.add_argument("--workers", type=int, default=1, help="並行取得数 (控えめに)")
    args = ap.parse_args()

    out_dir = Path(args.out)
    out_dir.mkdir(parents=True, exist_ok=True)
    index_path = out_dir / "index.jsonl"
    log_path = out_dir / "fetch-log.jsonl"

    laws = enumerate_laws()
    print(f"enumerated: {len(laws)} laws", flush=True)
    with index_path.open("w", encoding="utf-8") as f:
        for law in laws:
            f.write(json.dumps(law, ensure_ascii=False) + "\n")

    if args.limit:
        laws = laws[: args.limit]
    todo = []
    skipped = 0
    for law in laws:
        law_id = law["law_id"]
        if not law_id:
            continue
        if (out_dir / f"{law_id}.json").exists():
            skipped += 1
        else:
            todo.append(law)
    print(f"todo: {len(todo)} (skipped {skipped} already fetched)", flush=True)

    from concurrent.futures import ThreadPoolExecutor

    def fetch_one(law):
        law_id = law["law_id"]
        try:
            data = get_json(f"{API}/law_data/{law_id}")
        except RuntimeError as e:
            return (law_id, str(e))
        (out_dir / f"{law_id}.json").write_text(
            json.dumps(data, ensure_ascii=False), encoding="utf-8"
        )
        time.sleep(args.delay)
        return (law_id, None)

    done = failed = 0
    with log_path.open("a", encoding="utf-8") as log:
        with ThreadPoolExecutor(max_workers=max(1, args.workers)) as pool:
            for i, (law_id, error) in enumerate(pool.map(fetch_one, todo), 1):
                if error:
                    failed += 1
                    log.write(json.dumps({"law_id": law_id, "error": error}, ensure_ascii=False) + "\n")
                    log.flush()
                else:
                    done += 1
                if i % 200 == 0:
                    print(f"progress: {i}/{len(todo)} done={done} failed={failed}", flush=True)
    print(f"finished: done={done} skipped={skipped} failed={failed}", flush=True)
    return 0


if __name__ == "__main__":
    sys.exit(main())
