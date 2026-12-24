"""What the systematic searches share (shapes.py, bit_trees.py, case_sets.py): many small pieces in a circuit, tried again one by one when the circuit is not plainly equal.

Options: [-j PROCESSES] [-g GROUP,...] [-s SECONDS] [-p PART/PARTS] [-hold or -Os or -wrap] [-o TABLE]
-s stops after so many seconds, -p takes a part of the circuits, -hold and -Os change the judge (see run.py),
-wrap puts every circuit inside another module (see wrapped.py), -o writes a line for each group in TABLE.
Only the pieces that are neither equal nor "two answers" are printed: in the second case the translator does warn."""
import argparse
import concurrent.futures
import os
import sys
import time

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import run  # noqa: E402

OUTCOMES = [o for o, _ in run.OUTCOMES] + ["slow", "broken"]
WRAP = False
SAID = {"two answers", "stopped", "no reference"}   # somebody has warned


def check(search, name, text, reset, clock):
    folder = os.path.join(run.OUT, search); os.makedirs(folder, exist_ok=True); path = os.path.join(folder, name + ".sv")
    with open(path, "w") as h: h.write(text)
    if not WRAP: return run.judge((search, name, reset, clock, path))[5:]
    import wrapped
    case, why = wrapped.wrap((search, name, reset, clock, path), False)
    return run.judge(case)[5:] if case else (why[0] if why[0] in OUTCOMES else "broken", why[1])


def job(search, circuit, reset, clock, group, number, some, end):
    if time.time() > end: return None
    name = f"{search}_{group}_{number}"; outcome, line = check(search, name, circuit(name, group, some), reset, clock)
    if outcome == "equal" and "NOTE" not in line: return [(x, "equal", "") for x in some]
    out = [(x, *check(search, f"{name}_{k}", circuit(f"{name}_{k}", group, [x]), reset, clock)) for k, x in enumerate(some)]
    if outcome not in {o for _, o, _ in out} | {"equal"}: out.append(("pack", outcome, line))   # no piece does it alone: the pack is the circuit to look at
    return out


def main(search, groups, pieces, circuit, size, show=str, resets=(), clocks=None):
    """groups: the names of the groups; pieces(group): all its pieces; circuit(top, group, pieces): the text; size: how many pieces in a circuit; resets: the groups with a reset r; clocks: {group: its clocks} if not clk=2"""
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter); ap.add_argument("-j", type=int, default=4); ap.add_argument("-g", default=",".join(map(str, groups)))
    ap.add_argument("-s", type=float, default=1e9); ap.add_argument("-p", default="0/1"); ap.add_argument("-hold", action="store_true"); ap.add_argument("-Os", action="store_true"); ap.add_argument("-wrap", action="store_true"); ap.add_argument("-o"); o = ap.parse_args()
    global WRAP
    WRAP = o.wrap; judge = "-hold" if o.hold else "-Os" if o.Os else ""; end = time.time() + o.s; part, parts = map(int, o.p.split("/")); lines = []; known = {str(g): g for g in groups}
    run.ready()
    if judge: run.other_judge(judge)
    with concurrent.futures.ThreadPoolExecutor(o.j) as pool:
        for g in (known[x] for x in o.g.split(",")):
            every = list(pieces(g)); n = (len(every) + size - 1) // size; packs = {k: every[k::n] for k in range(n) if k % parts == part}   # neighbours are alike: they go to different circuits
            score, missed = {}, 0
            for f in concurrent.futures.as_completed([pool.submit(job, search, circuit, "r" if g in resets else "-", (clocks or {}).get(g, "clk=2"), g, k, p, end) for k, p in packs.items()]):
                if f.result() is None: missed += 1; continue
                for x, outcome, line in f.result():
                    if x != "pack" or outcome not in SAID: score[outcome] = score.get(outcome, 0) + 1   # a whole circuit is not one more piece: it counts only when nobody warns
                    if outcome not in ("equal", "two answers"): print(f"{g}\t{x if x == 'pack' else show(x)}\t{outcome}\t{line[:300]}", flush=True)
            print("#", g, f"pieces={len(every)}", " ".join(f"{k}={v}" for k, v in sorted(score.items())), f"circuits not tried={missed}", flush=True)
            lines.append("\t".join([str(g), judge + "-wrap" * WRAP or "normal", o.p, *(str(score.get(k, 0)) for k in OUTCOMES), str(missed)]))
            if o.o:
                head = "\t".join(["group", "judge", "part", *OUTCOMES, "circuits not tried"]); old = []
                if os.path.exists(o.o):
                    with open(o.o) as h: old = [l for l in h.read().split("\n")[1:] if l and l.split("\t")[:3] != lines[-1].split("\t")[:3]]   # a group that is done again takes the place of its line
                with open(o.o, "w") as h: h.write("\n".join([head, *old, lines[-1], ""]))
