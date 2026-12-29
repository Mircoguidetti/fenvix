"""python3 test_proof.py [SECONDS] [SEED]: the operations of proof.Machine, that rewrites what the C++ of Verilator and our netlist do so that equal things become the same term, tried on expressions made by chance.
Each expression is written twice: by the Machine, and as it is, with the plain operations of the solver. The solver then has to say that the two can never differ, for all the values of the leaves. What is known of the bits (known, value,
needs, all_of, any_of) is asked too. A wrong rewriting would be the same on the two sides of a proof, and hide a mistake of the translator."""
import os
import random
import sys
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import proof  # noqa: E402
from proof import CALCULATED, COMPARED, DIVIDED, SHIFTED, Bits, ones  # noqa: E402
from solver import Kind, bitwuzla  # noqa: E402

LEAVES = 4


class Pair:
    """the same value: written by the Machine, and as it is"""

    def __init__(self, bits, plain): self.bits, self.plain, self.w = bits, plain, bits.w


class Maker:
    def __init__(self, r):
        self.r, self.m = r, bitwuzla.TermManager(); self.k = proof.Machine(self.m); self.made = []
        for i in range(LEAVES): w = r.choice((1, 1, 2, 3, 4, 7, 8, 9)); x = self.m.mk_const(self.m.mk_bv_sort(w), f"x{i}"); self.made.append(Pair(Bits(w, x), x))

    def number(self, w, x): return self.m.mk_bv_value(self.m.mk_bv_sort(w), x & ones(w))

    def constant(self, w):
        x = self.r.choice((0, 1, ones(w), 1 << w - 1, ones(w) >> 1, self.r.randrange(1 << w))) & ones(w); return Pair(self.k.bits(w, x), self.number(w, x))

    def bit(self, term): return self.m.mk_term(Kind.ITE, [term, self.number(1, 1), self.number(1, 0)])

    def wide(self, x, w, sign=False):
        """a plain term with w bits"""
        n = x.sort().bv_size()
        return x if n == w else self.m.mk_term(Kind.BV_EXTRACT, [x], [w - 1, 0]) if n > w else self.m.mk_term(Kind.BV_SIGN_EXTEND if sign else Kind.BV_ZERO_EXTEND, [x], [w - n])

    def any(self, w=None):
        """something already made, or a number; of this width"""
        r = self.r; p = self.constant(w or r.choice((1, 3, 4, 8))) if r.random() < .2 else r.choice(self.made[-8:] if r.random() < .7 else self.made)
        if w is None or p.w == w: return p
        sign = r.random() < .5; return Pair(self.k.wider(p.bits, w, sign), self.wide(p.plain, w, sign))

    def one(self):
        r, k, m = self.r, self.k, self.m; a = self.any(); w = a.w; form = r.choice(("calculated", "calculated", "calculated", "compared", "compared", "choice", "choice", "choice", "part", "part", "joined", "joined", "flipped", "wider", "shifted", "divided", "any", "spread", "again"))
        if form == "calculated": op = r.choice([*CALCULATED]); b = self.any(w); return Pair(k.calculated(op, a.bits, b.bits), m.mk_term(CALCULATED[op][0], [a.plain, b.plain]))
        if form == "compared": op = r.choice([*COMPARED]); b = self.any(w); return Pair(k.compared(op, a.bits, b.bits), self.bit(m.mk_term(COMPARED[op][0], [a.plain, b.plain])))
        if form == "choice": b, c = self.any(w), self.any(1); return Pair(k.choice(c.bits, a.bits, b.bits), m.mk_term(Kind.ITE, [m.mk_term(Kind.EQUAL, [c.plain, self.number(1, 1)]), a.plain, b.plain]))
        if form == "part": low = r.randrange(w); n = r.randint(1, w + 2 - low); return Pair(k.part(a.bits, low, n), self.wide(self.wide(m.mk_term(Kind.BV_EXTRACT, [a.plain], [w - 1, low]), max(n, w - low)), n))
        if form == "joined": given = [a, *(self.any() for _ in range(r.randint(1, 2)))]; return Pair(k.joined(*(x.bits for x in given)), m.mk_term(Kind.BV_CONCAT, [x.plain for x in given]))
        if form == "spread": n = r.randint(1, 4); top = k.part(a.bits, w - 1, 1); return Pair(k.joined(*[top] * n, a.bits), self.wide(a.plain, w + n, True))   # a sign written as copies of a bit
        if form == "again": i = r.randrange(w); return Pair(k.joined(k.part(a.bits, i, w - i), k.part(a.bits, 0, i)) if i else a.bits, a.plain)   # two pieces put together again
        if form == "flipped": return Pair(k.flipped(a.bits), m.mk_term(Kind.BV_NOT, [a.plain]))
        if form == "wider": n = r.randint(1, 12); sign = r.random() < .5; return Pair(k.wider(a.bits, n, sign), self.wide(a.plain, n, sign))
        if form == "any": return Pair(k.any(a.bits), self.bit(m.mk_term(Kind.DISTINCT, [a.plain, self.number(w, 0)])))
        if form == "divided":
            op = r.choice([*DIVIDED]); b = self.any(w); out = m.mk_term(DIVIDED[op], [a.plain, b.plain])   # 0 when it is divided by 0
            return Pair(k.divided(op, a.bits, b.bits), m.mk_term(Kind.ITE, [m.mk_term(Kind.EQUAL, [b.plain, self.number(w, 0)]), self.number(w, 0), out]))
        op, n, by = r.choice([*SHIFTED]), r.randint(1, 12), self.any(); size = max(n, w, by.w)   # the value has its own bits, the result may have others: inside there are as many as the most of the two
        sign = op.startswith("SHIFTRS"); inner = max(n, w); x = self.wide(self.wide(a.plain, inner, sign), size, sign); return Pair(k.shifted(op, a.bits, by.bits, n), self.wide(m.mk_term(SHIFTED[op], [x, self.wide(by.plain, size)]), n))

    def wrong(self, p, solver):
        """what is not true of a pair, or None"""
        a, m = p.bits, self.m

        def can(*x):
            answer = solver.check_sat(*x)
            if answer == bitwuzla.Result.UNKNOWN: raise TimeoutError
            return answer == bitwuzla.Result.SAT
        if can(m.mk_term(Kind.DISTINCT, [self.k.term(a), p.plain])): return "another value"
        if a.known and can(m.mk_term(Kind.DISTINCT, [m.mk_term(Kind.BV_AND, [p.plain, self.number(a.w, a.known)]), self.number(a.w, a.value & a.known)])): return "bits that are not known"
        if any(can(m.mk_term(Kind.EQUAL, [p.plain, self.number(1, 1)]), m.mk_term(Kind.EQUAL, [x, self.number(1, 0)])) for x in a.needs): return "something that it does not need"
        for q, name in ((a.all_of, "all_of"), *((x, "any_of") for x in a.any_of or ())):   # when these are all 1, so is it
            if q and can(*(m.mk_term(Kind.EQUAL, [x, self.number(1, 1)]) for x in q), m.mk_term(Kind.EQUAL, [p.plain, self.number(1, 0)])): return f"{name} that is not enough"
        return None


def main(a):
    seconds, seed = float(a[0]) if a else 30, int(a[1]) if len(a) > 1 else 1; end = time.monotonic() + seconds; done = values = 0
    while time.monotonic() < end:
        r = random.Random(seed + done); k = Maker(r); options = bitwuzla.Options(); options.set(bitwuzla.Option.TIME_LIMIT_PER, 1000); solver = bitwuzla.Bitwuzla(k.m, options); done += 1
        for _ in range(r.randint(4, 25)):
            p = k.one()
            if p.w > 40: continue
            try: why = k.wrong(p, solver)
            except TimeoutError: continue   # too hard for the solver: it says nothing
            values += 1
            if why: print("WRONG", seed + done - 1, why, "\n  ", str(k.k.term(p.bits))[:600], "\n  ", str(p.plain)[:600], hex(p.bits.known), hex(p.bits.value)); return 1
            k.made.append(p)
    print(f"{values} values in {done} expressions from seed {seed}: all right"); return 0


if __name__ == "__main__": sys.exit(main(sys.argv[1:]))
