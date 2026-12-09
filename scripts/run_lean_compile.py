"""lean/full/*.lean を並列にコンパイルし、成否を lean/full-status/ に記録する。

再開可能: <law_id>.ok があるファイルは飛ばす。.fail は再試行する。
進捗は lean/full-status/progress.json に随時書く。

使い方:
  python3 scripts/run_lean_compile.py [--jobs 2] [--timeout 1800] [--ids FILE]
"""
from __future__ import annotations

import argparse
import json
import os
import subprocess
import sys
import time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
LEAN_DIR = ROOT / "lean" / "full"
STATUS = ROOT / "lean" / "full-status"
ELAN = Path.home() / ".elan" / "bin" / "elan"
TOOLCHAIN = "leanprover/lean4:v4.33.1"


def compile_one(path: Path, timeout: int) -> dict:
    law_id = path.stem
    ok_marker = STATUS / f"{law_id}.ok"
    if ok_marker.exists():
        return {"law_id": law_id, "skipped": True}
    started = time.time()
    env = dict(os.environ)
    env["PATH"] = str(ELAN.parent) + os.pathsep + env.get("PATH", "")
    try:
        proc = subprocess.run(
            [str(ELAN), "run", TOOLCHAIN, "lean", str(path)],
            capture_output=True, text=True, timeout=timeout, env=env,
        )
        elapsed = time.time() - started
        if proc.returncode == 0:
            ok_marker.write_text(f"{elapsed:.1f}\n", encoding="utf-8")
            fail = STATUS / f"{law_id}.fail"
            if fail.exists():
                fail.unlink()
            return {"law_id": law_id, "ok": True, "sec": elapsed}
        (STATUS / f"{law_id}.fail").write_text(
            f"rc={proc.returncode} sec={elapsed:.1f}\n"
            + ((proc.stdout or "")[-3000:] + (proc.stderr or "")[-1000:]),
            encoding="utf-8",
        )
        return {"law_id": law_id, "ok": False, "sec": elapsed}
    except subprocess.TimeoutExpired:
        elapsed = time.time() - started
        (STATUS / f"{law_id}.fail").write_text(f"timeout sec={elapsed:.1f}\n", encoding="utf-8")
        return {"law_id": law_id, "ok": False, "sec": elapsed, "timeout": True}


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--jobs", type=int, default=2)
    ap.add_argument("--timeout", type=int, default=1800)
    ap.add_argument("--ids", default=None)
    args = ap.parse_args()

    STATUS.mkdir(parents=True, exist_ok=True)
    if args.ids:
        wanted = set(Path(args.ids).read_text(encoding="utf-8").split())
        files = [LEAN_DIR / f"{i}.lean" for i in sorted(wanted)]
    else:
        files = sorted(LEAN_DIR.glob("*.lean"))
    total = len(files)
    done = ok = fail = skipped = 0
    started = time.time()
    with ThreadPoolExecutor(max_workers=args.jobs) as ex:
        futures = [ex.submit(compile_one, f, args.timeout) for f in files]
        for fut in futures:
            result = fut.result()
            done += 1
            if result.get("skipped"):
                skipped += 1
            elif result.get("ok"):
                ok += 1
            else:
                fail += 1
            if done % 25 == 0 or done == total:
                progress = {
                    "total": total, "done": done, "ok": ok, "fail": fail,
                    "skipped": skipped, "elapsed_sec": round(time.time() - started),
                    "updated": time.strftime("%Y-%m-%dT%H:%M:%S%z"),
                }
                (STATUS / "progress.json").write_text(
                    json.dumps(progress, ensure_ascii=False), encoding="utf-8"
                )
                print(f"compile progress: {done}/{total} ok={ok} fail={fail} skip={skipped}", flush=True)
    print(f"compile done: total={total} ok={ok} fail={fail} skipped={skipped}", flush=True)
    return 0


if __name__ == "__main__":
    sys.exit(main())
