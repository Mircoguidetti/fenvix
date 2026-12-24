"""Passes all the known circuits (casi/known.tsv) through the translator and prints those whose outcome is not the one written there.

  python3 -I known.py [PART/PARTS] [JOBS] [write]      write: puts the outcomes found in known.tsv"""
import collections
import os
import sys
import time
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import check  # noqa: E402

FOLDER = os.path.join(HERE, "..", "casi")
LIST = os.path.join(FOLDER, "known.tsv")


def one(row):
    files, top, reset, clock, defines, _ = row; paths = [os.path.abspath(os.path.join(FOLDER, f)) for f in files.split(",")]
    resets = None if not reset else [] if reset == "-" else reset.split(",")
    return check.apart(100, paths, top, resets if clock else None, clock or None, [d for d in defines.split("|") if d])


def main(a):
    part, parts = map(int, (a[0] if a else "0/1").split("/")); write = "write" in a; start, total, other = time.time(), collections.Counter(), 0
    with open(LIST) as h: lines = h.read().splitlines()
    rows = [l.split("\t") for l in lines if not l.startswith("#")]; mine = [r for k, r in enumerate(rows) if k % parts == part]
    with ThreadPoolExecutor(int(a[1]) if len(a) > 1 else os.cpu_count()) as pool:
        for r, (outcome, text, _) in zip(mine, pool.map(one, mine)):
            total[outcome] += 1
            if outcome != r[5]: other += 1; print("CASE", r[0], r[1], "|", outcome, "instead of", r[5], "|", text[:200], flush=True)
            if write: r[5] = outcome
    if write:
        with open(LIST, "w") as h: h.write("\n".join([l for l in lines if l.startswith("#")] + ["\t".join(r) for r in rows]) + "\n")
    print("COUNT known", dict(total), "| not as expected:", other, f"| {len(mine)} circuits in {time.time() - start:.0f} s")
    return 1 if other else 0


if __name__ == "__main__": sys.exit(main(sys.argv[1:]))
