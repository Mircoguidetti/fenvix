"""Values of the circuit as a graph without repetitions: the same operation on the same arguments is one node.
A node is (operation, width, arguments, numbers). The operations are those of FNX-IR (fase1/fnxir/ops.py, the only place where their meaning is
written), plus the leaves that moment.py and netlist.py replace: "ref" (bits of a variable
not worked out yet), "keep" (the same, for the bits that a `<=` leaves alone), "aref" (an element of an array), "sampled" (its argument as it was when the evaluation of
Verilator began), those of Moment, and "junk" (Runner.junk)."""
import bisect
import functools
import itertools
import operator
import os
import sys
from math import gcd

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "fase1", "fnxir"))
from ops import OPS  # noqa: E402

MAX_CELLS = 1 << 22   # values that Graph.tables keeps, more or less
MAX_FACTS = 200   # what is known where a condition is true: a few of the last ones, when it is made of thousands (Graph.sure)
SUMS = 16   # j - 1 - 1 - 1...: how many it goes back through. A loop that nobody can count is as long as the rounds that are tried
FEW_CHOICES = 4   # see Graph.picked
TRIED = 10   # bits of the leaves, at most, when all their values are tried
TOGETHER = {"and": operator.and_, "or": operator.or_, "xor": operator.xor}
TURNED = {"ult": "ugt", "ule": "uge", "ugt": "ult", "uge": "ule", "slt": "sgt", "sle": "sge", "sgt": "slt", "sge": "sle", "eq": "eq", "ne": "ne"}   # the same comparison with its operands exchanged
OPPOSITE = {"ult": "uge", "ule": "ugt", "ugt": "ule", "uge": "ult", "slt": "sge", "sle": "sgt", "sgt": "sle", "sge": "slt", "eq": "ne", "ne": "eq"}
CHOICES = 8  # bits of a position, at most, when all the places that it can take are listed
COMMUTATIVE = {"and", "or", "xor", "add", "mul", "eq", "ne"}


def ones(w): return (1 << w) - 1


def words(w): return (w + 15) // 16   # registers of the engine


class Full(Exception): pass   # Graph.inner has already made too many nodes


def equal(a, b):
    """how many parts at the beginning of two rows are the same"""
    low, high = 0, min(len(a), len(b))
    while low < high:
        k = (low + high + 1) // 2
        if a[low:k] == b[low:k]: low = k
        else: high = k - 1
    return low


MAX_PLACES = 1 << 12   # values of a position that are looked at one by one
DECIDED = {"eq", "ne", "ult", "ule", "ugt", "uge", "slt", "sle", "sgt", "sge", "and", "or"}


def plus(a, b):
    """(n, r) of the sum of two numbers: see Graph.steady"""
    n = gcd(a[0], b[0]); return n, (a[1] + b[1]) % n if n else a[1] + b[1]


class Graph:
    room = None   # how many nodes, besides constants, may still be made: only inside of `inner`

    def __init__(self):
        self.vast, self.made_of = set(), {}; self.index, self.nodes, self.nevers, self.unknown, self.parts, self.tops, self.bottoms, self.ends = {}, [], {}, 0, {}, {}, {}, {}; self.tables, self.cells, self.numbers, self.steps, self.positions, self.alike = {}, 0, {}, {}, {}, {}; self.leaves, self.ranges, self.known, self.surely, self.abouts = {}, {}, {}, {}, {}
        self.folded = {}   # the comparisons, and the conditions that go together, that turned out to be always the same
        self.holding, self.held = bytearray(), False   # for each node, 1 if one of its leaves is the old value of a latch ("held")

    def make(self, op, w, args=(), numbers=()):
        key = (op, w, tuple(args), tuple(numbers))
        i = self.index.get(key)
        if i is None:
            if op in ("add", "sub", "mul") and len(args) != 2: raise ValueError(f"{op} of {len(args)} sides")   # only two of them would count
            if self.room is not None and op != "const":
                if not self.room: raise Full
                self.room -= 1
            i = self.index[key] = len(self.nodes); self.nodes.append(key); held = op == "held"; self.held |= held; self.holding.append(held or self.held and any(self.holding[a] for a in args))
        return i

    def width(self, i): return self.nodes[i][1]

    def const(self, v, w): return self.make("const", w, (), (v & ones(w),))

    def value(self, i):
        """the number of a constant node, otherwise None"""
        n = self.nodes[i]
        return n[3][0] if n[0] == "const" else None

    def op(self, op, w, args, numbers=()):
        """a node of FNX-IR, written in its simplest form"""
        r = self.simplest(op, w, args, numbers)
        if w == 1 and op in DECIDED and self.nodes[r][0] == "const" and (known := sum(self.nodes[a][0] == "const" for a in args)) < (1 if op in ("and", "or") else 2): self.folded[op, tuple(args)] = None
        return r

    def simplest(self, op, w, args, numbers=()):
        values = [self.value(a) for a in args]
        if None not in values:
            return self.const(OPS[op][2](w, [self.width(a) for a in args], values, list(numbers)), w)
        if op in COMMUTATIVE and (values[0] is not None or values[1] is None and args[0] > args[1]): args, values = args[::-1], values[::-1]   # a constant goes to the right
        a, v = args[0], values[-1]
        if op == "and":
            if v == 0: return args[1]
            if v == ones(w) or a == args[1]: return a
        elif op == "or":
            if v == 0 or a == args[1]: return a
            if v == ones(w): return args[1]
        elif op in ("xor", "add", "sub"):
            if v == 0: return a
            if op != "add" and a == args[1]: return self.const(0, w)
            if op == "xor" and v == ones(w) and self.nodes[a][0] == "xor" and self.value(self.nodes[a][2][1]) == v: return self.nodes[a][2][0]
        elif op == "mul":
            if v == 0: return args[1]
            if v == 1: return a
        elif op in ("eq", "ne"):
            if a == args[1]: return self.const(op == "eq", 1)
            if self.width(a) == 1 and v is not None: return a if v == (op == "eq") else self.invert(a)
        elif op in ("ult", "ule", "ugt", "uge", "slt", "sle", "sgt", "sge"):
            low, high = [x or 0 for x in values], [self.highest(x) for x in args]   # each one is between its two numbers
            if op[0] == "u" or max(high) < 1 << self.width(a) - 1:
                if op[1] == "g": low, high = low[::-1], high[::-1]   # a > b is b < a
                if op[2:] == "t": result = 1 if high[0] < low[1] else 0 if low[0] >= high[1] else None
                else: result = 1 if high[0] <= low[1] else 0 if low[0] > high[1] else None
                if result is not None: return self.const(result, 1)
        elif op in ("shl", "shru", "shrs"):
            if v is not None:
                n, wa = min(v, w), w
                if n == 0: return a
                if op == "shl": return self.const(0, w) if n == w else self.concat([self.extract(a, 0, w - n), self.const(0, n)])
                if op == "shru": return self.const(0, w) if n == w else self.concat([self.const(0, n), self.extract(a, n, wa - n)])
        elif op == "mux":
            c, x, y = args
            if values[0] is not None: return x if values[0] else y
            if x == y: return x
            n = self.nodes[c]
            if n[0] == "xor" and self.value(n[2][1]) == 1: return self.op("mux", w, [n[2][0], y, x])
            if w == 1:
                if values[1] == 1 and values[2] == 0: return c
                if values[1] == 0 and values[2] == 1: return self.invert(c)
                if values[1] == 1: return self.op("or", 1, [c, y])
                if values[2] == 0: return self.op("and", 1, [c, x])
                if values[1] == 0: return self.op("and", 1, [self.invert(c), y])
                if values[2] == 1: return self.op("or", 1, [self.invert(c), x])
            if self.nodes[x][0] == "mux" and self.nodes[x][2][0] == c: return self.op("mux", w, [c, self.nodes[x][2][1], y])
            if self.nodes[y][0] == "mux" and self.nodes[y][2][0] == c: return self.op("mux", w, [c, x, self.nodes[y][2][2]])
            if w == 1 and self.invert(x) == y: return self.op("xor", 1, [c, y])
            cheap = lambda b: words(w) > 1 or self.nodes[b][0] == "xor" and self.value(self.nodes[b][2][1]) == 1   # noqa: E731   (the opposite of a condition costs one more operation)
            if self.nodes[x][0] == "mux":   # two choices with the same value on one side are one choice
                b, p, q = self.nodes[x][2]
                if q == y: return self.op("mux", w, [self.both(c, b), p, y])
                if p == y and cheap(b): return self.op("mux", w, [self.both(c, self.invert(b)), q, y])
            if self.nodes[y][0] == "mux":
                b, p, q = self.nodes[y][2]
                if p == x: return self.op("mux", w, [self.either(c, b), x, q])
                if q == x and cheap(b): return self.op("mux", w, [self.either(c, self.invert(b)), x, p])
        elif op == "extract": return self.extract(a, numbers[0], w)
        elif op == "concat": return self.concat(args)
        elif op == "repl" and w == self.width(a): return a
        if w == 1 and op in ("and", "or"):
            for x, c in (args, args[::-1]):   # (c ? p : q) & c is p & c: the latch of a clock gate, seen when it is closed
                n, plain = self.nodes[x], self.nodes[c]
                if n[0] == "mux" and n[2][0] in (c, plain[2][0] if plain[0] == "xor" and self.value(plain[2][1]) == 1 else c): return self.op(op, 1, [n[2][1 if (n[2][0] == c) == (op == "and") else 2], c])
            (x, low, n, want), (y, low2, n2, want2) = (self.test(i, op == "and") for i in args)   # bits of the same node that must have a value (and), or not have it (or): one comparison
            if x == y and low2 + n2 == low: low, n, want, low2, n2, want2 = low2, n2, want2, low, n, want
            if x == y and low + n == low2: return self.op("eq" if op == "and" else "ne", 1, [self.extract(x, low, n + n2), self.const(want | want2 << n, n + n2)])
        return self.make(op, w, args, numbers)

    def test(self, i, equal):
        """(node, low, width, value) if the 1 bit node i says that these bits of the node are (or, without `equal`, are not) worth that value"""
        want = int(equal); op, _, args, numbers = self.nodes[i]
        if op == "xor" and self.value(args[1]) == 1: want ^= 1; op, _, args, numbers = self.nodes[args[0]]
        if op == "extract": return args[0], numbers[0], 1, want
        if op == ("eq" if want else "ne") and self.value(args[1]) is not None and want == equal:
            x, w = args[0], self.width(args[0])
            return (self.nodes[x][2][0], self.nodes[x][3][0], w, self.value(args[1])) if self.nodes[x][0] == "extract" else (x, 0, w, self.value(args[1]))
        return i, 0, 0, 0

    def invert(self, a): w = self.width(a); return self.op("xor", w, [a, self.const(ones(w), w)])

    def extract(self, a, low, w):
        """bits low..low+w-1 of a; what lies above a is 0"""
        op, wa, args, numbers = self.nodes[a]
        if low >= wa: return self.const(0, w)
        if low + w > wa: return self.extend(self.extract(a, low, wa - low), w)
        if w == wa: return a
        if op == "const": return self.const(numbers[0] >> low, w)
        if op == "extract": return self.extract(args[0], numbers[0] + low, w)
        if op in ("ref", "keep"): return self.make(op, w, (), (numbers[0], numbers[1] + low))
        if op == "concat":
            if not w: return self.join([])
            first, last, ends = self.span(a, low, w); part = lambda k, x, y: self.extract(args[-1 - k], x - ends[k] + self.width(args[-1 - k]), y - x)   # noqa: E731   those in the middle are taken whole
            if first == last: return part(first, low, low + w)
            return self.join([self.row(part(last, ends[last - 1], low + w)), args[len(args) - last:len(args) - 1 - first], self.row(part(first, low, ends[first]))])
        if op == "repl" and self.width(args[0]) == 1: return self.op("repl", w, [args[0]])
        if op in ("shru", "and", "or", "xor", "mux"):
            key = (a, low, w)
            if key not in self.parts: self.parts[key] = self.choose(*args, low, w) if op == "shru" else self.inner(op, args, low, w)
            if self.parts[key] is not None: return self.parts[key]
        return self.make("extract", w, (a,), (low,))

    def pieces(self, a, low, w):
        """[(part, from, width)]: what bits low..low+w-1 of a concatenation are made of, from the highest. A table written one bit at a time has thousands of parts: they are not gone through one by one"""
        args = self.nodes[a][2]; k, _, ends = self.span(a, low, w); out = []; at = ends[k - 1] if k else 0
        while at < low + w: a0, a1 = max(low, at), min(low + w, ends[k]); out.append((args[-1 - k], a0 - at, a1 - a0)); at = ends[k]; k += 1
        return out[::-1]

    def span(self, a, low, w):
        """(first part that has some of the bits low..low+w-1 of a concatenation, last one, where each part ends), counted from the lowest one"""
        if a not in self.ends: self.ends[a] = [*itertools.accumulate([self.nodes[x][1] for x in reversed(self.nodes[a][2])])]
        ends = self.ends[a]; return bisect.bisect_right(ends, low), bisect.bisect_left(ends, low + w), ends

    def row(self, a): return self.nodes[a][2] if self.nodes[a][0] == "concat" else (a,)

    def inner(self, op, args, low, w):
        """some bits of an operation that works bit by bit, as the same operation on fewer bits; None if that needs more than one new node"""
        run = lambda: self.op(op, w, [*args[:op == "mux"], *(self.extract(x, low, w) for x in args[op == "mux":])])   # noqa: E731
        if self.room is not None: return run()   # inside of another one: if it needs too many, that one is not worth it either
        self.room = 1
        try: return run()
        except Full: return None   # at the second one, not at the end: they may be many
        finally: self.room = None

    def settled(self, amount):
        """{bit: value} of the lowest bits of a position, when they are always the same: `16 * row + 5`"""
        n, r = self.steady(amount); w = self.width(amount); return {k: r >> k & 1 for k in range(w if n == 0 else min(w, (n & -n).bit_length() - 1))}

    def reached(self, i, end):
        """the positions below `end` that this one may have, in order: maybe a few too many, never one missing"""
        n, r = self.steady(i); some = self.values_of(i); return sorted(k for k in some if k < end) if some is not None else range(r, end, n) if n else [r] if r < end else []

    def places(self, amount, wide):
        """for a position made at run time in a node of `wide` bits: (its bits that may change, node that is 1 if it is past the end, [position for each value of
        those bits, the first one is the highest]), None if there are too many"""
        fixed, bits, past = 0, [], self.const(0, 1); known = self.settled(amount)
        for k in range(self.width(amount)):
            if k in known: fixed |= known[k] << k; continue
            b = self.extract(amount, k, 1); v = self.value(b)
            if v is None and 1 << k < wide: bits.append((k, b))
            elif v is None: past = self.either(past, b)
            else: fixed |= v << k
        if len(bits) > CHOICES: return None
        return [b for _, b in bits[::-1]], past, [fixed + sum((n >> j & 1) << k for j, (k, _) in enumerate(bits)) for n in range(1 << len(bits))]

    def choose(self, x, amount, low, w):
        """w bits of x from `amount` + low up, as a tree of choices, if in the engine it costs less than moving all of x (one of the elements of a vector, or a table)"""
        wide = self.width(x); found = self.places(amount, wide)
        if found is None: return None
        bits, past, at = found; some = self.values_of(amount); element = lambda p: self.extract(x, p + low, w) if p + low < wide else self.const(0, w)   # noqa: E731
        if some and len(some) == 2 < len(at):   # its bits move together, as those of `b * 640 + 60`; with more places than two the tree is smaller
            (p, _), (q, second) = self.which(amount, sorted(some)); return self.op("mux", w, [second, element(q), element(p)])
        if 8 < len(at) and len(at) * w <= 256 and w & w - 1 == 0 and 1 << len(self.settled(amount)) > w:   # one bit of each row, `rq[p][3]`: the column is made once for all those who read it, and nothing is chosen one by one
            column = self.concat([element(p) for p in at[::-1]]); place = self.concat([*bits, *([self.const(0, w.bit_length() - 1)] if w > 1 else [])])
            return self.op("mux", w, [past, self.const(0, w), self.extract(self.op("shru", self.width(column), [column, place]), 0, w)])
        may = self.reached(amount, max(at) + 1); may = {*may} if len(may) < len(at) else None
        if may is not None and may.isdisjoint(at): return self.const(0, w)   # always past the end
        row = [element(p) if may is None or p in may else None for p in at]   # None: never there, as with `22 * row + column`
        most = 8 + 0.65 * len(at) * min(wide // len(at), w + 4)
        if (len(at) - 1) * words(w) >= most and len({*row}) == len(at) and all(p is not None and self.value(p) is None for p in row): return None   # all different: the choices would be too many, and they are not even tried
        for b in bits[::-1]: row = [self.op("mux", w, [b, y, x_]) if None not in (x_, y) else x_ if y is None else y for x_, y in zip(row[::2], row[1::2])]
        r = self.op("mux", w, [past, self.const(0, w), row[0]]); cost, seen, stack = 0, {x, amount, *bits}, [r]
        while stack:
            if cost >= most: return None
            i = stack.pop()
            if i in seen or self.value(i) is not None: continue
            seen.add(i); cost += words(self.width(i)); stack += self.nodes[i][2]
        return r if cost < most else None

    def push(self, a, low, w, memo):
        """like extract, but it goes through the operations that work bit by bit: needed when a variable depends on other bits of itself"""
        op, wa, args, numbers = self.nodes[a]
        if op in ("and", "or", "xor", "mux", "concat", "repl", "extract") and (w, low) != (wa, 0):
            key = (a, low, w)
            if key in memo: return memo[key]
            if op in ("and", "or", "xor"): r = self.op(op, w, [self.push(x, low, w, memo) for x in args])
            elif op == "mux": r = self.op("mux", w, [args[0], self.push(args[1], low, w, memo), self.push(args[2], low, w, memo)])
            elif op == "extract": r = self.push(args[0], numbers[0] + low, w, memo)
            elif op == "repl":
                n = self.width(args[0]); r = self.concat([self.push(args[0], max(low - k * n, 0), min(low + w, (k + 1) * n) - max(low, k * n), memo) for k in reversed(range(low // n, (low + w - 1) // n + 1))])
            else: r = self.concat([self.push(*x, memo) for x in self.pieces(a, low, w)])
            memo[key] = r; return r
        return self.extract(a, low, w)

    def concat(self, parts):
        """the first part holds the highest bits"""
        return self.join([self.nodes[p][2] if self.nodes[p][0] == "concat" else (p,) for p in parts])

    def join(self, runs):
        """the same with rows of parts that already have nothing to be put together inside, as those of a concatenation: only where one row meets the next there may be. A vector written one bit
        at a time has thousands of parts, that are not looked at again at every bit"""
        out, todo = [], [*runs][::-1]
        while todo:
            run = todo.pop(); x = self.joint(out[-1], run[0]) if out and run else None
            if x is None: out.extend(run)
            else: out.pop(); todo += run[1:], self.row(x)   # what they make together may be a number, and go together with the next one, or with the one before
        return out[0] if len(out) == 1 else self.make("concat", sum([self.nodes[x][1] for x in out]), out)

    def joint(self, x, y):
        """x and y, the lower bits, as one part that is not a concatenation, None if there is none"""
        (op, w, a, n), (op2, w2, a2, n2) = self.nodes[x], self.nodes[y]
        if op != op2: return None
        if op == "const": return self.const(n[0] << w2 | n2[0], w + w2)
        if op == "extract" and a == a2 and n[0] == n2[0] + w2: return self.extract(a[0], n2[0], w + w2)
        if op in ("ref", "keep") and n[0] == n2[0] and n[1] == n2[1] + w2: return self.make(op, w + w2, (), n2)
        return None

    def extend(self, a, w, signed=False):
        """a on w bits (never fewer than it has)"""
        wa = self.width(a)
        if w == wa: return a
        if w < wa: raise ValueError(f"extend from {wa} to {w} bits")
        if not signed: return self.concat([self.const(0, w - wa), a])
        return self.concat([self.op("repl", w - wa, [self.extract(a, wa - 1, 1)]), a])

    def fit(self, a, w): return self.extract(a, 0, w) if self.width(a) >= w else self.extend(a, w)

    def true(self, a):
        """1 bit: a is not 0"""
        w = self.width(a)
        return a if w == 1 else self.op("ne", 1, [a, self.const(0, w)])

    def both(self, a, b): return self.op("and", 1, [a, b])

    def compute(self, node, memo, leaf):
        """value of a node; leaf(node) gives the leaves and the elements of arrays"""
        stack = [node]
        while stack:
            i = stack[-1]
            if i in memo: stack.pop(); continue
            op, w, args, numbers = self.nodes[i]
            if op == "const": memo[i] = numbers[0]
            elif not args or op in ("aref", "memr"): memo[i] = leaf(i) & ones(w)
            else:
                missing = [a for a in args if a not in memo]
                if missing: stack += missing; continue
                memo[i] = OPS[op][2](w, [self.width(a) for a in args], [memo[a] for a in args], list(numbers))
            stack.pop()
        return memo[node]

    def support(self, node, memo=None, sampled=True):
        """leaves that a node depends on, elements of memories included; without `sampled`, not those that it reads only with $sampled"""
        asked = memo is None and sampled   # the same thing is asked again and again of the signals that start processes
        if asked and node in self.leaves: return set(self.leaves[node])
        out, seen, stack = set(), set() if memo is None else memo, [node]
        while stack:
            i = stack.pop()
            if i in seen: continue
            seen.add(i); op, _, args, _ = self.nodes[i]
            if op != "const" and (not args or op in ("aref", "memr")): out.add(i)
            if sampled or op != "sampled": stack += args
        if asked and len(seen) > 200 and len(out) < 200: self.leaves[node] = frozenset(out)
        return out

    def touches(self, node, good, memo):
        """True if `good` says so of one of the leaves that a node depends on. memo: what is known already, for more nodes with the same `good`"""
        stack = [node]
        while stack:
            i = stack[-1]; op, _, args, _ = self.nodes[i]
            if i in memo: stack.pop(); continue
            if any(memo.get(a) for a in args) or op != "const" and (not args or op in ("aref", "memr")) and good(i): memo[i] = True; continue
            missing = [a for a in args if a not in memo]
            if missing: stack += missing
            else: memo[i] = False
        return memo[node]

    def replace(self, node, memo):
        """the node with other nodes in place of some of its parts; memo: {part: other}, and it may be used again for more nodes"""
        stack = [node]
        while stack:
            i = stack[-1]
            if i in memo: stack.pop(); continue
            op, w, args, numbers = self.nodes[i]
            missing = [a for a in args if a not in memo]
            if missing: stack += missing; continue
            new = [memo[a] for a in args]
            memo[i] = i if new == list(args) else (self.make if op in ("memr", "aref", "sampled") else self.op)(op, w, new, numbers)
            stack.pop()
        return memo[node]

    def filled(self, node, v, old):
        """the node with old(position, width) in place of the old bits of latch v. Only the part that has some is looked at: the rest may be all the logic of the circuit, the same for every latch"""
        stack, memo = [node], {}
        while stack:
            i = stack[-1]
            if i in memo: stack.pop(); continue
            op, w, args, numbers = self.nodes[i]
            if not self.holding[i]: memo[i] = i
            elif op == "held": memo[i] = old(numbers[1], w) if numbers[0] == v else i
            if i in memo: stack.pop(); continue
            missing = [a for a in args if a not in memo]
            if missing: stack += missing; continue
            new = [memo[a] for a in args]
            memo[i] = i if new == list(args) else (self.make if op in ("memr", "aref", "sampled") else self.op)(op, w, new, numbers); stack.pop()
        return memo[node]

    def plain(self, node):
        """the node without "sampled": to put it inside of another one"""
        stack, seen, memo = [node], set(), {}
        while stack:
            i = stack.pop(); op, _, args, _ = self.nodes[i]
            if i in seen: continue
            seen.add(i); stack += args
            if op == "sampled": memo[i] = args[0]
        return self.replace(node, memo) if memo else node

    def spread(self, leaves):
        """({leaf: its lowest bit}, bits in all) in one number that gives a value to all the leaves. Two pieces of the same variable (`n` and its 2 lowest bits) take theirs from the same place: tried one by one they could have values that never come together"""
        whole, at, bits = {}, {}, 0

        for i in leaves: k, low, w = self.piece(i); whole.setdefault(k, []).append((low, low + w, i))
        for found in whole.values():
            end = None
            for a, b, i in sorted(found):
                if end is None or a >= end: start, end = bits - a, a   # nothing in common with those before
                at[i] = start + a
                if b > end: bits += b - end; end = b
        return at, bits

    def piece(self, i):
        """(variable, first bit, bits) of a leaf"""
        op, w, args, numbers = self.nodes[i]; return ((op, numbers[0]), numbers[1], w) if op == "ref" and not args and len(numbers) == 2 else (i, 0, w)

    def few(self, node):
        """(leaves, where they are in one number, bits in all) if all the values of the leaves of a node can be tried, otherwise None"""
        leaves = self.under(node)
        if leaves is None: return None
        leaves = tuple(sorted(leaves)); places, bits = self.spread(leaves); return None if bits > TRIED else (leaves, places, bits)

    def under(self, node):
        """the leaves of a node, or None if they have more bits than can be tried, or one of them is an element of an array or a value that was kept. It stops as soon as it knows: a condition of a path may stand on half of the circuit"""
        if node in self.vast: return None
        out, seen, stack, most = set(), set(), [node], 2 * TRIED; self.vast.add(node)   # vast: the nodes with too many bits under them, and so what is made of them
        while stack:
            i = stack.pop()
            if i in seen: continue
            seen.add(i); op, _, args, _ = self.nodes[i]
            if op in ("memr", "aref", "sampled") or i != node and i in self.vast: return None
            if op != "const" and not args:
                if self.width(i) > TRIED: return None   # an input of thousands of bits: the rest does not matter
                out.add(i)
                if len(out) >= most:
                    if self.spread(tuple(sorted(out)))[1] > TRIED: return None
                    most *= 2
            stack += args
        if self.spread(tuple(out))[1] > TRIED: return None
        self.vast.discard(node); return out

    def hopeless(self, node, deep=4):
        """True if what is known already is enough to say that a 1 bit node is surely 0: a condition of a path is often made of others that `never` has looked at, and of something that has too many leaves to be tried"""
        op, _, args, _ = self.nodes[node]
        return self.value(node) == 0 or self.nevers.get(node, False) or deep > 0 and op in ("and", "or") and (any if op == "and" else all)(self.hopeless(a, deep - 1) for a in args)

    def never(self, node):
        """True if a 1 bit node is surely 0: all the values of its leaves are tried, when they are few"""
        if self.value(node) is not None: return self.value(node) == 0
        if node not in self.nevers and self.hopeless(node): self.nevers[node] = True
        if node not in self.nevers:
            few = self.few(node); self.nevers[node] = few is not None
            if few:
                leaves, places, bits = few
                for n in {0, ones(bits), *(k * 619 & ones(bits) for k in range(1, 7))}:   # most nodes are 1 with some of these
                    if self.compute(node, {i: n >> low & ones(self.width(i)) for i, low in places.items()}, None): self.nevers[node] = False; break
                if self.nevers[node]: self.nevers[node] = not any(self.table(node, leaves, bits))
        return self.nevers[node]

    def most(self, node):
        """the largest value of a node, tried with all the values of its leaves when they are few (`b < 90 ? b : 3` is at most 89); otherwise as `highest` says"""
        few = self.few(node); return max(self.table(node, few[0], few[2])) if few else self.highest(node)

    def about(self, i):
        """(its leaves, the variables that they are pieces of) of a node, nothing if they cannot be tried: `within` asks it of every condition of a path, for every index"""
        if i not in self.abouts: leaves = frozenset(self.under(i) or ()); self.abouts[i] = leaves, frozenset(self.piece(x)[0] for x in leaves)
        return self.abouts[i]

    def conditions(self, path):
        """the conditions that a path is made of: a grid in one loop asks for them at every write, and they are nearly always the same"""
        if path not in self.made_of:
            out, stack, seen = {}, [path], set()
            while stack:
                i = stack.pop()
                if i in self.made_of: out.update(dict.fromkeys(self.made_of[i]))
                elif self.nodes[i][0] != "and": out[i] = None
                elif i not in seen: seen.add(i); stack += self.nodes[i][2]
            if len(out) > 2 * TRIED ** 2: return out   # not kept: there may be thousands of paths, each one longer than the one before
            self.made_of[path] = tuple(out)
        return self.made_of[path]

    def within(self, path, node):
        """(smallest, largest) value of a node where `path`, 1 bit, is 1. Of a path made of more conditions, only those that say something about the variables of the node count, as long as all the values can be tried"""
        key = path, node
        if key not in self.ranges:
            few = self.few(node); parts, low, high = [], *self.ranged(path, node)
            if few:
                mine = self.about(node)[1]; whole, leaves = node, self.about(node)[0]
                for i in self.conditions(path):
                    if self.value(i) is None and (a := self.about(i)[1]) & mine: parts.append((bool(a - mine), len(a), i))
                parts, held = [i for *_, i in sorted(parts)], None
                for i in parts:   # first those about nothing else
                    more = self.about(i)[0]
                    if not more <= leaves:
                        if self.spread(more | leaves)[1] > TRIED: continue
                        leaves |= more
                    held = i if held is None else self.both(held, i)
                if held is not None: whole = self.op("concat", self.width(node) + 1, [held, node]); few = self.few(whole)
                found = self.table(whole, few[0], few[2])
                if held is not None: found = [x & ones(self.width(node)) for x in found if x >> self.width(node)]
                if found: low, high = max(low, min(found)), min(high, max(found))
            elif found := self.picked(path, node): low, high = max(low, min(found)), min(high, max(found))
            self.ranges[key] = (low, high) if low <= high else (self.lowest(node), self.highest(node))   # nothing gets there
        return self.ranges[key]

    def untouched(self, path, node, base, deep=FEW_CHOICES):
        """where path is 1, node is still base: `if (n == 3) s <= 1; if (n == 7) s <= 0;` never gives s two values together"""
        if node == base: return True
        op, w, args, _ = self.nodes[node]; no = lambda c: self.never(self.both(path, c))   # noqa: E731
        if not deep: return False
        if op == "mux": return all(no(c) or self.untouched(path, x, base, deep - 1) for c, x in ((args[0], args[1]), (self.invert(args[0]), args[2])))
        if w == 1 and op in ("and", "or"): return any(x == base or self.untouched(path, x, base, deep - 1) for x in args) and all(x == base or no(x if op == "or" else self.invert(x)) or self.untouched(path, x, base, deep - 1) for x in args)
        return False

    def picked(self, path, node):
        """the values, where `path` is 1, of a node that is made only of numbers and of a few choices between them (`t = gap[i][l] ? i - 4 : i` under `if (t >= 0)`), whatever the conditions of the choices are made of; [] if it is not"""
        def cut(top, stop):
            """(the conditions of the choices that a node is made of, whether there is nothing else but numbers)"""
            conds, seen, stack = set(), set(), [top]
            while stack:
                i = stack.pop(); op, _, args, _ = self.nodes[i]
                if i in seen or op == "const" or i in stop: continue
                seen.add(i)
                if not args or op in ("aref", "memr") or len(seen) > 64: return conds, False
                if op == "mux" and not stop: conds.add(args[0]); stack += args[1:]
                else: stack += args
            return conds, True
        conds, plain = cut(node, ())
        if not plain or not 0 < len(conds) <= FEW_CHOICES: return []
        parts = [i for i in self.conditions(path) if cut(i, conds)[1]]; out = []
        for bits in itertools.product((0, 1), repeat=len(conds)) if parts else ():
            known = dict(zip(conds, bits))
            if all(self.compute(i, known, None) for i in parts): out.append(self.compute(node, known, None))
        return out

    def facts(self, path):
        """{node: (smallest, largest)} from the comparisons with a number that the path is made of, and {variable: [(first bit, bits, smallest, largest)]} for its pieces, and what `ranged` has found already"""
        if path not in self.known:
            bounds = self.sure(path, True)[0]; pieces = {}
            for i, (a, b) in bounds.items():
                v, low, w = self.piece(i); pieces.setdefault(v, []).append((low, w, a, b))
            self.known[path] = bounds, pieces, {}
        return self.known[path]

    def learn(self, bounds, node, low, high):
        """the node is between low and high, and so what it is made of"""
        todo = [(node, low, high, SUMS)]
        while todo:
            i, low, high, more = todo.pop(); op, w, args, _ = self.nodes[i]; a, b = bounds.get(i, (0, ones(w))); low, high = max(a, low), min(b, high)
            if low > high or op == "const" or (low, high) == (a, b) and i in bounds: continue
            a, b = bounds[i] = low, high
            if op == "concat":
                for left, x in zip(range(len(args) - 1, -1, -1), reversed(args)):   # from the lowest bits. left: how many are above it (the same node may be there more than once)
                    n = self.width(x)
                    if a >> n == b >> n: todo.append((x, a & ones(n), b & ones(n), more))
                    elif not left: todo.append((x, a, b, more))
                    a, b = a >> n, b >> n
            elif op == "add" and len(args) == 2 and more:
                for x, y in (args, args[::-1]):
                    if (k := self.value(y)) is not None and (a - k) >> w == (b - k) >> w: todo.append((x, a - k & ones(w), b - k & ones(w), more - 1))
            elif op == "sub" and more and (k := self.value(args[1])) is not None and (a + k) >> w == (b + k) >> w: todo.append((args[0], a + k & ones(w), b + k & ones(w), more - 1))

    def sure(self, path, true):
        """({node: (smallest, largest)}, {node: the same with a sign}) where a condition is true, or false. A path is the one before it and one condition more: what was found for that one is kept"""
        stack = [(path, true)]
        while stack:
            i, yes = key = stack[-1]
            if key in self.surely: stack.pop(); continue
            op, w, args, _ = self.nodes[i]; bounds, sides = {}, {}; each = []
            if op == "xor" and w == 1 and self.value(args[1]) == 1: each = [(args[0], not yes)]
            elif op in ("and", "or") and w == 1: each = [(a, yes) for a in args]
            if missing := [x for x in each if x not in self.surely]: stack += missing; continue
            stack.pop(); each = [self.surely[x] for x in each]
            if op in OPPOSITE and w == 1:
                a, b = args; op = op if yes else OPPOSITE[op]
                if self.value(b) is None: a, b, op = b, a, TURNED[op]
                if (k := self.value(b)) is not None and self.value(a) is None:
                    w = self.width(a); s = k - (k >> w - 1 << w)
                    if op[0] == "s" and self.nodes[a][0] == "concat":   # made wider with its sign: the number without the bits in front
                        more, *left = self.nodes[a][2]; x = left[0] if len(left) == 1 else None
                        if x is not None and self.nodes[more][2][:1] == (self.extract(x, self.width(x) - 1, 1),) and self.nodes[more][0] == "repl" and -(1 << self.width(x) - 1) <= s < 1 << self.width(x) - 1: a, w = x, self.width(x)
                    if op == "eq": self.learn(bounds, a, k, k)
                    elif op in ("ult", "ule"): self.learn(bounds, a, 0, k - (op == "ult"))
                    elif op in ("ugt", "uge"): self.learn(bounds, a, k + (op == "ugt"), ones(w))
                    elif op != "ne": sides[a] = (-(1 << w - 1), s - (op == "slt")) if op in ("slt", "sle") else (s + (op == "sgt"), (1 << w - 1) - 1)
            elif len(each) == 1: bounds, sides = each[0]
            elif each and op == ("and" if yes else "or"):
                (one, first), (two, second) = sorted(each, key=lambda x: -len(x[0])); bounds, sides = dict([*one.items()][-MAX_FACTS:]) if len(one) > 2 * MAX_FACTS else dict(one), dict([*first.items()][-MAX_FACTS:]) if len(first) > 2 * MAX_FACTS else dict(first)
                for k, x in two.items(): self.learn(bounds, k, *x)
                for k, (a, b) in second.items(): c, d = sides.get(k, (a, b)); sides[k] = max(a, c), min(b, d)
            elif each:   # one of these: what is true in both of them
                (one, first), (two, second) = each
                for k in one.keys() & two.keys(): self.learn(bounds, k, min(one[k][0], two[k][0]), max(one[k][1], two[k][1]))
                sides = {k: (min(first[k][0], second[k][0]), max(first[k][1], second[k][1])) for k in first.keys() & second.keys()}
            for a, (least, most) in sides.items():
                w = self.width(a)
                if least > most: continue
                if least >= 0 or most < 0: self.learn(bounds, a, least & ones(w), most & ones(w))
                elif min(self.highest(a), bounds.get(a, (0, ones(w)))[1]) >> w - 1 == 0: self.learn(bounds, a, 0, max(most, 0))
            self.surely[key] = bounds, sides
        return self.surely[path, true]

    def ranged(self, path, node, deep=24):
        """as `within`, when the values are too many to be tried: from the comparisons with a number that the path is made of, through what the node is made of"""
        low, high = self.lowest(node), self.highest(node); bounds, pieces, memo = self.facts(path); op, w, args, numbers = self.nodes[node]
        if not bounds or op == "const": return low, high
        if node in memo: return memo[node]
        found = [bounds[node]] if node in bounds else []; inner = lambda k: self.ranged(path, args[k], deep - 1); fits = lambda a, b: found.append((a & ones(w), b & ones(w))) if a >> w == b >> w else None   # noqa: E731
        if op == "ref":
            v, first, _ = self.piece(node)
            for at, n, a, b in pieces.get(v, ()):
                if at <= first and first + w <= at + n: fits(a >> first - at, b >> first - at)
                elif first < at < first + w <= at + n and a >> (m := first + w - at) == b >> m: found.append(((a & ones(m)) << at - first, (b & ones(m)) << at - first | ones(at - first)))
        elif deep and op == "concat":
            a = b = 0
            for k, x in enumerate(args): c, d = inner(k); a, b = a << self.width(x) | c, b << self.width(x) | d
            found.append((a, b))
        elif deep and op in ("add", "sub", "mul") and len(args) == 2: (a, b), (c, d) = inner(0), inner(1); fits(*((a + c, b + d) if op == "add" else (a - d, b - c) if op == "sub" else (a * c, b * d)))
        elif deep and op == "mux": (a, b), (c, d) = inner(1), inner(2); found.append((min(a, c), max(b, d)))
        elif deep and op == "extract": a, b = inner(0); fits(a >> numbers[0], b >> numbers[0])
        elif deep and op == "and": found.append((0, min(inner(k)[1] for k in range(len(args)))))
        elif deep and op == "modu" and (k := self.value(args[1])): (a, b) = inner(0); found.append((a, b) if b < k else (0, k - 1))
        elif deep and op == "divu" and (k := self.value(args[1])): (a, b) = inner(0); found.append((a // k, b // k))
        for a, b in found:
            if max(low, a) <= min(high, b): low, high = max(low, a), min(high, b)
        memo[node] = low, high; return low, high

    def steady(self, i):
        """(n, r) if a position is always r more than a multiple of n: the column of a table when only the row changes. n = 0: it is always r; n = 1: nothing is known"""
        if i not in self.steps: self.steps[i] = self._steady(i)
        return self.steps[i]

    def apart(self, a, b):
        """no bit is 1 in both: one is a multiple of a power of two that the other one never gets to"""
        return any((low := (n | r) & -(n | r)) == 0 or self.highest(y) < low for (n, r), y in ((self.steady(a), b), (self.steady(b), a)))

    def _steady(self, i):
        op, w, args, numbers = self.nodes[i]
        if op == "const": return 0, numbers[0]
        if op == "concat":
            n, r = 0, 0
            for a in args: n2, r2 = self.steady(a); n, r = plus((n << self.width(a), r << self.width(a)), (n2, r2))
            return n, r
        if op == "mux": (n, r), (n2, r2) = self.steady(args[1]), self.steady(args[2]); n = gcd(n, n2, abs(r - r2)); return n, r % n if n else r
        if op == "and" and (c := next((v for v in map(self.value, args) if v), 0)): return c & -c, 0   # `(p + 1) % 4 * 4` is a sum & 12
        if op == "extract" and numbers[0] == 0: x, top = self.steady(args[0]), self.highest(args[0])
        elif op == "or" and len(args) == 2 and self.apart(*args): x, top = functools.reduce(plus, (self.steady(a) for a in args)), sum(self.highest(a) for a in args)   # `(p & 12) | k` is a sum
        elif op == "add": x, top = functools.reduce(plus, (self.steady(a) for a in args)), sum(self.highest(a) for a in args)
        elif op == "sub" and self.lowest(args[0]) >= self.highest(args[1]): n, r = self.steady(args[1]); return plus(self.steady(args[0]), (n, -r))
        elif op == "mul" and any(self.value(a) for a in args): c, a = sorted(args, key=lambda a: self.value(a) is None); c = self.value(c); (n, r), top = self.steady(a), c * self.highest(a); x = n * c, r * c
        else: return 1, 0
        n = x[0] if top < 1 << w else gcd(x[0], 1 << w); return n, x[1] % n if n else x[1]   # what goes past the end comes in again from 0

    def values_of(self, i):
        """the values that a position can have, None if they are more than MAX_PLACES or not worked out: maybe a few too many, never one missing. The index of an array with more than one dimension has only a few of them"""
        if i not in self.positions: found = self._values_of(i); self.positions[i] = self.alike.setdefault(found, found)   # thousands of positions have the same values: they are kept once
        return self.positions[i]

    def values_of_chain(self, i):
        """the same for a choice of choices: only the sets of what is chosen are kept. A table of 4,096 places is a chain of as many choices, and a set for each of them would take gigabytes"""
        found, seen, todo = set(), {i}, [i]
        while todo:
            for a in self.nodes[todo.pop()][2][1:]:
                if a in seen: continue
                seen.add(a)
                if self.nodes[a][0] == "mux" and a not in self.positions: todo.append(a); continue
                if (some := self.values_of(a)) is None: return None
                found |= some
                if len(found) > MAX_PLACES: return None
        return found

    def _values_of(self, i):
        op, w, args, numbers = self.nodes[i]; found = None
        if op == "const": return frozenset(numbers)
        if op in ("add", "sub", "mul", "concat") and len(args) == 2 and None not in (sets := [self.values_of(a) for a in args]) and len(sets[0]) * len(sets[1]) <= 4 * MAX_PLACES:
            up = self.width(args[1]); found = {(x + y if op == "add" else x - y if op == "sub" else x * y if op == "mul" else x << up | y) & (1 << w) - 1 for x in sets[0] for y in sets[1]}
        elif op == "concat" and len(args) > 2 and None not in (sets := [self.values_of(a) for a in args]) and functools.reduce(lambda n, x: n * len(x), sets, 1) <= 4 * MAX_PLACES:
            found = {0}
            for a, x in zip(args, sets): found = {v << self.width(a) | y for v in found for y in x}
        elif op == "mux" and (x := self.values_of_chain(i)) is not None: found = x
        elif op == "extract" and (x := self.values_of(args[0])) is not None: found = {v >> numbers[0] & (1 << w) - 1 for v in x}
        elif (top := self.highest(i)) < MAX_PLACES: (n, r), first = self.steady(i), self.lowest(i); found = range(first + (r - first) % n, top + 1, n) if n else (r,)
        return None if found is None or len(found) > MAX_PLACES else frozenset(found)

    def table(self, node, leaves, bits):
        """the values of a node for all the values of its leaves. They are kept, because the condition of a round of a loop is made of the one of the round before"""
        if self.cells > MAX_CELLS: self.tables, self.cells = {}, 0
        memo = self.tables.setdefault(leaves, {}); stack = [node]
        for i, low in self.spread(leaves)[0].items(): w = self.width(i); memo[i] = (bytes if w <= 8 else list)(n >> low & ones(w) for n in range(1 << bits))
        while stack:
            i = stack[-1]
            if i in memo: stack.pop(); continue
            op, w, args, numbers = self.nodes[i]; missing = [a for a in args if a not in memo]
            if missing: stack += missing; continue
            widths, numbers = [self.width(a) for a in args], list(numbers); self.cells += 1 << bits if w > 8 else 1 << max(bits - 3, 0); stack.pop()
            if op in TOGETHER and w <= 8 and len(args) == 2:   # the conditions of a long path: all the values at once
                a, b = (int.from_bytes(memo[x], "little") for x in args); memo[i] = TOGETHER[op](a, b).to_bytes(1 << bits, "little"); continue
            found = numbers * (1 << bits) if op == "const" else [OPS[op][2](w, widths, list(x), numbers) for x in zip(*(memo[a] for a in args))]
            memo[i] = bytes(found) if w <= 8 else found
        return memo[node]

    def aimed(self, node, goal, mask, r, budget=300):
        """{leaf: value} chosen, as far as it is easy, so that the bits `mask` of a node are those of goal: from the result back to the leaves, one operand at a time, the others being at random. Nothing says that it is so: who asks has to work it out"""
        leaves = {i: r.getrandbits(self.width(i)) & r.getrandbits(self.width(i)) for i in sorted(self.support(node))}; todo = [(node, goal, mask)]; compares = {"eq", "ne", "ult", "ule", "ugt", "uge", "slt", "sle", "sgt", "sge"}
        while todo and budget:
            i, goal, mask = todo.pop(); op, w, args, numbers = self.nodes[i]; budget -= 1; goal &= mask
            if i in leaves: leaves[i] = leaves[i] & ~mask | goal; continue
            if op == "const" or not mask: continue
            if op == "extract": todo.append((args[0], goal << numbers[0], mask << numbers[0]))
            elif op == "concat":
                at = w
                for a in args: at -= self.width(a); todo.append((a, goal >> at & ones(self.width(a)), mask >> at & ones(self.width(a))))
            elif op in ("and", "or"):   # some bits need both of the operands, for the others one is enough
                x = self.value(args[0]); y = self.value(args[1])
                if x is not None or y is not None: todo.append((args[0 if x is None else 1], goal, mask & (y if x is None else x) if op == "and" else mask & ~(y if x is None else x))); continue   # the others may be anything
                one = r.getrandbits(w) if x is y is None else 0 if y is None else ones(w); need = goal if op == "and" else ~goal
                todo += [(args[0], goal, mask & (need | one)), (args[1], goal, mask & (need | ~one))]; r.random() < 0.5 and todo.append(todo.pop(-2))
            elif op == "mux":
                k = r.choice([k for k in (1, 2) if self.value(args[k]) is None or not (self.value(args[k]) ^ goal) & mask] or [1, 2]); todo += [(args[k], goal, mask), (args[0], int(k == 1), 1)]
            elif op in compares or op in ("xor", "add", "sub"):
                k = 0 if self.value(args[0]) is None and (self.value(args[1]) is not None or r.random() < 0.5) else 1; n = self.width(args[k]); x = self.compute(args[1 - k], {}, leaves.__getitem__)
                if op == "xor": found = goal ^ x
                elif op == "add": found, mask = goal - x, ones(mask.bit_length())
                elif op == "sub": found, mask = goal + x if k == 0 else x - goal, ones(mask.bit_length())
                else:
                    good = [y for y in (x, x + 1, x - 1, 0, ones(n), 1 << n - 1, r.getrandbits(n), r.getrandbits(n)) if OPS[op][2](1, [n, n], [y & ones(n), x] if k == 0 else [x, y & ones(n)], []) == goal]
                    if not good: continue
                    found, mask = r.choice(good), ones(n)
                todo.append((args[k], found & ones(n), mask))
            elif op in ("shl", "shru", "shrs"):
                x, n = self.value(args[1]), self.width(args[1])
                if x is None: x = r.randrange(min(w, (goal & -goal).bit_length() or w) if op == "shl" else w - goal.bit_length() + 1 if goal.bit_length() else w) & ones(n); todo.append((args[1], x, ones(n)))   # by as much as leaves room for the bits that are wanted
                if x < w: todo.append((args[0], goal >> x if op == "shl" else goal << x & ones(w), mask >> x if op == "shl" else mask << x & ones(w)))
            elif op in ("mul", "divu", "divs", "modu", "mods"):
                k = 1 if op == "mul" and self.value(args[0]) is not None else 0; x = self.value(args[1 - k]); more = r.choice((0, r.getrandbits(w)))
                if x is None: x = r.choice((1, r.getrandbits(w) | 1)) if op == "mul" else goal + 1 + r.getrandbits(3) & ones(w) if op.startswith("mod") else 1 + r.getrandbits(3) & ones(w); todo.append((args[1 - k], x, ones(w)))
                if not x: continue
                low = (x & -x).bit_length() - 1
                found = (goal >> low) * pow(x >> low, -1, 1 << w) if op == "mul" else goal * x + more % x if op.startswith("div") else goal + x * more
                todo.append((args[k], found & ones(w), ones(w)))
        return leaves

    def decided(self, node, budget=20000):
        """the node without the choices that the ones around them have already made: c ? x : (c ? y : z) is c ? x : z. As it is if that takes too many steps"""
        memo, left = {}, [budget]

        def learn(facts, i, bit):
            facts, stack = dict(facts), [(i, bit)]
            while stack:
                i, bit = stack.pop(); facts[i] = bit; op, _, args, _ = self.nodes[i]
                if op == ("and" if bit else "or"): stack += [(a, bit) for a in args]
                elif op == "xor" and self.value(args[1]) == 1: stack.append((args[0], 1 - bit))
            return facts

        def go(i, facts):
            op, w, args, numbers = self.nodes[i]
            if w == 1 and i in facts: return self.const(facts[i], 1)
            if not args: return i
            key = i, frozenset(facts.items())
            if key in memo: return memo[key]
            left[0] -= 1
            if left[0] < 0: raise OverflowError
            if op == "mux":
                c = go(args[0], facts); v = self.value(c)
                r = go(args[1 if v else 2], facts) if v is not None else self.mux(c, go(args[1], learn(facts, args[0], 1)), go(args[2], learn(facts, args[0], 0)))
            else:
                new = [go(a, facts) for a in args]; r = i if new == list(args) else (self.make if op in ("memr", "aref", "sampled") else self.op)(op, w, new, numbers)
            memo[key] = r; return r
        try: return go(node, {})
        except (OverflowError, RecursionError): return node

    def highest(self, node):
        """a number that the node never goes past"""
        stack, top = [node], self.tops
        while stack:
            i = stack[-1]; op, w, args, numbers = self.nodes[i]; most = ones(w)
            if i in top: stack.pop(); continue
            missing = [a for a in args if a not in top] if op in ("concat", "mux", "and", "or", "xor", "add", "mul", "extract", "divu", "modu", "divs", "mods", "shrs", "sub") else []
            if missing: stack += missing; continue
            h = [top.get(a, 0) for a in args]; r = most
            if op == "const": r = numbers[0]
            elif op == "concat":
                r = 0
                for a, x in zip(args, h): r = r << self.width(a) | x
            elif op == "mux": r = max(h[1:])
            elif op == "and": r = min(h)
            elif op in ("or", "xor"): r = ones(max(h).bit_length())
            elif op == "add": r = sum(h)
            elif op == "mul": r = h[0] * h[1]
            elif op == "sub" and self.lowest(args[0]) >= h[1]: r = h[0] - self.lowest(args[1])
            elif op == "extract": r = h[0] >> numbers[0]
            elif op == "divu": r = h[0] // max(self.value(args[1]) or 1, 1)
            elif op == "modu" and self.value(args[1]): r = min(h[0], self.value(args[1]) - 1)
            elif op in ("divs", "mods") and h[0] < 1 << w - 1 and 0 < (k := self.value(args[1]) or 0) < 1 << w - 1: r = h[0] // k if op == "divs" else min(h[0], k - 1)   # `(int'(p) + i) % N`: neither side is ever negative
            elif op == "shrs" and h[0] < 1 << w - 1: r = h[0] >> (self.value(args[1]) or 0)
            top[i] = r if r <= most else most; stack.pop()
        return top[node]

    def lowest(self, node):
        """a number that the node never goes below: the position of an element of a table at a constant row and a column that changes"""
        if node not in self.bottoms:
            op, w, args, numbers = self.nodes[node]; r = 0
            if op == "const": r = numbers[0]
            elif op == "concat":
                for a in args: r = r << self.width(a) | self.lowest(a)
            elif op == "mul" and self.highest(args[0]) * self.highest(args[1]) < 1 << w: r = self.lowest(args[0]) * self.lowest(args[1])
            elif op == "add" and sum(map(self.highest, args)) < 1 << w: r = sum(map(self.lowest, args))
            elif op == "sub": r = max(0, self.lowest(args[0]) - self.highest(args[1]))
            elif op == "extract" and numbers[0] == 0 and self.highest(args[0]) < 1 << w: r = self.lowest(args[0])
            self.bottoms[node] = r
        return self.bottoms[node]

    def either(self, a, b): return self.op("or", 1, [a, b])

    def mux(self, c, a, b):
        """a if c, otherwise b. When they are made of pieces, those that are the same on both sides stay out of the choice: a vector whose bits are set one by one, each on its own condition, would
        otherwise be chosen whole at every step, and looking inside all those choices takes a time that grows with the cube of its bits"""
        if a != b and "concat" in (self.nodes[a][0], self.nodes[b][0]) and self.value(c) is None:
            left, right = self.row(a), self.row(b); k = equal(left, right); above, left, right = left[:k], left[k:], right[k:]; k = equal(left[::-1], right[::-1])
            below, left, right = left[len(left) - k:], left[:len(left) - k], right[:len(right) - k]; out, same = [], bool(above or below)   # most of the times only one part is different
            for x, y in self.aligned(left, right):
                if x == y: same = True; out.append([x])
                elif out and len(out[-1]) == 2: out[-1][0].append(x); out[-1][1].append(y)
                else: out.append(([x], [y]))
            if same: return self.join([above, *(self.row(x[0] if len(x) == 1 else self.op("mux", sum(map(self.width, x[0])), [c, self.concat(x[0]), self.concat(x[1])])) for x in out), below])
        return self.op("mux", self.width(a), [c, a, b])

    def aligned(self, a, b):
        """[(piece of the parts a, piece of the parts b)] of the same width, from the highest bits, cut where either of the two is cut"""
        left, right = [*a[::-1]], [*b[::-1]]; out = []; i, j, x, y = 0, 0, None, None   # i, j: bits still to be taken of x and y
        while left or right or i:
            if not i: x = left.pop(); i = self.width(x)
            if not j: y = right.pop(); j = self.width(y)
            n = min(i, j); i -= n; j -= n; out.append((self.extract(x, i, n), self.extract(y, j, n)))
        return out

    def insert(self, old, new, low):
        """old with the bits of new from low up; low is a number"""
        w, wn = self.width(old), self.width(new)
        if low >= w: return old
        if low + wn > w: new = self.extract(new, 0, w - low); wn = w - low
        parts = [self.extract(old, low + wn, w - low - wn)] if low + wn < w else []
        return self.concat(parts + [new] + ([self.extract(old, 0, low)] if low else []))

    def window(self, low, wn, w):
        """(first, bits, position inside) of the only part of w bits that wn bits at position `low` may touch, as a row of a table; None if it is more than half of them"""
        first, most = self.lowest(low), self.highest(low); k = (most - first).bit_length()
        if first >= w or 2 * (most + wn - first) > w: return None
        at = self.extract(low, 0, max(k, 1)) if first % (1 << max(k, 1)) == 0 and k <= self.width(low) else self.op("sub", self.width(low), [low, self.const(first, self.width(low))])
        return first, min(most + wn, w) - first, at

    def extract_at(self, a, low, w):
        """w bits of a from a position that is a node; 0 past the end"""
        near = self.window(low, w, self.width(a)) if self.highest(low) + w <= self.width(a) else None
        if near: first, size, low = near; return self.extract_at(self.extract(a, first, size), low, w)
        return self.extract(self.op("shru", self.width(a), [a, low]), 0, w)

    def which(self, low, some):
        """[(place, is it this one?)] for each of the values that a position can have"""
        back = 0
        while self.nodes[low][0] in ("add", "sub") and (k := self.value(self.nodes[low][2][1])) is not None: back += k if self.nodes[low][0] == "add" else -k; low = self.nodes[low][2][0]   # the same question for all the cells of a row
        n = self.width(low); return [(p, self.op("eq", 1, [low, self.const(p - back & ones(n), n)])) for p in some]

    def spots(self, low, wn, w, far=False):
        """[(place, is it this one?)] for a position that is a node, where wn bits of a vector of w bits go to one of its elements, that do not touch each other; None if it is not so, or if they are too many: to look at
        each one costs less than moving a mask over all of them. far: also with a position that is a sum, as the cells of a bank that changes (`w[~b][i][j]`)"""
        some = sorted(self.values_of(low) or ()) if far else ()
        if some and all(p + wn <= q for p, q in zip(some, some[1:])) and len(some) * (3 + words(wn)) < 16 + 1.3 * (some[-1] + wn - some[0]):
            return [(p, c) for p, c in self.which(low, some) if p < w]
        near = self.window(low, wn, w)
        if near: first, size, at = near; found = self.spots(at, wn, size); return found and [(p + first, c) for p, c in found]
        found = self.places(low, w)
        if found is None: return None
        bits, past, at = found
        if any(p + wn > q for p, q in zip(at, at[1:])) or len(at) * (3 + words(wn)) >= 16 + 1.3 * w: return None
        index = self.concat(bits) if bits else self.const(0, 1); inside = self.invert(past)
        return [(p, self.both(inside, self.op("eq", 1, [index, self.const(k, max(len(bits), 1))]))) for k, p in enumerate(at) if p < w]

    def insert_at(self, old, new, low):
        """the same with a position that is a node; bits past the end are lost, like VL_ASSIGNSEL of Verilator"""
        if self.value(low) is not None: return self.insert(old, new, self.value(low))
        w, wn = self.width(old), self.width(new); near = self.window(low, wn, w)
        if near: first, size, at = near; return self.insert(old, self.insert_at(self.extract(old, first, size), new, at), first)
        found = self.spots(low, wn, w)
        if found is not None:
            for p, c in found: old = self.insert(old, self.op("mux", wn, [c, new, self.extract(self.extend(old, max(w, p + wn)), p, wn)]), p)
            return old
        wide = self.fit(new, w)
        mask = self.op("shl", w, [self.const(ones(self.width(new)), w), low])
        return self.op("or", w, [self.op("and", w, [old, self.invert(mask)]), self.op("shl", w, [wide, low])])
