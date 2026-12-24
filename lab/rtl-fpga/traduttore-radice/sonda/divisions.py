"""Divisions that Verilator turns into 1. It writes 1 for x / x (V3Const.cpp, AstDiv with operandsSame), so for x = 0 the result is 1 and not 0,
as soon as the two operands become the same after its own simplifications: `(b | 0) / b`, `(1 ? b : c) / b`. That can only happen when the two operands
have the same value whatever the variables are, so here both are computed on random values. Only the divisions with equal operands need a
look at Verilator's last tree."""
import random

SAMPLES = 64
COMPARE = {"EQ": lambda a, b: a == b, "EQCASE": lambda a, b: a == b, "NEQ": lambda a, b: a != b, "NEQCASE": lambda a, b: a != b, "GT": lambda a, b: a > b, "LT": lambda a, b: a < b, "GTE": lambda a, b: a >= b, "LTE": lambda a, b: a <= b}
SUMS = {"ADD": lambda a, b: a + b, "SUB": lambda a, b: a - b, "MUL": lambda a, b: a * b, "AND": lambda a, b: a & b, "OR": lambda a, b: a | b, "XOR": lambda a, b: a ^ b, "MULS": lambda a, b: a * b}


class Unknown(Exception): pass


def signed(v, w): return v - (1 << w) if v >> w - 1 else v


class Sampler:
    def __init__(self, width, constant):
        """width(node) -> bits, constant(node) -> number, None if it has x digits"""
        self.width, self.constant = width, constant

    def equal(self, a, b):
        """"no": the operands are different for some values; "yes": never seen different; "zero": always zero; "?": an operation unknown here"""
        try: xs = self.values(a); ys = self.values(b)
        except Unknown: return "?"
        return "no" if xs != ys else "yes" if any(xs) else "zero"

    def kind(self, n):
        """what may happen to the division n: "same" (x / x), "plain" (one operand is a constant: any program may simplify it), "never" (the operands
        are different values and Verilator has to keep it), "?" (not known)"""
        a, b = n["lhsp"][0], n["rhsp"][0]; e = self.equal(a, b)
        try: alone = {len(set(self.values(x))) == 1 for x in (a, b)}
        except Unknown: return "?"
        return "same" if e == "yes" else "?" if e == "zero" and alone != {True} else "plain" if True in alone else "never"

    def variables(self, n):
        """the variables that the division n reads"""
        out, todo = set(), [n["lhsp"], n["rhsp"]]
        while todo:
            x = todo.pop()
            if isinstance(x, list): todo.extend(x)
            elif isinstance(x, dict):
                if x.get("type") == "VARREF": out.add(x.get("varp"))
                todo.extend(v for v in x.values() if isinstance(v, (dict, list)))
        return out

    def leaf(self, key, w):
        r = random.Random(repr(key)); return [r.getrandbits(r.choice((w, w, min(w, 2)))) if r.random() > .1 else 0 for _ in range(SAMPLES)]

    def values(self, n):
        t, w = n.get("type"), self.width(n)
        if not w: raise Unknown(t)
        full = (1 << w) - 1
        if t == "CONST":
            v = self.constant(n)
            if v is None: raise Unknown(t)
            return [v & full] * SAMPLES
        if t == "VARREF": return self.leaf((n.get("varp"), n.get("name")), w)
        k = [n[x][0] for x in ("lhsp", "rhsp") if n.get(x)]
        if t == "COND":
            c, x, y = (self.values(n[q][0]) for q in ("condp", "thenp", "elsep")); return [p if s else q for s, p, q in zip(c, x, y)]
        if t == "SEL":
            x = self.values(n["fromp"][0]); at = self.values((n.get("lsbp") or n.get("bitp"))[0]); return [v >> s & full for v, s in zip(x, at)]
        if t == "ARRAYSEL": return self.leaf(("ARRAYSEL", self.name(n["fromp"][0]), self.values(n["bitp"][0])), w)
        if t == "REPLICATE":
            x = self.values(n["srcp"][0]); m = self.width(n["srcp"][0]); return [sum(v << i for i in range(0, w, m)) for v in x]
        if not k: raise Unknown(t)
        x = self.values(k[0]); m = self.width(k[0])
        if len(k) == 1:
            if t == "EXTEND": return x
            if t == "EXTENDS": return [signed(v, m) & full for v in x]
            if t == "NOT": return [~v & full for v in x]
            if t == "NEGATE": return [-v & full for v in x]
            if t == "LOGNOT": return [int(not v) for v in x]
            if t == "REDOR": return [int(v != 0) for v in x]
            if t == "REDAND": return [int(v == (1 << m) - 1) for v in x]
            if t == "REDXOR": return [bin(v).count("1") & 1 for v in x]
            raise Unknown(t)
        y = self.values(k[1]); p = self.width(k[1])
        if t in SUMS: return [SUMS[t](a, b) & full for a, b in zip(x, y)]
        if t in COMPARE: return [int(COMPARE[t](a, b)) for a, b in zip(x, y)]
        if t[:-1] in COMPARE and t[-1] == "S": return [int(COMPARE[t[:-1]](signed(a, m), signed(b, p))) for a, b in zip(x, y)]
        if t == "CONCAT": return [a << p | b for a, b in zip(x, y)]
        if t == "LOGAND": return [int(bool(a and b)) for a, b in zip(x, y)]
        if t == "LOGOR": return [int(bool(a or b)) for a, b in zip(x, y)]
        if t == "SHIFTL": return [a << b & full if b < w else 0 for a, b in zip(x, y)]
        if t == "SHIFTR": return [a >> b for a, b in zip(x, y)]
        if t == "SHIFTRS": return [signed(a, m) >> min(b, m) & full for a, b in zip(x, y)]
        if t == "DIV": return [a // b if b else 0 for a, b in zip(x, y)]
        if t == "MODDIV": return [a % b if b else 0 for a, b in zip(x, y)]
        if t in ("DIVS", "MODDIVS"):
            out = []
            for a, b in zip(x, y):
                a, b = signed(a, m), signed(b, p); q = abs(a) // abs(b) if b else 0
                if (a < 0) != (b < 0): q = -q
                out.append((q if t == "DIVS" else a - q * b if b else 0) & full)
            return out
        raise Unknown(t)

    def name(self, n):
        """what a word is read from: a variable, or a word of a wider array"""
        if n.get("type") == "VARREF": return n.get("varp"), n.get("name")
        if n.get("type") == "ARRAYSEL": return self.name(n["fromp"][0]), self.values(n["bitp"][0])
        raise Unknown(n.get("type"))
