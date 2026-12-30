"""The rounds of the loops inside of a function, counted with numbers. Verilator unrolls them before the tree that the translator reads, and there an index is only a number that has already been cut (`s[i]` of 8 elements, 3 bits of i):
nobody can see any more whether it was larger. Here the function runs in the tree of the pass `width`, where the index is still whole; what is not a number is not known, and nothing is said about an index made from it."""
from graph import ones
from position import OF_BITS, number
from tree import walk

def parts(n): return [x for v in n.values() if isinstance(v, list) for x in v if isinstance(x, dict) and "type" in x]


STEPS = 200000   # statements for all the functions of a circuit


class Lost(Exception):
    """a loop, or a jump, that depends on something that is not a number"""


class Jump(Exception): pass


class Turns:
    def __init__(self, t): self.t, self.wide, self.now, self.mine, self.once, self.steps, self.fits = t, t.wide, {}, set(), {}, 0, {}

    def bits(self, n): s = self.wide.shape(n["dtypep"]) if n.get("dtypep") else None; return s.width if s and not s.dims else None

    def value(self, n):
        """the value of an expression, None if it is not known"""
        op, w = n["type"], self.bits(n); both = [n[k][0] for k in ("lhsp", "rhsp") if n.get(k)]
        if op == "CONST": x = number(n); return None if x is None or w is None else x & ones(w)
        if op == "VARREF": v = self.wide.at.get(n["varp"], {}); return self.value(v["valuep"][0]) if v.get("isParam") and v.get("valuep") else self.now.get(n["varp"])
        if op == "EXPRSTMT":   # `s[k++]`: done once, whoever asks for it
            if id(n) not in self.once: self.block(n.get("stmtsp", [])); self.once[id(n)] = self.value(n["resultp"][0])
            return self.once[id(n)]
        if op == "COND": c = self.value(n["condp"][0]); return None if c is None else self.value(n["thenp" if c else "elsep"][0])
        if op == "SEL": x, low = self.value(n["fromp"][0]), self.value(n["lsbp"][0]); return None if None in (x, low, w) else x >> low & ones(w)
        xs = [self.value(x) for x in both]
        if op == "LOGAND" and 0 in xs: return 0
        if op == "LOGOR" and any(xs): return 1
        if not xs or None in xs or w is None: return None
        size = self.bits(both[0]); sign = lambda x, z: x - (1 << z) if z and x >> z - 1 & 1 else x   # noqa: E731
        if op in OF_BITS: return int(OF_BITS[op](xs[0], size)) & ones(w)
        if op in ("EXTEND", "EXTENDS", "NOT", "NEGATE", "LOGNOT", "SIGNED", "UNSIGNED", "REDOR", "CASTWRAP"):
            x = xs[0]; return {"EXTENDS": sign(x, size), "NOT": ~x, "NEGATE": -x, "LOGNOT": not x, "REDOR": x != 0}.get(op, x) & ones(w)
        if len(xs) < 2: return None
        a, b = xs
        if op.endswith("S") and op not in ("MULS",): a, b, op = sign(a, size), sign(b, self.bits(both[1])) if op != "SHIFTRS" else b, op[:-1]
        if op in ("DIV", "MODDIV"):
            if not b: return None
            q = abs(a) // abs(b) * (1 if (a < 0) == (b < 0) else -1); return (q if op == "DIV" else a - q * b) & ones(w)
        if op in ("SHIFTL", "SHIFTR"): return None if b > 4096 else (a << b if op == "SHIFTL" else a >> b) & ones(w)
        made = {"ADD": a + b, "SUB": a - b, "MUL": a * b, "MULS": a * b, "AND": a & b, "OR": a | b, "XOR": a ^ b, "EQ": a == b, "NEQ": a != b, "LT": a < b, "LTE": a <= b, "GT": a > b, "GTE": a >= b, "LOGAND": a and b, "LOGOR": a or b}.get(op)
        return None if made is None else int(made) & ones(w)

    def block(self, ns):
        for n in ns: self.statement(n)

    def statement(self, n):
        self.steps += 1; op = n["type"]; self.once = {}   # `if (y[k++])`: k goes on each time the statement is met
        if self.steps > STEPS: raise Lost
        if op in ("BEGIN", "INITIALAUTOMATICSTMT", "INITIALSTATICSTMT"): return self.block(n.get("stmtsp", []))
        if op == "JUMPBLOCK":
            try: self.block(n.get("stmtsp", []))
            except Jump as e:
                if e.args[0] != n.get("addr"): raise
            return None
        if op == "JUMPGO": raise Jump(n.get("blockp"))
        if op == "LOOP":
            while True:
                try: self.block(n.get("stmtsp", []) + n.get("contsp", []))
                except StopIteration: return None
        if op == "LOOPTEST":
            if (x := self.value(n["condp"][0])) is None: raise Lost
            if not x: raise StopIteration
            return None
        if op == "IF":
            if (x := self.value(n["condp"][0])) is not None: return self.block(n.get("thensp" if x else "elsesp", []))
            before = dict(self.now); ends = []
            for k in ("thensp", "elsesp"):
                self.now = dict(before)
                try: self.block(n.get(k, []))
                except (Jump, StopIteration): raise Lost from None   # only on some paths
                ends.append(self.now)
            self.now = {v: x for v, x in ends[0].items() if ends[1].get(v) == x}; return None
        if op.startswith("ASSIGN"):
            to = n["lhsp"][0]; x = self.value(n["rhsp"][0]) if n["rhsp"][0]["type"] != "CRESET" else 0; self.look(to)
            self.lose(n)
            if to["type"] == "VARREF" and to["varp"] in self.mine and x is not None and self.bits(to): self.now[to["varp"]] = x & ones(self.bits(to))
            return None
        self.look(n); self.lose(n)
        for y in walk(n):
            if y["type"] in ("LOOP", "JUMPGO", "LOOPTEST"): raise Lost   # a statement that is not known here
        return None

    def lose(self, n):
        """what a statement writes, other than by the assignments that are followed here, is not known any more"""
        todo = [n]
        while todo:
            y = todo.pop()
            if y["type"] == "VARREF" and y.get("access") != "RD": self.now.pop(y["varp"], None)
            if id(y) not in self.once: todo += parts(y)

    def look(self, n):
        """the indexes of what is written: does the number fit in the bits that are left of it?"""
        inside = {id(y) for y in walk(n)}   # a cast may have a sign, that the tree of this pass has lost: nothing is said of it
        for y in walk(n):
            for x, w, *_ in self.t.selects.get(y["loc"], ()) if y["type"] in ("SEL", "ARRAYSEL") else ():
                if id(x) in inside: v = self.value(x); self.fits[y["loc"]] = self.fits.get(y["loc"], True) and v is not None and v < 1 << w and not self.below_0(x, v) and not any(z["loc"] in self.wide.casts for z in walk(x))

    def below_0(self, x, v):
        """an index with a sign that is less than 0: for the standard nothing is there"""
        w = self.bits(x); return bool(w and v >> w - 1 & 1 and self.wide.struct(self.wide.at.get(x.get("dtypep"), {})).get("signed"))

    def run(self, f):
        self.now, self.once, self.mine = {}, {}, {y["addr"] for y in walk(f) if y["type"] == "VAR"}; places = {y["loc"] for y in walk(f) if y["type"] in ("SEL", "ARRAYSEL") and y["loc"] in self.t.selects}
        try:
            if any(y["type"] in ("FUNCREF", "TASKREF") and y.get("taskp") == f["addr"] for y in walk(f)): raise Lost   # one that calls itself may change its own variables
            self.block(f.get("stmtsp", []))
        except (Lost, Jump, StopIteration): self.fits.update(dict.fromkeys(places, False))


def fits(t):
    """{place of an index of something written in a function: True if in every round it fits in the bits that the vector or the array needs}"""
    if t.fitting is None:
        x = Turns(t)
        for f in walk(t.wide.root):
            if f["type"] in ("FUNC", "TASK") and any(y["type"] == "LOOP" for y in walk(f)): x.run(f)
        for group in t.joined:   # Verilator makes only one assignment of two, with the place of the first
            if not all(x.fits.get(k, True) for k in group): x.fits.update(dict.fromkeys(group, False))
        t.fitting = x.fits
    return t.fitting
