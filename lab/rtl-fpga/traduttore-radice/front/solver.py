"""What a circuit has to receive for each of its comparisons to be at its limit, and for each of its choices to go both ways, worked out by a solver (Bitwuzla 0.11.1) instead of by rules: `bench.Aims` follows
the calculations backwards with a rule for each kind, and what has no rule (`x * x == K`, `a + b + c > K`, two conditions on the same signal, a clock taken from the bit 23 of a counter) was never tried, in silence.
Here each question is either answered, or proven impossible, or counted as not tried: `check.py` says how many.

The solver only chooses what is tried. The values are always compared with Verilator, and `Limits.look` counts as tried only what has really happened in the comparison.

  bash solver_install.sh     puts the package, with its version fixed, in $FNX_STRUMENTI/python; without it `available` is False and the bench works as before, and says so"""
import collections
import functools
import heapq
import itertools
import os
import random
import sys
import time

PACKAGE = os.path.join(os.environ.get("FNX_STRUMENTI", ""), "python")
if os.path.isdir(PACKAGE) and PACKAGE not in sys.path: sys.path.append(PACKAGE)
try:
    import bitwuzla
    from bitwuzla import Kind
except ImportError: bitwuzla = Kind = None

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "n5-clock", "fnxir2"))
import calendario  # noqa: E402

available, missing = bitwuzla is not None, "the solver is not there"   # missing: why, when it is not
COMPARISONS = {"eq", "ne", "ult", "ule", "ugt", "uge", "slt", "sle", "sgt", "sge"}
GOALS = 6000        # questions about one circuit
EFFORTS = 300, 2000, 10000  # for one question, in the steps that the solver counts by itself: the same on every machine
WHOLE = 300_000     # for all of them
REAL, PHASE, REST = 1, 2, 4
ONE, SECONDS = 8, 60   # seconds for one question, and for all of them: a part of the work of the solver has no steps. A large circuit, or one with many wide multiplications, may reach them: then the text says how many questions have not been asked
SPACE, PAGE = 1000, os.sysconf("SC_PAGE_SIZE")   # MB that one solver may take before another one takes its place
PRICE = 60          # of a question, on top of its steps
FRESH = 20          # questions for one solver: it keeps all those that it has had, and each one would take longer than the one before
FOLLOWED = 2_000_000   # nodes looked at, in one comparison, to know what a wrong bit would change: afterwards what is not answered yet stays NOT TRIED
CHANCES = 48        # states chosen at random first: they answer the easy questions
DEEP = 60           # conditions on the way to a place that are asked together
CALCULATION = {"and": "BV_AND", "or": "BV_OR", "xor": "BV_XOR", "add": "BV_ADD", "sub": "BV_SUB", "mul": "BV_MUL", "divu": "BV_UDIV", "divs": "BV_SDIV", "modu": "BV_UREM", "mods": "BV_SREM",
               "eq": "EQUAL", "ne": "DISTINCT", "ult": "BV_ULT", "ule": "BV_ULE", "ugt": "BV_UGT", "uge": "BV_UGE", "slt": "BV_SLT", "sle": "BV_SLE", "sgt": "BV_SGT", "sge": "BV_SGE"}


def goals(fnx):
    """[(what has to be so on the way there, what is asked, node)], each one as (kind, node, node or number): "is" a node has this value, "same" two nodes are equal, "next" the first one is the second one plus 1, "from" a node is
    not less than a number, "both" a node has this value and another one has that. The way only helps to find an answer: it is the first one that leads from there to what the circuit gives. node: the bit that a mistake there would turn, or (a node, the
    one whose value a mistake would put in its place, or a number less than 0: ~0, ~1), None if there is not one"""
    nodes, wide, out, seen = fnx.nodi, fnx.larghezze, dict.fromkeys(()), set(); todo = collections.deque((i, ()) for i in [i for _, i in fnx.uscite] + [d["next"] for d in fnx.regs.values()])
    for d in fnx.mems.values(): todo += [x for on, at, value in d["scritture"] for x in ((on, ()), (at, (("is", on, 1),)), (value, (("is", on, 1),)))]

    def put(way, bit, *asked): out.setdefault((way, asked, bit))

    def limits(i, way):
        op, w, args, _ = nodes[i]
        if op in COMPARISONS:
            put(way, i, "same", *args)
            if op in ("eq", "ne"): put(way, i, "is", i, int(op == "ne"))
            else: put(way, i, "next", *args); put(way, i, "next", *args[::-1])
        elif op in ("divu", "divs", "modu", "mods"): put(way, None, "is", args[1], 0)
        elif op in ("shl", "shru", "shrs") and 1 << wide[args[1]] > w: put(way, None, "from", args[1], w)
        elif op == "memr" and fnx.mems[args[0]]["profondita"] < 1 << wide[args[1]]: put(way, None, "from", args[1], fnx.mems[args[0]]["profondita"])

    def choices(i):
        """[(condition, what it chooses when it is 1, when it is 0)]: a node as a choice between two others, also one of 1 bit written with `and` and `or`; ~0 and ~1: these numbers"""
        op, w, args, _ = nodes.get(i, ("", 0, (), ()))
        if op == "mux": return [tuple(args)]
        if w != 1 or op not in ("and", "or"): return []
        opposite = lambda x: args_[0] if nodes.get(x, ("",))[0] == "xor" and nodes.get((args_ := nodes[x][2])[1], ("",))[0] == "const" else None   # noqa: E731
        if op == "or" and all(nodes.get(a, ("",))[0] == "and" for a in args):   # c & x | ~c & y
            for (c, x), (d, y) in itertools.product(*((z, z[::-1]) for z in (nodes[a][2] for a in args))):
                if opposite(d) == c: return [(c, x, y)]
                if opposite(c) == d: return [(d, y, x)]
        return [(a, b, ~0) if op == "and" else (a, ~1, b) for a, b in (args, args[::-1])]

    def order(i, way):
        """who wins when two conditions are so together, and each one chooses something else"""
        for c, *sides in choices(i):
            for x, inside in enumerate(sides):   # x: the value of c that does not lead there
                for d, one, zero in choices(inside):
                    if d != c and nodes.get(d, ("",))[0] != "const": put(way, (i, one), "both", c, (x, d, 1)); put(way, (i, zero), "both", c, (x, d, 0))
    for d in fnx.mems.values():
        for (a, at, _), (b, to, _) in itertools.pairwise(d["scritture"]):   # the same word written twice: the second one stays
            if wide[at] == wide[to]: put((("is", a, 1), ("is", b, 1)), None, "same", at, to)
    while todo and len(out) < GOALS:
        i, way = todo.popleft()
        if i in seen or i not in nodes: continue
        seen.add(i); op, w, args, _ = nodes[i]; more = lambda n, x: (*way, ("is", n, x)) if nodes.get(n, ("",))[0] != "const" and len(way) < DEEP else way; limits(i, way); order(i, way)   # noqa: E731
        if op == "mux":
            for x in (1, 0): put(way, args[0], "is", args[0], x)
            todo += [(args[0], way), (args[1], more(args[0], 1)), (args[2], more(args[0], 0))]
        elif op in ("and", "or") and w == 1:
            free = int(op == "and")
            for a, b in (args, args[::-1]): put(more(b, free), a, "is", a, 0); put(more(b, free), a, "is", a, 1); todo.append((a, more(b, free)))
        else: todo += [(a, way) for a in args[op == "memr":]]
    for i, (op, _, _, _) in nodes.items():   # the comparisons that the translator has worked out by itself: nothing leads there
        if i not in seen and op in COMPARISONS and len(out) < GOALS: limits(i, ())
    return [x for x in out if all(k != "is" or nodes.get(n, ("",))[0] != "const" for k, n, _ in (x[1],))]


class Effects:
    """what a wrong bit would change, in a circuit without the lost comparisons that Netlist.asked puts next to it"""

    def __init__(self, fnx):
        self.left = FOLLOWED; self.fnx = fnx; self.place = {i: k for k, i in enumerate(fnx.nodi)}; self.users, self.data, roots, always = {}, {}, collections.defaultdict(set), "*"   # roots: {node: the clock edges where the bench sees it}
        for x in [x for n, x in fnx.uscite if not n.startswith("asked~")] + [x for a in fnx.areset.values() for x in a]: roots[x].add(always)
        for i, d in fnx.regs.items(): roots[d["next"]].add(fnx.dom_reg[i][0])
        for m, d in fnx.mems.items():
            for (on, at, x), (domain, _) in zip(d["scritture"], fnx.dom_memw[m]): roots[on].add(domain); [self.data.setdefault(y, []).append((on, domain)) for y in (at, x)]   # these two only count when something is written
        self.roots, self.alive, todo = roots, set(), [*roots, *self.data]
        while todo:
            i = todo.pop()
            if i in self.alive: continue
            self.alive.add(i)
            if i in fnx.nodi: op, _, args, _ = fnx.nodi[i]; args = args[op == "memr":]; todo += args; [self.users.setdefault(a, []).append(i) for a in args]

    def matters(self, bit, v, word):
        """the clock edges ("*": all of them) where something would be different, with these values of the nodes, were this bit the other one"""
        from ops import OPS
        bit, value = bit if isinstance(bit, tuple) else (bit, None); value = v[bit] ^ 1 if value is None else v[value] if value in v else ~value
        if value == v[bit] or self.left <= 0: return set()
        new, wide, seen, left, out = {bit: value}, self.fnx.larghezze, set(), [(-1, bit)], set()
        while left and "*" not in out:
            _, i = heapq.heappop(left); self.left -= 1
            if i != bit:
                op, w, args, numbers = self.fnx.nodi[i]
                x = word(args[0], new.get(args[1], v[args[1]])) if op == "memr" else OPS[op][2](w, [wide[a] for a in args], [new.get(a, v[a]) for a in args], numbers)
                if x == v[i]: continue
                new[i] = x
            out |= self.roots.get(i, set()) | {domain for on, domain in self.data.get(i, ()) if v[on]}
            for u in self.users.get(i, ()):
                if u not in seen: seen.add(u); heapq.heappush(left, (self.place[u], u))
        return out

    def reached(self, bit):
        """the nodes made from this one, in their order"""
        seen, todo = set(), [bit]
        while todo:
            for u in self.users.get(todo.pop(), ()):
                if u not in seen: seen.add(u); todo.append(u)
        return sorted(seen, key=self.place.get)


def joined(parts):
    """`a|b|c`, in brackets by groups when they are many: Python cannot read thousands of them in a row"""
    while len(parts) > 100: parts = [f"({'|'.join(parts[k:k + 100])})" for k in range(0, len(parts), 100)]
    return "|".join(parts)


def runner(fnx, wanted):
    """a function (values of the inputs and of the registers, function (memory, address)) -> values of the nodes `wanted`: the whole circuit written as one function of Python, because it is worked out at every tick"""
    from ops import OPS
    wide = fnx.larghezze; lines, table = [], {}; plain = {"and": "&", "or": "|", "xor": "^", "eq": "==", "ne": "!=", "ult": "<", "ule": "<=", "ugt": ">", "uge": ">="}
    for i in [i for i, _, _ in fnx.ingressi] + list(fnx.regs): lines.append(f"v{i}=V[{i!r}]")
    for i, (op, w, args, numbers) in fnx.nodi.items():
        a = [f"v{x}" for x in args]; all_ = (1 << w) - 1
        if op == "const": x = str(numbers[0] & all_)
        elif op in plain: x = f"{a[0]}{plain[op]}{a[1]}" if op in ("and", "or", "xor") else f"int({a[0]}{plain[op]}{a[1]})"
        elif op in ("add", "sub", "mul"): x = f"({a[0]}{ {'add': '+', 'sub': '-', 'mul': '*'}[op]}{a[1]})&{all_}"
        elif op == "mux": x = f"{a[1]} if {a[0]} else {a[2]}"
        elif op == "extract": x = f"({a[0]}>>{numbers[0]})&{all_}"
        elif op == "concat": at = 0; parts = []; [(parts.append(f"{b}<<{at}" if at else b), at := at + wide[n]) for b, n in zip(a[::-1], args[::-1])]; x = joined(parts)
        elif op == "memr": x = f"M({args[0]!r},v{args[1]})"
        else: table[i] = (OPS[op][2], w, [wide[n] for n in args], numbers); x = f"T[{i!r}][0](T[{i!r}][1],T[{i!r}][2],[{','.join(a)}],T[{i!r}][3])"
        lines.append(f"v{i}={x}")
    names = {"T": table}; exec("def f(V,M):\n " + "\n ".join(lines or ["pass"]) + f"\n return {{{','.join(f'{n!r}:v{n}' for n in wanted)}}}", names); return names["f"]


def holds(x, v):
    """what is asked is so, with these values of the nodes"""
    kind, a, b = x; return v[a] == b if kind == "is" else v[a] == v[b] if kind == "same" else v[a] == v[b] + 1 if kind == "next" else v[a] == b[0] and v[b[1]] == b[2] if kind == "both" else v[a] >= b


class Formula:
    """a circuit written for the solver. names: {input or register: the name that its value has in the answers}; terms: {node: term} for the first and for the second tick"""

    def __init__(self, net, fnx, manager):
        self.net, self.fnx, self.manager = net, fnx, manager; self.names = {**{i: n for i, n, _ in fnx.ingressi}, **{i: i for i in fnx.regs}}
        self.terms, self.memories, self.one = ({}, {}), ({}, {}), manager and manager.mk_bv_value(manager.mk_bv_sort(1), 1)

    def leaves(self, solver, nodes, when, start=None):
        """what the leaves under these nodes, looked at in the tick `when`, are worth in the answer; start: only the leaves of this tick, when there are two"""
        out, seen, todo = {}, set(), [(n, when) for n in nodes]; fnx = self.fnx
        while todo:
            i, t = todo.pop()
            if (i, t) in seen or i not in self.terms[t]: continue
            seen.add((i, t)); value = lambda i, t=t: int(solver.get_value(self.terms[t][i]).value(10))   # noqa: E731
            if i in self.names:
                if t and i in fnx.regs: todo += [(x, 0) for x in (*fnx.areset.get(i, ()), fnx.regs[i]["next"])]
                elif start in (None, t): out[self.names[i]] = value(i)
                continue
            op, _, args, _ = fnx.nodi[i]
            if op == "memr":
                if t: todo += [(x, 0) for w in fnx.mems[args[0]]["scritture"] for x in w]
                if start in (None, 0) and value(args[1]) < fnx.mems[args[0]]["profondita"]: out["mem", args[0], value(args[1])] = int(solver.get_value(self.word(self.memories[0][args[0]], self.terms[t][args[1]])).value(10))   # what it holds at the start
                args = args[1:]
            todo += [(a, t) for a in args]
        return out

    def asked(self, x, when=0):
        kind, a, b = x; m = self.manager; t = self.term(a, when); w = self.fnx.larghezze[a]; number = lambda k, w=w: m.mk_bv_value(m.mk_bv_sort(w), k)   # noqa: E731
        if kind == "is": return m.mk_term(Kind.EQUAL, [t, number(b)])
        if kind == "both": return m.mk_term(Kind.AND, [self.asked(("is", a, b[0]), when), self.asked(("is", *b[1:]), when)])
        if kind == "from": return m.mk_term(Kind.BV_UGE, [t, number(b)])
        if kind == "same": return m.mk_term(Kind.EQUAL, [t, self.term(b, when)])
        return m.mk_term(Kind.AND, [m.mk_term(Kind.EQUAL, [t, m.mk_term(Kind.BV_ADD, [self.term(b, when), number(1)])]), m.mk_term(Kind.DISTINCT, [self.term(b, when), number((1 << w) - 1)])])

    def term(self, i, when=0):
        """node i for the solver, in the first or in the second tick, and all those that it is made of"""
        m, fnx, todo = self.manager, self.fnx, [(i, when)]; is_one = lambda i, t: m.mk_term(Kind.EQUAL, [self.terms[t][i], self.one])   # noqa: E731
        while todo:
            x, t = todo[-1]; terms = self.terms[t]
            if x in terms: todo.pop(); continue
            if x in self.names:
                if t and x in fnx.regs:   # it starts from what the first tick has given it
                    reset, after = fnx.areset.get(x), fnx.regs[x]["next"]; missing = [(a, 0) for a in (*(reset or ()), after) if a not in self.terms[0]]; todo += missing
                    if not missing: terms[x] = m.mk_term(Kind.ITE, [is_one(reset[2], 0), self.terms[0][reset[1]], self.terms[0][after]]) if reset else self.terms[0][after]
                else: terms[x] = m.mk_const(m.mk_bv_sort(fnx.larghezze[x]))
                continue
            op, w, args, numbers = fnx.nodi[x]; missing = [(a, t) for a in args[op == "memr":] if a not in terms]
            if op == "memr" and args[0] not in self.memories[t]:
                if t: missing += [(a, 0) for w in fnx.mems[args[0]]["scritture"] for a in w if a not in self.terms[0]]
                if not missing: self.memories[t][args[0]] = self.memory(args[0], t)
            if missing: todo += missing
            else: terms[x] = self.made(op, w, args, numbers, t)
        return self.terms[when][i]

    def memory(self, k, t):
        m, d = self.manager, self.fnx.mems[k]; at = max(1, (d["profondita"] - 1).bit_length(), *(self.fnx.larghezze[a] for _, a, _ in d["scritture"]), *(self.fnx.larghezze[a[1]] for op, _, a, _ in self.fnx.nodi.values() if op == "memr" and a[0] == k))
        if k not in self.memories[0]: self.memories[0][k] = m.mk_const(m.mk_array_sort(m.mk_bv_sort(at), m.mk_bv_sort(d["larghezza"])))
        out = self.memories[0][k]
        for on, a, x in d["scritture"] if t else (): on, a, x = (self.terms[0][n] for n in (on, a, x)); out = m.mk_term(Kind.ITE, [m.mk_term(Kind.EQUAL, [on, self.one]), m.mk_term(Kind.ARRAY_STORE, [out, self.wider(a, at), x]), out])
        return out

    def word(self, memory, at): return self.manager.mk_term(Kind.ARRAY_SELECT, [memory, self.wider(at, memory.sort().array_index().bv_size())])

    def wider(self, x, w, kind=None): n = x.sort().bv_size(); return x if n == w else self.manager.mk_term(kind or Kind.BV_ZERO_EXTEND, [x], [w - n])

    def made(self, op, w, args, numbers, tick, term=None):
        m, wide = self.manager, self.fnx.larghezze; term = term or self.terms[tick].get; bits = lambda n, k: m.mk_bv_value(m.mk_bv_sort(n), k)   # noqa: E731
        if op == "const": return bits(w, numbers[0] & (1 << w) - 1)
        if op == "memr":
            at = term(args[1])
            return m.mk_term(Kind.ITE, [m.mk_term(Kind.BV_ULT, [self.wider(at, wide[args[1]] + 32), bits(wide[args[1]] + 32, self.fnx.mems[args[0]]["profondita"])]), self.word(self.memories[tick][args[0]], at), bits(w, 0)])
        t = [term(a) for a in args]
        if op in COMPARISONS: return m.mk_term(Kind.ITE, [m.mk_term(getattr(Kind, CALCULATION[op]), t), self.one, bits(1, 0)])
        if op in ("divu", "divs", "modu", "mods"):   # as ops.py: divided by 0 is 0, and so is the smallest number of 32 or 64 bits divided by -1
            none = m.mk_term(Kind.EQUAL, [t[1], bits(w, 0)])
            if op == "divs" and w in (32, 64): none = m.mk_term(Kind.OR, [none, m.mk_term(Kind.AND, [m.mk_term(Kind.EQUAL, [t[0], bits(w, 1 << w - 1)]), m.mk_term(Kind.EQUAL, [t[1], bits(w, (1 << w) - 1)])])])
            return m.mk_term(Kind.ITE, [none, bits(w, 0), m.mk_term(getattr(Kind, CALCULATION[op]), t)])
        if op in CALCULATION: return m.mk_term(getattr(Kind, CALCULATION[op]), t)
        if op == "mux": return m.mk_term(Kind.ITE, [m.mk_term(Kind.EQUAL, [t[0], self.one]), t[1], t[2]])
        if op == "extract": return m.mk_term(Kind.BV_EXTRACT, t, [numbers[0] + w - 1, numbers[0]])
        if op == "concat": return m.mk_term(Kind.BV_CONCAT, t) if len(t) > 1 else t[0]
        if op == "repl": return m.mk_term(Kind.BV_REPEAT, t, [w // wide[args[0]]])
        by = wide[args[1]]; size = max(w, by)   # a shift: the two sides may have different widths
        moved = m.mk_term({"shl": Kind.BV_SHL, "shru": Kind.BV_SHR, "shrs": Kind.BV_ASHR}[op], [self.wider(t[0], size, Kind.BV_SIGN_EXTEND if op == "shrs" else None), self.wider(t[1], size)]); return m.mk_term(Kind.BV_EXTRACT, [moved], [w - 1, 0]) if size > w else moved

def new_solver(manager): options = bitwuzla.Options(); options.set(bitwuzla.Option.PRODUCE_MODELS, True); options.set(bitwuzla.Option.TIME_LIMIT_PER, 1000 * ONE); return bitwuzla.Bitwuzla(manager, options)


def used():
    """MB of memory that this process has now"""
    with open("/proc/self/statm") as h: return int(h.read().split()[1]) * PAGE >> 20


class Limits(Formula):
    """scenes: [[(core, whole, {question that it answers: edges of the clocks where the bench sees it}), ...]], one or two ticks for each. whole: {leaf: value} for all the inputs (by name), the registers (variable, element) and the words of memory (variable, address) that are read; core: only
    those that the question needs. The first tick starts from a state at rest; there is a second one for what only starts when a signal made inside the circuit changes, like a clock taken from the bit 23 of a counter.
    impossible: how many questions have no answer; open: those that have not happened yet in the comparison"""

    def __init__(self, net, fnx, asks=True):
        """asks: False without questions, only for the scenes of a proof"""
        super().__init__(net, fnx, bitwuzla.TermManager() if available else None); self.proof, self.given, self.aims = None, 0, None; self.scenes, self.impossible, self.effort, self.turned = [], 0, WHOLE, {}; self.goals = goals(fnx) if available and asks else []; self.effects = Effects(fnx)
        self.under = {}; self.goals = [(way, asked, bit if (bit[0] if isinstance(bit, tuple) else bit) in self.effects.alive else None) for way, asked, bit in self.goals if self.depends(self.nodes((asked,))) not in (0, PHASE)]; self.open = set(range(len(self.goals)))   # what only depends on the time is not a question
        used = fnx.domini_usati(); self.active = [edges for _, edges in calendario.tick_attivi(fnx.clocks, used)[1]] if used else [frozenset()]   # the edges of each tick of the comparison, that then begin again
        if not self.goals: return
        self.run = runner(fnx, [*self.names, *fnx.nodi]); self.chance = random.Random("scenes"); self.solve(); regs, mems = ({i: x for x, i in d.items()} for d in (net.state_ids, net.memory_ids))   # by variable: another translation of the same circuit has other numbers
        def named(d): return {(mems[n[1]], n[2]) if isinstance(n, tuple) else regs[n] if n in regs else n: x for n, x in d.items() if isinstance(n, (str, tuple)) or n in regs}
        self.scenes = [[(named(core), named(whole), found) for core, whole, found in s] for s in self.scenes]

    def edges(self, k): turn = k % len(self.active); return self.active[turn] | {"*", ("turn", turn)}

    def prove(self, proof):
        """takes the states where a proof (proof.Proof) says that something is different: they are tried on the C++ like every other scene, the first ones, because the circuit may never get there"""
        own = []
        for n, (turn, d) in enumerate(proof.scenes):
            found = {("proof", n): {"*" if turn is None else ("turn", turn)}}; own.append([(d, d, found)])
            if self.net.views: first = {**d, **{x: d["old", x] for x in d if ("old", x) in d}}; own.append([(first, first, {}), (d, d, found)])   # a latch that has been open is what it is only after a tick with the inputs from before
        self.scenes = own + self.scenes[self.given:]; self.proof, self.given = proof, len(own)

    def ticks(self, most):
        """[(what the leaves have to be, True if this tick starts from there)] from the tick 1 on, at most so many: every scene in a tick where the clock has the edge that shows its answers, then all of them again with other values
        in the leaves that do not matter"""
        out, left, n = [], collections.deque((s, {(t, q, frozenset(edges)) for t, (_, _, found) in enumerate(s) for q, edges in found.items()}) for s in self.scenes), sum(map(len, self.scenes)); again = itertools.cycle(self.scenes)

        def play(s, part): out.extend((tick[part], not t) for t, tick in enumerate(s))
        while left and len(out) < 4 * n + 2 * len(self.active):
            k = len(out) + 1
            for turn, (s, asked) in enumerate(left):
                seen = {x for x in asked if x[2] & self.edges(k + x[0])}
                if seen or not asked:
                    play(s, 1); del left[turn]
                    if asked - seen: left.append((s, asked - seen))
                    break
            else: play(next(again), 0)
        while len(out) < min(150, 3 * n): play(next(again), 0)
        return out[:most]

    def nodes(self, asked): return [n for kind, a, b in asked for n in ((a, b) if kind in ("same", "next") else (a, b[1]) if kind == "both" else (a,))]

    def depends(self, nodes):
        """REAL if one of the nodes is made from an input, a memory or a register, PHASE if from the place in the pattern of the clocks, REST if from a register that `rests` knows"""
        todo = list(nodes); under, net = self.under, self.net
        while todo:
            i = todo[-1]
            if i in under: todo.pop(); continue
            if i in self.names: under[i] = REST | REAL if i in net.rests else PHASE if i in net.added_ids.values() else REAL; continue
            op, _, args, _ = self.fnx.nodi[i]; args = args[op == "memr":]; missing = [a for a in args if a not in under]; todo += missing
            if not missing: under[i] = functools.reduce(int.__or__, (under[a] for a in args), REAL if op == "memr" else 0)
        return functools.reduce(int.__or__, (under[i] for i in nodes), 0)

    def solve(self):
        end = time.process_time() + SECONDS; m = self.manager; solver, asks, least = new_solver(m), 0, used(); self.most = EFFORTS[0]; count = [0]
        def enough(): count[0] += 1; return count[0] > self.most or not count[0] % 256 and used() > least + 2 * SPACE
        solver.configure_terminator(enough); rest = [m.mk_term(Kind.EQUAL, [self.term(a), self.term(b)]) for a, b in self.net.rests.items()]
        quiet = [self.asked(("is", x, 1 - v)) for x, v in self.net.levels]; no, yes = bitwuzla.Result.UNSAT, bitwuzla.Result.SAT

        def ask(*terms):
            nonlocal solver, asks, least
            if asks == FRESH or used() > least + SPACE: solver = None; solver, asks, least = new_solver(m), 0, used(); solver.configure_terminator(enough)
            asks += 1; count[0] = 0; result = solver.check_sat(*terms); self.effort -= count[0] + PRICE + len(self.fnx.nodi) // 20; return result
        self.quiet = self.leaves(solver, [x for x, _ in self.net.levels], 0) if quiet and ask(*quiet, *rest) == yes else {}
        known, impossible = self.by_chance(), set()   # known: those that a scene answers already

        def find(n, asked, extra=lambda when: ([], [])):
            """looks for a scene where all this is so; False if there cannot be one, whatever has happened before"""
            terms, nodes = [self.asked(x) for x in asked] + extra(0)[0], self.nodes(asked) + extra(0)[1]; result = ask(*terms)
            if result != yes: return result != no
            still = rest if self.depends(nodes) & REST else []   # the others are worked out afterwards: they do not matter here
            if not still and not quiet or ask(*terms, *still, *quiet) == yes or quiet and ask(*terms, *still) == yes: scene = [self.leaves(solver, nodes, 0)]
            elif ask(*(self.asked(x, 1) for x in asked), *extra(1)[0], *rest, *quiet) == yes: scene = [self.leaves(solver, nodes, 1, 0), self.leaves(solver, nodes, 1, 1)]
            else: return True
            whole, found = self.follow(scene, known)
            if any(found) or n not in self.shown: self.scenes.append(list(zip(scene, whole, found))); self.shown.add(n); known.update(*found)
            return True
        self.shown = set()
        for turn, self.most in enumerate(EFFORTS):   # first all the ways, that cost less; the hard ones at the end, with what is left
            for n, (way, asked, bit) in enumerate(self.goals):
                if self.effort <= 0 or time.process_time() > end: break
                if n not in known and n not in impossible and turn != 1 and not find(n, (*way, asked)) and bit is None:   # the way was only the first one
                    if way and find(n, (asked,)): self.goals[n] = (), asked, bit
                    else: impossible.add(n)
                if n not in known and n not in impossible and turn and bit is not None and not find(n, (asked,), functools.partial(self.wrong, bit)): impossible.add(n)
        self.open -= impossible; self.impossible = len(impossible); del self.manager, self.terms, self.memories, self.turned

    def wrong(self, bit, when):
        """([that something is different if this bit is the other one], [the nodes that say so])"""
        if (bit, when) in self.turned: return self.turned[bit, when]
        key, (bit, value) = (bit, when), bit if isinstance(bit, tuple) else (bit, None); m, reached, effects = self.manager, self.effects.reached(bit), self.effects; self.effort -= len(reached) // 4; nodes, out = [bit], []; self.term(bit, when)
        new = {bit: m.mk_term(Kind.BV_NOT, [self.term(bit, when)]) if value is None else self.term(value, when) if value in self.fnx.larghezze else m.mk_bv_value(m.mk_bv_sort(1), ~value)}
        for i in reached:
            op, w, args, numbers = self.fnx.nodi[i]; self.term(i, when); terms = self.terms[when]; new[i] = self.made(op, w, args, numbers, when, lambda a: new.get(a, terms.get(a)))
        for i in new:
            if i not in effects.roots and i not in effects.data: continue
            other = m.mk_term(Kind.DISTINCT, [self.term(i, when), new[i]]); nodes.append(i)
            if i in effects.roots: out.append(other); continue
            nodes += [on for on, _ in effects.data[i]]; out += [m.mk_term(Kind.AND, [other, m.mk_term(Kind.EQUAL, [self.term(on, when), self.one])]) for on, _ in effects.data[i]]
        self.turned = {k: x for k, x in self.turned.items() if k[0] == key[0]} | {key: ([m.mk_term(Kind.OR, out) if len(out) > 1 else out[0]], nodes)}   # the next questions are often about the same bit
        return self.turned[key]

    def answered(self, values, word, among):
        """{question that these values answer (what is asked is so, and a mistake there would change something): the clock edges where the bench sees it}"""
        effect, out = functools.cache(lambda bit: self.effects.matters(bit, values, word)), {}
        for k in among:
            way, asked, bit = self.goals[k]
            if holds(asked, values) and (all(holds(x, values) for x in way) if bit is None else effect(bit)): out[k] = {"*"} if bit is None else effect(bit)
        return out

    def value(self, w): c = self.chance; return c.choice((0, (1 << w) - 1, c.getrandbits(w), c.getrandbits(w), c.getrandbits(w), c.getrandbits(min(w, 4)), 1 << c.randrange(w)))

    def follow(self, scene, known):
        """([the same with a value for all the leaves] for the ticks of a scene, [`answered` for each one, without the questions that are known])"""
        out, found, fnx = [], [], self.fnx; among = [n for n in range(len(self.goals)) if n not in known]; wide, inputs = fnx.larghezze, {n for _, n, _ in fnx.ingressi}
        for k, core in enumerate(scene):
            if not k: whole = {n: self.value(wide[i]) for i, n in self.names.items()} | self.quiet | core
            else: whole = {n: self.value(wide[i]) for i, n in self.names.items() if n in inputs} | {n: x for n, x in self.quiet.items() if n in inputs} | {n: x for n, x in core.items() if n in inputs} | later

            def word(m, at): return whole.setdefault(("mem", m, at), self.value(fnx.mems[m]["larghezza"])) if at < fnx.mems[m]["profondita"] else 0
            v = self.run({i: whole[n] for i, n in self.names.items()}, word)
            if not k: whole |= {r: v[x] for r, x in self.net.rests.items()}; v = self.run({i: whole[n] for i, n in self.names.items()}, word)
            found.append(self.answered(v, word, among)); later = {i: v[a[1]] if a and v[a[2]] else v[d["next"]] for i, d in fnx.regs.items() for a in (fnx.areset.get(i),)} | {n: x for n, x in whole.items() if isinstance(n, tuple)}
            for m, d in fnx.mems.items(): later |= {("mem", m, v[at]): v[x] for on, at, x in d["scritture"] if v[on] and v[at] < d["profondita"]}
            out.append(whole if not k else {n: x for n, x in whole.items() if n in inputs})
        return out, found

    def by_chance(self):
        """the questions that some states chosen at random answer; the states that answer a new one become scenes"""
        known = set()
        for _ in range(CHANCES):
            whole, found = self.follow([{}], known)
            if any(found): known.update(*found); self.scenes.append([({}, whole[0], found[0])])
        return known

    def look(self, k, values, memory):
        """what is so in the tick k, with the inputs and the registers that the circuit has: {number of the node: value}, function (number of the memory, address)"""
        if self.open: self.open -= {n for n, edges in self.answered(self.run(values, memory), memory, self.open).items() if edges & self.edges(k)}

    def said(self):
        """for the result of the comparison"""
        if not available: return f", limits not worked out: {missing}"
        proved = self.proof.said() if self.proof else ""
        missed, more = len(self.open), len(self.goals) >= GOALS   # more: the circuit has others, and they are not in the list
        many = len(self.goals) - self.impossible; return proved if not many and not more else f"{proved}, {many} limits{f' of which {missed} NOT TRIED' if missed else ' tried' if more else ' all tried'}{' and others NOT TRIED' if more else ''}"
