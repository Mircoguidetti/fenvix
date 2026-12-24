"""Passes circuits written by others (one file, one top module) through the translator and compares each one with Verilator.

  python3 -I public.py LIST.tsv FOLDER [PART/PARTS] [JOBS]      LIST.tsv: file TAB top module (what follows is ignored)
One line per circuit: CASE file top | outcome: details | seconds; the last line, COUNT, holds the totals. The files are data: they are given to Verilator and
never run, and the ones that call the system of the computer ($fopen, $system, DPI...) are skipped."""
import collections
import os
import re
import sys
import time
from concurrent.futures import ThreadPoolExecutor

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import check  # noqa: E402

SYSTEM = re.compile(rb'`systemc_|\$(system|c(pure)?\d*\s*\(|fopen|fwrite|fdisplay|writemem|dumpfile|readmem|fread|fgets)|"DPI')
LIMIT = int(os.environ.get("LIMIT", "60"))


def one(job):
    folder, name, top = job; path = os.path.join(folder, name)
    with open(path, "rb") as h:
        if SYSTEM.search(h.read()): return name, top, "skipped", "calls the system", 0
    return name, top, *check.apart(LIMIT, [path], top)


def main(a):
    part, parts = map(int, (a[2] if len(a) > 2 else "0/1").split("/"))
    with open(a[0]) as h: rows = [l.rstrip("\n").split("\t") for l in h if l.strip() and not l.startswith("#")]
    jobs = [(a[1], r[0], r[1]) for k, r in enumerate(rows) if k % parts == part]; count, start = collections.Counter(), time.time()
    with ThreadPoolExecutor(int(a[3]) if len(a) > 3 else os.cpu_count()) as pool:
        for name, top, outcome, text, seconds in pool.map(one, jobs):
            count[outcome] += 1; count["same, with values that Verilator does not define"] += outcome == "same" and "does not define" in text; print("CASE", name, top, "|", f"{outcome}: {text[:300]}", f"| {seconds}s", flush=True)
    print("COUNT", {k: n for k, n in count.items() if n}, f"| {len(jobs)} circuits in {time.time() - start:.0f} s")
    return 1 if count["different"] or count["broken"] else 0


if __name__ == "__main__": sys.exit(main(sys.argv[1:]))
