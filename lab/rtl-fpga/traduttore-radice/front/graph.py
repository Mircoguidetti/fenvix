"""Values of the circuit as a graph without repetitions: the same operation on the same arguments is one node.
A node is (operation, width, arguments, numbers). The operations are those of FNX-IR (fase1/fnxir/ops.py, the only place where their meaning is
written), plus the leaves that moment.py and netlist.py replace: "ref" (bits of a variable
not worked out yet), "keep" (the same, for the bits that a `<=` leaves alone), "aref" (an element of an array), those of Moment, and "junk" (Runner.junk)."""
import os
import sys

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "fase1", "fnxir"))
from ops import OPS  # noqa: E402

TRIED = 10   # bits of the leaves, at most, when all their values are tried
COMMUTATIVE = {"and", "or", "xor", "add", "mul", "eq", "ne"}


def ones(w): return (1 << w) - 1


class Graph:
    def __init__(self):
        self.index, self.nodes, self.nevers, self.unknown = {}, [], {}, 0

    def make(self, op, w, args=(), numbers=()):
        key = (op, w, tuple(args), tuple(numbers))
        i = self.index.get(key)
        if i is None: i = self.index[key] = len(self.nodes); self.nodes.append(key)
        return i

    def width(self, i): return self.nodes[i][1]

    def const(self, v, w): return self.make("const", w, (), (v & ones(w),))

    def value(self, i):
        """the number of a constant node, otherwise None"""
        n = self.nodes[i]
        return n[3][0] if n[0] == "const" else None

    def op(self, op, w, args, numbers=()):
        """a node of FNX-IR, written in its simplest form"""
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
        elif op == "extract": return self.extract(a, numbers[0], w)
        elif op == "concat": return self.concat(args)
        elif op == "repl" and w == self.width(a): return a
        return self.make(op, w, args, numbers)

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
            out, high = [], wa
            for x in args:
                high -= (wx := self.width(x))
                a0, a1 = max(low, high), min(low + w, high + wx)
                if a0 < a1: out.append(self.extract(x, a0 - high, a1 - a0))
            return self.concat(out)
        if op == "repl" and self.width(args[0]) == 1: return self.op("repl", w, [args[0]])
        return self.make("extract", w, (a,), (low,))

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
            else:
                out, high = [], wa
                for x in args:
                    high -= (wx := self.width(x)); a0, a1 = max(low, high), min(low + w, high + wx)
                    if a0 < a1: out.append(self.push(x, a0 - high, a1 - a0, memo))
                r = self.concat(out)
            memo[key] = r; return r
        return self.extract(a, low, w)

    def concat(self, parts):
        """the first part holds the highest bits"""
        out = []
        for p in parts:
            for x in (self.nodes[p][2] if self.nodes[p][0] == "concat" else [p]):
                if out:
                    (op, w, a, n), (op2, w2, a2, n2) = self.nodes[out[-1]], self.nodes[x]
                    if op == op2 == "const": out[-1] = self.const(n[0] << w2 | n2[0], w + w2); continue
                    if op == op2 == "extract" and a == a2 and n[0] == n2[0] + w2: out[-1] = self.extract(a[0], n2[0], w + w2); continue
                    if op == op2 and op in ("ref", "keep") and n[0] == n2[0] and n[1] == n2[1] + w2: out[-1] = self.make(op, w + w2, (), n2); continue
                out.append(x)
        return out[0] if len(out) == 1 else self.make("concat", sum(map(self.width, out)), out)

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

    def support(self, node, memo=None):
        """leaves that a node depends on, elements of memories included"""
        out, seen, stack = set(), set() if memo is None else memo, [node]
        while stack:
            i = stack.pop()
            if i in seen: continue
            seen.add(i); op, _, args, _ = self.nodes[i]
            if op != "const" and (not args or op in ("aref", "memr")): out.add(i)
            stack += args
        return out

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
            memo[i] = i if new == list(args) else (self.make if op in ("memr", "aref") else self.op)(op, w, new, numbers)
            stack.pop()
        return memo[node]

    def never(self, node):
        """True if a 1 bit node is surely 0: all the values of its leaves are tried, when they are few"""
        if self.value(node) is not None: return self.value(node) == 0
        if node not in self.nevers:
            leaves = sorted(self.support(node)); widths = [self.width(i) for i in leaves]; bits = sum(widths); self.nevers[node] = bits <= TRIED and not any(self.nodes[i][0] in ("memr", "aref") for i in leaves)
            for n in range(1 << bits) if self.nevers[node] else ():
                given = {}
                for i, w in zip(leaves, widths): given[i] = n & ones(w); n >>= w
                if self.compute(node, given, None): self.nevers[node] = False; break
        return self.nevers[node]

    def either(self, a, b): return self.op("or", 1, [a, b])

    def mux(self, c, a, b): return self.op("mux", self.width(a), [c, a, b])

    def insert(self, old, new, low):
        """old with the bits of new from low up; low is a number"""
        w, wn = self.width(old), self.width(new)
        if low >= w: return old
        if low + wn > w: new = self.extract(new, 0, w - low); wn = w - low
        parts = [self.extract(old, low + wn, w - low - wn)] if low + wn < w else []
        return self.concat(parts + [new] + ([self.extract(old, 0, low)] if low else []))

    def insert_at(self, old, new, low):
        """the same with a position that is a node; bits past the end are lost, like VL_ASSIGNSEL of Verilator"""
        if self.value(low) is not None: return self.insert(old, new, self.value(low))
        w = self.width(old); wide = self.fit(new, w)
        mask = self.op("shl", w, [self.const(ones(self.width(new)), w), low])
        return self.op("or", w, [self.op("and", w, [old, self.invert(mask)]), self.op("shl", w, [wide, low])])
