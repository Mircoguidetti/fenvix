"""Where an index falls, for the standard and for Verilator, when the vector or the array does not begin at 0 or goes up: `v[m]` with a `logic [7:-8] v`. There Verilator works out the position with 32 bits (`8 + m`), and on the way
the index loses its sign and gets more bits than its own. For the standard it is worked out with the bits and the sign that the source gives it. Here both are worked out with numbers, for every value of what the index is made of
when they are few, otherwise for some of them and for those where something changes; nothing is said about an index with something in it that this file does not know.
The two calculations become one function of Python, one operation for each line: an index may be a sum of hundreds of things."""
import itertools
import math
import random
import re

from graph import ones
from tree import walk

OF_BITS = {"COUNTONES": lambda x, w: x.bit_count(), "ONEHOT": lambda x, w: x.bit_count() == 1, "ONEHOT0": lambda x, w: x.bit_count() < 2, "REDXOR": lambda x, w: x.bit_count() & 1, "REDXNOR": lambda x, w: ~x.bit_count() & 1, "REDAND": lambda x, w: x == ones(w)}   # {operation on all the bits of a number: its value}

SUMS = {"ADD": "+", "SUB": "-", "MUL": "*", "AND": "&", "OR": "|", "XOR": "^"}
BEYOND = {"FUNCREF", "METHODCALL", "ARRAYSEL"}   # their sign is the one of what they give
EXHAUSTIVE, ENOUGH = 1 << 14, 1 << 20   # an index is tried with all its values when they are not more than these, until a circuit has tried so many of them: the copies of a `generate` may be thousands
STARTS, STEPS = 6, 16   # otherwise: how many times all the variables of an index get a value by chance, and in how many places each one of them is then tried
CHANGES = 1000   # of what an index gives, that are looked for while one of its variables goes from a place to another
KEYWORDS = {"int": 32, "integer": 32, "byte": 8, "shortint": 16, "longint": 64}


def number(n):
    """the value of a CONST, also as the tree of the source writes one that has no width (?32?sh7)"""
    m = re.fullmatch(r"\??\d+['?]s?h([0-9a-f]+)", n.get("name", "")) if n.get("type") == "CONST" else None
    return int(m.group(1), 16) if m else None


class Unknown(Exception):
    """an index with something that is not worked out here"""


def signed(x, w): return x - (1 << w) if x >> w - 1 & 1 else x


def divided(a, b, rest):
    """as in Verilog, but 0 when b is 0: there the standard says x, and it has a note of its own"""
    if not b: return 0
    q = abs(a) // abs(b); q = -q if (a < 0) != (b < 0) else q; return a - q * b if rest else q


def written_as(n):
    """an expression as text: the same one has the same value wherever it is"""
    return f"{n['type']}:{n.get('name', '')}:{n.get('widthConst', '')}({','.join(written_as(x) for k, v in n.items() if isinstance(v, list) and k != 'dtypep' for x in v if isinstance(x, dict) and 'type' in x)})"


def bare(n):
    while n["type"] in ("EXTEND", "EXTENDS"): n = n["lhsp"][0]
    return n


def once(n):
    """a replication of one time: Verilator writes so every `{a, b}`"""
    return number(n["countp"][0]) == 1


def uncut(n, w):
    """w without the cut that Verilator has moved from a cast to what is inside it: `2'(p - z[c])` is by now `p[1:0] - z[c][1:0]`. n: the same as the source writes it, a variable, an element of an array or a field"""
    if w["type"] != "SEL" or number(w["lsbp"][0]) != 0: return w
    x = y = w["fromp"][0]; op = n["type"]
    if op == "VARREF": return x if x["type"] == "VARREF" and x["name"].split(".")[-1] == n["name"] else w
    if op == "MEMBERSEL":   # `s.g.f`, `m[i].f`: Verilator has one selection for each step of the name, and the cut is one more
        while n["type"] in ("MEMBERSEL", "SELBIT") and y["type"] in ("SEL", "STRUCTSEL", "ARRAYSEL"): n, y = n["fromp"][0], y["fromp"][0]
        return w if n["type"] in ("MEMBERSEL", "SELBIT") else x
    while op == "SELBIT" and n["type"] == "SELBIT" and y["type"] == "ARRAYSEL": n, y = n["fromp"][0], y["fromp"][0]
    return x if op == "SELBIT" and n["type"] == y["type"] == "VARREF" else w   # `z[c][0]` is one bit by itself


class Index:
    """an index as the source writes it next to what Verilator has made of it (the tree of its pass `width`, wide). leaves: {text: (its name in the code, its bits, its values if they are not all those)}; numbers: the parameters of the module; sure: nobody
    doubts that the two are the same index: otherwise their numbers have to be the same"""

    def __init__(self, wide, positive, numbers, sure): self.sure, self.wide, self.positive, self.numbers, self.leaves, self.lines, self.known = sure, wide, positive, numbers, {}, [], {}

    def bits(self, n):
        s = self.wide.shape(n.get("dtypep"))
        if s is None or s.dims or not s.width: raise Unknown
        return s.width

    def put(self, code):
        """the name of what this operation gives"""
        if code not in self.known: self.known[code] = f"t{len(self.lines)}"; self.lines.append(f"{self.known[code]} = {code}")
        return self.known[code]

    def signed(self, x, w): return self.put(f"({x} ^ {1 << w - 1}) - {1 << w - 1}")

    def wider(self, x, w, to, sign): return self.put(f"{self.signed(x, w)} & {ones(to)}") if sign and to > w else x if to >= w else self.put(f"{x} & {ones(to)}")

    def leaf(self, n, sign):
        w, turns = self.bits(n), self.wide.counted.get(id(n)); name, *_ = self.leaves.setdefault(written_as(n), (f"x{len(self.leaves)}", w, turns)); return w, sign, lambda to, s: self.wider(name, w, to, s and sign)

    def both(self, op, x, y, w, sign):
        if op in SUMS: return self.put(f"({x} {SUMS[op]} {y}) & {ones(w)}")
        if op == "XNOR": return self.put(f"{x} ^ {y} ^ {ones(w)}")
        return self.put(f"divided({self.signed(x, w)}, {self.signed(y, w)}, {op == 'MODDIV'}) & {ones(w)}" if sign else f"divided({x}, {y}, {op == 'MODDIV'})")

    def shifted(self, op, x, by, w):
        by = self.put(f"min({by}, 99)")
        return self.put(f"({x} << {by}) & {ones(w)}" if op == "SHIFTL" else f"({self.signed(x, w)} >> {by}) & {ones(w)}" if op == "SHIFTRS" else f"{x} >> {by}")

    def standard(self, n, w):
        """(own bits, sign, function (bits, sign that everything around it has) -> name of its value) of n, an expression of the source; w: the same one in the other tree, or the number that Verilator has already made of it"""
        op, w = n["type"], uncut(n, bare(w)); inside = lambda k: self.standard(n[k][0], w if w["type"] == "CONST" else w[k][0])   # noqa: E731
        if op in ("SIGNED", "UNSIGNED"): a, s, f = self.standard(n["lhsp"][0], w); x = f(a, s); sign = op == "SIGNED"; return a, sign, lambda to, s: self.wider(x, a, to, s and sign)
        if op in ("CAST", "CASTPARSE"):
            to = (n.get("dtp") or n.get("childDTypep") or [{}])[0]; size, sign = number(to) or KEYWORDS.get(to.get("keyword")) or self.numbers.get(to.get("name")) if to.get("type") in ("CONST", "VARREF", "BASICDTYPE") else None, to.get("type") == "BASICDTYPE"
            if w["type"] == "CASTWRAP": size, sign, w = self.bits(w), self.positive(self.wide, w), w["lhsp"][0]
            elif to.get("type") == "BASICDTYPE": raise Unknown
            if not size and to.get("type") and not to["type"].endswith("DTYPE"): size = self.bits(w)   # `$clog2(N)'(x)`, `(W + 1)'(x)`: Verilator has worked it out. Without more bits than x has, x is worth the same
            if not size or size > 64: raise Unknown
            if n.get("lhsp", [{}])[0].get("type") == "MEMBERSEL": w = uncut(n["lhsp"][0], w)
            elif w["type"] == "SEL" and not number(w["lsbp"][0]) and w["fromp"][0]["type"] != "VARREF" or w["type"] == "SEL" and self.bits(w) == size and n.get("lhsp", [{}])[0].get("type") not in ("SELBIT", "SELEXTRACT", "SELPLUS", "SELMINUS", "MEMBERSEL"): w = w["fromp"][0]
            a, s, f = self.standard((n.get("lhsp") or n["fromp"])[0], w); x = self.wider(f(max(a, size), s), max(a, size), size, False); sign = sign if to.get("type") in ("BASICDTYPE", "REFDTYPE") else s; return size, sign, lambda to, t: self.wider(x, size, to, t and sign)
        if op == "CONST" or op == "VARREF" and w["type"] == "CONST":
            m = re.fullmatch(r"\?32\?(s?)h[0-9a-f]+|(\d+)'(s?)h[0-9a-f]+", (n if op == "CONST" else w).get("name", ""))
            if not m: raise Unknown
            v, a, s = number(n if op == "CONST" else w), int(m[2] or 32), bool(m[1] or m[3])
            if op == "VARREF" and v != self.numbers.get(n["name"], v): raise Unknown   # it is what Verilator has made of something around it
            if not self.sure and (w["type"] != "CONST" or (v ^ (number(w) or 0)) & ones(min(a, self.bits(w)))): raise Unknown
            return a, s, lambda to, t: self.wider(v, a, to, True) if t and s and to > a and v >> a - 1 else str(v & ones(to))
        if op == "VARREF":
            if w["type"] != "VARREF": raise Unknown
            return self.leaf(w, self.positive(self.wide, w))
        if op == "REPLICATE" and once(n): return self.standard(n["srcp"][0], w["srcp"][0] if w["type"] == "REPLICATE" and once(w) else w)
        if op == "CONCAT" and w["type"] in ("CONCAT", "CONST"):
            if w["type"] == "CONST": raise Unknown
            (a, s, f), (b, t, g) = inside("lhsp"), inside("rhsp"); x = self.put(f"{f(a, s)} << {b} | {g(b, t)}"); return a + b, False, lambda to, _: self.wider(x, a + b, to, False)
        if op == "MUL" and w["type"] == "SHIFTL":   # by a power of 2, that is one of the two
            k = next((k for k in ("lhsp", "rhsp") if (v := number(n[k][0])) and v == 1 << (number(w["rhsp"][0]) or 0)), None)
            if not k: raise Unknown
            w = {"type": op, k: n[k], "rhsp" if k == "lhsp" else "lhsp": w["lhsp"]}
        if op in SUMS or op in ("XNOR", "DIV", "MODDIV"):
            if w["type"] != "CONST" and w["type"].rstrip("S") != op.rstrip("S"): raise Unknown
            here = lambda x: x["type"] == "CONST" or x["type"] == "VARREF" and x["name"] in self.numbers   # noqa: E731
            if op in SUMS and op != "SUB" and w["type"] != "CONST" and bare(w["lhsp"][0])["type"] == "CONST" != bare(w["rhsp"][0])["type"] and here(n["rhsp"][0]) and not here(n["lhsp"][0]): w = {**w, "lhsp": w["rhsp"], "rhsp": w["lhsp"]}   # `j * 3`: Verilator puts the number first
            (a, s, f), (b, t, g) = inside("lhsp"), inside("rhsp"); return max(a, b), s and t, lambda to, z: self.both(op, f(to, z), g(to, z), to, z)
        if op in ("NOT", "NEGATE"):
            if w["type"] not in (op, "CONST"): raise Unknown
            a, s, f = inside("lhsp"); return a, s, lambda to, z: self.put(f"{f(to, z)} ^ {ones(to)}" if op == "NOT" else f"-{f(to, z)} & {ones(to)}")
        if op in ("SHIFTL", "SHIFTR", "SHIFTRS"):
            if not w["type"].startswith("SHIFT") and w["type"] != "CONST": raise Unknown
            (a, s, f), (b, t, g) = inside("lhsp"), inside("rhsp"); return a, s, lambda to, z: self.shifted("SHIFTR" if op == "SHIFTRS" and not z else op, f(to, z), g(b, t), to)
        if op == "COND":
            if w["type"] != "COND": raise Unknown
            c = self.leaf(bare(w["condp"][0]), False); (a, s, f), (b, t, g) = inside("thenp"), inside("elsep"); return max(a, b), s and t, lambda to, z: self.put(f"{f(to, z)} if {c[2](c[0], False)} else {g(to, z)}")
        if w["type"] == "CONST" or op.startswith("POW") or op in ("PATTERN", "STREAML", "STREAMR", "SHIFTRSOVR", "CONCAT", "REPLICATE"): raise Unknown   # the bits around it count
        return self.leaf(w, (op == "MEMBERSEL" or op in BEYOND or w["type"] in BEYOND) and self.positive(self.wide, w))

    def verilator(self, n):
        """the name of the value of an expression of the tree of the pass `width`, as it is there"""
        if (x := self.leaves.get(written_as(n))): return x[0]
        op, w = n["type"], self.bits(n); inside = lambda k: self.verilator(n[k][0])   # noqa: E731
        if op == "CONST" and number(n) is not None: return str(number(n) & ones(w))
        if op in ("EXTEND", "EXTENDS"): return self.wider(inside("lhsp"), self.bits(n["lhsp"][0]), w, op == "EXTENDS")
        if op == "CASTWRAP" and self.bits(n["lhsp"][0]) == w : return inside("lhsp")
        if op == "REPLICATE" and once(n): return inside("srcp")
        if op == "SEL": return self.put(f"{inside('fromp')} >> {inside('lsbp')} & {ones(w)}")
        if op == "COND": return self.put(f"{inside('thenp')} if {inside('condp')} else {inside('elsep')}")
        if op == "CONCAT": return self.put(f"{inside('lhsp')} << {self.bits(n['rhsp'][0])} | {inside('rhsp')}")
        if op == "NOT": return self.put(f"{inside('lhsp')} ^ {ones(w)}")
        if op == "NEGATE": return self.put(f"-{inside('lhsp')} & {ones(w)}")
        if op not in (*SUMS, "MULS", "XNOR", "DIV", "MODDIV", "DIVS", "MODDIVS", "SHIFTL", "SHIFTR", "SHIFTRS"): raise Unknown
        if op.startswith("SHIFT"): return self.shifted(op, inside("lhsp"), inside("rhsp"), w)
        return self.both(op.rstrip("S"), inside("lhsp"), inside("rhsp"), w, op.endswith("S"))

    def holds(self, n):
        """the name of the value of a condition, made of the same variables as the index"""
        op, sign = n["type"], n["type"].endswith("S"); signs = {"EQ": "==", "NEQ": "!=", "LT": "<", "LTE": "<=", "GT": ">", "GTE": ">="}
        if op == "LOGNOT": return self.put(f"not {self.holds(n['lhsp'][0])}")
        if op in ("LOGAND", "LOGOR"): return self.put(f"{self.holds(n['lhsp'][0])} {op[3:].lower()} {self.holds(n['rhsp'][0])}")
        if op.removesuffix("S") not in signs: raise Unknown
        a, b = (self.verilator(n[k][0]) for k in ("lhsp", "rhsp")); w = self.bits(n["lhsp"][0]); a, b = (self.signed(a, w), self.signed(b, w)) if sign else (a, b); return self.put(f"{a} {signs[op.removesuffix('S')]} {b}")

    def function(self, *given):
        code = "\n ".join([f"def run({', '.join(x[0] for x in self.leaves.values())}):", *self.lines, f"return {', '.join(given)}"]); names = {"divided": divided, "min": min}; exec(code, names); return names["run"]   # noqa: S102

    def tried(self, run, budget, near=None):
        """(what `run` gives for the values of the leaves, True if it has been tried with all of them). near: numbers that are tried in any case, where a condition has to be true: there two leaves are also given the same value. With all the values when they are few, otherwise from some places by chance, one leaf at a time, and on both sides of where it starts to give something else"""
        all_ = [turns if turns.__class__ is range and turns[:1] == range(1) and turns.step == 1 else [v & ones(w) for v in turns] if turns is not None else range(1 << w) for _, w, turns in self.leaves.values()]; sizes = [x.stop if isinstance(x, range) else len(x) for x in all_]; many = math.prod(sizes); out = set()   # len() of a range stops at 63 bits
        if many <= EXHAUSTIVE and budget[0] >= many: budget[0] -= many; return {x for v in itertools.product(*all_) for x in run(*v)}, True
        r = random.Random("index")
        for _ in range(STARTS):
            start = [x[r.choice((0, n - 1, n // 2, r.randrange(n), r.randrange(n), r.randrange(min(n, 16))))] for x, n in zip(all_, sizes, strict=True)]
            for k, (x, n) in enumerate(zip(all_, sizes, strict=True)):
                def at(i): return run(*start[:k], x[i], *start[k + 1:])   # noqa: B023
                places = sorted({0, n - 1, *(n * i // STEPS for i in range(STEPS)), *(r.randrange(n) for _ in range(STEPS)), *range(min(n, 4)), *range(max(0, n - 20), n), *(i for i in near or () if i < n)}); todo = [(a, at(a), b, at(b)) for a, b in itertools.pairwise(places)] or [(0, at(0), 0, at(0))]
                for turn, (a, one, b, other) in enumerate(todo):   # the widest places first: with many bits it could start to give something else in every one of them
                    out |= one | other
                    if one != other and b - a > 1 and turn < CHANGES: c = (a + b) // 2; there = at(c); todo += (a, one, c, there), (c, there, b, other)
            for k, l in itertools.combinations(range(len(all_)) if near is not None else (), 2):
                both = {*all_[k]} & {*all_[l]} if max(sizes[k], sizes[l]) <= EXHAUSTIVE else range(min(sizes[k], sizes[l])); both = sorted(both) if isinstance(both, set) else both
                for x in {both[0], both[-1], *(both[r.randrange(min(sizes[k], sizes[l]) if isinstance(both, range) else len(both))] for _ in range(2 * STEPS))} if both else (): out |= run(*(x if j in (k, l) else y for j, y in enumerate(start)))
        return out, False


def path_of(k):
    """the nodes that make a position, from the outer one to the one where the index is moved"""
    out = [k]
    while k["type"] in ("SEL", "EXTEND", "MUL"): k = k["fromp"][0] if k["type"] == "SEL" else k["lhsp"][0] if k["type"] == "EXTEND" else k["rhsp"][0]; out.append(k)
    return out


def falls(wide, positive, x, source, moved, numbers, budget, sure=True, guards=()):
    """how the place where the selection x (SEL or ARRAYSEL of the tree of the pass `width`) finds its first bit differs from the one of the standard: a set of
      "sign"     the index is less than 0 and one of the vector, and another place is read or written, or none
      "bits"     the same with an index that is not less than 0
      "part"     only some of the bits are inside, and Verilator takes none of them, or others
      "negative" the index is less than 0 and outside, and Verilator finds a place for it
      "wrapped"  the index, not less than 0, is outside, and Verilator finds a place for it because it has worked it out with more bits, or because the place starts again from 0 after 32 bits
      "outside"  the same because it takes only the last bits of a position that is too large
    and the nodes that make the position, from the outer one; None if it is not worked out here, or if the vector begins at 0. source: what the source writes there (SELBIT, SELPLUS, SELMINUS); moved: see standard.py; numbers: the parameters
    of the module; budget: [how many values the circuit may still try]; sure: see Index; guards: [(condition, whether it is true)] where this is looked at (`i == 0 ? a : v[2 * i - 1 +: 3]`)"""
    k = at = x["bitp"][0] if x["type"] == "ARRAYSEL" else x["lsbp"][0]; scale = 1
    while k["type"] in ("SEL", "EXTEND", "MUL"):
        if k["type"] == "MUL":
            if number(k["lhsp"][0]) is None: return None
            scale *= number(k["lhsp"][0])
        elif k["type"] == "SEL" and number(k["lsbp"][0]) != 0: return None
        k = k["fromp"][0] if k["type"] == "SEL" else k["lhsp"][0] if k["type"] == "EXTEND" else k["rhsp"][0]
    y = moved(k); own = source["bitp"][0] if source.get("bitp") else {}
    if y is not None and own.get("type") in ("SUB", "ADD") and (c := k["rhsp" if y is k["lhsp"][0] else "lhsp"][0])["name"][0] != "?" and any(own[x][0]["type"] == "CONST" and number(own[x][0]) == number(c) and own[x][0]["loc"] == c["loc"] for x in ("lhsp", "rhsp")): y = None   # `64'd7 - a`, written so, and not a number of Verilator that is the same by chance: `v[31 - (a + b)]` of a `[0:31]`
    plain = y is None; s = wide.shape(x["fromp"][0].get("dtypep"))
    if plain:   # it begins at 0: Verilator only loses the bits that are inside when the first ones are before it (`v[n +: 2]` with n = -1)
        if source["type"] not in ("SELPLUS", "SELMINUS") or x["type"] != "SEL" or k["type"] == "CONST": return None   # a number is looked at by itself (standard.PART_READ and the one next to it)
        y = bare(k)
    if not s or not scale or source["type"] not in ("SELBIT", "SELPLUS", "SELMINUS"): return None
    try:
        index = Index(wide, positive, numbers, sure); own, sign, value = index.standard(source["bitp"][0], y)
        if plain and not sign: return None
        first, there, whole = value(own, sign), index.verilator(at), index.verilator(y); size = 1 if x["type"] == "ARRAYSEL" else max(1, index.bits(x) // scale); first = index.signed(first, own) if sign else first; wide_ = ones(min(32, index.bits(y)))
    except (Unknown, KeyError, IndexError): return None
    seen = []
    for c, yes in guards:
        try: seen.append((index.holds(c), yes))
        except (Unknown, KeyError, IndexError): pass   # then it may be looked at with any value
    todo = [c for c, yes in guards if yes]
    while todo:   # `i == 8 ? v[i +: 4] : 0`: i is only 8 there, a value that a few places by chance would hardly find
        c = todo.pop(); sides = [c[k][0] for k in ("lhsp", "rhsp")] if c["type"] in ("LOGAND", "EQ", "EQCASE") else []
        if c["type"] == "LOGAND": todo += sides; continue
        for a, b in (sides, sides[::-1]) if sides else ():
            while a["type"] == "EXTEND": a = a["lhsp"][0]
            if (leaf := index.leaves.get(written_as(a))) and b["type"] == "CONST" and number(b) is not None: index.leaves[written_as(a)] = (leaf[0], leaf[1], [number(b)] if number(b) == number(b) & ones(leaf[1]) else leaf[2])
    away = 0 if plain else signed(number(k["rhsp" if y is k["lhsp"][0] else "lhsp"][0]) & ones(32), 32); many = s.dims[0] if x["type"] == "ARRAYSEL" else s.width // scale; work = index.function(first, there, whole, *(c for c, _ in seen)); wanted = tuple(yes for _, yes in seen); nothing = frozenset(); met = []
    kinds = {x: frozenset({x}) for x in ("part", "sign", "bits", "negative", "wrapped", "outside")}

    def run(*v):
        i, there, whole, *here = work(*v)
        if (*map(bool, here),) != wanted and met is not None: return nothing
        if met is not None: met.append(1)
        first = i if plain else away + i if k["type"] == "ADD" else away - i if y is k["rhsp"][0] else i - away
        if -size < first < many: return nothing if there == first * scale else kinds["part" if not 0 <= first <= many - size else "sign" if i < 0 else "bits"]
        return nothing if there >= many * scale else kinds["negative" if i < 0 and own < 32 else "wrapped" if (whole ^ i) & wide_ or first & ones(32) < many else "outside"]
    near = {y for c, _ in guards for n in walk(c) if n["type"] == "CONST" and (x := number(n)) is not None for y in (x - 1, x, x + 1) if y >= 0} if guards else None; out, all_ = index.tried(run, budget, near)
    if not all_ and guards and len(met) < STEPS: met = None; out, _ = index.tried(run, budget)   # the conditions have been true in too few of the places that have been tried (`i == k` with 32 bits): as if they were not there
    return (out & {"part"}, []) if plain else (out, path_of(at))
