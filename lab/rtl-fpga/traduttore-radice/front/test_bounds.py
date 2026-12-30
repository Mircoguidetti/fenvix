"""What graph.py, and `decided` of execute.py, say about the values that a node may have (`within`, `ranged`, `never`, `most`, `lowest`, `highest`, `steady`, `values_of`, `spots`), and what `extract` reads at such a position, against all the values of its leaves: random expressions
on few bits, where the same signal, or a piece of it, comes back in more than one place, under paths that grow one condition at a time as those of an `else if` do.

  python3 -I test_bounds.py [COUNT] [SEED]"""
import os
import random
import sys
import types

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import execute  # noqa: E402
import graph  # noqa: E402

COMPARES = ("ult", "ule", "ugt", "uge", "slt", "sle", "sgt", "sge", "eq", "ne")


class Few:
    """expressions made of variables of few bits"""
    def __init__(self, g, r):
        self.g, self.r = g, r; self.leaves = [g.make("ref", r.choice((1, 2, 2, 3, 4)), (), (k, 0)) for k in range(r.choice((1, 2, 3, 3)))]; self.made = list(self.leaves)

    def number(self, w): return self.g.const(self.r.choice((0, 1, graph.ones(w), self.r.getrandbits(w), self.r.getrandbits(w), self.r.getrandbits(w))), w)

    def node(self, deep):
        g, r = self.g, self.r
        if not deep or r.random() < 0.2: return r.choice(self.made)
        k = r.choice(("concat", "concat", "again", "wide", "signed", "extract", "extract", "add", "add", "sub", "mul", "and", "or", "xor", "mux", "modu", "divu", "mods", "divs", "shrs")); a = self.node(deep - 1); w = g.width(a)
        if w > 12: k = "extract"
        if k in ("and", "or") and r.random() < 0.3: a = g.op("and", w, [a, g.const(graph.ones(w) >> (j := r.randrange(w)) << j, w)]); a = g.op("add", w, [a, self.number(w)]) if r.random() < 0.3 else a; b = r.getrandbits(min(w, j + r.randint(0, 1))) if k == "or" else graph.ones(w); out = g.op(k, w, [a, g.const(b, w)])   # `(p & 12) | 1`
        elif k == "extract": low = r.randrange(w); out = g.extract(a, low, r.randint(1, w - low))
        elif k == "wide": out = g.extend(a, w + r.randint(1, 3))
        elif k == "signed": out = g.extend(a, w + r.randint(1, 3), True)
        elif k == "again": out = g.concat([a, *r.choice(((), (self.node(deep - 1),), (self.number(r.randint(1, 3)),))), a])
        elif k == "concat": out = g.concat([a, self.node(deep - 1)][::r.choice((1, -1))])
        else:
            b = self.number(w) if r.random() < 0.6 else g.fit(self.node(deep - 1), w); pair = [a, b] if k in ("modu", "divu", "mods", "divs", "shrs") or r.random() < 0.7 else [b, a]
            if k in ("modu", "divu", "mods", "divs", "shrs") and not g.value(b): pair = [a, g.const(r.randint(1, graph.ones(w)), w)]
            out = g.mux(self.test(deep - 1), *pair) if k == "mux" else g.op(k, w, pair)
        if len(self.made) < 12: self.made.append(out)
        return out

    def test(self, deep):
        """a condition"""
        g, r = self.g, self.r; k = r.random()
        if deep and k < 0.45: return g.op("and" if k < 0.2 else "or", 1, [self.test(deep - 1), self.test(deep - 1)])
        if deep and k < 0.55: return g.invert(self.test(deep - 1))
        a = self.node(r.randint(0, 2)); return g.op(r.choice(COMPARES), 1, [a, self.number(g.width(a))][::r.choice((1, 1, 1, -1))])


def main(a):
    count, seed = int(a[0]) if a else 2000, int(a[1]) if len(a) > 1 else 1; asked = wrong = decided = 0; tried = graph.TRIED
    for s in range(seed, seed + count):
        r = random.Random(s); g = graph.Graph(); p = Few(g, r); runner = types.SimpleNamespace(g=g); runner.excluded = lambda i, sure, me=runner: execute.Runner.excluded(me, i, sure); graph.TRIED = r.choice((0, 0, tried, 3)); path, bad = g.const(1, 1), None   # with 0 only the rules are left, without trying the values
        bits = sum(g.width(i) for i in p.leaves); at = [sum(g.width(i) for i in p.leaves[:k]) for k in range(len(p.leaves))]; memos = [({}, lambda i, n=n: n >> at[g.nodes[i][3][0]] + g.nodes[i][3][1]) for n in range(1 << bits)]   # noqa: B023
        values = lambda i: [g.compute(i, *x) for x in memos]   # noqa: B023, E731
        for _ in range(r.randint(1, 4)):   # an `else if` more
            here = p.test(2); path_ = g.both(path, here); path = g.both(path, g.invert(here)); there = values(path_)
            for i in dict.fromkeys([p.node(2), p.node(2), r.choice(p.made), *p.leaves]):
                all_ = values(i); some = [x for x, y in zip(all_, there) if y]; asked += 1
                said = {"lowest": (g.lowest(i), None), "highest": (0, g.highest(i)), "most": (0, g.most(i))}
                if some: said |= {"within": g.within(path_, i), "ranged": g.ranged(path_, i)}
                for name, (low, high) in said.items():
                    seen = some if name in ("within", "ranged") else all_
                    if min(seen) < low or high is not None and max(seen) > high: bad = name, i, low, high, min(seen), max(seen)
                n, rest = g.steady(i)
                if any((x - rest) % n if n else x != rest for x in all_): bad = "steady", i, n, rest
                if (few := g.values_of(i)) is not None and not few.issuperset(all_): bad = "values_of", i, sorted(few)[:9]
                wide, w = r.choice((40, 70, 200)), r.choice((1, 3, 8)); spots = g.spots(i, w, wide, True)   # where it is written, and what is read there
                if spots is not None and any([p for p, c in spots if g.compute(c, *m)] != [x] * (x < wide) for m, x in zip(memos, all_)): bad = "spots", i, wide, w
                full, low = r.getrandbits(wide) | 1 << wide - 1, r.randrange(5); at_ = g.extend(i, wide) if g.width(i) < wide else i
                read = g.extract(g.op("shru", wide, [g.const(full, wide), at_]), low, w)
                if any(y != full >> x + low & graph.ones(w) for x, y in zip(all_, values(read))): bad = "a read at a place that changes", i, wide, low, w
            if g.never(path_) and any(there): bad = "never", path_
            asks = [p.test(1), here, *(a for x in (path_, here) for a in g.nodes[x][2] if g.width(a) == 1)]; c = r.choice(asks); d = p.test(1); joined = g.both(g.either(g.both(path_, g.invert(d)), g.both(g.both(path_, d), c)), r.choice((d, d, g.invert(d), c)))   # `if (!d) ... else if (!c) break;`, and then somebody asks again
            for q in (path_, joined):
                known = execute.Runner.decided(runner, q, c); decided += known is not None
                if known is not None and any(y and x != known for x, y in zip(values(c), values(q))): bad = "decided", q, c, known
        if bad: wrong += 1; print("WRONG seed", s, *bad)
    print(f"COUNT bounds | {count} graphs, {asked} expressions, {decided} conditions already decided by the path, wrong: {wrong}"); return 1 if wrong else 0


if __name__ == "__main__": sys.exit(main(sys.argv[1:]))
