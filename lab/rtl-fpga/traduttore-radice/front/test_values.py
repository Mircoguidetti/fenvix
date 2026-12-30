"""What a process has written so far in a vector (execute.Values) against plain numbers. The parts of a large vector wait, each one at its place, until somebody looks at the whole of it: here random parts are written in any order, one
over the other, read back one at a time and all together, on paths that part and come together again, and every answer is compared with the one of a number of Python, for some values of the inputs.

  python3 test_values.py [SECONDS] [SEED]"""
import os
import random
import sys
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import execute  # noqa: E402
from execute import Values  # noqa: E402
from graph import Graph, ones  # noqa: E402

TRIES = 3   # how many values of the inputs


def main(seconds=20, seed=1):
    r, end, made, asked, joined = random.Random(seed), time.time() + seconds, 0, 0, 0; execute.WIDE = 8; usual = execute.CELL
    while time.time() < end:
        g = Graph(); wide = r.choice((8, 24, 64, 200)); execute.CELL = r.choice((1, 4, 8, 32, usual)); execute.LONG = r.choice((4, 32, 1024)); given, named = {}, {}   # {leaf: its values}
        def leaf(w, name):   # noqa: B023
            x = g.make("ref", w, (), (name, 0)); given[x] = named[name] = [r.getrandbits(w) for _ in range(TRIES)]; return x   # noqa: B023
        before = leaf(wide, "v"); other = leaf(wide, "u"); bits = [leaf(1, f"c{k}") for k in range(4)]; numbers = [{} for _ in range(TRIES)]; memo = {}
        def mine(x): return g.touches(x, lambda i: g.nodes[i][0] == "ref" and g.nodes[i][3][0] == "v", memo)   # noqa: B023
        def worth(x):
            for i in g.support(x):   # a piece of a leaf is a leaf too
                name, low = g.nodes[i][3]   # noqa: B023
                for n, v in zip(numbers, named[name]): n[i] = g.const(v >> low & ones(g.width(i)), g.width(i))   # noqa: B023
            return [g.value(g.replace(x, n)) for n in numbers]   # noqa: B023
        def cut(values, low, w): return [x >> low & ones(w) for x in values]

        def some(values, plain):
            """(first bit, bits, node, its values): what is written: a number, a piece of another vector or of the old value, or a piece of the vector itself, as `d[i] = d[j]`"""
            w = r.choice((1, 2, 4, 8, wide)) if r.random() < 0.8 else r.randrange(1, wide + 1); w = min(w, wide); low = r.randrange((wide - w) // w + 1) * w if r.random() < 0.7 else r.randrange(wide - w + 1); way, at = r.random(), r.randrange(wide - w + 1)   # noqa: B023
            if way < 0.3: x = r.getrandbits(w); return low, w, g.const(x, w), [x] * TRIES   # noqa: B023
            if way < 0.7 or "v" not in values and way < 0.9: return low, w, g.extract(other, at, w), cut(given[other], at, w)   # noqa: B023
            if way < 0.9: return low, w, values.part("v", at, w), cut(plain, at, w)
            return low, w, g.extract(before, at, w), cut(given[before], at, w)   # noqa: B023

        def run(values, plain, rounds, depth):
            """a piece of a process: writes, reads and `if`; gives back what it has written and what the vector is worth"""
            nonlocal made, asked, joined
            for _ in range(rounds):
                way = r.random()
                if way < 0.6:
                    low, w, x, new = some(values, plain); values.put("v", before, low, w, x, mine); plain = [p & ~(ones(w) << low) | n << low for p, n in zip(plain, new)]; made += 1   # noqa: B023
                elif way < 0.62: x = r.choice((other, before)); values["v"] = x; plain = given[x]   # noqa: B023
                elif way < 0.8 and "v" in values:
                    w = r.randrange(1, wide + 1); low = r.randrange(wide - w + 1); asked += 1; assert worth(values.part("v", low, w)) == cut(plain, low, w), "part"   # noqa: B023
                    whole = values.copy()["v"]; assert worth(whole) == plain, "copy"; assert values.own("v", mine) or not mine(whole), "own"
                elif way < 0.82 and "v" in values: assert worth(values["v"]) == plain, "whole"
                elif depth:
                    c = r.choice(bits); a, b = values.copy(), values.copy(); a, p = run(a, plain, r.randrange(6), depth - 1); b, q = run(b, plain, r.randrange(6), depth - 1); plain = [y if x else z for x, y, z in zip(given[c], p, q)]; values = Values(g)   # noqa: B023
                    if "v" in a or "v" in b:
                        if found := a.joined(c, b, "v", None if "v" in a and "v" in b else before, mine): values.take("v", found); joined += 1   # noqa: B023
                        else: values["v"] = g.mux(c, a.get("v", before), b.get("v", before))   # noqa: B023
                row = [*values.waiting.get("v", [])]; assert all(a + n <= b for (a, n, _), (b, _, _) in zip(row, row[1:])) and all(g.width(x) == n and n > 0 for _, n, x in row), "in order"   # noqa: B023
                assert all(x[0] // values.waiting["v"].size == k and x[1] <= values.waiting["v"].reach for k, cell in enumerate(values.waiting["v"].cells if row else ()) for x in cell), "in the right list"
            if "v" in values: assert worth(values.copy()["v"]) == plain, "at the end"
            return values, plain
        run(Values(g), given[before], r.choice((10, 40, 100)), 3)
    print("COUNT values |", made, "writes,", asked, "reads,", joined, "paths joined: all right")


if __name__ == "__main__": main(*map(int, sys.argv[1:]))
