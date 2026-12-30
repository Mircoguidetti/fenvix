"""Does the judge see a mistake put on purpose in circuits that nobody has made for it? One node of the translation is made wrong (a comparison always 0 or always 1, or put wrong at its limit; an addition that is a subtraction; a
choice with its sides exchanged; one bit of a number; a carry that stops halfway), or the order of two choices or of two writes is turned, and the judge must see a difference. When it does not, another way of asking the solver
(`apart`: the right circuit against the wrong one, without Verilator) says if they are the same circuit, or shows a state where they are not. The judge may miss it only where it says so: NOT PROVED.
`blind.py` has chosen shapes, `mutants.py` other mistakes, on circuits made by chance.

  python3 -I unseen.py COUNT SEED [PART/PARTS] [JOBS]          COUNT of the known circuits (casi/known.tsv), chosen by the seed
  python3 -I unseen.py FILE.sv:TOP...
Prints the mistakes that nobody has seen and that the judge has not declared, with a state where they change something."""
import collections
import copy
import os
import random
import re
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
from netlist import calendario  # noqa: E402
import proof  # noqa: E402
import solver  # noqa: E402
import tree  # noqa: E402
from solver import Kind, bitwuzla  # noqa: E402
from known import FOLDER, LIST  # noqa: E402

LIMIT = {"ult": "ule", "ule": "ult", "ugt": "uge", "uge": "ugt", "slt": "sle", "sle": "slt", "sgt": "sge", "sge": "sgt"}
MOST, SECONDS = 24, 240   # mistakes in one circuit, seconds for it
WALK = 2000; NEVER = f"not seen, and no difference in {WALK} ticks from the beginning"


def with_node(fnx, i, new, *more):
    """a copy of the circuit where the node i is another one; more: the nodes that this one needs, [(number, width, node)]"""
    wrong = copy.deepcopy(fnx); wrong.larghezze.update({n: w for n, w, _ in more}); wrong.nodi = {k: x for n, y in wrong.nodi.items() for k, x in ((*((m, z) for m, _, z in more), (i, new)) if n == i else ((n, y),))}; return wrong


def mistakes(fnx, limits):
    """[(what is wrong, function that makes the wrong circuit)]. Not in the comparisons made only from the place in the pattern of the clocks: most of what the solver would say about them never happens"""
    out, last = [], max((k for k in fnx.larghezze if isinstance(k, int)), default=0) + 1_000_000; free = range(last, last + 8)   # far from the numbers that Netlist.asked gives

    def add(text, i, new, *more): out.append((f"{text} in node {i}", lambda: with_node(fnx, i, new, *more)))
    for i, (op, w, args, numbers) in fnx.nodi.items():
        if op == "const" or limits.depends([i]) in (0, solver.PHASE): continue
        if op in bench.COMPARISONS:
            for k in (0, 1): add(f"{op} always {k}", i, ("const", 1, [], [k]))
            if op in LIMIT: add(f"{op} as {LIMIT[op]}", i, (LIMIT[op], w, args, numbers))
        if op in ("add", "sub"):
            add(f"{op} the other way", i, ("sub" if op == "add" else "add", w, args, numbers)); half = w // 2
            if w > 3: add("a carry that stops halfway", i, ("concat", w, [free[4], free[5]], []), *((free[2 * k + j], n, ("extract", n, [a], [low])) for k, (low, n) in enumerate(((half, w - half), (0, half))) for j, a in enumerate(args)), *((free[4 + k], n, (op, n, [free[2 * k], free[2 * k + 1]], numbers)) for k, n in enumerate((w - half, half))))
        if op == "mux":
            add("the two sides exchanged", i, (op, w, [args[0], args[2], args[1]], numbers))
            for side in (1, 2):   # the condition inside wins over the one outside
                inside = fnx.nodi.get(args[side])
                if inside and inside[0] == "mux" and inside[2][0] != args[0]: d, p, q = inside[2]; rest = [*args]; rest[side] = q; add(f"who wins between {args[0]} and {d}", i, ("mux", w, [d, p, free[0]], []), (free[0], w, ("mux", w, rest, [])))
        if op in ("and", "or") and w == 1: add(f"{op} without one of the two", i, ("and", 1, [args[0], args[0]], []))
        if op in ("concat", "extract", "xor", "and", "or") and w > 1: add("one bit turned", i, ("xor", w, [free[0], free[1]], []), (free[0], w, (op, w, args, numbers)), (free[1], w, ("const", w, [], [1 << i % w])))
    for m, d in fnx.mems.items():
        for k in range(len(d["scritture"]) - 1):
            def turned(m=m, k=k):
                wrong = copy.deepcopy(fnx)
                for x in (wrong.mems[m]["scritture"], wrong.dom_memw[m]): x[k], x[k + 1] = x[k + 1], x[k]
                return wrong
            out.append((f"the writes {k} and {k + 1} of the memory {m} exchanged", turned))
    return out


def apart(net, one, other, clocks, hidden=(), most=200_000):
    """a state at rest where two circuits with the same inputs, registers and memories give something different ({input or register: value} as text), None if there is none, "" after so many steps without an answer. Nothing of Verilator is
    asked: this is what the judge is checked with. hidden: the registers that nobody compares: what they are worth counts only for what it gives in the next tick"""
    used = one.domini_usati(); levels = lambda t: {n: int(t >= f and (t - f) // (p // 2) % 2 == 0) for n, (p, f) in clocks.items()}; answer = None   # noqa: E731
    whole, turns = calendario.tick_attivi(one.clocks, used) if used else (1, [(0, ())])

    def fixed(t):
        """what follows from the time alone just before the tick t: ({input: value}, {register: value})"""
        before = levels(t + whole - 1) if used else {}
        return {i: before[n] for i, n, _ in one.ingressi if n in before}, {r: net.rest(net.g.nodes[i][3][0], before, t) for i, r in net.added_ids.items() if used and net.g.nodes[i][0] == "level"}
    names = {n for n, _ in other.uscite if not n.startswith("view~")}   # view~: what the bench compares of a variable that is not a register, worked out once more
    for k, (t, edges) in enumerate(turns):
        m = bitwuzla.TermManager(); find, count, different = solver.new_solver(m), [0], []; number = lambda i, x: m.mk_bv_value(m.mk_bv_sort(one.larghezze[i]), x)   # noqa: E731

        def enough(count=count): count[0] += 1; return count[0] > most

        def entering(given, tick): return {i: number(i, given[i]) if i in given else m.mk_const(m.mk_bv_sort(w), f"{n}{tick}") for i, n, w in one.ingressi}

        def differ(x, y): different.append(m.mk_term(Kind.DISTINCT, [x, y]))
        find.configure_terminator(enough); sides = [proof.Ours(net, x, m) for x in (one, other)]; memories = sides[0].words(); wide = sides[1].words()
        if any(memories[j].sort() != wide[j].sort() for j in memories): return ""
        begin, past = turns[k - 1]; levels_, state = fixed(begin); first = {i: number(i, state[i]) if i in state else m.mk_const(m.mk_bv_sort(d["larghezza"]), f"r{i}") for i, d in one.regs.items()}; given = entering(levels_, "~was")
        term = sides[0].tick(given, first, memories); rules = [m.mk_term(Kind.EQUAL, [term(x), term(y)]) for x, y in net.rests.items()]
        if used: first, memories = sides[0].after(term, first, {*past, "*"}); given = entering(fixed(t)[0], "")   # the right circuit has done the tick before: a latch that is open holds what enters
        now = [(first, memories)] * 2
        for tick in range(2 if hidden else 1):
            when, active = turns[(k + tick) % len(turns)]; given_ = entering(fixed(when)[0], "~next") if tick else given; terms = [side.tick(given_, *held) for side, held in zip(sides, now)]
            for (n, x), (_, y) in zip(*([z for z in side.uscite if z[0] in names] for side in (one, other))): differ(terms[0](x), terms[1](y))
            now = [side.after(term, held[0], {*active, "*"}) for side, term, held in zip(sides, terms, now)]
            for i in one.regs:
                if i not in hidden: differ(now[0][0][i], now[1][0][i])
            for j, d in one.mems.items():   # a word may be written again with what it holds: what counts is what is there afterwards
                at = m.mk_const(memories[j].sort().array_index(), f"any{tick}"); w = at.sort().bv_size(); inside = m.mk_term(Kind.BV_ULT, [sides[0].wider(at, w + 32), m.mk_bv_value(m.mk_bv_sort(w + 32), d["profondita"])])
                different.append(m.mk_term(Kind.AND, [inside, m.mk_term(Kind.DISTINCT, [m.mk_term(Kind.ARRAY_SELECT, [x[1][j], at]) for x in now])]))
        if not different: continue
        result = find.check_sat(m.mk_term(Kind.OR, different) if len(different) > 1 else different[0], *rules)
        if result == bitwuzla.Result.SAT: return ", ".join([f"turn {k}", *(f"{n} = {find.get_value(given[i]).value(16)}" for i, n, _ in one.ingressi), *(f"{one.regs[i]['nome']} = {find.get_value(x).value(16)}" for i, x in first.items())])
        if result != bitwuzla.Result.UNSAT: answer = ""
    return answer


def together(one, other):
    """the two circuits, from their beginning, give the same outputs for WALK ticks. A state where they differ, that `apart` has found, may be one where the circuit never goes; but it may also be one that takes millions of ticks"""
    r, now, same = random.Random(0), {}, {n for n, _ in one.uscite if not n.startswith("view~")} & {n for n, _ in other.uscite}; run = [bench.Version2(x, False).i if x.domini_usati() else None for x in (one, other)]; free = [(n, w) for _, n, w in one.ingressi if n not in one.clocks]
    resets = {n for n, w in free if w == 1 and re.search("rst|reset|clr|clear", n.lower())}
    for tick in range(WALK):
        out, times = [], [i.tick_reale() for i in run if i]; t = min(times, default=0)
        for n, w in free if not times or max(times) == t else ():   # the inputs change before an edge that both of them follow
            if n not in now or r.random() < 0.3: now[n] = bench.random_value(r, w)
            if n in resets and WALK // 4 <= tick < WALK * 3 // 4: now[n] = int(tick < WALK // 2)   # off for a while, whichever way it works: a reset that comes by chance every few ticks would never let the circuit go on
        for i, x in zip(run, (one, other)):
            if i:
                i.imposta({n: y for n, y in now.items() if n in i.ingr_nome}); out.append(i.valuta())
                if i.tick_reale() == t: i.fronte()   # one of the two may have nothing to do on this edge
            else: out.append(bench.combinational(x, {**{n: 0 for _, n, _ in x.ingressi}, **now}))
        if any(out[0][n] != out[1][n] for n in same): return False
    return bool(now) or not free   # one follows only one edge of the clock and the other only the other one: the inputs have never moved, and nobody can say that the two are the same


def forgotten(files, top, folder, t, given, resets):
    """a translation that has lost what the circuit does with the level of a clock, and with that also the edge where it would be seen: what the judge says. None if the circuit does nothing with it"""
    right, asked = netlist.Netlist.follows_level, []; made = [netlist.translate(t, given, lambda: tree.divisions(files, top), False, True)[0]]; netlist.Netlist.follows_level = lambda net: asked.append(right(net))
    try: found, text, *_ = check.compared(files, top, (), folder, t, given, resets, check.TICKS, check.RUNS, None, 1); made.append(netlist.translate(t, given, lambda: tree.divisions(files, top), False, True)[0])
    except (tree.Stop, netlist.Loop): return "stop" if any(asked) else None
    finally: netlist.Netlist.follows_level = right
    return None if not any(asked) else "declared" if found == "same" and "NOT PROVED" in text else NEVER if found == "same" and together(*made) else found


def one(row):
    """(the row, outcome, {what: how many}, [text of a mistake that nobody has seen])"""
    files, top, clock = row; folder = tempfile.mkdtemp(prefix="unseen_"); count, bad = collections.Counter(), []; signal.signal(signal.SIGALRM, late); signal.alarm(SECONDS)
    try:
        tree.verilator(files, top, folder); t = tree.load(folder, (files, top, ())); found, resets = netlist.clocks_of(t); given = check.clocks(clock) if clock else check.periods(found)[0]
        fnx, net = netlist.translate(t, given, lambda: tree.divisions(files, top), False, True); limits = solver.Limits(net, net.asked(fnx), False); resets_ = resets; resets = {net.port(n) for n in resets or ()}
        ref = bench.Reference(folder, net, fnx, {net.port(n): x for n, x in given.items()}, check.CACHE, limits); runs = [(bench.LIMITS, True, False), *check.RUNS]

        def seen(fx, seed, scatter, lowered): return bool(bench.compare(ref, net, fx, seed, check.TICKS, resets, scatter and not ref.hidden, lowered))

        def judged(fx):
            """(does the judge see a difference, what the proof says): with what check.py prepares for a translation, so that also the limits are those of the wrong circuit. They take the longest: only if nothing is seen without them"""
            net.wide = None; asked = net.asked(fx); p = proof.Proof(net, fx, folder, ref.clocks); ref.aims = bench.Aims(asked)
            for asks, runs_ in ((False, runs[:1]), (True, runs)):
                ref.limits = solver.Limits(net, asked, asks); ref.limits.prove(p)
                if (asks or p.scenes) and any(seen(fx, *x) for x in runs_): return True, p
            return False, p
        if judged(fnx)[0]: return row, "already different", count, bad
        hidden = set(fnx.regs) - {i for x, i in net.state_ids.items() if x in ref.registers and x not in net.views}   # what the bench sees of a register only through a wire (mixed.py: some of its bits are never read), the latches that Verilator does not show, and what the translator has added
        jobs = mistakes(fnx, limits)
        for text, make in random.Random(top).sample(jobs, MOST) if len(jobs) > MOST else jobs:
            wrong = make(); found, p = judged(wrong)
            if found: count["seen"] += 1; continue
            net.wide = None; wide = net.asked(fnx); state = apart(net, wide, wrong, ref.clocks, hidden); told = p.reason or p.differ or p.open
            what = "the same circuit" if state is None and (not hidden or apart(net, wide, wrong, ref.clocks) is None) else "only in a register that nobody can see" if state is None else "not worked out" if not state else "not seen, and the judge says that it is not proved" if told else NEVER if together(wide, wrong) else "NOT SEEN"; count[what] += 1
            if what in ("NOT SEEN", NEVER): bad.append((what, f"{text} | {state}"[:400]))
        answer = forgotten(files, top, folder, t, given, resets_)
        if answer: count["NOT SEEN" if answer == "same" else answer if answer == NEVER else "seen"] += 1; bad += [("NOT SEEN" if answer == "same" else answer, "the level of a clock is forgotten")] * (answer in ("same", NEVER))
        return row, "tried", count, bad
    except (tree.Stop, tree.NoReference, netlist.Loop, RecursionError) as e: return row, "not translated", count, [str(e)[:80]]
    except TimeoutError: return row, "tried in part" if count else "slow", count, bad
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
            if outcome.startswith("tried"): missed += sum(what == "NOT SEEN" for what, _ in bad); [print(what, os.path.relpath(files[0], FOLDER), top, "|", x, flush=True) for what, x in bad]
            if outcome in ("broken", "already different"): print(outcome.upper(), os.path.relpath(files[0], FOLDER), top, *bad, flush=True)
    print("COUNT unseen |", len(rows), "circuits", dict(outcomes), "| mistakes", dict(total), f"| {time.time() - start:.0f} s"); return bool(missed or outcomes["broken"])


if __name__ == "__main__": sys.exit(main(sys.argv[1:]))
