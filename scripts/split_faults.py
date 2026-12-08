"""results/faults.csv を 16,000 行ごとの分割 CSV へ再生成する。"""
from __future__ import annotations

import argparse
from pathlib import Path

CHUNK = 16_000


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--input", default="results/faults.csv")
    ap.add_argument("--out-dir", default="results/faults")
    args = ap.parse_args()
    source = Path(args.input)
    out_dir = Path(args.out_dir)
    out_dir.mkdir(parents=True, exist_ok=True)
    lines = source.read_text(encoding="utf-8").splitlines(keepends=True)
    if not lines:
        raise SystemExit(f"empty input: {source}")
    header, rows = lines[0], lines[1:]
    expected = (len(rows) + CHUNK - 1) // CHUNK
    for index in range(expected):
        part = rows[index * CHUNK:(index + 1) * CHUNK]
        path = out_dir / f"faults-{index:03d}.csv"
        with path.open("w", encoding="utf-8", newline="") as file:
            file.write(header)
            file.writelines(part)
    removed = []
    for path in sorted(out_dir.glob("faults-*.csv")):
        number = int(path.stem.rsplit("-", 1)[1])
        if number >= expected:
            path.unlink()
            removed.append(path.name)
    print(f"rows={len(rows)} files={expected} removed={len(removed)}")
    if removed:
        print("removed: " + ",".join(removed))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
