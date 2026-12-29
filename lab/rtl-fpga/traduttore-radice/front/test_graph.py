"""The simplifications of graph.py against the plain operations: random expressions are built twice, once as they are written and once with Graph.op, and must have the
same value for random leaves.

  python3 -I test_graph.py [COUNT] [SEED]"""
import ast
import collections
import glob
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import graph  # noqa: E402

WIDTHS = (1, 1, 1, 2, 3, 4, 7, 8, 16, 17, 32, 40, 64, 128)


class Pair:
    """an expression written plainly (`make`) and simplified (`op`), in the same graph"""
    def __init__(self, g, r): self.g, self.r, self.pool = g, r, []

    def leaf(self, w): i = self.g.make("in", w, (), (f"x{len(self.g.nodes)}",)); return i, i

    def number(self, w): i = self.g.const(self.r.choice((0, 1, graph.ones(w), self.r.getrandbits(w), 1 << self.r.randrange(w))), w); return i, i

    def pick(self, w):
        """an expression of w bits, one of those already made when there is one"""
        same = [p for p in self.pool if self.g.width(p[0]) == w]
        if same and self.r.random() < 0.7: return self.r.choice(same)
        larger = [p for p in self.pool if self.g.width(p[0]) > w]
        if larger and self.r.random() < 0.6: return self.part(self.r.choice(larger), w)
        return self.number(w) if self.r.random() < 0.3 else self.leaf(w)

    def part(self, p, w): low = self.r.randrange(self.g.width(p[0]) - w + 1); return self.g.make("extract", w, (p[0],), (low,)), self.g.extract(p[1], low, w)

    def apply(self, op, w, args, numbers=()): return self.g.make(op, w, [a for a, _ in args], numbers), self.g.op(op, w, [b for _, b in args], numbers)

    def position(self, wide):
        """where to read or write in a node of `wide` bits: often a multiple of a power of 2, sometimes past the end"""
        if self.r.random() < 0.4: return self.row()
        r, z = self.r, self.r.choice((0, 0, 1, 2, 3, 4, 5)); n = r.randint(1, 5); parts = [self.number(1)] * (r.random() < 0.3) + [self.pick(n)] + [(self.g.const(0, z),) * 2] * (z > 0)
        used = sum(self.g.width(a) for a, _ in parts)
        if used < wide: parts = [(self.g.const(0, wide - used),) * 2] + parts
        x = self.apply("concat", max(used, wide), parts); return x if used <= wide else self.part(x, wide)

    def row(self):
        """where to read or write in a table: a column of a row that changes, counted from the beginning or from the end"""
        r = self.r; n = r.randint(1, 5); w = r.choice((16, 32)); c = lambda x: (self.g.const(x, w),) * 2   # noqa: E731
        x = self.apply("concat", w, [(self.g.const(0, w - n),) * 2, self.pick(n)])
        if r.random() < 0.3: x = self.apply("sub", w, [c(r.randrange(40)), x])
        x = self.apply("mul", w, [x, c(r.randint(1, 24))])
        for _ in range(r.randrange(3)): x = self.apply(r.choice(("add", "sub")), w, [x, c(r.randrange(70))][::r.choice((1, 1, 1, -1))])
        return self.part(x, r.choice((6, 7, 8))) if r.random() < 0.5 else x

    def pieces(self, w):
        """a vector written one piece at a time, as a loop does, often under a condition for each piece"""
        r, g = self.r, self.g; plain, ours = self.pick(w); n = r.choice([x for x in (1, 1, 2, 4, 8) if w % x == 0]); order = list(range(0, w, n)); r.random() < 0.3 and order.reverse(); test = r.choice((None, "same", "each")); c = self.pick(1)
        for low in order[:r.choice((3, 40, 200))]:
            old = plain, ours; new = self.part(old, n) if r.random() < 0.3 else self.pick(n); parts = [(g.make("extract", w - low - n, (plain,), (low + n,)),)] * (low + n < w) + [new] + [(g.make("extract", low, (plain,), (0,)),)] * (low > 0)
            plain, ours = g.make("concat", w, [x[0] for x in parts]), g.insert_at(ours, new[1], g.const(low, 32))
            if test: c = self.pick(1) if test == "each" else c; plain, ours = g.make("mux", w, (c[0], plain, old[0])), g.mux(c[1], ours, old[1])
        return plain, ours

    def step(self):
        r, g = self.r, self.g; w = r.choice(WIDTHS); k = r.randrange(11)
        if k == 0: return self.apply(r.choice(("and", "or", "xor", "add", "sub")), w, [self.pick(w), self.pick(w)])
        if k == 1: return self.apply(r.choice(("and", "or")), 1, [self.pick(1), self.pick(1)])
        if k == 2: return self.apply(r.choice(("eq", "ne")), 1, [self.pick(w), self.pick(w)])
        if k == 3: c, x, y = self.pick(1), self.pick(w), self.pick(w); return g.make("mux", w, (c[0], x[0], y[0])), g.mux(c[1], x[1], y[1])
        if k == 4: a, b = self.pick(w), self.pick(r.choice((1, 2, 5, 16))); return self.apply("concat", w + g.width(b[0]), [a, b])
        if k == 5: return self.apply(r.choice(("shl", "shru")), w, [self.pick(w), self.position(w)])
        if k == 9: return self.apply(r.choice(("ult", "ule", "ugt", "uge", "slt", "sle", "sgt", "sge")), 1, [self.pick(w), self.pick(w)]) if r.random() < 0.6 else self.apply(r.choice(("mul", "divu", "modu")), w, [self.pick(w), self.pick(w)])
        if k == 6: a = self.pick(w); return self.apply("xor", w, [a, (g.const(graph.ones(w), w),) * 2])
        if k == 10: return self.pieces(w)
        old, low = self.pick(w), self.position(w); n = r.randint(1, w)
        if k == 7: a, b = self.apply("shru", w, [old, low]); return self.part((a, b), n) if r.random() < 0.5 else (g.make("extract", n, (a,), (0,)), g.extract_at(old[1], low[1], n))
        new = self.pick(n); plain = g.make("concat", w, (g.const(0, w - n), new[0])) if n < w else new[0]; mask = g.make("shl", w, (g.const(graph.ones(n), w), low[0]))   # what insert_at means
        plain = g.make("or", w, (g.make("and", w, (old[0], g.make("xor", w, (mask, g.const(graph.ones(w), w))))), g.make("shl", w, (plain, low[0]))))
        return plain, g.insert_at(old[1], new[1], low[1])


def twice():
    """names that a module of this folder gives twice at its first level: the second hides the first, and a note comes out with the text of another"""
    out = []
    for path in sorted(glob.glob(os.path.join(os.path.dirname(os.path.abspath(__file__)), "*.py"))):
        with open(path) as h: body = ast.parse(h.read()).body
        names = [n.name for n in body if isinstance(n, (ast.FunctionDef, ast.ClassDef))] + [t.id for n in body if isinstance(n, ast.Assign) for t in n.targets if isinstance(t, ast.Name)]
        out += [f"{os.path.basename(path)}: {name}" for name, k in collections.Counter(names).items() if k > 1]
    return out


def main(a):
    count, seed = int(a[0]) if a else 2000, int(a[1]) if len(a) > 1 else 1; steps = wrong = 0
    for x in twice(): wrong += 1; print("WRONG name given twice", x)
    for s in range(seed, seed + count):
        r = random.Random(s); g = graph.Graph(); p = Pair(g, r)
        for _ in range(25): p.pool.append(p.step())
        if any(g.width(g.extract(x, r.randrange(g.width(x) + 1), 0)) for _, x in p.pool): wrong += 1; print("WRONG seed", s, "a part of no bits")
        for _ in range(12):
            memo, values = {}, {}
            def leaf(i): return values.setdefault(i, r.choice((r.getrandbits(g.width(i)), r.getrandbits(g.width(i)), 0, graph.ones(g.width(i)))))   # noqa: B023, E306
            bad = [x for x in p.pool if g.compute(x[0], memo, leaf) != g.compute(x[1], memo, leaf)]
            bad = bad or [x for x in p.pool if g.compute(x[1], memo, leaf) != g.compute(g.decided(x[1]), memo, leaf) or any(not g.lowest(i) <= g.compute(i, memo, leaf) <= g.highest(i) for i in x)]
            if bad: wrong += 1; print("WRONG seed", s, *(g.nodes[i] for i in bad[0])); break
        steps += len(p.pool)
    print(f"COUNT graph | {count} graphs, {steps} expressions, wrong: {wrong}"); return 1 if wrong else 0


if __name__ == "__main__": sys.exit(main(sys.argv[1:]))
