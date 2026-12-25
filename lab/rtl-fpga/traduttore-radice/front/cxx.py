"""Where the C++ of Verilator is not worth what its own tree says. Nobody can list the forms of Verilog that lead there, because the passes in between move everything around; so this file reads the tree after the
last pass, `cast`, from which the C++ comes out operator by operator (V3EmitCFunc.h), and follows the rules of C++ on it:
 - a comparison, a CData and an SData become an `int` in every operation. A negative one is right in its 32 bits, but `>>` and a wider type fill what is above with ones;
 - an operation between values of 32 bits is worth 32 bits, also when the tree says 64;
 - a word of a local vector that nothing has written yet holds what was in memory.
Every value is (kind, lowest, highest, right): kind "i" int, "u" 32 bits without a sign, "q" 64, "w" wider or something else; right: how many of its low bits are what they should be, ALL if there is nothing to say."""
import tree as T

ALL = 1 << 20
FULL = {"i": (-1 << 31, (1 << 31) - 1), "u": (0, (1 << 32) - 1), "q": (0, (1 << 64) - 1), "w": (0, 0)}
SIZE = {"i": 32, "u": 32, "q": 64, "w": 0}
ORDER = {"LT", "LTE", "GT", "GTE"}
EQUAL = {"EQ", "NEQ", "EQCASE", "NEQCASE", "EQWILD", "NEQWILD"}
LOGIC = {"LOGAND", "LOGOR", "LOGEQ", "LOGIF", "LOGNOT"}
SIGN = "a negative `int` in the C++ of Verilator, that brings its ones along"
SHORT = "an operation on 32 bits in the C++ of Verilator, where 64 are needed"
DIRTY = "a word of a vector that is read before it is written: Verilator leaves there whatever was in memory"


class Reader:
    """the forms found in one tree: {(line, what): names of the variables that they go into}"""

    def __init__(self, tree):
        self.tree, self.bad, self.target, self.types = tree, {}, None, {}
        for f in (n for n in tree.at.values() if n["type"] == "CFUNC"):
            self.dirty = {}   # (local vector, word) -> its bits that still hold what was in memory
            self.locals = {x["addr"] for x in T.walk(f) if x["type"] == "VAR" and x.get("direction", "NONE") == "NONE" and self.kind(x)[0] == "w"}
            for s in f.get("stmtsp", []): self.run(s)

    def width(self, n):
        d = n.get("dtypep")
        if d not in self.types: s = self.tree.shape(d); self.types[d] = s.width if s else 0
        return self.types[d]

    def kind(self, n):
        """the value of any variable of this type"""
        w = self.width(n)
        if not 0 < w <= 64: return "w", 0, 0, ALL
        return "i" if w <= 16 else "u" if w <= 32 else "q", 0, (1 << w) - 1, ALL

    def report(self, n, what): self.bad.setdefault((T.place(n), what), set()).add(self.target)

    def to(self, v, kind):
        """v after the C++ has turned it into this kind"""
        k, low, high, right = v
        if k == kind or "w" in (k, kind): return v
        if low < 0: low, high, right = *FULL[kind], min(right, 32)
        return kind, low, high, ALL if right >= SIZE[kind] else right

    def need(self, n, v, bits, sign=False):
        """v is used in a place where all its `bits` count, and its sign too"""
        if v[0] != "w" and (v[3] < bits or sign and v[1] < 0): self.report(n, SIGN)

    def made(self, n, kind, low, high, right):
        """the result of an operation, that may not fit in its kind"""
        a, b = FULL[kind]
        if low < a or high > b:
            if self.width(n) > 32 and kind != "q": self.report(n, SHORT)
            low, high = a, b
        return kind, low, high, min(right, 32) if kind == "i" and low < 0 else right

    # ---------- expressions
    def value(self, n):
        t = n["type"]
        if t == "CONST":
            x, w = T.number(n), n["name"].split("'")[0]   # the C++ has the width of the number, that may be less than the one of its place
            if x is None or not 0 < int(w) <= 64: return self.kind(n)
            return "u" if int(w) <= 32 else "q", x, x, ALL
        if t == "VARREF": return self.kind(self.tree.at[n["varp"]])
        if t == "ARRAYSEL": self.value(n["fromp"][0]); self.need(n, self.value(n["bitp"][0]), 32, True); return self.element(n)
        if t == "WORDSEL":
            x, k = n["fromp"][0], n["bitp"][0]; self.need(n, self.value(k), 32, True); return "u", *FULL["u"], ALL
        if t == "CCAST":
            v = self.value(n["lhsp"][0]); s = n["size"]
            if v[0] == "w": return self.kind(n)
            if s > 32: return self.to(v, "q")
            top = (1 << s) - 1; fits = 0 <= v[1] and v[2] <= top
            return ("i" if s <= 16 else "u", v[1] if fits else 0, v[2] if fits else top, ALL if v[3] >= s else v[3])
        if t == "COND":
            self.need(n, self.value(n["condp"][0]), 32); a, b = self.value(n["thenp"][0]), self.value(n["elsep"][0]); k = self.join(a, b); a, b = self.to(a, k), self.to(b, k)
            return a if k == "w" else self.made(n, k, min(a[1], b[1]), max(a[2], b[2]), min(a[3], b[3]))
        if t == "EXPRSTMT":
            for s in n.get("stmtsp", []): self.run(s)
            return self.value(n["resultp"][0])
        if t == "SEL": v = self.shift(n, "SHIFTR", self.value(n["fromp"][0]), self.value(n["lsbp"][0])); return self.to(v, "u") if v[0] == "q" and self.width(n) <= 32 else v if v[0] != "w" else self.kind(n)   # the rest are macros, that are left only without the pass `expand`
        if t == "REPLICATE":
            v = self.value(n.get("srcp", n.get("lhsp"))[0])
            if self.width(n) <= 32 and v[0] == "i" and 1 in (v[2], self.width(n.get("srcp", n.get("lhsp"))[0])):
                return self.made(n, "i", -v[2], -v[1], v[3])
            return self.other(n, [v])
        sides = [self.value(n[k][0]) for k in ("lhsp", "rhsp") if n.get(k)]
        if any(v[0] == "w" for v in sides) or not sides: return self.other(n)
        a, b = sides[0], sides[-1]
        if t in ORDER | EQUAL and len(sides) == 2:
            k = self.join(a, b)
            for v in sides: self.need(n, self.to(v, k), SIZE[k], k == "i" and t in ORDER)
            return "i", 0, 1, ALL
        if t in LOGIC or t == "REDOR":
            for v in sides: self.need(n, v, 32)
            return "i", 0, 1, ALL
        if t in ("AND", "OR", "XOR", "ADD", "SUB", "MUL"): return self.both(n, t, a, b)
        if t in ("NOT", "NEGATE"):
            k, low, high, right = a; d = t == "NOT"
            return self.made(n, k, -high - d, -low - d, right) if k == "i" else self.made(n, k, *((low, high) if low == high == 0 and not d else FULL[k]), right) if self.width(n) <= SIZE[k] else self.made(n, k, -1, 0, right)
        if t in ("SHIFTL", "SHIFTR"): return self.shift(n, t, a, b)
        if t == "EXTEND" and self.width(n) <= 64: return a if self.width(n) <= 32 else self.to(a, "q")
        if t == "CONCAT" and self.width(n) <= 64:
            k = "u" if self.width(n) <= 32 else "q"; low = self.width(n["rhsp"][0]); at = "u", low, low, ALL
            return self.both(n, "OR", self.shift(n, "SHIFTL", self.to(a, k), at), self.to(b, k))
        return self.other(n, sides)

    def shift(self, n, t, a, b):
        if "w" in (a[0], b[0]): return self.kind(n)
        self.need(n, b, 32); k, low, high, right = a; first, last = (max(0, min(x, 63)) for x in (b[1], b[2])); last = min(last, max(self.width(n), 1) - 1); first = min(first, last)
        if t == "SHIFTL": return self.made(n, k, min(low << last, low), high << last, right) if k != "u" or self.width(n) > 32 else (k, 0, FULL[k][1], right)
        return k, min(low >> last, low >> first), high >> first, right if right == ALL else max(0, right - last)

    def other(self, n, sides=None):
        """a function of the library (verilated_funcs.h), that takes IData and QData and is right when these are"""
        if sides is None: sides = [self.value(x) for k, v in n.items() if isinstance(v, list) for x in v if isinstance(x, dict) and x["type"] != "TEXT" and x.get("dtypep")]
        for v in sides: self.need(n, v, SIZE[v[0]])
        return self.kind(n)

    def join(self, a, b): return max(a[0], b[0], key="iuqw".index)

    def both(self, n, t, a, b):
        k = self.join(a, b); a, b = self.to(a, k), self.to(b, k); right = min(a[3], b[3])
        if t == "AND":
            for x, y in ((a, b), (b, a)):   # nothing is left of the bits that are wrong
                if y[3] == ALL and 0 <= y[1] and y[2] < 1 << min(x[3], 64): return k, 0, min(y[2], x[2]) if x[1] >= 0 and x[3] == ALL else y[2], ALL
            return self.made(n, k, *((0, min(x[2] for x in (a, b) if x[1] >= 0)) if a[1] >= 0 or b[1] >= 0 else FULL[k]), right)
        if t in ("OR", "XOR"): return self.made(n, k, *((0, (1 << max(a[2], b[2]).bit_length()) - 1) if a[1] >= 0 and b[1] >= 0 else FULL[k]), right)
        if t == "ADD": low, high = a[1] + b[1], a[2] + b[2]
        elif t == "SUB": low, high = a[1] - b[2], a[2] - b[1]
        else: xs = [x * y for x in a[1:3] for y in b[1:3]]; low, high = min(xs), max(xs)
        if k == "u" and self.width(n) <= 32 or k == "q": low, high = (low, high) if FULL[k][0] <= low and high <= FULL[k][1] else FULL[k]
        return self.made(n, k, low, high, right)

    def element(self, n):
        """the value of an element of an array: its variable says the type, the node may say a larger one"""
        depth = 0
        while n["type"] == "ARRAYSEL": n = n["fromp"][0]; depth += 1
        if n["type"] != "VARREF": return "w", 0, 0, ALL
        return self.kind(self.tree.at[n["varp"]])

    # ---------- statements
    def word(self, n):
        """(variable, word) of a WORDSEL of a local vector at a fixed place"""
        if n["type"] != "WORDSEL" or n["fromp"][0]["type"] != "VARREF" or n["bitp"][0]["type"] != "CONST" or n["fromp"][0]["varp"] not in self.locals: return None
        return n["fromp"][0]["varp"], n["bitp"][0]["name"]

    def stains(self, n, own):
        """the bits of this expression that hold what was in memory. own: the word that it goes into, that nothing has written if it is not known"""
        w, t = self.word(n), n["type"]
        if w: return self.dirty.get(w, FULL["u"][1] if w == own else 0)
        sides = [x for v in n.values() if isinstance(v, list) for x in v if isinstance(x, dict)]
        if t in ("AND", "OR") and len(sides) == 2:
            for x, y in (sides, sides[::-1]):
                c = T.number(x) if x["type"] == "CONST" else None
                if c is not None: return self.stains(y, own) & (c if t == "AND" else ~c & FULL["u"][1])
        found = 0
        for x in sides: found |= self.stains(x, own)
        return found if t in ("AND", "OR", "XOR", "NOT", "CCAST", "COND") or not found else FULL["u"][1]

    def run(self, n):
        t = n["type"]
        if t.startswith("ASSIGN") and "rhsp" in n:
            left, right = n["lhsp"][0], n["rhsp"][0]; self.target = next((x["name"] for x in T.walk(left) if x["type"] == "VARREF"), None); v = self.value(right)
            if left["type"] in ("WORDSEL", "ARRAYSEL"): self.need(left, self.value(left["bitp"][0]), 32, True)
            size = self.kind(self.tree.at[left["varp"]]) if left["type"] == "VARREF" else self.element(left) if left["type"] == "ARRAYSEL" else self.kind(left); bits = {"i": 8 if size[2] < 256 else 16, "u": 32, "q": 64, "w": 0}[size[0]]
            if size[0] != "w" and v[0] != "w": self.need(n, self.to(v, "q") if size[0] == "q" else v, bits)
            w = self.word(left)
            if self.stains(right, w) and not w: self.report(n, DIRTY)
            if w: self.dirty[w] = self.stains(right, w)
            else: self.dirty = {k: x for k, x in self.dirty.items() if k[0] != left.get("varp")}
            return
        if t == "VAR": return
        for k, v in n.items():
            if not isinstance(v, list): continue
            for x in v:
                if not isinstance(x, dict): continue
                if x.get("dtypep") and x["type"] not in ("VAR",) and not x["type"].startswith("ASSIGN"):
                    r = self.value(x)
                    if k == "condp": self.need(x, r, 32)
                else: self.run(x)
