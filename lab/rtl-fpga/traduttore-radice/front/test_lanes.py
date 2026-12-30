"""The lanes of a wide element of an array, read and put together a piece at a time (execute.element_part and execute.after), against the element made whole each time: every circuit is translated in the two ways, and the two must
give the same outputs for 2,000 ticks. The judge does the same against Verilator, but it needs seconds for each circuit, and here there are thousands.

  python3 test_lanes.py [CIRCUITS] [SEED] [GENERATOR]"""
import os
import sys
import tempfile
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.setrecursionlimit(20000)
import check  # noqa: E402
import execute  # noqa: E402
import fuzz  # noqa: E402
import netlist  # noqa: E402
import tree  # noqa: E402
import unseen  # noqa: E402


def one(seed, kind):
    _, top, text = fuzz.circuit(seed, kind); outcomes = []
    with tempfile.TemporaryDirectory(prefix="lanes_") as folder:
        path = os.path.join(folder, top + ".sv"); given = None
        with open(path, "w") as h: h.write(text)
        try: tree.verilator([path], top, folder)
        except tree.NoReference: return "no reference"
        for execute.ROW in (1 << 60, 1):   # never, always
            t = tree.load(folder, ([path], top, ()))
            try: given = given or check.periods(netlist.clocks_of(t)[0])[0]; outcomes.append(netlist.translate(t, given)[0])
            except (tree.Stop, netlist.Loop) as e: outcomes.append(f"stop: {e}")
    if any(isinstance(x, str) for x in outcomes): return "stop" if all(isinstance(x, str) for x in outcomes) else f"WRONG: only one of the two stops: {[x for x in outcomes if isinstance(x, str)][0][:200]}"
    return "same" if unseen.together(*outcomes) else "WRONG: different values"


def main(count=200, seed=1, kind="lanes"):
    start, total = time.time(), {}
    for k in range(count):
        found = one(seed + k, kind); word = found.partition(":")[0]; total[word] = total.get(word, 0) + 1
        if word == "WRONG": print("CASE", seed + k, kind, "|", found, flush=True)
    print("COUNT lanes |", kind, total, f"| {count} circuits from {seed}, wrong: {total.get('WRONG', 0)}, in {time.time() - start:.0f} s"); return bool(total.get("WRONG"))


if __name__ == "__main__": sys.exit(main(*map(int, sys.argv[1:3]), *sys.argv[3:]))
