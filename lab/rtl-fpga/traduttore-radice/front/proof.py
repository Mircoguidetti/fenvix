"""The translation against Verilator for all the states and all the inputs at once, not for some of them. The tree after the last pass of Verilator (`cast`) is what its C++ is written from, operator by operator: here it is run with
symbols, from any state at rest to the end of the next tick, and a solver (Bitwuzla) is asked if something of what comes out can differ from the netlist. Nothing of graph.py or execute.py is used on that side: a mistake there cannot
hide itself.

An answer "they differ" is only a state to try: the bench gives it to the C++ of Verilator, because the circuit may never get there. "They are the same" is worth for one tick from a state at rest (no signal has changed and is still waited
for), with inputs that stay as they are during the tick; where the C++ is not worth what the tree says is the matter of cxx.py. What cannot be read here, or is too hard for the solver, is counted as not proved, and the bench tries it as before.

  python3 -I proof.py FILE.sv:TOP [CLOCK]"""
import collections
import functools
import glob
import math
import os
import re
import sys
import tempfile
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import tree as T  # noqa: E402
from netlist import calendario, ports  # noqa: E402
from solver import Formula, Kind, bitwuzla  # noqa: E402

WORK = 150_000   # operations that the C++ does with something that is not known
ASKED = 100_000   # the same, to know if a loop of the C++ may go on
ROUNDS = 5000   # of a loop whose end is known
TURNS = 40   # of a loop that goes on until nothing changes, when nobody knows how long
SMALL, LARGE = 64, 1 << 14   # words of an array kept one by one: of any array, and of one that never changes, that holds registers or that is a port
STEPS, EFFORT = (20_000, 1_000_000), 2_000_000   # of the solver: for one question, the first time and the second one, and for a circuit
ONE, SECONDS = 8, 30   # seconds for one question, and for all those of a circuit: part of the work of the solver has no steps
EVALUATED = ("_eval_stl", "_eval_sample", "_eval_ico", "_eval_act", "_eval_inact", "_eval_nba", "_eval_obs", "_eval_react", "_eval_postponed")
SKIPPED = {"COMMENT", "CSTMT", "DISPLAY", "STOP", "FINISH", "VAR", "CRESET", "FFLUSH", "TEXT"}
CALCULATED = {"ADD": (Kind.BV_ADD, lambda a, b: a + b), "SUB": (Kind.BV_SUB, lambda a, b: a - b), "MUL": (Kind.BV_MUL, lambda a, b: a * b), "MULS": (Kind.BV_MUL, lambda a, b: a * b), "AND": (Kind.BV_AND, lambda a, b: a & b),
              "OR": (Kind.BV_OR, lambda a, b: a | b), "XOR": (Kind.BV_XOR, lambda a, b: a ^ b)}
COMPARED = {"EQ": (Kind.EQUAL, lambda a, b: a == b), "NEQ": (Kind.DISTINCT, lambda a, b: a != b), "LT": (Kind.BV_ULT, lambda a, b: a < b), "GT": (Kind.BV_UGT, lambda a, b: a > b), "LTE": (Kind.BV_ULE, lambda a, b: a <= b), "GTE": (Kind.BV_UGE, lambda a, b: a >= b),
            "LTS": (Kind.BV_SLT, lambda a, b: a < b), "GTS": (Kind.BV_SGT, lambda a, b: a > b), "LTES": (Kind.BV_SLE, lambda a, b: a <= b), "GTES": (Kind.BV_SGE, lambda a, b: a >= b)}
COMPARED.update(EQCASE=COMPARED["EQ"], NEQCASE=COMPARED["NEQ"])
DIVIDED = {"DIV": Kind.BV_UDIV, "MODDIV": Kind.BV_UREM, "DIVS": Kind.BV_SDIV, "MODDIVS": Kind.BV_SREM}
SHIFTED = {"SHIFTL": Kind.BV_SHL, "SHIFTLOVR": Kind.BV_SHL, "SHIFTR": Kind.BV_SHR, "SHIFTROVR": Kind.BV_SHR, "SHIFTRS": Kind.BV_ASHR, "SHIFTRSOVR": Kind.BV_ASHR}


class Unread(Exception):
    """something that is not read here"""


def timed_solver(manager):
    options = bitwuzla.Options(); options.set(bitwuzla.Option.PRODUCE_MODELS, True); options.set(bitwuzla.Option.TIME_LIMIT_PER, 1000 * ONE); return bitwuzla.Bitwuzla(manager, options)


def ones(w): return (1 << w) - 1


def signed(x, w): return x - (x >> w - 1 << w)


def alike(a, b): return a.term is not None and b.term is not None and a.term == b.term


def opposite(negated, a, b): return any(x.term in negated and negated[x.term] == y.term for x, y in ((a, b), (b, a)))


class Bits:
    """a value of w bits: term, and what is already known of it (known: a mask, value: those bits); no term when all of it is known. parts: the two values that it is made of, the upper one first, when it is one next to the other"""
    __slots__ = ("known", "parts", "term", "value", "w")

    def __init__(self, w, term=None, known=0, value=0, parts=None): self.w, self.term, self.known, self.value, self.parts = w, term, known, value, parts

    @property
    def number(self): return self.value if self.known == ones(self.w) else None


class Machine:
    """the operations on Bits"""

    def __init__(self, manager): self.m, self.count, self.negated = manager, 0, {}

    def bits(self, w, x): return Bits(w, None, ones(w), x & ones(w))

    def counted(self):
        self.count += 1
        if self.count > WORK: raise Unread("too large")

    def fresh(self, w): self.count += 1; return Bits(w, self.m.mk_const(self.m.mk_bv_sort(w), f"dirty{self.count}"))

    def term(self, a):
        if a.term is None: a.term = self.m.mk_bv_value(self.m.mk_bv_sort(a.w), a.value)
        return a.term

    def make(self, w, kind, args, numbers=(), known=0, value=0):
        self.counted()
        if known == ones(w): return self.bits(w, value)
        return Bits(w, self.m.mk_term(kind, [self.term(a) for a in args], list(numbers)), known, value & known)

    def truth(self, kind, args): return Bits(1, self.m.mk_term(Kind.ITE, [self.m.mk_term(kind, [self.term(a) for a in args]), self.term(self.bits(1, 1)), self.term(self.bits(1, 0))]))

    def wider(self, a, w, sign=False):
        """a with w bits, more or less than it has"""
        if w == a.w: return a
        if w < a.w: return self.part(a, 0, w)
        if a.number is not None: return self.bits(w, signed(a.value, a.w) if sign else a.value)
        above = ones(w) ^ ones(a.w)
        if not sign: return self.joined(self.bits(w - a.w, 0), a)
        top = a.known >> a.w - 1 & 1; return self.make(w, Kind.BV_SIGN_EXTEND, [a], [w - a.w], a.known | above * top, a.value | above * (a.value >> a.w - 1 & 1))

    def part(self, a, low, w):
        if low >= a.w: return self.bits(w, 0)
        if low + w > a.w: return self.wider(self.part(a, low, a.w - low), w)
        if w == a.w: return a
        if a.parts and a.number is None:
            up, down = a.parts
            if low >= down.w: return self.part(up, low - down.w, w)
            if low + w <= down.w: return self.part(down, low, w)
            return self.joined(self.part(up, 0, low + w - down.w), self.part(down, low, down.w - low))
        return self.make(w, Kind.BV_EXTRACT, [a], [low + w - 1, low], a.known >> low & ones(w), a.value >> low & ones(w))

    def joined(self, a, b):
        if a.parts and None not in (a.parts[1].number, b.number): return self.joined(a.parts[0], self.bits(a.parts[1].w + b.w, a.parts[1].value << b.w | b.value))
        if b.parts and None not in (a.number, b.parts[0].number): a, b = self.bits(a.w + b.parts[0].w, a.value << b.parts[0].w | b.parts[0].value), b.parts[1]
        out = self.make(a.w + b.w, Kind.BV_CONCAT, [a, b], (), a.known << b.w | b.known, a.value << b.w | b.value); out.parts = a, b; return out

    def flipped(self, a):
        if a.parts and a.number is None: return self.joined(*(self.flipped(x) for x in a.parts))
        out = self.make(a.w, Kind.BV_NOT, [a], (), a.known, ~a.value)
        if out.term is not None and a.term is not None: self.negated[out.term] = a.term
        return out

    def beside(self, a, b):
        """a | b where they have no bit in the same place, one below the other; None if it is not so"""
        for x, y in ((a, b), (b, a)):
            low = ~(x.known & ~x.value) & ones(x.w); k = (low & -low).bit_length() - 1   # the zeros that x ends with
            if k > 0 and (y.known & ~y.value) >> k == ones(y.w - k): return self.joined(self.part(x, k, x.w - k), self.part(y, 0, k))
        return None

    def calculated(self, op, a, b):
        w, (kind, plain) = a.w, CALCULATED[op]
        if None not in (a.number, b.number): return self.bits(w, plain(a.value, b.value))
        for x, y in ((a, b), (b, a)):
            if x.number is None: continue
            if op in ("ADD", "OR", "XOR") and not x.value or op == "AND" and x.value == ones(w) or op in ("MUL", "MULS") and x.value == 1: return y
            if op in ("MUL", "MULS") and not x.value & x.value - 1: return self.shifted("SHIFTL", y, self.bits(32, x.value.bit_length() - 1), w) if x.value else x
        if op == "SUB" and b.number == 0: return a
        if op == "AND":
            for x, y in ((a, b), (b, a)):
                if x.number is not None and not x.value & x.value + 1: k = x.value.bit_length(); return self.wider(self.part(y, 0, k), w)
        if op in ("OR", "XOR", "ADD") and (both := self.beside(a, b)) is not None: return both
        if a.term is not None and b.term is not None:
            if alike(a, b): return a if op in ("AND", "OR") else self.bits(w, 0) if op in ("XOR", "SUB") else self.make(w, kind, [a, b])
            if op == "AND" and opposite(self.negated, a, b): return self.bits(w, 0)
        zeros, set_ = (x.known & ~x.value for x in (a, b)), (x.known & x.value for x in (a, b))
        if op == "AND": z, q = zeros; s, t = set_; return self.make(w, kind, [a, b], (), z | q | s & t, s & t)
        if op == "OR": z, q = zeros; s, t = set_; return self.make(w, kind, [a, b], (), z & q | s | t, s | t)
        both = a.known & b.known if op == "XOR" else 0; return self.make(w, kind, [a, b], (), both, a.value ^ b.value)

    def compared(self, op, a, b):
        kind, plain = COMPARED[op]; sign = op[-1] == "S"
        if None not in (a.number, b.number): return self.bits(1, plain(*(signed(x.value, x.w) if sign else x.value for x in (a, b))))
        k = (ones(a.w) & ~(a.known & b.known & ~(a.value ^ b.value))).bit_length()   # above here they have the same bits
        if 0 < k < a.w: return self.compared(op[:-1] if sign else op, self.part(a, 0, k), self.part(b, 0, k))
        if op in ("EQ", "NEQ") and a.term is not None and b.term is not None and opposite(self.negated, a, b): return self.bits(1, op == "NEQ")
        if alike(a, b): return self.bits(1, op in ("EQ", "EQCASE", "LTE", "GTE", "LTES", "GTES"))
        if (a.value ^ b.value) & a.known & b.known and op in ("EQ", "NEQ", "EQCASE", "NEQCASE"): return self.bits(1, op.startswith("N"))
        if a.w == 1 and op in ("EQ", "NEQ") and b.number is not None: return a if (op == "EQ") == b.value else self.flipped(a)
        return self.truth(kind, [a, b])

    def divided(self, op, a, b):
        sign = op[-1] == "S"
        if b.number == 0: return self.bits(a.w, 0)
        if None not in (a.number, b.number):
            x, y = (signed(v.value, v.w) if sign else v.value for v in (a, b)); q = abs(x) // abs(y); q = -q if (x < 0) != (y < 0) else q; return self.bits(a.w, q if op.startswith("DIV") else x - q * y)
        return self.choice(self.compared("EQ", b, self.bits(b.w, 0)), self.bits(a.w, 0), self.make(a.w, DIVIDED[op], [a, b]))

    def shifted(self, op, a, by, w):
        """a, that has its own bits, for a result of w"""
        right = op.startswith("SHIFTR"); arithmetic = op.startswith("SHIFTRS"); a = self.wider(a, max(w, a.w), arithmetic)
        if by.number is not None:
            k = min(by.value, a.w)
            if not right: out = a if not k else self.joined(self.part(a, 0, a.w - k), self.bits(k, 0)) if k < a.w else self.bits(a.w, 0)
            elif arithmetic: out = self.wider(self.part(a, min(k, a.w - 1), a.w - min(k, a.w - 1)), a.w, True)
            else: out = self.wider(self.part(a, k, a.w - k), a.w) if k < a.w else self.bits(a.w, 0)
            return self.wider(out, w)
        size = max(a.w, by.w); return self.wider(self.make(size, SHIFTED[op], [self.wider(a, size, arithmetic), self.wider(by, size)]), w)

    def choice(self, c, a, b):
        if c.number is not None: return a if c.value else b
        if a.number is not None and a.number == b.number or alike(a, b): return a
        self.counted(); same = a.known & b.known & ~(a.value ^ b.value); return Bits(a.w, self.m.mk_term(Kind.ITE, [self.m.mk_term(Kind.EQUAL, [self.term(c), self.term(self.bits(1, 1))]), self.term(a), self.term(b)]), same, a.value & same)

    def any(self, a):
        """1 if a is not 0"""
        return self.bits(1, 1) if a.value & a.known else a if a.w == 1 else self.compared("NEQ", a, self.bits(a.w, 0))


def widths(tree, folder):
    """{node: the bits that its value has}, where the JSON only has the type of C++ that holds it: the file for people says so"""
    name, = glob.glob(os.path.join(folder, "Vt_*_cast.tree"))
    with open(name, errors="replace") as h: rows = [(m[1], x) for x in h if (m := re.match(r"\s+[\d:]+\W+([A-Z0-9_]+) 0x", x))]
    nodes = [x for x in T.walk(tree.root) if x["type"] != "NETLIST"]
    if [x["type"] for x in nodes] != [x for x, _ in rows]: raise Unread("the two files of the tree do not go together")
    return {n["addr"]: int(m[1]) for n, (_, x) in zip(nodes, rows) if (m := re.search(r"@dt=\S*w[us]?(?:\d+/)?(\d+)\)", x))}


class Queue:
    """the writes that wait for the end of a process (VlNBACommitQueue): [(they happen, a mask if it writes a part, positions, value)]"""

    def __init__(self, items=()): self.items = tuple(items)


class Model(Machine):
    """the program of Verilator. now: {variable, or (variable, element): what it is worth}; big arrays are one term of the solver"""

    def __init__(self, tree, folder, manager):
        super().__init__(manager); self.least = widths(tree, folder); self.tree, self.now, self.undo, self.alias, self.names = tree, {}, [], {}, {}; self.functions, self.still = {}, set()
        modules = tree.root["modulesp"]; root = modules[0]; cells = collections.defaultdict(list)
        for m in modules:
            for x in T.walk(m):
                if x["type"] == "CELL": cells[x["modp"]].append((m, x))

        def path(m):
            """the name of a module inside of the whole circuit, for those that have stayed modules"""
            if m is root or m["type"] == "PACKAGE": return ""
            above, x = cells[m["addr"]][0]; return f"{path(above)}{x['origName' if '.' not in x['name'] else 'name']}."
        for m in modules:
            own = [x for x in m.get("stmtsp", []) if x["type"] == "VAR"]
            if m is not root and own and m["type"] in ("MODULE", "IFACE") and len(cells[m["addr"]]) != 1: raise Unread("a module that the C++ has more than once")   # the tree does not say any more which one a variable belongs to
            for x in own if m["type"] in ("MODULE", "IFACE", "PACKAGE") else (): self.names.setdefault(path(m) + x["name"], x["addr"])
        self.functions = {x["name"]: x for x in root.get("stmtsp", []) if x["type"] == "CFUNC"}
        self.moving = {y["varp"] for f in self.reached(EVALUATED) for y in T.walk(f) if y["type"] == "VARREF" and y.get("access") != "RD"}   # what changes after the beginning
        self.single = {*self.names.values()} - self.moving; self.places = None; self.asked, self.path = 0, []   # path: the conditions of the branches where we are
        self.done = "#done"; self.now[self.done] = self.bits(1, 0); self.now["#out"] = None; self.depth = 0

    def reached(self, names):
        """these functions and all those that they call"""
        todo = [self.functions[n] for n in names if n in self.functions]; seen = {}
        while todo:
            f = todo.pop()
            if f["addr"] not in seen: seen[f["addr"]] = f; todo += [self.tree.at[x["funcp"]] for x in T.walk(f) if x["type"] == "CCALL"]
        return [*seen.values()]

    def changes(self, element):
        """an element of an array is written after the beginning, too"""
        if self.places is None:
            self.places, whole, some = {}, collections.Counter(), collections.Counter()   # {variable: the elements that are written one by one, None: all of them}
            for f in self.reached(EVALUATED):
                for y in T.walk(f):
                    if y["type"] == "VARREF" and y.get("access") != "RD": whole[y["varp"]] += 1
                    if not y["type"].startswith("ASSIGN") or (n := y["lhsp"][0])["type"] != "ARRAYSEL": continue
                    at = []
                    while n["type"] == "ARRAYSEL": at.append(T.number(n["bitp"][0])); n = n["fromp"][0]
                    if n["type"] == "VARREF" and None not in at and len(at) == len((s := self.shape(self.tree.at[n["varp"]])).dims): some[n["varp"]] += 1; self.places.setdefault(n["varp"], set()).add(functools.reduce(lambda x, y: x * y[1] + y[0], zip(at[::-1], s.dims), 0))
            self.places = {v: x for v, x in self.places.items() if whole[v] == some[v]}
        v, k = element; return v not in self.places or k in self.places[v]

    def split(self, v, s): return s.words() <= SMALL or s.words() <= LARGE and v in self.single

    # ---------- variables
    def shape(self, n):
        s = self.tree.shape(n.get("dtypep"))
        if s is None or not s.width: raise Unread(f"{n['type']} {n.get('name', '')}: not made of bits")
        return s

    def write(self, key, value):
        if self.undo and key not in self.undo[-1]: self.undo[-1][key] = self.now.get(key)
        self.now[key] = value

    def initial(self, v):
        """the value of a variable that nobody has written, from its declaration"""
        d = self.tree.at[v]; s = self.shape(d); given = (d.get("valuep") or [None])[0]
        fresh = (lambda w: self.bits(w, 0)) if v in self.still else self.fresh   # what nobody ever writes
        if not s.dims: self.now[v] = fresh(s.width) if given is None else self.wider(self.value(given), s.width); return
        if not self.split(v, s): self.now[v] = self.m.mk_const(self.m.mk_array_sort(self.m.mk_bv_sort(max(1, (s.words() - 1).bit_length())), self.m.mk_bv_sort(s.width)), f"dirty{v}")
        if given is not None or self.split(v, s):
            for k, x in enumerate(self.elements(given, s, s.dims) if given is not None else [fresh(s.width) for _ in range(s.words())]):
                if self.split(v, s): self.now[v, k] = x
                else: self.put(v, s, self.bits(32, k), x)

    def elements(self, n, s, dims):
        """the values of an array written with all its elements, one inside another when it has more than one dimension"""
        if not dims: return [self.wider(self.value(n), s.width)]
        if n is None or n["type"] not in ("INITARRAY", "CONSARRAY"): raise Unread("a whole array" if n is None else n["type"])
        given = {int(x.get("index", 0)): x["valuep"][0] for x in n.get("itemsp", n.get("initsp", []))}; rest = (n.get("defaultp") or [None])[0]; made = {}

        def part(k):
            x = given.get(k, rest)
            if x is None: raise Unread("an array whose elements are not all given")
            if x["addr"] not in made: made[x["addr"]] = self.elements(x, s, dims[1:])
            return made[x["addr"]]
        return [y for k in range(dims[0]) for y in part(k)]

    def of(self, n):
        """the variable that a VARREF means: its own, or the one that the caller has given for it"""
        v = n["varp"]; return self.alias.get(v, v)

    def whole(self, v):
        """all of a variable: {key: value}"""
        s = self.shape(self.tree.at[v])
        if s.dims and self.split(v, s): self.get(v, s, self.bits(32, 0)); return {(v, k): self.now[v, k] for k in range(s.words())}
        if v not in self.now: self.initial(v)
        return {v: self.now[v]}

    def get(self, v, s, at):
        if (v, 0) not in self.now and v not in self.now: self.initial(v)
        if not self.split(v, s): array = self.now[v]; return Bits(s.width, self.m.mk_term(Kind.ARRAY_SELECT, [array, self.term(self.wider(at, array.sort().array_index().bv_size()))]))
        if at.number is not None: return self.now[v, at.value] if at.value < s.words() else self.fresh(s.width)
        return self.chosen(at, [self.now[v, k] for k in range(s.words())])

    def chosen(self, at, elements):
        """the element number `at`; nobody knows what is past the last one, but the C++ has already looked at the bounds"""
        if len(elements) == 1: return elements[0]
        k = (len(elements) - 1).bit_length() - 1; low, up = elements[:1 << k], elements[1 << k:]
        return self.choice(self.part(at, k, 1), self.chosen(at, up), self.chosen(at, low))

    def value_of(self, v, k=None):
        """what a variable, or an element of it, is worth now"""
        s = self.shape(self.tree.at[v])
        if k is not None: return self.get(v, s, self.bits(32, k))
        if v not in self.now: self.initial(v)
        return self.now[v]

    def put(self, v, s, at, value):
        if not self.split(v, s):
            if v not in self.now: self.initial(v)
            array = self.now[v]; self.write(v, self.m.mk_term(Kind.ARRAY_STORE, [array, self.term(self.wider(at, array.sort().array_index().bv_size())), self.term(value)])); return
        if (v, 0) not in self.now: self.initial(v)   # all of its elements are there, or none
        if at.number is not None:
            if at.value < s.words(): self.write((v, at.value), value)
            return
        self.get(v, s, self.bits(32, 0))
        for k in range(s.words()): self.write((v, k), self.choice(self.compared("EQ", at, self.bits(at.w, k)), value, self.now[v, k]))

    def place(self, n):
        """(variable, shape, position) of an ARRAYSEL, also of one inside another"""
        at = []
        while n["type"] == "ARRAYSEL": at.append(self.value(n["bitp"][0])); n = n["fromp"][0]
        if n["type"] != "VARREF": raise Unread(f"an element of {n['type']}")
        v = self.of(n); return v, (s := self.shape(self.tree.at[v])), self.position(at[::-1], s)

    def row(self, n):
        """(variable, shape, position of the first element, how many) of a whole array, or of one of its rows"""
        at = []
        while n["type"] == "ARRAYSEL": at.append(self.value(n["bitp"][0])); n = n["fromp"][0]
        if n["type"] != "VARREF": raise Unread("a whole array")
        v = self.of(n); s = self.shape(self.tree.at[v]); left = len(s.dims) - len(at); return v, s, self.position([*at[::-1], *[self.bits(32, 0)] * left], s), math.prod(s.dims[len(at):])

    def position(self, at, s):
        if len(at) != len(s.dims): raise Unread("a row of an array")
        out = self.bits(32, 0)
        for a, n in zip(at, s.dims): out = self.calculated("ADD", self.calculated("MUL", out, self.bits(32, n)), self.wider(a, 32))
        return out

    # ---------- expressions
    def with_sign(self, n, w):
        """an operand as a number with sign of w bits: VL_EXTENDS_* repeats the last of its own bits and leaves what there is above them"""
        x = self.value(n); own = min(self.least.get(n["addr"], x.w), x.w); out = self.wider(self.part(x, 0, own), w, True); above = ones(x.w) ^ ones(own)
        return out if x.known & above == above and not x.value & above else self.calculated("OR", out, self.wider(x, w))

    def value(self, n):
        op = n["type"]; inside = lambda k: self.value(n[k][0])   # noqa: E731
        if op == "VARREF":
            v = self.of(n)
            if v not in self.now:
                if self.shape(self.tree.at[v]).dims: raise Unread("a whole array")
                self.initial(v)
            if not isinstance(self.now[v], Bits): raise Unread("a whole array")
            return self.now[v]
        if op == "ARRAYSEL": return self.get(*self.place(n))
        if op == "CCALL": return self.call(n)
        if op == "CMETHODHARD": return self.looked(n)
        w = self.shape(n).width
        if op == "CONST":
            x = T.number(n)
            if x is None: raise Unread(f"a number with digits x: {n['name']}")
            return self.bits(w, x)
        if op == "CCAST": return self.wider(inside("lhsp"), w)
        if op == "EXTENDS": return self.with_sign(n["lhsp"][0], w)
        if op == "EXTEND": return self.wider(inside("lhsp"), w)
        if op == "NOT": return self.flipped(self.wider(inside("lhsp"), w))
        if op == "NEGATE": return self.calculated("SUB", self.bits(w, 0), self.wider(inside("lhsp"), w))
        if op in CALCULATED and op != "MULS": return self.calculated(op, *(self.wider(inside(k), w) for k in ("lhsp", "rhsp")))
        if op == "MULS": return self.calculated(op, *(self.with_sign(n[k][0], w) for k in ("lhsp", "rhsp")))
        if op in COMPARED and op[-1] == "S": return self.wider(self.compared(op, *(self.with_sign(n[k][0], max(64, self.shape(n[k][0]).width)) for k in ("lhsp", "rhsp"))), w)
        if op in COMPARED: a, b = inside("lhsp"), inside("rhsp"); size = max(a.w, b.w); return self.wider(self.compared(op, *(self.wider(x, size) for x in (a, b))), w)
        if op in DIVIDED: return self.divided(op, *(self.with_sign(n[k][0], w) if op[-1] == "S" else self.wider(inside(k), w) for k in ("lhsp", "rhsp")))
        if op.startswith("SHIFTRS"): return self.shifted(op, self.with_sign(n["lhsp"][0], w), inside("rhsp"), w)
        if op in SHIFTED: return self.shifted(op, inside("lhsp"), inside("rhsp"), w)
        if op == "COND": c = self.any(inside("condp")); return self.wider(inside("thenp" if c.value else "elsep"), w) if c.number is not None else self.choice(c, *(self.wider(inside(k), w) for k in ("thenp", "elsep")))
        if op == "WORDSEL": a, k = inside("fromp"), inside("bitp"); return self.part(a, 32 * k.value, 32) if k.number is not None else self.chosen(k, [self.part(a, x, 32) for x in range(0, a.w, 32)])
        if op == "SEL": a, k, own = inside("fromp"), inside("lsbp"), min(self.least.get(n["addr"], w), w); return self.wider(self.part(a, k.value, own) if k.number is not None else self.part(self.shifted("SHIFTR", a, k, a.w), 0, own), w)
        if op == "CONCAT": return self.wider(self.joined(inside("lhsp"), inside("rhsp")), w)
        if op == "REPLICATE":
            a, k = inside("srcp"), T.number(n["countp"][0]); out = a
            for _ in range(k - 1): out = self.joined(out, a)
            return self.wider(out, w)
        if op in ("REDOR", "LOGNOT", "REDAND", "REDXOR"):
            a = inside("lhsp")
            if op == "REDXOR":
                out = self.part(a, 0, 1)
                for k in range(1, a.w): out = self.calculated("XOR", out, self.part(a, k, 1))
                return self.wider(out, w)
            return self.wider(self.any(a) if op == "REDOR" else self.flipped(self.any(a)) if op == "LOGNOT" else self.compared("EQ", a, self.bits(a.w, ones(a.w))), w)
        if op in ("LOGAND", "LOGOR"):
            a, b = (self.any(inside(k)) for k in ("lhsp", "rhsp")); return self.wider(self.calculated(op[3:], a, b), w)
        if op in ("COUNTONES", "ONEHOT", "ONEHOT0"):
            a = inside("lhsp"); out = self.bits(32, 0)
            for k in range(a.w): out = self.calculated("ADD", out, self.wider(self.part(a, k, 1), 32))
            return self.wider(out if op == "COUNTONES" else self.compared("EQ" if op == "ONEHOT" else "LTE", out, self.bits(32, 1)), w)
        if op == "TRIGGERED":
            v = self.of(n["trigRefp"][0]); s = self.shape(self.tree.at[v]); out = self.bits(1, 0)
            for k in map(int, str(n["indices"]).replace(",", " ").split()): out = self.calculated("OR", out, self.part(self.get(v, s, self.bits(32, k // 64)), k % 64, 1))
            return self.wider(out, w)
        if op == "CLOG2":
            a = inside("lhsp"); less = self.calculated("SUB", a, self.bits(a.w, 1)); out = self.bits(32, 0)
            for k in range(a.w): out = self.choice(self.part(less, k, 1), self.bits(32, k + 1), out)
            return self.wider(self.choice(self.any(a), out, self.bits(32, 0)), w)
        if op == "MATCHMASKED": return self.wider(self.matched(inside("lhsp"), inside("matchp")), w)
        if op == "STREAML" and (k := T.number(n["rhsp"][0])):
            a = inside("lhsp"); own = min(self.least.get(n["lhsp"][0]["addr"], a.w), a.w); out = None
            for at in range(0, own, k): piece = self.part(a, at, min(k, own - at)); out = piece if out is None else self.joined(out, piece)
            return self.wider(out, w)
        if op == "STREAMR": x = inside("lhsp"); return self.wider(self.part(x, 0, min(self.least.get(n["lhsp"][0]["addr"], x.w), x.w)), w)
        if op in ("POW", "POWSS", "POWSU", "POWUS"): return self.power(op, inside("lhsp"), inside("rhsp"), w, self.least.get(n["addr"], w), self.least.get(n["rhsp"][0]["addr"], 32))
        if op == "EXPRSTMT": self.run(n.get("stmtsp", [])); return self.wider(inside("resultp"), w)
        if op == "CEXPR" and any("assertCtlGet" in x.get("text", "") or "assertOn" in x.get("text", "") for x in T.walk(n)): return self.bits(w, 1)   # nobody has asked Verilator not to look at the assertions
        raise Unread(op)

    def power(self, op, a, by, w, own, bits):
        """VL_POW_* and VL_POWSS_*: own, bits: those of the result and of the exponent"""
        a = self.wider(a, w); one, zero, bits = self.bits(w, 1), self.bits(w, 0), min(bits, by.w); out, p = one, a
        for k in range(bits):
            if by.number is not None and not by.value >> k: break
            if k: p = self.calculated("MUL", p, p)
            out = self.choice(self.part(by, k, 1), self.calculated("MUL", out, p), out)
        if op[-2:] in ("SS", "US"):   # one divided by it
            less = self.choice(self.compared("EQ", a, self.bits(w, ones(own))), self.choice(self.part(by, 0, 1), self.bits(w, ones(own)), one), zero) if op == "POWSS" else zero
            out = self.choice(self.part(by, bits - 1, 1), self.choice(self.compared("EQ", a, one), one, less), out)
        return out

    def looked(self, n):
        """what a method of an array gives: something about all its elements"""
        elements = lambda x: (lambda v, s, first, k: [self.get(v, s, self.calculated("ADD", first, self.bits(32, j))) for j in range(k)] if k <= LARGE else [])(*self.row(x)); mine = elements(n["fromp"][0]); name, args = n["name"], n.get("pinsp", [])   # noqa: E731
        w = self.shape(n).width
        if name == "neq" and mine and args[0]["type"] in ("VARREF", "ARRAYSEL"):
            out = self.bits(1, 0)
            for a, b in zip(mine, elements(args[0]), strict=True): out = self.calculated("OR", out, self.compared("NEQ", a, b))
            return self.wider(out, w)
        raise Unread(f"the method {name}")

    def matched(self, a, table):
        """the first row {what counts, how much it is} of a table that a value has (VL_MATCHMASKED_*)"""
        w = a.w if a.w > 64 else 64 if a.w > 32 else 32; a = self.wider(a, w); rows = []
        if table.number is None: raise Unread("a table that is not a constant")
        for k in range(table.w // (2 * w)):
            mask, bits = (self.part(table, w * (2 * k + j), w) for j in (0, 1)); found = self.compared("EQ", self.calculated("AND", a, mask), bits); rows.append((found, k))
            if found.number == 1: break
        else: raise Unread("a table without a last row")
        out = self.bits(32, rows[-1][1])
        for found, k in rows[-2::-1]: out = self.choice(found, self.bits(32, k), out)
        return out

    # ---------- statements
    def branch(self, c, one, other):
        """one() if c, otherwise other()"""
        if c.number is not None: return one() if c.value else other()
        ways = []
        for x, work in enumerate((other, one)):
            self.undo.append({}); self.path.append((c, x)); work(); self.path.pop(); back = self.undo.pop(); ways.append({k: self.now[k] for k in back}); self.now.update({k: x for k, x in back.items() if x is not None})
            for k in [k for k, x in back.items() if x is None]: del self.now[k]
        b, a = ways
        for k in dict.fromkeys((*a, *b)): self.write(k, self.merged(c, *(way[k] if k in way else self.now.get(k) for way in (a, b))))

    def merged(self, c, a, b):
        if isinstance(a, Queue) or isinstance(b, Queue): a, b = a or Queue(), b or Queue()
        if a is None or b is None: return b if a is None else a   # a variable of only one of the two ways: outside of it nobody reads it
        if isinstance(a, Queue): k = next((k for k, (x, y) in enumerate(zip(a.items, b.items)) if x is not y), min(len(a.items), len(b.items))); return Queue([*a.items[:k], *((self.calculated("AND", c, x[0]), *x[1:]) for x in a.items[k:]), *((self.calculated("AND", self.flipped(c), x[0]), *x[1:]) for x in b.items[k:])])
        if isinstance(a, Bits): return self.choice(c, a, b)
        return a if a == b else self.m.mk_term(Kind.ITE, [self.m.mk_term(Kind.EQUAL, [self.term(c), self.term(self.bits(1, 1))]), a, b])

    def run(self, list_, then=lambda: None):
        """the statements, and then what follows them, if nothing has left the list before: inside the same branch, because there the counters of a loop are still numbers"""
        for k, n in enumerate(list_):
            self.statement(n); done = self.now[self.done]
            if done.number == 1: return
            if done.number is None: self.unless(done, lambda: self.run(list_[k + 1:], then)); return   # noqa: B023
        then()

    def unless(self, done, work):
        """what is left of a list or of a loop, where it has not been left already"""
        def go_on(): self.write(self.done, self.bits(1, 0)); work()
        self.branch(done, lambda: self.write(self.done, self.bits(1, 1)), go_on)

    def statement(self, n):
        op = n["type"]
        if op == "VAR" and "varp" not in n: self.forget(n)
        elif op in SKIPPED:
            if op == "CSTMT" and not any("VL_DEBUG" in x.get("text", "") for x in T.walk(n) if x["type"] == "TEXT"): raise Unread("C++ written as it is")
        elif op.startswith("ASSIGN"): self.assign(n["lhsp"][0], n["rhsp"][0])
        elif op == "IF": self.branch(self.any(self.value(n["condp"][0])), lambda: self.run(n.get("thensp", [])), lambda: self.run(n.get("elsesp", [])))
        elif op == "CLOCALSCOPE": self.run(n.get("stmtsp", []))
        elif op == "STMTEXPR":
            x = n["exprp"][0]
            if x["type"] == "CMETHODHARD": self.method(x)
            elif x["type"] == "CCALL": self.call(x)
            else: raise Unread(x["type"])
        elif op == "LOOP": self.loop(n)
        elif op == "LOOPTEST": self.branch(self.any(self.value(n["condp"][0])), lambda: None, lambda: self.leave("#loop"))
        elif op == "CRETURN": self.write("#out", self.value(n["lhsp"][0])); self.leave("#return")
        elif op == "JUMPGO": self.leave("#" + n["blockp"])
        elif op == "JUMPBLOCK": self.within("#" + n["addr"], lambda: self.run(n.get("stmtsp", [])))
        else: raise Unread(op)

    def leave(self, name):
        """what follows is not done, up to the end of the loop or of the block"""
        self.write(self.done, self.bits(1, 1)); self.write(name, self.bits(1, 1))

    def within(self, name, work):
        """a loop or a block: what has left it goes on after it, what has left more than it does not"""
        old = self.now.get(name) or self.bits(1, 0); self.write(name, self.bits(1, 0)); work(); self.write(self.done, self.calculated("AND", self.now[self.done], self.flipped(self.now[name]))); self.write(name, old)

    def forget(self, d):
        """a variable of a function begins again with nothing in it"""
        s = self.tree.shape(d.get("dtypep"))
        for k in (d["addr"], *((d["addr"], k) for k in range(s.words() if s and s.dims and self.split(d["addr"], s) else 0))):
            if k in self.now: self.write(k, None); del self.now[k]

    def loop(self, n):
        turns = [0]

        def again():
            while True:
                turns[0] += 1; deep, here = len(self.undo), []
                if turns[0] > ROUNDS: raise Unread("a loop that does not end")
                if self.path and turns[0] % TURNS == 0 and not self.possible(self.bits(1, 1)): return
                self.run(n.get("stmtsp", []), lambda: here.append(1) if len(self.undo) == deep else again())   # noqa: B023
                if not here: return
        self.within("#loop", again)

    def assign(self, to, given):
        if given["type"] == "CRESET": self.reset(to); return
        if to["type"] == "VARREF":
            v = self.of(to); s = self.shape(self.tree.at[v])
            if s.dims:
                if given["type"] in ("INITARRAY", "CONSARRAY"):
                    for k, x in enumerate(self.elements(given, s, s.dims)): self.put(v, s, self.bits(32, k), x)
                    return
                if given["type"] != "VARREF" or self.split(v, s) != self.split(self.of(given), s):
                    u, r, first, n = self.row(given)
                    if n > LARGE: raise Unread("a large row of an array")
                    for k, x in enumerate([self.get(u, r, self.calculated("ADD", first, self.bits(32, k))) for k in range(n)]): self.put(v, s, self.bits(32, k), x)
                    return
                u = self.of(given); other = self.whole(u); self.whole(v)
                for k, x in other.items(): self.write((v, k[1]) if isinstance(k, tuple) else v, x)
                return
            self.write(v, self.wider(self.value(given), s.width)); return
        if to["type"] == "ARRAYSEL" and self.shape(to).dims:
            v, s, start, n = self.row(to); u, r, first, _ = self.row(given)
            if n > LARGE: raise Unread("a large row of an array")
            for k, x in enumerate([self.get(u, r, self.calculated("ADD", first, self.bits(32, k))) for k in range(n)]): self.put(v, s, self.calculated("ADD", start, self.bits(32, k)), x)
            return
        x = self.value(given)
        if to["type"] == "ARRAYSEL": v, s, at = self.place(to); self.put(v, s, at, self.wider(x, s.width)); return
        if to["type"] in ("WORDSEL", "SEL"):
            f = to["fromp"][0]; old = self.value(f); k = self.value(to["bitp" if to["type"] == "WORDSEL" else "lsbp"][0]); w = 32 if to["type"] == "WORDSEL" else self.least.get(to["addr"], self.shape(to).width); k = self.calculated("MUL", self.wider(k, 40), self.bits(40, w)) if to["type"] == "WORDSEL" else k; x = self.wider(x, w)
            if k.number is None and to["type"] == "WORDSEL":
                new = None
                for j in range(0, old.w, 32): word = self.part(old, j, min(32, old.w - j)); word = self.choice(self.compared("EQ", k, self.bits(40, j)), self.part(x, 0, word.w), word); new = word if new is None else self.joined(word, new)
            elif k.number is not None:
                low = k.value; w = min(w, old.w - low)
                if w <= 0: return
                new = self.wider(x, w)
                if low: new = self.joined(new, self.part(old, 0, low))
                if low + w < old.w: new = self.joined(self.part(old, low + w, old.w - low - w), new)
            else: mask = self.shifted("SHIFTL", self.bits(old.w, ones(w)), k, old.w); new = self.calculated("OR", self.calculated("AND", old, self.flipped(mask)), self.shifted("SHIFTL", self.wider(x, old.w), k, old.w))
            if f["type"] == "VARREF": self.write(self.of(f), new)
            elif f["type"] == "ARRAYSEL": self.put(*self.place(f), new)
            else: raise Unread(f"a write in {f['type']}")
            return
        raise Unread(f"a write in {to['type']}")

    def reset(self, to):
        """a variable takes its first value, that is 0 unless one asks Verilator for something else; those of a function may be left as they are"""
        if to["type"] != "VARREF": raise Unread(f"a first value for {to['type']}")
        v = self.of(to); d = self.tree.at[v]; s = self.shape(d); first = self.fresh(s.width) if d.get("noReset") else self.bits(s.width, 0)
        if s.dims and not self.split(v, s): raise Unread("the first value of a large array")
        for k in range(s.words()) if s.dims else (None,): self.write(v if k is None else (v, k), first)

    def call(self, n):
        f = self.tree.at[n["funcp"]]; given, ports = n.get("argsp", []), f.get("argsp", [])
        if self.depth > 100 or len(given) != len(ports): raise Unread("a call")
        old, self.alias = self.alias, dict(self.alias); values = []
        for p, a in zip(ports, given):
            if p.get("direction") in ("REF", "CONSTREF", "OUTPUT", "INOUT") or self.shape(p).dims:
                if a["type"] != "VARREF": raise Unread("a call that gives a part of a variable")
                values.append((p, old.get(a["varp"], a["varp"])))
            else: self.alias, inner = old, self.alias; values.append((p, self.wider(self.value(a), self.shape(p).width))); self.alias = inner
        for p, x in values:
            if isinstance(x, Bits): self.alias.pop(p["addr"], None); self.write(p["addr"], x)
            else: self.alias[p["addr"]] = x
        for d in f.get("varsp", []): self.forget(d)
        self.depth += 1; done, out = self.now[self.done], self.now["#out"]; self.write(self.done, self.bits(1, 0)); self.write("#out", None); self.run([*f.get("initsp", []), *f.get("stmtsp", []), *f.get("finalsp", [])]); found = self.now["#out"]
        self.write(self.done, done); self.write("#out", out); self.depth -= 1; self.alias = old; return found

    def method(self, n):
        """the queue of the writes with <= to an array in a loop"""
        q = self.of(n["fromp"][0]); name, args = n["name"], n.get("pinsp", []); old = self.now.get(q) or Queue()
        if name == "enqueue": x, *at = args; self.write(q, Queue([*old.items, (self.bits(1, 1), [self.value(a) for a in at], self.value(x))]))
        elif name == "commit" and args[0]["type"] == "VARREF":
            v = self.of(args[0]); s = self.shape(self.tree.at[v])
            for on, (*at,), x in old.items:
                mask = self.wider(at.pop(0), s.width) if len(at) > len(s.dims) else self.bits(s.width, ones(s.width)); k = self.position(at, s); there = self.get(v, s, k)   # a mask: only a part of the element is written
                self.put(v, s, k, self.choice(on, self.calculated("OR", self.calculated("AND", self.wider(x, s.width), mask), self.calculated("AND", there, self.flipped(mask))), there))
            self.write(q, Queue())
        elif name == "fill" and n["fromp"][0]["type"] == "VARREF" and self.split(q, s := self.shape(self.tree.at[q])):
            x = self.wider(self.value(args[0]), s.width)
            for k in range(s.words()): self.write((q, k), x)
        else: raise Unread(f"the method {name}")

    # ---------- the program: VerilatedEvalLoop::evalImpl
    def function(self, name, *given):
        f = self.functions.get(name)
        if f is None: return self.bits(1, 0)
        for p, x in zip(f.get("argsp", []), given): self.write(p["addr"], self.wider(x, self.shape(p).width))
        for d in f.get("varsp", []): self.forget(d)
        self.write(self.done, self.bits(1, 0)); self.write("#out", None); self.run([*f.get("initsp", []), *f.get("stmtsp", []), *f.get("finalsp", [])]); self.write(self.done, self.bits(1, 0)); out = self.now["#out"]; return self.bits(1, 0) if out is None else self.any(out)

    def possible(self, c):
        """c can be 1 where we are"""
        solver = timed_solver(self.m); count = [0]; one = self.term(self.bits(1, 1)); is_ = lambda a, x: self.m.mk_term(Kind.EQUAL, [self.term(a), one if x else self.term(self.bits(1, 0))])   # noqa: E731

        def enough(): count[0] += 1; return count[0] > STEPS[0]
        if self.asked > ASKED: raise Unread("the program of Verilator goes round too many times")
        solver.configure_terminator(enough); found = solver.check_sat(*(is_(a, x) for a, x in self.path), is_(c, 1)); self.asked += count[0] + 1; return found != bitwuzla.Result.UNSAT

    def until(self, work):
        """do {...} while (work(first time))"""
        turns = [0]

        def again(first):
            more = work(first); turns[0] += 1
            if more.number is None and turns[0] > 1 and not self.possible(more): return
            if turns[0] > TURNS and more.number != 0: raise Unread("a loop of the scheduler with no known end")
            self.branch(more, lambda: again(False), lambda: None)
        again(True)

    def settle(self): self.until(lambda first: self.function("_eval_stl", self.bits(1, first)))

    def before(self, name):
        """gives every __Vtrigprevexpr of a function, where Verilator keeps what a signal was worth, the value of now, and returns them"""
        if name not in self.functions: return set()
        wanted = {y["varp"] for f in self.reached({name}) for y in T.walk(f) if y["type"] == "VARREF" and y.get("access") != "RD" and "__Vtrigprev" in self.tree.at[y["varp"]]["name"]}
        self.undo.append({}); self.function(name, self.bits(1, 1)); back = self.undo.pop(); kept = {k: self.now[k] for k in back if (k[0] if isinstance(k, tuple) else k) in wanted}
        for k, x in back.items():
            if x is None: self.now.pop(k, None)
            else: self.now[k] = x
        self.now.update(kept); return set(kept)

    def step(self):
        """one call of eval()"""
        self.function("_eval_sample"); self.until(lambda first: self.function("_eval_ico", self.bits(1, first)))

        def active(_): return self.function("_eval_act")

        def inactive(_): self.until(active); return self.function("_eval_inact")

        def later(_): self.until(inactive); return self.function("_eval_nba")

        def observed(_): self.until(later); return self.function("_eval_obs")

        def reactive(_): self.until(observed); return self.function("_eval_react")
        self.until(reactive); self.function("_eval_postponed")


class Ours(Formula):
    """the netlist, for the same solver"""

    def tick(self, inputs, state, memories):
        """function that gives the term of a node, from the terms of the inputs, of the registers and of the memories"""
        known = {**inputs, **state}; fnx = self.fnx; self.memories = (memories, {})

        def term(i):
            todo = [i]
            while todo:
                x = todo[-1]
                if x in known: todo.pop(); continue
                op, w, args, numbers = fnx.nodi[x]; missing = [a for a in args[op == "memr":] if a not in known]
                if missing: todo += missing
                else: known[x] = self.made(op, w, args, numbers, 0, known.get)
            return known[i]
        return term

    def words(self):
        """{memory: any content}, with addresses as wide as the widest one that is used"""
        out, m, fnx = {}, self.manager, self.fnx
        for j, d in fnx.mems.items():
            at = max(1, (d["profondita"] - 1).bit_length(), *(fnx.larghezze[a] for _, a, _ in d["scritture"]), *(fnx.larghezze[a[1]] for op, _, a, _ in fnx.nodi.values() if op == "memr" and a[0] == j))
            out[j] = m.mk_const(m.mk_array_sort(m.mk_bv_sort(at), m.mk_bv_sort(d["larghezza"])), f"m{j}")
        return out

    def after(self, term, state, edges):
        """({register: term}, {memory: term}) at the end of a tick where these edges of the clocks happen. term: what `tick` has given back"""
        m, fnx = self.manager, self.fnx; on = lambda i: m.mk_term(Kind.EQUAL, [term(i), self.one]); later, stored = {}, dict(self.memories[0])   # noqa: E731
        for i, d in fnx.regs.items():
            (domain, gate), reset = fnx.dom_reg[i], fnx.areset.get(i); new = state[i]
            if domain in edges:
                new = m.mk_term(Kind.ITE, [on(reset[0]), term(reset[1]), term(d["next"])]) if reset else term(d["next"])
                if gate is not None: new = m.mk_term(Kind.ITE, [on(gate), new, state[i]])
            later[i] = m.mk_term(Kind.ITE, [on(reset[2]), term(reset[1]), new]) if reset else new
        for j, d in fnx.mems.items():
            for (en, at, x), (domain, gate) in zip(d["scritture"], fnx.dom_memw.get(j, [])):
                if domain in edges: stored[j] = m.mk_term(Kind.ITE, [on(en) if gate is None else m.mk_term(Kind.AND, [on(en), on(gate)]), m.mk_term(Kind.ARRAY_STORE, [stored[j], self.wider(term(at), stored[j].sort().array_index().bv_size()), term(x)]), stored[j]])
        return later, stored


class Widths:
    """the widths of the nodes of a graph, as those of a circuit"""

    def __init__(self, g): self.g = g

    def __getitem__(self, i): return self.g.width(i)


class Rest(Formula):
    """what a node of the graph of the translator is worth in a circuit at rest, as Netlist.reader says it for numbers"""

    def __init__(self, net, fnx, m, k, before, inputs, state, memories):
        super().__init__(net, fnx, m); self.k, self.before, self.state, self.kept, self.done = k, before, state, memories, {}; self.given = {n: inputs[i] for i, n, _ in fnx.ingressi}; self.larghezze, self.fnx = Widths(net.g), self   # `made` only asks for the widths
        self.senses = {s.index: s for s in net.senses.values()}

    def under(self, i):
        """(the nodes that this one needs, what it is worth once they are known)"""
        net, m = self.net, self.manager; op, w, args, numbers = net.g.nodes[i]; bits = lambda x: m.mk_bv_value(m.mk_bv_sort(w), x)   # noqa: E731
        if op in ("in", "was", "clock"): n = numbers[0]; return (), lambda: bits(self.before[n]) if n in self.before else self.given[n] if n in self.given else m.mk_const(m.mk_bv_sort(w), f"{n}~old")
        if op == "state": j = net.state_ids.get(tuple(numbers)); return (), lambda: m.mk_const(m.mk_bv_sort(w), f"unknown{i}") if j is None else self.state[j]
        if op == "level": return (), lambda: bits(net.rest(numbers[0], self.before, self.k))
        if op == "past": x = net.free.resolve(numbers[0]); return (x,), lambda: self.done[x]
        if op == "memr" and numbers[0] in net.memory_ids:
            j = net.memory_ids[numbers[0]]; memory = self.kept[j]; size = memory.sort().array_index().bv_size(); wide = net.g.width(args[0]) + 32
            return (args[0],), lambda: m.mk_term(Kind.ITE, [m.mk_term(Kind.BV_ULT, [self.wider(self.done[args[0]], wide), m.mk_bv_value(m.mk_bv_sort(wide), net.shape(numbers[0]).words())]), m.mk_term(Kind.ARRAY_SELECT, [memory, self.cut(self.done[args[0]], size)]), bits(0)])
        if op in ("junk", "aref", "memr"): return (), lambda: m.mk_const(m.mk_bv_sort(w), f"unknown{i}")
        if not args and op != "const": x = self.senses[numbers[0]].free; return (x,), lambda: self.done[x]
        return args, lambda: self.made(op, w, args, numbers, 0, self.done.get)

    def cut(self, x, w): n = x.sort().bv_size(); return self.wider(x, w) if n <= w else self.manager.mk_term(Kind.BV_EXTRACT, [x], [w - 1, 0])

    def term(self, i, when=0):
        stack = [i]
        while stack:
            needs, work = self.under(stack[-1]); missing = [x for x in needs if x not in self.done]
            if len(stack) > 100_000: raise Unread("a signal made from itself")
            if missing: stack += missing
            else: self.done[stack.pop()] = work()
        return self.done[i]


class Proof:
    """same: how many outputs, registers and memories can never differ, in one of the ticks of the pattern of the clocks; differ: {name: (ours, theirs)} for those where the solver has found that they do, open: the names of those where it
    has not answered. scenes: [(number of the tick, {leaf: value})], where they differ, as solver.Limits calls the leaves; ("old", name): what an input was worth before. reason: why something has not been asked at all"""

    def __init__(self, net, fnx, folder, clocks):
        self.net, self.fnx = net, fnx; self.same, self.differ, self.open, self.scenes, self.reason, self.effort, self.end = 0, {}, [], [], None, EFFORT, time.monotonic() + SECONDS; used = fnx.domini_usati(); names = {n for _, n, _ in fnx.ingressi}
        levels = lambda t: {n: int(t >= f and (t - f) // (p // 2) % 2 == 0) for n, (p, f) in clocks.items()}   # noqa: E731
        try:
            if any(n.startswith("junk~") for n in names): raise Unread("a translation with values that nobody knows")
            tree = T.last(folder)
            if used:
                turns = calendario.tick_attivi(fnx.clocks, used)[1]; whole = calendario.tick_attivi(fnx.clocks, used)[0]; last = turns[-1][0] - whole
                for turn, (t, edges) in enumerate(turns):   # from the tick before, when everything was at rest, up to this one
                    way = [levels(u + whole if u < 0 else u) for u in range(last, t + 1)]; last = t; self.tick(tree, folder, turn, t, edges, [x for k, x in enumerate(way) if not k or k > len(way) - 3 or x != way[k - 1]])
            else:
                for x in ({tuple(levels(t).items()) for t in range(max([1, *(p for n, (p, _) in clocks.items() if n in names)]))}): self.tick(tree, folder, None, 0, (), [dict(x)] * 2)
        except (Unread, T.Stop) as e: self.reason = str(e)
        except RecursionError: self.reason = "too deep"

    def said(self):
        """for the result of the comparison"""
        total = self.same + len(self.differ) + len(self.open)
        if self.reason or not total: return f", NOT PROVED: {self.reason}" if self.reason else ""
        return ", proved for all the states" if self.same == total else f", proved {self.same} of {total}, NOT PROVED {', '.join([*self.differ, *self.open][:3])}"

    def tick(self, tree, folder, turn, k, active, way):
        """tick number k. A state at rest with some inputs, the edges that start nothing, new inputs, then the edges of this tick. way: the levels of the clocks in all these moments"""
        before, after = way[0], way[-1]
        net, fnx = self.net, self.fnx; m = bitwuzla.TermManager(); model = Model(tree, folder, m); names = model.names; const = lambda w, n: m.mk_const(m.mk_bv_sort(w), n)   # noqa: E731
        number = lambda w, x: m.mk_bv_value(m.mk_bv_sort(w), x); same = lambda a, b: m.mk_term(Kind.EQUAL, [a, b])   # noqa: E731
        old, inputs = ({i: number(w, level[n]) if n in level else const(w, f"{n}{when}") for i, n, w in fnx.ingressi} for when, level in (("~old", before), ("", way[-2]))); state = {i: const(d["larghezza"], f"r{i}") for i, d in fnx.regs.items()}
        size = {j: max(1, (d["profondita"] - 1).bit_length()) for j, d in fnx.mems.items()}; memories = Ours(net, fnx, m).words(); address = {j: x.sort().array_index().bv_size() for j, x in memories.items()}; first = Ours(net, fnx, m).tick(old, state, memories)
        worth = Rest(net, fnx, m, k, before, old, state, memories).term
        for i, r in net.added_ids.items(): state[r] = worth(i)

        # Verilator: what its first instructions leave, then any state, then everything that follows from it
        model.still = {*names.values()} - model.moving
        for x in ("_eval_static", "_eval_initial"): model.function(x)
        begun = {x: y for x, y in model.now.items() if (x[0] in model.moving and model.changes(x) if isinstance(x, tuple) else x in model.moving)}
        for x in begun: del model.now[x]
        for x in {x[0] for x in begun if isinstance(x, tuple)} & {x[0] for x in model.now if isinstance(x, tuple)}:   # an array where some elements never change
            for k in range((s := model.shape(tree.at[x])).words()): model.now.setdefault((x, k), model.fresh(s.width))
        places = {v: names[net.names[v]] for v in {*(v for v, _ in net.state_ids), *net.memory_ids} if net.names[v] in names}
        model.single |= {places[v] for v, _ in net.state_ids if v in places} | {names[n] for n in (*net.inputs.values(), *net.outputs.values()) if n in names}; kept = {places[v] for v in net.memory_ids if v in places}; model.single -= kept
        for x in [x for x in model.now if (x[0] if isinstance(x, tuple) else x) in kept]: del model.now[x]   # its words are those of our memory

        def send(leaves):
            """the values of the inputs that are not clocks"""
            given = {n: leaves[i] for i, n, _ in fnx.ingressi}
            for v, n in net.inputs.items():
                s, to = net.shape(v), names.get(n)
                if to is None: raise Unread("an input that is not there")
                if s.dims and not model.split(to, s): raise Unread("a port that is a large array")
                for j, x in enumerate(ports(n, s)):
                    if n not in before: model.now[(to, j) if s.dims else to] = Bits(s.width, given[x]) if x in given else model.fresh(s.width)

        def clocks(levels):
            for n, x in levels.items():
                if n in names: model.now[names[n]] = model.bits(1, x)
        for name, v in names.items():
            if name.startswith("__V") and "Triggered" in name or name.startswith("__Vdly_Set"):
                for x in model.whole(v): model.now[x] = model.bits(model.now[x].w, 0)   # nothing waits
        send(old); clocks(before)
        for (v, j), i in net.state_ids.items():
            s = net.shape(v)
            if v not in places: continue
            if not model.split(places[v], s): raise Unread("a large array of registers")
            model.now[(places[v], j) if s.dims else places[v]] = Bits(s.width, state[i])
        for v in {v for v in net.registers if v not in net.memory_ids and net.names[v] in names}:
            s, to = net.shape(v), names[net.names[v]]
            for j in range(s.words()) if model.split(to, s) else ():
                if (v, j) not in net.live: model.now[(to, j) if s.dims else to] = model.bits(s.width, net.initial_value(v, j))   # an element that no process writes is a constant
        for v, j in net.memory_ids.items():
            if v not in places: raise Unread("a memory that is not there")
            s = net.shape(v)
            if model.split(places[v], s): model.now.update({(places[v], x): Bits(s.width, m.mk_term(Kind.ARRAY_SELECT, [memories[j], number(address[j], x)])) for x in range(s.words())})
            elif address[j] != size[j]: raise Unread("a memory with a longer address")
            else: model.now[places[v]] = memories[j]
        rules = []; zero = lambda w: model.bits(w, 0)   # noqa: E731
        for v, n in net.names.items():   # a bit that nobody writes never changes
            if (to := names.get(n)) not in model.moving or v in net.memory_ids or not (s := net.shape(v)).width or s.dims and not model.split(to, s): continue
            for j in range(s.words()):
                left = ones(s.width) ^ net.driven_bits(v, j); x = (to, j) if s.dims else to
                if not left or v in net.inputs: continue
                first_ = model.calculated("AND", begun.get(x, zero(s.width)), model.bits(s.width, left)); now = model.now.get(x)
                if now is None: model.now[x] = model.calculated("OR", model.calculated("AND", model.fresh(s.width), model.bits(s.width, ones(s.width) ^ left)), first_)
                else: rules.append(same(model.term(model.calculated("AND", now, model.bits(s.width, left))), model.term(first_)))
        for v, to in places.items():
            s = net.shape(v)
            for j in range(s.words()) if s.dims and v not in net.memory_ids else (): model.now.setdefault((to, j), model.fresh(s.width))
        model.settle(); clocked = model.before("_eval_act")   # nothing has just changed
        rules += [m.mk_term(Kind.IMPLIES, [same(first(on), number(1, 1)), same(state[i], first(value))]) for i, (_, value, on) in fnx.areset.items()]
        for s in [s for s in net.senses.values() if s.level]:   # a reset that is active has already done what it does
            for i in {i for p in net.edge if s in p.senses for v in p.runner.writes for j in net.elements(p, v) if v not in net.memory_ids and (i := net.state_ids.get((v, j))) is not None}: rules.append(m.mk_term(Kind.IMPLIES, [same(worth(s.free), number(1, int(s.kind == "POS"))), same(state[i], first(fnx.regs[i]["next"]))]))
        rules += [same(state[i], model.term(model.value_of(places[v], j if net.shape(v).dims else None))) for (v, j), i in net.state_ids.items() if v in net.latches and v in places]   # a latch that is open has the value of what enters
        for level in way[1:-1]: clocks(level); model.step()
        send(inputs)
        for x in model.before("_eval_ico") - clocked: model.now[x] = model.flipped(model.now[x])   # as if every input had changed: this only chooses what is worked out again
        model.step(); pairs = []; ours = Ours(net, fnx, m); term = ours.tick(inputs, state, memories); outs = dict(fnx.uscite)
        for v, n in net.outputs.items():
            s = net.shape(v)
            if names.get(n) is None or s.dims and not model.split(names[n], s): raise Unread("an output that is a large array")
            pairs += [(x, term(outs[x]), model.term(model.value_of(names[n], j if s.dims else None))) for j, x in enumerate(ports(n, s))]
        clocks(after); model.step(); edges = {*active, "*"}
        later, stored = ours.after(term, state, edges)
        if net.late_writes: raise Unread("writes of a clock made inside")
        end = Ours(net, fnx, m).tick(inputs, later, stored) if net.views else None
        for (v, j), i in net.state_ids.items():
            if v in places and (v, j) in net.live: s = net.shape(v); pairs.append((net.names[v] + (f"[{j}]" if s.dims else ""), end(outs[net.views[v, j]]) if (v, j) in net.views else later[i], model.term(model.value_of(places[v], j if s.dims else None))))
        spots = {j: {term(a[1]) for op, _, a, _ in fnx.nodi.values() if op == "memr" and a[0] == j} | {term(a) for _, a, _ in d["scritture"]} for j, d in fnx.mems.items()}   # the words that a scene has to say
        for v, j in net.memory_ids.items():
            s = net.shape(v)
            if model.split(places[v], s): pairs += [(f"{net.names[v]}[{x}]", m.mk_term(Kind.ARRAY_SELECT, [stored[j], number(address[j], x)]), model.term(model.now[places[v], x])) for x in range(s.words())]; continue
            any_ = const(address[j], f"any{j}"); spots[j].add(any_); rules.append(m.mk_term(Kind.BV_ULE, [any_, number(address[j], s.words() - 1)])); pairs.append((net.names[v], *(m.mk_term(Kind.ARRAY_SELECT, [x, any_]) for x in (stored[j], model.now[places[v]]))))
        self.ask(m, rules, pairs, turn, memories, spots, {**{("old", n): old[i] for i, n, _ in fnx.ingressi if n not in before}, **{n: inputs[i] for i, n, _ in fnx.ingressi if n not in before}, **{x: state[i] for x, i in net.state_ids.items()}})

    def ask(self, m, rules, pairs, turn, memories, spots, leaves):
        """can one of these pairs be different? leaves: {name: term} of what a scene has to say"""
        solver = timed_solver(m); count = [0]; most = STEPS[1]; words = [(v, j) for v, j in self.net.memory_ids.items()]

        def enough(): count[0] += 1; return count[0] > most

        def value(x): return int(solver.get_value(x).value(10))
        solver.configure_terminator(enough)
        for x in rules: solver.assert_formula(x)
        if solver.check_sat() != bitwuzla.Result.SAT: raise Unread("no state at rest has been found")
        hard = [x for x in pairs if x[1] != x[2]]; self.same += len(pairs) - len(hard); left = [(most, x) for most in STEPS for x in hard]; done = set()
        for most, x in left:
            if id(x) in done: continue
            name, a, b = x; count[0] = 0; answer = solver.check_sat(m.mk_term(Kind.DISTINCT, [a, b])) if self.effort > 0 and time.monotonic() < self.end else None; self.effort -= count[0] + 1
            if answer in (bitwuzla.Result.UNSAT, bitwuzla.Result.SAT): done.add(id(x))
            if answer == bitwuzla.Result.UNSAT: self.same += 1
            elif answer != bitwuzla.Result.SAT: self.open += [name] if most == STEPS[1] else []
            elif name not in self.differ:
                self.differ[name] = value(a), value(b); scene = {n: value(x) for n, x in leaves.items()}
                for v, j in words:
                    memory = memories[j]; at = memory.sort().array_index(); n = self.fnx.mems[j]["profondita"]
                    for k in {value(x) for x in spots[j]} | set(range(n if n <= SMALL else 0)):
                        if k < n: scene[v, k] = value(m.mk_term(Kind.ARRAY_SELECT, [memory, m.mk_bv_value(at, k)]))
                self.scenes.append((turn, scene))


def main(a):
    import check
    import netlist
    sys.setrecursionlimit(20000); path, top = a[0].rsplit(":", 1); folder = tempfile.mkdtemp(prefix="proof_"); T.verilator([path], top, folder); t = T.load(folder, ([path], top, ())); clocks = check.clocks(a[1]) if len(a) > 1 else check.periods(netlist.clocks_of(t)[0])[0]
    fnx, net = netlist.translate(t, clocks, lambda: T.divisions([path], top), False, True); p = Proof(net, fnx, folder, {net.port(n): x for n, x in clocks.items()})
    print(top, "proved the same", p.same, "| differ", [(n, hex(x), hex(y)) for n, (x, y) in p.differ.items()][:6], "| not answered", p.open[:6], "|", p.reason or "")


if __name__ == "__main__": main(sys.argv[1:])
