"""Does the judge see a mistake in every comparison of circuits that nobody has made for it? Each comparison of the translation is taken away (always 0, always 1) or put wrong at its limit, and the judge must see a
difference. When it does not, the solver says if the circuit with the mistake is the same circuit, or shows a state where it is not. A comparison that the judge counts as NOT TRIED may be missed: what may not happen is that it
says nothing. `blind.py` has chosen shapes, `mutants.py` other mistakes, on circuits made by chance.

  python3 -I unseen.py COUNT SEED [PART/PARTS] [JOBS]          COUNT of the known circuits (casi/known.tsv), chosen by the seed
  python3 -I unseen.py FILE.sv:TOP...
Prints the mistakes that nobody has seen and that the judge has not declared, with a state where they change something."""
import collections
import copy
import os
import random
import shutil
import signal
import sys
import tempfile
import time
from concurrent.futures import ProcessPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
sys.setrecursionlimit(20000)
import bench  # noqa: E402
import check  # noqa: E402
import netlist  # noqa: E402
import solver  # noqa: E402
import tree  # noqa: E402
from known import FOLDER, LIST  # noqa: E402

LIMIT = {"ult": "ule", "ule": "ult", "ugt": "uge", "uge": "ugt", "slt": "sle", "sle": "slt", "sgt": "sge", "sge": "sgt"}
ORDERS = 15         # choices whose order is turned in one circuit
MOST, SECONDS = 60, 300   # mistakes in one circuit, seconds for it


def mistakes(fnx, limits):
    """[(node, what is put in its place)]. Not the comparisons made only from the place in the pattern of the clocks: most of what the solver would say about them never happens"""
    out = []
    for i, (op, w, args, numbers) in fnx.nodi.items():
        if op in bench.COMPARISONS and limits.depends([i]) not in (0, solver.PHASE): out += [(i, ("const", 1, [], [k])) for k in (0, 1)] + ([(i, (LIMIT[op], w, args, numbers))] if op in LIMIT else [])
    return out


def swapped(fnx):
    """[(node, a condition, the one inside, a copy of the circuit where the second one wins when both are so)]"""
    out = []
    for i, (op, w, args, _) in fnx.nodi.items():
        for side in (1, 2) if op == "mux" else ():
            inside = fnx.nodi.get(args[side])
            if not inside or inside[0] != "mux" or inside[2][0] == args[0]: continue
            wrong = copy.deepcopy(fnx); new, (d, p, q) = max(k for k in fnx.larghezze if isinstance(k, int)) + 1, inside[2]; rest = [*args]; rest[side] = q; wrong.larghezze[new] = w
            wrong.nodi = {k: x for n, y in wrong.nodi.items() for k, x in (((new, ("mux", w, rest, [])), (i, ("mux", w, [d, p, new], []))) if n == i else ((n, y),))}; out.append((i, args[0], d, wrong))
    return out


def one(row):
    """(the row, outcome, {what: how many}, [text of a mistake that nobody has seen])"""
    files, top, clock = row; folder = tempfile.mkdtemp(prefix="unseen_"); count, bad = collections.Counter(), []; signal.signal(signal.SIGALRM, late); signal.alarm(SECONDS)
    try:
        tree.verilator(files, top, folder); t = tree.load(folder, (files, top, ())); found, resets = netlist.clocks_of(t); given = check.clocks(clock) if clock else check.periods(found)[0]
        fnx, net = netlist.translate(t, given, lambda: tree.divisions(files, top), False, True); limits = solver.Limits(net, wide := net.asked(fnx)); resets = {net.port(n) for n in resets or ()}
        ref = bench.Reference(folder, net, fnx, {net.port(n): x for n, x in given.items()}, check.CACHE, limits); runs = [(bench.LIMITS, True, False), *check.RUNS]

        def seen(fx): return any(bench.compare(ref, net, fx, seed, check.TICKS, resets, scatter and not ref.hidden, lowered) for seed, scatter, lowered in runs)
        if seen(fnx): return row, "already different", count, bad
        hidden = set(fnx.regs) - {i for x, i in net.state_ids.items() if x in ref.registers}   # the latches that Verilator does not show, and what the translator has added
        jobs, said = mistakes(fnx, limits), {limits.goals[k][2] for k in limits.open}   # said: the comparisons where the judge itself counts something as NOT TRIED
        if len(limits.goals) >= solver.GOALS: said |= {i for i, _ in jobs}   # "and others NOT TRIED": nobody knows which ones
        for i, new in random.Random(top).sample(jobs, MOST) if len(jobs) > MOST else jobs:
            wrong = copy.deepcopy(fnx); wrong.nodi[i] = new
            if seen(wrong): count["seen"] += 1; continue
            state = solver.apart(net, wide, wrong, hidden); what = "the same circuit" if state is None and (not hidden or solver.apart(net, wide, wrong) is None) else "only in a register that nobody can see" if state is None else "not worked out" if not state else "not seen, and the judge says that it has not tried it" if i in said else "NOT SEEN"; count[what] += 1
            if what == "NOT SEEN": bad.append(f"{fnx.nodi[i][0]} as {new[0]} {new[3] or ''} in node {i} | {state}"[:400])
        for i, c, d, wrong in random.Random(top).sample(turned, ORDERS) if len(turned := swapped(fnx)) > ORDERS else turned:   # here what the judge has to try comes from the wrong circuit, as it would
            asked = net.asked(wrong); ref.limits, ref.aims = solver.Limits(net, asked), bench.Aims(asked)
            if seen(wrong): count["order seen"] += 1; continue
            open_ = {n for k in ref.limits.open for n in ref.limits.nodes((ref.limits.goals[k][1],))}; state = solver.apart(net, wide, wrong, hidden)
            what = "the same circuit" if state is None else "not worked out" if not state else "not seen, and the judge says that it has not tried it" if {c, d} & open_ or len(ref.limits.goals) >= solver.GOALS else "NOT SEEN"; count[what] += 1
            if what == "NOT SEEN": bad.append(f"who wins between {c} and {d} in node {i} | {state}"[:400])
        return row, "tried", count, bad
    except (tree.Stop, tree.NoReference, netlist.Loop, RecursionError) as e: return row, "not translated", count, [str(e)[:80]]
    except TimeoutError: return row, "slow", count, bad
    except Exception as e: return row, "broken", count, [repr(e)[:200]]
    finally: signal.alarm(0); shutil.rmtree(folder, ignore_errors=True)


def late(*_): raise TimeoutError


def quiet():
    """what the C++ of the circuit prints"""
    nothing = os.open(os.devnull, os.O_WRONLY); os.dup2(nothing, 1); os.dup2(nothing, 2)


def main(a):
    start, total, outcomes, missed = time.time(), collections.Counter(), collections.Counter(), 0; part, parts, jobs = 0, 1, os.cpu_count()
    if ":" in a[0]: rows = [([os.path.abspath(f)], top, "") for f, _, top in (x.partition(":") for x in a)]
    else:
        if len(a) > 2: part, parts = map(int, a[2].split("/"))
        if len(a) > 3: jobs = int(a[3])
        with open(LIST) as h: known = [x.split("\t") for x in h.read().splitlines() if x[0] != "#"]
        known = [x for x in known if x[5] == "same" and not x[4]]; rows = [([os.path.join(FOLDER, f) for f in x[0].split(",")], x[1], x[3]) for x in random.Random(int(a[1])).sample(known, int(a[0]))][part::parts]
    with ProcessPoolExecutor(jobs, initializer=quiet, max_tasks_per_child=1) as pool:
        for (files, top, _), outcome, count, bad in pool.map(one, rows):
            total += count; outcomes[outcome] += 1
            if outcome == "tried": missed += len(bad); [print("NOT SEEN", os.path.relpath(files[0], FOLDER), top, "|", x, flush=True) for x in bad]
            if outcome in ("slow", "broken"): print(outcome.upper(), os.path.relpath(files[0], FOLDER), top, *bad, flush=True)
    print("COUNT unseen |", len(rows), "circuits", dict(outcomes), "| mistakes", dict(total), f"| {time.time() - start:.0f} s"); return bool(missed or outcomes["broken"])


if __name__ == "__main__": sys.exit(main(sys.argv[1:]))
