"""Does the bench see a wrong translation? One mistake at a time is put on purpose in translations that are right, and the comparison must say "different".

  python3 -I mutants.py COUNT SEED [PART/PARTS] [JOBS]                       circuits from fuzz.py, MISTAKES mistakes in each one
  python3 -I mutants.py COUNT SEED PART/PARTS JOBS FILE.v[,OTHER.v] TOP      COUNT mistakes in one circuit
Prints every mistake that was not seen, and in how many of STATES random states it changes something (0: the result is the same circuit, there was nothing to
see), then the totals for each kind."""
import collections
import copy
import os
import random
import re
import sys
import tempfile
import time
from concurrent.futures import ThreadPoolExecutor

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import bench  # noqa: E402
import check  # noqa: E402
import fuzz  # noqa: E402

MISTAKES = 4
STATES = 1000
OTHER = {"add": "sub", "sub": "add", "and": "or", "or": "and", "xor": "or", "eq": "ne", "ne": "eq", "ult": "ule", "ule": "ult", "ugt": "uge", "uge": "ugt", "slt": "ult", "sle": "ule", "sgt": "ugt", "sge": "uge",
         "shru": "shl", "shl": "shru", "shrs": "shru", "divu": "modu", "modu": "divu", "divs": "divu", "mods": "modu", "mul": "add"}


def mistakes(fnx):
    """[(kind, function that puts the mistake)] for all that can go wrong in a translation"""
    out = []

    def node(kind, i, *new): out.append((kind, lambda: fnx.nodi.__setitem__(i, new)))
    for i, (op, w, args, numbers) in fnx.nodi.items():
        if op in OTHER: node(f"{op} for {OTHER[op]}", i, OTHER[op], w, args, numbers)
        elif op == "const":
            for b in range(w): node("bit of a constant", i, op, w, args, [numbers[0] ^ 1 << b])
        elif op == "mux": node("sides of a mux", i, op, w, [args[0], args[2], args[1]], numbers)
        elif op == "extract" and numbers[0]: node("place of the bits", i, op, w, args, [numbers[0] - 1])
        elif op == "concat" and fnx.larghezze[args[0]] == fnx.larghezze[args[1]] and args[0] != args[1]: node("order of the bits", i, op, w, [args[1], args[0], *args[2:]], numbers)
    for i, d in fnx.regs.items():
        if not d["interno"]: out.append(("initial value", lambda d=d: d.__setitem__("init", d["init"] ^ 1)))
        same = [j for j, e in fnx.regs.items() if j != i and e["larghezza"] == d["larghezza"]]
        if same: out.append(("next value of another register", lambda d=d, j=same[0]: d.__setitem__("next", fnx.regs[j]["next"])))
        domain, gate = fnx.dom_reg[i]
        if domain != "*" and len(fnx.domini_usati()) > 1: out.append(("clock of a register", lambda i=i, d=domain, g=gate: fnx.dom_reg.__setitem__(i, (next(x for x in sorted(fnx.domini_usati()) if x != d), g))))
    for m, d in fnx.mems.items():
        if len(d["scritture"]) > 1: out.append(("order of two writes", lambda d=d: d["scritture"].reverse()))
        for k, (on, at, x) in enumerate(d["scritture"]):
            if fnx.larghezze[at] == fnx.larghezze[x]: out.append(("address for data", lambda d=d, k=k, w=(on, x, at): d["scritture"].__setitem__(k, w)))
    return out


def everything(fnx, r):
    """what a circuit gives (outputs, next values, writes) in one random state: the state only depends on r"""
    from ops import OPS
    v, words = {i: bench.random_value(r, w) for i, w in [*((i, w) for i, _, w in fnx.ingressi), *((i, d["larghezza"]) for i, d in fnx.regs.items())]}, {}
    salt = r.random()
    for i, (op, w, args, numbers) in fnx.nodi.items():
        if op == "memr":
            m, at = args[0], v[args[1]]
            v[i] = words.setdefault((m, at), bench.random_value(random.Random(f"{salt} {m} {at}"), w)) if at < fnx.mems[m]["profondita"] else 0
        else: v[i] = OPS[op][2](w, [fnx.larghezze[a] for a in args], [v[a] for a in args], numbers)
    out = [v[i] for _, i in fnx.uscite] + [(fnx.dom_reg[i], v[d["next"]], d["init"]) for i, d in fnx.regs.items()]
    for m, d in fnx.mems.items():
        now = {}
        for (on, at, x), domain in zip(d["scritture"], fnx.dom_memw[m]):
            if v[on]: now[domain, v[at]] = v[x]
        out.append(now)
    return out


def main(a):
    count, seed = int(a[0]), int(a[1]); part, parts = map(int, (a[2] if len(a) > 2 else "0/1").split("/")); start, seen, missed, nothing = time.time(), *(collections.Counter() for _ in range(3))
    given = [os.path.abspath(x) for x in a[4].split(",")] if len(a) > 4 else None
    jobs = [(s, k) for s in range(seed, seed + count) if (s - seed) % parts == part for k in range(1 if given else MISTAKES)]
    with tempfile.TemporaryDirectory(prefix="mutants_") as d, ThreadPoolExecutor(int(a[3]) if len(a) > 3 else os.cpu_count()) as pool:
        def one(job):
            s, k = job; _, name, text = (None, a[5], None) if given else fuzz.circuit(s); f = given or [os.path.join(d, f"{name}_{k}.sv")]
            if not given:
                with open(f[0], "w") as h: h.write(text)

            def spoil(fnx):
                r = random.Random(f"{s} {k}"); groups = collections.defaultdict(list)
                for kind, put in mistakes(fnx): groups[kind].append(put)
                kind = r.choice(sorted(groups)); right = copy.deepcopy(fnx); r.choice(groups[kind])()
                changed = sum(everything(right, random.Random(n)) != everything(fnx, random.Random(n)) for n in range(STATES))
                return f"{kind}: {changed}"
            return s, k, *check.apart(120, f, name, spoil=spoil)
        for s, k, outcome, text, _ in pool.map(one, jobs):
            kind, _, text = re.sub(r"^\[[^]]*\] ", "", text).partition("|")
            if not text: continue   # not translated
            kind, _, changed = kind.partition(": "); changed = int(changed)
            if outcome == "different": seen[kind] += 1
            elif changed: missed[kind] += 1; print("NOT SEEN", s, k, kind, "| it changes something in", changed, "random states of", STATES, flush=True)
            else: nothing[kind] += 1
    for kind in sorted({*seen, *missed, *nothing}): print("COUNT", kind, "| seen", seen[kind], "| not seen", missed[kind], "| nothing to see", nothing[kind])
    print("COUNT all | seen", sum(seen.values()), "| not seen", sum(missed.values()), "| nothing to see", sum(nothing.values()), f"| {time.time() - start:.0f} s")


if __name__ == "__main__": main(sys.argv[1:])
