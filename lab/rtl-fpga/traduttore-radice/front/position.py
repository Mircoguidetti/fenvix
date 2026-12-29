"""Where an index falls, for the standard and for Verilator, when the vector or the array does not begin at 0 or goes up: `v[m]` with a `logic [7:-8] v`. There Verilator works out the position with 32 bits (`8 + m`), and on the way
the index loses its sign and gets more bits than its own. For the standard it is worked out with the bits and the sign that the source gives it. Here both are worked out with numbers, for every value of what the index is made of
when they are few, otherwise for some thousands of them; nothing is said about an index with something in it that this file does not know."""
import itertools
import random
import re

from graph import ones

SUMS = {"ADD": "+", "SUB": "-", "MUL": "*", "AND": "&", "OR": "|", "XOR": "^"}
BEYOND = {"FUNCREF", "METHODCALL", "ARRAYSEL"}   # their sign is the one of what they give
EXHAUSTIVE, SOME = 14, 3000   # bits of the variables of an index that is tried with all their values; how many values otherwise


def number(n):
    """the value of a CONST, also as the tree of the source writes one that has no width (?32?sh7)"""
    m = re.fullmatch(r"\??\d+['?]s?h([0-9a-f]+)", n.get("name", "")) if n.get("type") == "CONST" else None
    return int(m.group(1), 16) if m else None


class Unknown(Exception):
    """an index with something that is not worked out here"""


def signed(x, w): return x - (1 << w) if x >> w - 1 & 1 else x


def wider(x, w, to, sign): return signed(x, w) & ones(to) if sign and to > w else x & ones(to)


def divided(a, b, rest):
    q = abs(a) // abs(b); q = -q if (a < 0) != (b < 0) else q; return a - q * b if rest else q


def written_as(n):
    """an expression as text: the same one has the same value wherever it is"""
    return f"{n['type']}:{n.get('name', '')}:{n.get('widthConst', '')}({','.join(written_as(x) for k, v in n.items() if isinstance(v, list) and k != 'dtypep' for x in v if isinstance(x, dict) and 'type' in x)})"


def bare(n):
    while n["type"] in ("EXTEND", "EXTENDS"): n = n["lhsp"][0]
    return n


class Index:
    """an index as the source writes it next to what Verilator has made of it (the tree of its pass `width`, wide). leaves: {text: (its name in the code, its bits)}"""

    def __init__(self, wide, positive): self.wide, self.positive, self.leaves = wide, positive, {}

    def bits(self, n):
        s = self.wide.shape(n.get("dtypep"))
        if s is None or s.dims or not s.width: raise Unknown
        return s.width

    def leaf(self, n, sign):
        w = self.bits(n); name, _ = self.leaves.setdefault(written_as(n), (f"x{len(self.leaves)}", w)); return w, sign, lambda to, s: f"wider({name},{w},{to},{s and sign})"

    def standard(self, n, w):
        """(own bits, sign, function (bits, sign that everything around it has) -> code) of n, an expression of the source; w: the same one in the other tree"""
        op, w = n["type"], bare(w); inside = lambda k: self.standard(n[k][0], w[k][0])   # noqa: E731
        if op in ("SIGNED", "UNSIGNED"): a, s, f = self.standard(n["lhsp"][0], w); code = f(a, s); sign = op == "SIGNED"; return a, sign, lambda to, s: f"wider({code},{a},{to},{s and sign})"
        if op == "CASTPARSE":
            size = number(n["dtp"][0]) if n.get("dtp") else None
            if not size or size > 64: raise Unknown
            if w["type"] == "SEL" and not number(w["lsbp"][0]) and w["fromp"][0]["type"] != "VARREF" or w["type"] == "SEL" and self.bits(w) == size and n["lhsp"][0]["type"] not in ("SELBIT", "SELEXTRACT", "SELPLUS", "SELMINUS", "MEMBERSEL"): w = w["fromp"][0]
            a, s, f = self.standard(n["lhsp"][0], w); code = f"wider({f(max(a, size), s)},{max(a, size)},{size},False)"; return size, s, lambda to, t: f"wider({code},{size},{to},{t and s})"
        if op == "CONST" or w["type"] == "CONST":
            m = re.fullmatch(r"\?32\?(s?)h[0-9a-f]+|(\d+)'(s?)h[0-9a-f]+", (n if op == "CONST" else w).get("name", ""))
            if not m or op not in ("CONST", "VARREF"): raise Unknown
            v, a, s = number(n if op == "CONST" else w), int(m[2] or 32), bool(m[1] or m[3]); return a, s, lambda to, t: f"wider({v},{a},{to},{t and s})"
        if op == "VARREF":
            if w["type"] != "VARREF": raise Unknown
            return self.leaf(w, self.positive(self.wide, w))
        if op in SUMS or op in ("XNOR", "DIV", "MODDIV"):
            if w["type"].rstrip("S") != op.rstrip("S"): raise Unknown
            (a, s, f), (b, t, g) = inside("lhsp"), inside("rhsp"); sign = s and t

            def both(to, z):
                x, y = f(to, z), g(to, z)
                if op in SUMS: return f"(({x}{SUMS[op]}{y})&{ones(to)})"
                if op == "XNOR": return f"(({x}^{y})^{ones(to)})"
                return f"(divided(signed({x},{to}),signed({y},{to}),{op == 'MODDIV'})&{ones(to)})" if z else f"divided({x},{y},{op == 'MODDIV'})"
            return max(a, b), sign, both
        if op in ("NOT", "NEGATE"):
            if w["type"] != op: raise Unknown
            a, s, f = inside("lhsp"); return a, s, lambda to, z: f"({f(to, z)}^{ones(to)})" if op == "NOT" else f"(-{f(to, z)}&{ones(to)})"
        if op in ("SHIFTL", "SHIFTR", "SHIFTRS"):
            if not w["type"].startswith("SHIFT"): raise Unknown
            (a, s, f), (b, t, g) = inside("lhsp"), inside("rhsp"); by = f"min({g(b, t)},99)"
            return a, s, lambda to, z: f"(({f(to, z)}<<{by})&{ones(to)})" if op == "SHIFTL" else f"((signed({f(to, z)},{to})>>{by})&{ones(to)})" if op == "SHIFTRS" and z else f"({f(to, z)}>>{by})"
        if op == "COND":
            if w["type"] != "COND": raise Unknown
            c = self.leaf(bare(w["condp"][0]), False); (a, s, f), (b, t, g) = inside("thenp"), inside("elsep"); return max(a, b), s and t, lambda to, z: f"({f(to, z)} if {c[2](c[0], False)} else {g(to, z)})"
        if op.startswith("POW") or op in ("PATTERN", "STREAML", "STREAMR", "SHIFTRSOVR"): raise Unknown   # the bits around it count
        return self.leaf(w, (op == "MEMBERSEL" or op in BEYOND or w["type"] in BEYOND) and self.positive(self.wide, w))

    def verilator(self, n):
        """the code for an expression of the tree of the pass `width`, as it is there"""
        if (x := self.leaves.get(written_as(n))): return x[0]
        op, w = n["type"], self.bits(n)
        if op == "CONST" and number(n) is not None: return str(number(n) & ones(w))
        if op in ("EXTEND", "EXTENDS"): return f"wider({self.verilator(n['lhsp'][0])},{self.bits(n['lhsp'][0])},{w},{op == 'EXTENDS'})"
        if op == "SEL": return f"(({self.verilator(n['fromp'][0])}>>{self.verilator(n['lsbp'][0])})&{ones(w)})"
        if op == "COND": return f"({self.verilator(n['thenp'][0])} if {self.verilator(n['condp'][0])} else {self.verilator(n['elsep'][0])})"
        if op == "NOT": return f"({self.verilator(n['lhsp'][0])}^{ones(w)})"
        if op == "NEGATE": return f"(-{self.verilator(n['lhsp'][0])}&{ones(w)})"
        if op not in (*SUMS, "MULS", "XNOR", "DIV", "MODDIV", "DIVS", "MODDIVS", "SHIFTL", "SHIFTR", "SHIFTRS"): raise Unknown
        x, y = self.verilator(n["lhsp"][0]), self.verilator(n["rhsp"][0])
        if op in SUMS or op == "MULS": return f"(({x}{SUMS[op.rstrip('S')]}{y})&{ones(w)})"
        if op == "XNOR": return f"(({x}^{y})^{ones(w)})"
        if op.startswith("SHIFT"): return f"(({x}<<min({y},99))&{ones(w)})" if op == "SHIFTL" else f"((signed({x},{w})>>min({y},99))&{ones(w)})" if op == "SHIFTRS" else f"({x}>>min({y},99))"
        return f"(divided(signed({x},{w}),signed({y},{w}),{op == 'MODDIVS'})&{ones(w)})" if op.endswith("S") else f"divided({x},{y},{op == 'MODDIV'})"

    def values(self):
        """values for the leaves"""
        sizes = [w for _, w in self.leaves.values()]
        if sum(sizes) <= EXHAUSTIVE: yield from itertools.product(*(range(1 << w) for w in sizes)); return
        r = random.Random("index")
        for _ in range(SOME): yield tuple(r.choice((0, 1, ones(w), ones(w) >> 1, 1 << w - 1, r.getrandbits(w), r.getrandbits(w), r.getrandbits(w), r.getrandbits(min(w, 4)))) & ones(w) for w in sizes)


def path_of(k):
    """the nodes that make a position, from the outer one to the one where the index is moved"""
    out = [k]
    while k["type"] in ("SEL", "EXTEND", "MUL"): k = k["fromp"][0] if k["type"] == "SEL" else k["lhsp"][0] if k["type"] == "EXTEND" else k["rhsp"][0]; out.append(k)
    return out


def falls(wide, positive, x, source, moved):
    """how the place where the selection x (SEL or ARRAYSEL of the tree of the pass `width`) finds its first bit differs from the one of the standard: a set of
      "sign"     the index is less than 0 and one of the vector, and another place is read or written, or none
      "bits"     the same with an index that is not less than 0
      "part"     only some of the bits are inside, and Verilator takes none of them, or others
      "negative" the index is less than 0 and outside, and Verilator finds a place for it
      "wrapped"  the index, not less than 0, is outside, and Verilator finds a place for it because it has worked it out with more bits
      "outside"  the same because it takes only the last bits of a position that is too large
    and the nodes that make the position, from the outer one; None if it is not worked out here, or if the vector begins at 0. source: what the source writes there (SELBIT, SELPLUS, SELMINUS); moved: see standard.py"""
    k = at = x["bitp"][0] if x["type"] == "ARRAYSEL" else x["lsbp"][0]; scale = 1
    while k["type"] in ("SEL", "EXTEND", "MUL"):
        if k["type"] == "MUL":
            if number(k["lhsp"][0]) is None: return None
            scale *= number(k["lhsp"][0])
        elif k["type"] == "SEL" and number(k["lsbp"][0]) != 0: return None
        k = k["fromp"][0] if k["type"] == "SEL" else k["lhsp"][0] if k["type"] == "EXTEND" else k["rhsp"][0]
    y = moved(k); plain = y is None; s = wide.shape(x["fromp"][0].get("dtypep"))
    if plain:   # it begins at 0: Verilator only loses the bits that are inside when the first ones are before it (`v[n +: 2]` with n = -1)
        if source["type"] not in ("SELPLUS", "SELMINUS") or x["type"] != "SEL" or k["type"] == "CONST": return None   # a number is looked at by itself (standard.PART_READ and the one next to it)
        y = bare(k)
    if not s or not scale or source["type"] not in ("SELBIT", "SELPLUS", "SELMINUS"): return None
    try:
        index = Index(wide, positive); own, sign, code = index.standard(source["bitp"][0], y); theirs, whole = index.verilator(at), index.verilator(y)
        if plain and not sign: return None
        away = 0 if plain else signed(number(k["rhsp" if y is k["lhsp"][0] else "lhsp"][0]) & ones(32), 32); many, size = (s.dims[0], 1) if x["type"] == "ARRAYSEL" else (s.width // scale, max(1, index.bits(x) // scale))
        i = f"signed({code(own, sign)},{own})" if sign else code(own, sign)
        run = eval(f"lambda {','.join(n for n, _ in index.leaves.values())}: ({i},{theirs},{whole})", {"wider": wider, "signed": signed, "divided": divided, "min": min})   # noqa: S307
    except (Unknown, KeyError, IndexError): return None
    out = set()
    for v in index.values():
        try: i, there, wide_ = run(*v)
        except ZeroDivisionError: continue
        first = i if plain else away + i if k["type"] == "ADD" else away - i if y is k["rhsp"][0] else i - away; inside = -size < first < many; found = there < many * scale
        if inside and there != first * scale: out.add("part" if not 0 <= first <= many - size else "sign" if i < 0 else "bits")
        elif not inside and found: out.add("negative" if i < 0 and own < 32 else "wrapped" if (wide_ ^ i) & ones(min(32, index.bits(y))) else "outside")
    return (out & {"part"}, []) if plain else (out, path_of(at))
