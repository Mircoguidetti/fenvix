"""Passes all the known circuits (casi/known.tsv) through the translator and prints those whose outcome is not the one written there.

  python3 -I known.py [PART/PARTS] [JOBS] [write]      write: puts the outcomes found in known.tsv
An outcome written there can be "same or two answers": the model with -O0 reads memory that nobody wrote, as the note says, and what is there changes with the length of the path."""
import collections
import os
import subprocess
import sys
import time
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import by_hand  # noqa: E402
import check  # noqa: E402

FOLDER = os.path.join(HERE, "..", "casi")
LIST = os.path.join(FOLDER, "known.tsv")


def one(row):
    files, top, reset, clock, defines, expected = row; paths = [os.path.abspath(os.path.join(FOLDER, f)) for f in files.split(",")]
    resets = None if not reset else [] if reset == "-" else reset.split(",")
    found = check.apart(100, paths, top, resets if clock else None, clock or None, [d for d in defines.split("|") if d])
    if expected == "written over":   # Verilator writes past the end of a wide vector, over its other variables: the witness is a copy of its library that does not. The note has to be there all the same
        if "where Verilator writes over its other variables" not in found[1]: return "written over, without a note", *found[1:]
        done = subprocess.run([sys.executable, "-I", os.path.join(HERE, "guarded.py"), f"{paths[0]}:{top}"], capture_output=True, text=True, timeout=600)
        return ("different also when Verilator does not write over its variables", (done.stdout or done.stderr[-300:]).strip(), found[2]) if done.returncode else (expected, *found[1:])
    if found[0] != "no witness": return found
    if files not in by_hand.CASES:   # another simulator says if our value is right
        asked = subprocess.run([sys.executable, "-I", os.path.join(HERE, "witness.py"), paths[0], top, clock or "-", found[1].rpartition("NOBODY SAYS ")[2].replace(", ", ",")], capture_output=True, text=True, timeout=600) if os.environ.get("ICARUS") and len(paths) == 1 else None
        if asked and not asked.returncode: return found
        return "no witness, and nobody has worked it out by hand", f"{(asked.stdout or asked.stderr[-200:]).strip()} | {found[1]}" if asked else found[1], found[2]
    done = subprocess.run([sys.executable, "-I", os.path.join(HERE, "by_hand.py"), files], capture_output=True, text=True, timeout=300)   # no model of Verilator can say if our value is still the right one
    return found if not done.returncode else ("different from what was worked out by hand", (done.stdout or done.stderr[-300:]).strip(), found[2])


def main(a):
    part, parts = map(int, (a[0] if a else "0/1").split("/")); write = "write" in a; start, total, other = time.time(), collections.Counter(), 0
    with open(LIST) as h: lines = h.read().splitlines()
    rows = [l.split("\t") for l in lines if not l.startswith("#")]; mine = [r for k, r in enumerate(rows) if k % parts == part]
    with ThreadPoolExecutor(int(a[1]) if len(a) > 1 else os.cpu_count()) as pool:
        for r, (outcome, text, _) in zip(mine, pool.map(one, mine)):
            total[outcome] += 1
            if outcome not in r[5].split(" or "): other += 1; print("CASE", r[0], r[1], "|", outcome, "instead of", r[5], "|", text[:200], flush=True)
            if write and outcome not in r[5].split(" or "): r[5] = outcome
    if write:
        with open(LIST, "w") as h: h.write("\n".join([l for l in lines if l.startswith("#")] + ["\t".join(r) for r in rows]) + "\n")
    print("COUNT known", dict(total), "| not as expected:", other, f"| {len(mine)} circuits in {time.time() - start:.0f} s")
    return 1 if other else 0


if __name__ == "__main__": sys.exit(main(sys.argv[1:]))
