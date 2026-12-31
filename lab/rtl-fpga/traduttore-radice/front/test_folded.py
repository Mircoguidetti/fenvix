"""What a process reads of an array after many writes, also at places that change (execute.Runner.element, all_written, folded), against an array of numbers. Random writes, whole or of some bits, on paths that part and go on from an
older log; every read is worked out for some values of the inputs where its path is true.

  python3 test_folded.py [SECONDS] [SEED]"""
import os
import random
import sys
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from execute import NOTHING, Runner, State, Write  # noqa: E402
from graph import Graph, ones  # noqa: E402


class Shape:
    def __init__(self, words, width): self.dims, self.width, self.all = (words,), width, words

    def words(self): return self.all


def runner(g, shape):
    r = Runner.__new__(Runner); r.g, r.halfway, r.asked, r.covered, r.sure, r.folds, r.scans = g, set(), {}, {}, {}, {}, {}; r.made, r.led = (None, ()), {}; r.shape = lambda v: shape; return r


def main(seconds=20, seed=1):
    r, end, made, asked, folded = random.Random(seed), time.time() + seconds, 0, 0, 0
    while time.time() < end:
        g, words, w = Graph(), r.choice((8, 12, 16, 32, 48, 64)), r.choice((1, 1, 4, 9)); shape = Shape(words, w); run = runner(g, shape); bits = words.bit_length()
        x = [g.make("ref", 3, (), (f"x{k}", 0)) for k in range(4)]; whole = [g.make("ref", bits, (), (f"p{k}", 0)) for k in range(3)]; data = [g.make("ref", w, (), (f"d{k}", 0)) for k in range(4)]; c = [g.make("ref", 1, (), (f"c{k}", 0)) for k in range(6)]
        rows = [g.op("add", bits + 1, [g.op("mul", bits + 1, [g.extend(a, bits + 1), g.const(8, bits + 1)]), g.const(k, bits + 1)]) for a in x[:2] for k in range(8)]   # the column is always the same
        turns = [g.op("add", bits, [g.const(8 * k, bits), g.extend(g.op("add", 3, [a, g.const(j, 3)]), bits)]) for a in x[2:] for k in range(max(words // 8, 1)) for j in range(8)]   # the row is
        at = lambda: r.choice(r.choice((rows, turns, turns, whole)))   # noqa: B023, E731
        true = lambda path, e: all(e[g.nodes[a][3][0]] == v for a, v in path)   # noqa: E731
        node = lambda path: g.op("and", 1, [node(path[:-1]), c_ if path[-1][1] else g.invert(c_)]) if path and (c_ := path[-1][0]) else g.const(1, 1)   # noqa: B023, E731
        states, old = [(NOTHING, [], ())], g.make("ref", w * words, (), ("m", 0))

        def write(path, a, whole_=False):
            low = 0 if whole_ or r.random() < 0.7 else r.randrange(w); n = w - low if low == 0 else r.randrange(1, w - low + 1); return Write(node(path), a, low, g.extract(r.choice(data), 0, n))   # noqa: B023
        for _ in range(r.choice((10, 40, 120))):
            log, plain, path = states[-1] if r.random() < 0.9 else r.choice(states); way = r.random(); more = []
            if way < 0.25: more = [write(path, g.const(k, bits), True) for k in range(words)]
            elif way < 0.6: more = [write(path, at() if r.random() < 0.8 else g.const(r.randrange(words), bits)) for _ in range(r.choice((1, 7, 20, 50)))]
            elif way < 0.8: path = (*path, (r.choice(c), r.randrange(2)))
            elif way < 0.95: path = path[:-1]
            else:   # two paths that meet
                other, _, past = r.choice(states[-6:]); k = log.common(other); log = run.queued(log, other, k, node(past)) if log and other else log; plain = [*log]; path = path[:next((j for j, (a, b) in enumerate(zip(path, past)) if a != b), min(len(path), len(past)))]
            for y in more: log, plain = log.add(y), [*plain, y]
            states.append((log, plain, path)); made += len(more)
            for _ in range(r.randrange(4)):
                a = at() if r.random() < 0.8 else g.const(r.randrange(words), bits); state = State.__new__(State); state.path, state.array_now = node(path), {"m": log} if log else {}; before = len(run.folds); y = run.element(state, "m", a); folded += len(run.folds) > before; asked += 1
                for _ in range(3):
                    e = {g.nodes[i][3][0]: r.getrandbits(g.width(i)) for i in (*x, *whole, *data, *c)} | {g.nodes[i][3][0]: v for i, v in path}
                    if not true(path, e): continue   # a path that never happens
                    m = [r.getrandbits(w) for _ in range(words)]; value = lambda i: worth(g, i, e, m, w)   # noqa: B023, E731
                    now = [*m]
                    for z in plain:
                        k = value(z.address)
                        if value(z.cond) and k < words: n = g.width(z.data); now[k] = now[k] & ~(ones(n) << z.low) | value(z.data) << z.low
                    k = value(a); assert k >= words or value(y) == now[k], (seed, made, asked)   # past the end the tree of Verilator does not read, nor write
    print("COUNT folded |", made, "writes,", asked, "reads,", folded, "with the writes at places that change put into the values: all right")


def worth(g, i, e, m, w):
    """what a node is worth for the values e of the inputs and m of the elements before the process"""
    leaves = {}
    for x in g.support(i):
        op, _, args, numbers = g.nodes[x]
        if op == "ref" and numbers[0] in e: leaves[x] = e[numbers[0]] >> numbers[1] & ones(g.width(x))
        elif op == "ref" and numbers[0] == "m": leaves[x] = sum(v << k * w for k, v in enumerate(m)) >> numbers[1] & ones(g.width(x))
        elif op == "aref": k = worth(g, args[0], e, m, w); leaves[x] = m[k] if k < len(m) else 0
        else: raise AssertionError(g.nodes[x])
    return g.compute(i, leaves, None)


if __name__ == "__main__": sys.setrecursionlimit(20000); main(*map(int, sys.argv[1:]))
