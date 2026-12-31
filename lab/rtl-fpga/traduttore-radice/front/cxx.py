"""Where the C++ of Verilator is not worth what its own tree says. Nobody can list the forms of Verilog that lead there, because the passes in between move everything around; so this file reads the tree after the
last pass, `cast`, from which the C++ comes out operator by operator (V3EmitCFunc.h), and follows the rules of C++ on it:
 - a comparison, a CData and an SData become an `int` in every operation. A negative one is right in its 32 bits, but `>>` and a wider type fill what is above with ones;
 - an operation between values of 32 bits is worth 32 bits, also when the tree says 64;
 - a word of a local vector that nothing has written yet holds what was in memory;
 - a function of the library for more than 64 bits (VL_ADD_W, VL_SUB_W...) leaves its carry in the last word, past the width of the result.
Every value is (kind, lowest, highest, right): kind "i" int, "u" 32 bits without a sign, "q" 64, "w" wider or something else; right: how many of its low bits are what they should be, ALL if there is nothing to say."""
import tree as T

ALL = 1 << 20
FULL = {"i": (-1 << 31, (1 << 31) - 1), "u": (0, (1 << 32) - 1), "q": (0, (1 << 64) - 1), "w": (0, 0)}
SIZE = {"i": 32, "u": 32, "q": 64, "w": 0}
ORDER = {"LT", "LTE", "GT", "GTE"}
LOOSE = {"ADD", "SUB", "MUL", "MULS", "NEGATE", "NOT", "SHIFTL", "SHIFTLOVR", "SHIFTRS", "SHIFTRSOVR", "EXTENDS", "REPLICATE", "STREAMR", "DIV", "DIVS", "MODDIV", "MODDIVS", "POW", "POWSS", "POWSU", "POWUS", "SEL"}
EQUAL = {"EQ", "NEQ", "EQCASE", "NEQCASE", "EQWILD", "NEQWILD"}
TRUTH = ORDER | {"NEQ", "NEQCASE", "GTS", "GTES", "LTS", "LTES"}   # of more than 64 bits: macros of the library that end with a comparison, so they are an `int` too. VL_EQ_W and the others are functions that give an IData
PASSES = {"AND", "OR", "XOR", "NOT", "ADD", "SUB", "MUL", "NEGATE", "SHIFTL", "COND"}   # what is past the width of an operand gets no lower in the result
LOGIC = {"LOGAND", "LOGOR", "LOGEQ", "LOGIF", "LOGNOT"}
SIGN = "a negative `int` in the C++ of Verilator, that brings its ones along"
LARGE = "a calculation on small numbers that does not fit in an `int` of the C++ of Verilator: C++ does not say what it is worth, and it may change with the options of the compiler"
SHORT = "an operation on 32 bits in the C++ of Verilator, where 64 are needed"
POWER = "a power (**) of not more than 32 bits with an exponent of more than 32: the C++ of Verilator gives 64 bits (VL_POW_IIQ), and those past the width are not taken away where it is used in something wider"
MINUS = "a power (**) with a sign whose base has another number of bits than the result: the C++ of Verilator looks for a base of -1 with the bits of the result (VL_POWSS_*), does not find it, and with an exponent below 0 gives 0 instead of 1 or -1"
PAST = "bits past the width of a calculation of more than 64 bits, that the C++ of Verilator does not take away"
TURNED = "`{<<N{x}}` with N wider than all of x: the C++ of Verilator 5.054 loses some of the bits (for the standard, and here, x stays as it is)"
DIRTY = "a word of a vector that is read before it is written: Verilator leaves there whatever was in memory"
PIECES = "a variable of Verilator's own (often the result of a function without `automatic`) that is written one piece at a time: the C++ of Verilator never clears it, and what it has past its width is whatever was in memory"


class Reader:
    """the forms found in one tree: {(line, what): variables that they go into}, each one (name, place of its declaration), or None. `copies`: the same for the variables that get the wrong value later, because
    Verilator has worked out two equal calculations only once and reads the result of the first (`y = x`). A variable may have the same name as others, so inside of this class it is its address"""

    def __init__(self, tree):
        self.tree, self.bad, self.target, self.types, self.readers = tree, {}, None, {}, {}; self.decided, self.opened = set(), set()   # decided: the names of what the conditions decide; opened: see leaves. readers: {variable: {(place of a statement that reads it, what it goes into)}}
        short = {v for v, x in tree.at.items() if x["type"] == "VAR" and x.get("noReset") and self.kind(x)[0] != "w" and self.width(x) not in (1, 8, 16, 32, 64)}
        anywhere = {x["addr"] for f in tree.at.values() if f["type"] == "CFUNC" for x in T.walk(f) if x["type"] == "VAR"}   # those that a C function declares
        anywhere |= {x["lhsp"][0]["varp"] for x in tree.at.values() if x["type"].startswith("ASSIGN") and "lhsp" in x and x["lhsp"][0]["type"] == "VARREF" and not any(y["type"] == "VARREF" and y["varp"] == x["lhsp"][0]["varp"] for y in T.walk(x["rhsp"][0]))} if short else set()   # and those written in one time, by any of them
        anywhere |= {x["varp"] for c in tree.at.values() if c["type"] == "CCALL" for y in c.get("argsp", []) for x in T.walk(y) if x["type"] == "VARREF" and x.get("access") != "RD"} if short else set()   # and those given to another function, that writes them there
        for f in (n for n in tree.at.values() if n["type"] == "CFUNC"):
            self.dirty = {}   # (local vector, word) -> its bits that still hold what was in memory
            pieces = {x["varp"] for y in T.walk(f) if y["type"].startswith("ASSIGN") and "lhsp" in y and (y["lhsp"][0]["type"] != "VARREF" or any(z["type"] == "VARREF" and z["varp"] == y["lhsp"][0]["varp"] for z in T.walk(y["rhsp"][0]))) for x in T.walk(y["lhsp"][0]) if x["type"] == "VARREF" and x.get("access") != "RD"} if short else set()   # written here a piece at a time, on some path
            self.fresh = {x["addr"] for x in T.walk(f) if x["type"] == "VAR" and x["addr"] in short} | (short - anywhere) | short & pieces   # the same for those of not more than 64 bits, until something is written in all of their bits
            self.stale = set()   # vectors of Verilator's own that nothing clears (`noReset`), written a piece at a time: what is past their width is what was in memory
            self.past = {}    # local vector -> the bits of its last word that are right, when what is above them may be anything
            self.locals = {x["addr"] for x in T.walk(f) if x["type"] == "VAR" and x.get("direction", "NONE") == "NONE" and self.kind(x)[0] == "w"}
            for s in f.get("stmtsp", []): self.run(s)
        own = lambda v: "__V" in tree.at[v]["name"]; todo = [(x, v) for x, names in self.bad.items() for v in names if v]   # noqa: E731   a value that Verilator has put aside in a variable of its own: it is wrong also where that variable is read
        while todo:
            (line, what), v = todo.pop()
            for at, name in self.leaves(v, what) if own(v) else ():
                names = self.bad.setdefault((at, what), set())
                if name not in names: names.add(name); todo.append(((at, what), name))
        self.copies = {}
        for x, names in self.bad.items():
            seen, todo = set(), [v for v in names if v]
            while todo:
                for _, v in self.readers.get(self.key(todo.pop()), ()):
                    if v and v not in seen and v not in names: seen.add(v); todo.append(v)
            self.copies[x] = {self.name(v) for v in seen if v in tree.at}
        self.bad = {x: {v and self.name(v) for v in names} for x, names in self.bad.items()}

    def leaves(self, v, what):
        """the statements that read v, and those that a condition made of v decides: [(place, variable)]. Each condition is opened once for each kind of error"""
        out, todo = [], [v]
        while todo:
            for at, name in self.readers.get(self.key(todo.pop()), ()):
                if name not in self.decided: out.append((at, name))
                elif (name, what) not in self.opened: self.opened.add((name, what)); todo.append(name)
        return out

    def decides(self, n):
        """the name of what the condition of n decides: it is read by the assignments under n and by the conditions under it, that are made only once, so a long chain of `else if` does not cost its square"""
        name = f"if {n['addr']}"; todo = [(n, name)] if name not in self.decided else []; self.decided.add(name)
        while todo:
            x, inside = todo.pop(); stack = [*T.children(x)]
            while stack:
                y = stack.pop()
                if y["type"] == "IF":
                    own = f"if {y['addr']}"; self.readers.setdefault(inside, set()).add((T.place(y), own))
                    if own not in self.decided: self.decided.add(own); todo.append((y, own))
                    continue
                if y["type"].startswith("ASSIGN") and "lhsp" in y: self.readers.setdefault(inside, set()).add((T.place(y), next((z["varp"] for z in T.walk(y["lhsp"][0]) if z["type"] == "VARREF"), None)))
                stack += T.children(y)
        return name

    def key(self, v):
        """a variable of Verilator's own is passed from one C function to another, where it is declared again with the same name"""
        if v in self.decided: return v
        name = self.tree.at[v]["name"]; return name if "__V" in name else v

    def name(self, v): return self.tree.at[v]["name"], self.tree.at[v].get("loc")

    def reads(self, n, x):
        """statement n reads what is inside of x"""
        for y, part in [(x, False), *((z, k == "fromp" and y["type"] in ("SEL", "WORDSEL")) for y in T.walk(x) for k, v in y.items() if v.__class__ is list for z in v if z.__class__ is dict)]:   # part: they take their own bits only; of a word `value` knows how many are right. Two that are equal may be the same node (tree.dumped)
            if y["type"] == "VARREF" and y.get("varp") in self.stale and not part: self.report(n, DIRTY)
            if y["type"] == "VARREF": self.readers.setdefault(self.key(y["varp"]), set()).add((T.place(n), self.target))

    def width(self, n):
        d = n.get("dtypep")
        if d not in self.types: s = self.tree.shape(d); self.types[d] = s.width if s else 0
        return self.types[d]

    def kind(self, n):
        """the value of any variable of this type"""
        w = self.width(n)
        if not 0 < w <= 64: return "w", 0, 0, ALL
        return "i" if w <= 16 else "u" if w <= 32 else "q", 0, (1 << w) - 1, ALL

    def report(self, n, what):
        """target: the variable that is given a value here, None if there is none (a call, a print), or the statement whose condition this is: then it goes into all that is written inside"""
        if isinstance(self.target, str) and self.target in self.decided:   # what a condition decides
            for at, name in self.leaves(self.target, what): self.bad.setdefault((at, what), set()).add(name)
            return
        found = {self.target} if not isinstance(self.target, dict) else {next((z["varp"] for z in T.walk(y["lhsp"][0]) if z["type"] == "VARREF"), None) for y in T.walk(self.target) if y["type"].startswith("ASSIGN") and "lhsp" in y} or {None}
        self.bad.setdefault((T.place(n), what), set()).update(found)

    def to(self, v, kind):
        """v after the C++ has turned it into this kind"""
        k, low, high, right = v
        if k == kind or "w" in (k, kind): return v
        if low < 0: low, high, right = *FULL[kind], min(right, 32)
        return kind, low, high, ALL if right >= SIZE[kind] else right

    def need(self, n, v, bits, sign=False):
        """v is used in a place where all its `bits` count, and its sign too"""
        if v[0] != "w" and (v[3] < bits or sign and v[1] < 0): self.report(n, PIECES if self.unclean else PAST if self.spilled else POWER if self.powered else SIGN)

    def made(self, n, kind, low, high, right):
        """the result of an operation, that may not fit in its kind"""
        a, b = FULL[kind]
        if low < a or high > b:
            if self.width(n) > 32 and kind != "q": self.report(n, SHORT)
            elif kind == "i" and n["type"] in ("ADD", "SUB", "MUL"): self.report(n, LARGE)
            low, high = a, b
        return kind, low, high, min(right, 32) if kind == "i" and low < 0 else right

    # ---------- expressions
    def value(self, n):
        t = n["type"]
        if t == "CONST":
            x, w = T.number(n), n["name"].split("'")[0]   # the C++ has the width of the number, that may be less than the one of its place
            if x is None or not 0 < int(w) <= 64: return self.kind(n)
            return "u" if int(w) <= 32 else "q", x, x, ALL
        if t == "VARREF":
            k = self.kind(self.tree.at[n["varp"]])
            if n["varp"] in self.fresh: self.unclean = True; return k[0], 0, FULL[k[0]][1], self.width(self.tree.at[n["varp"]])
            return k
        if t == "ARRAYSEL": self.value(n["fromp"][0]); self.need(n, self.value(n["bitp"][0]), 32, True); return self.element(n)
        if t == "WORDSEL":
            x, k = n["fromp"][0], n["bitp"][0]; self.need(n, self.value(k), 32, True); right = self.past.get(x.get("varp"), ALL) if (top := k["type"] != "CONST" or T.number(k) == (self.width(x) - 1) // 32) else ALL; self.spilled |= right < ALL
            if top and x["type"] == "VARREF" and x["varp"] in self.stale: right = min(right, self.last(x["varp"])); self.unclean = True
            end = 32
            if right == ALL and k["type"] == "CONST" and T.number(k) == (self.width(x) - 1) // 32:
                if x["type"] == "VARREF" and x["varp"] not in self.stale: end = self.last(x["varp"])
                if x["type"] == "ARRAYSEL": end = self.width(x) % 32 or 32   # an element of a memory: nothing past its width is ever written there without a note
            return "u", 0, (1 << min(end or 32, 32)) - 1, right
        if t == "CCAST":
            v = self.value(n["lhsp"][0]); s = n["size"]
            if v[0] == "w": return self.kind(n)
            if s > 32: return self.to(v, "q")
            top = (1 << s) - 1; fits = 0 <= v[1] and v[2] <= top
            return ("i" if s <= 16 else "u", v[1] if fits else 0, v[2] if fits else top, ALL if v[3] >= s else v[3])
        if t == "COND":
            c = self.value(n["condp"][0]); self.need(n, c, SIZE[c[0]]); a, b = self.value(n["thenp"][0]), self.value(n["elsep"][0]); k = self.join(a, b); a, b = self.to(a, k), self.to(b, k)
            return a if k == "w" else self.made(n, k, min(a[1], b[1]), max(a[2], b[2]), min(a[3], b[3]))
        if t == "EXPRSTMT":
            for s in n.get("stmtsp", []): self.run(s)
            return self.value(n["resultp"][0])
        if t == "SEL": v = self.shift(n, "SHIFTR", self.value(n["fromp"][0]), self.value(n["lsbp"][0])); return self.to(v, "u") if v[0] == "q" and self.width(n) <= 32 < self.width(n["fromp"][0]) else v if v[0] != "w" else self.kind(n)   # the rest are macros, that are left only without the pass `expand`
        if t == "REPLICATE":
            v = self.value(n.get("srcp", n.get("lhsp"))[0])
            if self.width(n) <= 32 and v[0] == "i" and 1 in (v[2], self.width(n.get("srcp", n.get("lhsp"))[0])):
                return self.made(n, "i", -v[2], -v[1], v[3])
            return self.other(n, [v])
        sides = [self.value(n[k][0]) for k in ("lhsp", "rhsp") if n.get(k)]
        if t not in PASSES and any(self.soiled(n[k][0]) for k in ("lhsp", "rhsp") if n.get(k)): self.report(n, PAST)   # `>>`, a comparison, a wider type: what is past the width comes in
        if t == "POWSS" and self.tree.powers.get(n["addr"]): self.report(n, MINUS)
        if t.startswith("POW") and self.width(n) <= 32 < self.width(n["rhsp"][0]) and sides[1][0] == "w": self.powered = True; self.other(n); return "q", 0, FULL["q"][1], 32
        if any(v[0] == "w" for v in sides) or not sides: self.other(n); return ("i", 0, 1, ALL) if t in TRUTH else self.kind(n)
        a, b = sides[0], sides[-1]
        if t in ORDER | EQUAL and len(sides) == 2:
            k = self.join(a, b)
            for v in sides: self.need(n, self.to(v, k), SIZE[k], k == "i" and t in ORDER)
            return "i", 0, 1, ALL
        if t.startswith("POW") and self.width(n) <= 32 < self.width(n["rhsp"][0]): self.powered = True; self.other(n, sides); return "q", 0, FULL["q"][1], 32
        if t == "STREAML" and self.width(n) <= 64:   # VL_STREAML_III, _QQI: the mask of a piece is made with `size % 32`, or 64
            k, w = T.number(n["rhsp"][0]), self.width(n)
            if k is not None and k > w and 0 < k % (32 if w <= 32 else 64) < w: self.report(n, TURNED)
        if t in LOGIC or t in ("REDOR", "REDAND"):
            for v in sides: self.need(n, v, SIZE[v[0]])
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
        self.need(n, b, 32); k, low, high, right = a; first, last = (max(0, min(x, 63)) for x in (b[1], b[2])); last = min(last, max(self.width(n), 1, self.width(n["lhsp"][0]) if n["type"] == "SHIFTR" else 1) - 1); first = min(first, last)   # `(IData)(f >> 32)` has 32 bits, and what it moves has 64
        up = right + first if right < ALL and n["type"] == "SHIFTL" else right   # the bits that come in from below are 0. Not for the two sides of a concatenation: the JSON gives the lower one the bits of its type, that may be more than its own (`{x, d}` of 40 bits, with 8 of d)
        if t == "SHIFTL": return self.made(n, k, min(low << last, low), high << last, up) if k != "u" or self.width(n) > 32 or high << last <= FULL[k][1] else (k, 0, FULL[k][1], up)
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
    def end(self, v):
        """how many bits of its last word a local vector has, ALL if they are the whole word or if it is not a local vector"""
        if v not in self.locals: return ALL
        return self.last(v)

    def last(self, v):
        """the same for any vector"""
        own = self.width(self.tree.at[v]) % 32
        return own or (0 if self.tree.narrow is None else self.tree.narrow.get(v, 0) % 32 or ALL)

    def loose(self, n):
        """the last word of this value of more than 64 bits may have something past its width (`cleanOut` in V3AstNodeExpr.h)"""
        t = n["type"]
        if t == "VARREF": return n["varp"] in self.past
        if t in ("AND", "OR", "XOR", "COND"): sides = [self.loose(n[k][0]) for k in ("lhsp", "rhsp", "thenp", "elsep") if n.get(k)]; return all(sides) if t == "AND" else any(sides)
        return t in LOOSE

    def soiled(self, n):
        """a value of more than 64 bits with something past its width that the tree does not know of: it comes from a local vector whose last word has it"""
        t = n["type"]
        if t == "VARREF": return n["varp"] in self.past
        return t in PASSES and (all if t == "AND" else any)(self.soiled(n[k][0]) for k in ("lhsp", "rhsp", "thenp", "elsep") if n.get(k))

    def word(self, n):
        """(variable, word) of a WORDSEL of a local vector at a fixed place"""
        if n["type"] != "WORDSEL" or n["fromp"][0]["type"] != "VARREF" or n["bitp"][0]["type"] != "CONST" or n["fromp"][0]["varp"] not in self.locals: return None
        return n["fromp"][0]["varp"], n["bitp"][0]["name"]

    def stains(self, n, own):
        """the bits of this expression that hold what was in memory. own: the word that it goes into, that nothing has written if it is not known"""
        w, t = self.word(n), n["type"]
        if w: v = self.tree.at[w[0]]; return self.dirty.get(w, FULL["u"][1] if w == own and (v.get("noReset") or v.get("noCReset") or v.get("varType") == "STMTTEMP") else 0)   # the C++ clears the others where it declares them (AstVar::needsCReset)
        sides = [x for v in n.values() if isinstance(v, list) for x in v if isinstance(x, dict)]
        if t in ("AND", "OR") and len(sides) == 2:
            for x, y in (sides, sides[::-1]):
                c = T.number(x) if x["type"] == "CONST" else None
                if c is not None: return self.stains(y, own) & (c if t == "AND" else ~c & FULL["u"][1])
        found = 0
        for x in sides: found |= self.stains(x, own)
        return found if t in ("AND", "OR", "XOR", "NOT", "CCAST", "COND") or not found else FULL["u"][1]

    def state(self): return dict(self.dirty), dict(self.past), set(self.stale), set(self.fresh)

    def merge(self, other):
        dirty, past, stale, fresh = other; self.stale |= stale; self.fresh |= fresh
        for k, x in dirty.items(): self.dirty[k] = self.dirty.get(k, 0) | x
        for k, x in past.items(): self.past[k] = min(self.past.get(k, x), x)

    def run(self, n, again=False):
        t = n["type"]; self.spilled = self.powered = self.unclean = False   # one of the values of this statement has something past its width
        if t.startswith("ASSIGN") and "rhsp" in n:
            left, right = n["lhsp"][0], n["rhsp"][0]; self.target = next((x["varp"] for x in T.walk(left) if x["type"] == "VARREF"), None); self.reads(n, right); v = self.value(right)
            for x in T.walk(left):   # the places where it writes are read too: `m[__VdlyDim0] = ...`
                for k in ("bitp", "lsbp"):
                    if x.get(k): self.reads(n, x[k][0])
            if left["type"] in ("WORDSEL", "ARRAYSEL"): self.need(left, self.value(left["bitp"][0]), 32, True)
            size = self.kind(self.tree.at[left["varp"]]) if left["type"] == "VARREF" else self.element(left) if left["type"] == "ARRAYSEL" else self.kind(left); bits = {"i": 8 if size[2] < 256 else 16, "u": 32, "q": 64, "w": 0}[size[0]]
            w, own = self.word(left), left["varp"] if left["type"] == "VARREF" else left["fromp"][0].get("varp") if left["type"] == "WORDSEL" else None; end = self.end(own)
            if end < ALL and (left["type"] == "VARREF" if w is None else int(w[1].split("h")[1], 16) == (self.width(left["fromp"][0]) - 1) // 32):   # what a local vector has past its width counts only where somebody reads it. A bit in a place that is not fixed changes nothing: the tree of `active` says if it may go past the end
                self.past.pop(own, None)
                if self.loose(right) if w is None else v[1] < 0 or v[2] >> end or v[3] < ALL: self.past[own] = min(end, v[3])
                if w: bits = end
            if own not in self.locals and left["type"] != "WORDSEL" and self.soiled(right): self.report(n, PAST)
            if left["type"] == "VARREF" and own in self.fresh:
                if v[3] >= bits: self.fresh.discard(own)
            elif size[0] != "w" and v[0] != "w": self.need(n, self.to(v, "q") if size[0] == "q" else v, bits)
            if self.stains(right, w) and not w: self.report(n, DIRTY)
            if left["type"] == "VARREF": self.stale.discard(own)
            if left["type"] == "SEL" and left["fromp"][0]["type"] == "VARREF":
                v = left["fromp"][0]["varp"]
                if self.tree.at[v].get("noReset") and self.kind(self.tree.at[v])[0] == "w" and self.last(v) < ALL: self.stale.add(v)
            if left["type"] == "WORDSEL" and own and self.tree.at[own].get("noReset") and self.last(own) < ALL and (left["bitp"][0]["type"] != "CONST" or T.number(left["bitp"][0]) == (self.width(left["fromp"][0]) - 1) // 32):   # some bits of the last word: the others stay as they are
                if any(x["type"] == "VARREF" and x["varp"] == own for x in T.walk(right)): self.stale.add(own)
                elif left["bitp"][0]["type"] == "CONST": self.stale.discard(own)
            if w: self.dirty[w] = self.stains(right, w)
            else: self.dirty = {k: x for k, x in self.dirty.items() if k[0] != left.get("varp")}
            return
        if t == "VAR": return
        if t in ("IF", "LOOP") and not again:   # whichever way it goes: what one of them leaves behind stays
            before = self.state()
            if t == "LOOP": self.run(n, True); self.merge(before); self.run(n, True); return self.merge(before)
            self.run({**n, "elsesp": [], "whole": n}, True); after = self.state(); self.dirty, self.past, self.stale, self.fresh = before
            self.run({**n, "condp": [], "thensp": []}, True); return self.merge(after)
        whole = n.get("whole", n)
        for k, v in n.items():
            if not isinstance(v, list): continue
            for x in v:
                if not isinstance(x, dict): continue
                if x.get("dtypep") and x["type"] not in ("VAR",) and not x["type"].startswith("ASSIGN"):
                    self.target = whole if k == "condp" else None; r = self.value(x); decides = self.target
                    if k == "condp":
                        if any(z["type"] == "VARREF" for z in T.walk(x)): self.target = self.decides(whole); self.reads(whole, x)
                        self.target = decides; self.need(x, r, 32)
                else: self.run(x)
