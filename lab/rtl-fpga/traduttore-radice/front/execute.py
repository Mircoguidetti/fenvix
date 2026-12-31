"""Runs the statements of one process with nodes of the graph in place of numbers. What the process does is exactly what is written in the tree of
Verilator: every operation has its own node there, with the widths and the signs already decided."""
import bisect
import collections
import functools
import heapq
import itertools
import os
import re

import standard
import turns
from graph import ones
from tree import Stop, number, place, walk

# operation of Verilator -> operation of FNX-IR, for operands and result that already have the right widths
SAME_WIDTH = {"ADD": "add", "SUB": "sub", "MUL": "mul", "MULS": "mul", "DIV": "divu", "DIVS": "divs", "MODDIV": "modu", "MODDIVS": "mods", "AND": "and", "OR": "or", "XOR": "xor"}
COMPARE = {"EQ": "eq", "NEQ": "ne", "EQCASE": "eq", "NEQCASE": "ne", "GT": "ugt", "GTS": "sgt", "LT": "ult", "LTS": "slt", "GTE": "uge", "GTES": "sge", "LTE": "ule", "LTES": "sle"}
SHIFT = {"SHIFTL": "shl", "SHIFTR": "shru", "SHIFTRS": "shrs", "SHIFTLOVR": "shl", "SHIFTROVR": "shru", "SHIFTRSOVR": "shrs"}
SILENT = {"COMMENT", "DISPLAY", "FINISH", "STOP", "FFLUSH", "DUMPCTL", "FCLOSE", "COVERINC", "COVERTOGGLE", "SYSIGNORE", "STMTPRAGMA", "PRAGMA", "TYPEDEF", "VAR", "PRINTTIMESCALE", "TIMEFORMAT", "MONITOROFF", "STACKTRACET"}   # they never write a variable
MAX_STEPS = 400_000
MAX_OPEN = 1024     # rounds of a loop that may stop at any of them, because its condition is not a constant
MAX_DEPTH = 100     # functions inside functions
MAX_COLUMN = 1 << 14   # bits of a vector where the places of a column are looked for one by one
MAX_LANES = 1 << 10   # elements of an array of latches whose parts are written by different processes
SMALLEST = "the smallest number divided by -1: Verilator gives it back when it does the division by itself, and 0 when the circuit does it"
SHORT = 32          # writes that are copied when another path goes on from the same Log
WIDE = int(os.environ.get("FRONT_WIDE") or 1 << 9)   # bits of a vector whose parts wait also when the paths of an `if` divide or come together; for a smaller one it is as quick to make it again each time. FRONT_WIDE=4 in the tests: the same way for small vectors
LANE = 32    # bits of an element whose writes are kept in one list
ROW = min(WIDE, 128)   # bits of an element of an array that is read and put together a piece at a time
ONE_BY_ONE = 1 << 10   # elements of an array that is not written as a whole, whose values are kept one by one, see `folded`
LATE = 16   # writes at a place that changes that are looked at one by one by every read, see `folded`
WHOLE = 60   # bits: more than any index can need (Runner.uncut_sum)
FEW = 256   # writes of an element that are looked at one by one, to know if the path that reads it has surely done them
CELL = 0      # bits of such a vector whose parts are kept in one list; 0: it depends on how long the vector is (Row.empty)
LONG = 1 << 10   # bits of the longest part
MAX_WHOLE = 1 << 12   # elements of an array that is written or read all at once


class Write:
    """one assignment to an element of an array: if `cond`, bits low.. of the element at `address` become `data`"""
    __slots__ = ("cond", "address", "low", "data", "roots")   # roots: the assignments of the source that it comes from: joining two paths writes it again as a new object

    def __init__(self, cond, address, low, data, roots=None): self.cond, self.address, self.low, self.data = cond, address, low, data; self.roots = roots or frozenset((self,))


class Segment:
    """a list of writes that only grows, with what has been looked for in it. Whoever uses it knows how many of its items are his"""
    __slots__ = ("items", "size", "fixed", "moving", "seen", "first", "whole", "cells", "placed")   # cells: {(address, lane): places}, of the first `placed` items, None for one that changes and for a write of many lanes. size: how many of the items are in fixed, {address: the places of those that may be there}, and moving, {n: {r: places of the others, at an address that is r more than a multiple of n}}; seen: how many are in first, {address, or None if it changes: place of the first one}; whole: the last one that has been made of this and of another

    def __init__(self, items): self.items = items; self.size, self.fixed, self.moving, self.seen, self.first, self.whole, self.cells, self.placed = 0, {}, {}, 0, {}, None, {}, 0

    def touching(self, g, k, size):
        """the writes that may change the element at the constant address k"""
        fixed, moving = self.fixed, self.moving
        for j in range(self.size, len(self.items)):
            a = self.items[j].address; n, r = g.steady(a); some = (r,) if g.value(a) is not None or not n else g.values_of(a)
            if some is None or len(some) > MAX_COLUMN // 16: moving.setdefault(n, {}).setdefault(r, []).append(j)
            else:
                for x in some: fixed.setdefault(x, []).append(j)
        self.size = len(self.items); own = [x for x in (fixed.get(k), *(rows.get(k % n) for n, rows in moving.items())) if x]
        return [self.items[j] for j in (heapq.merge(*own) if len(own) > 1 else own[0] if own else ()) if j < size]

    def around(self, g, k, size, low, end):
        """those that may change the bits from `low` to `end` of the element at the constant address k"""
        cells, items = self.cells, self.items
        for j in range(self.placed, len(items)):
            x = items[j]; a, first, last = g.value(x.address), x.low // LANE, (x.low + g.width(x.data) - 1) // LANE
            for c in range(first, last + 1) if a is not None and last - first < 8 else (None,): cells.setdefault((a, c), []).append(j)
        self.placed = len(items); own = [y for y in (cells.get((k, None)), cells.get((None, None)), *(cells.get((k, c)) for c in range(low // LANE, (end - 1) // LANE + 1))) if y]; found, last = [], -1
        for j in heapq.merge(*own) if len(own) > 1 else own[0] if own else ():
            if j >= size: break
            if j != last and (x := items[j]).low < end and x.low + g.width(x.data) > low and (g.value(x.address) == k or self.reaches(g, x.address, k)): found.append(x)
            last = j
        return found

    def reaches(self, g, a, k):
        """the address a, that changes, may be k"""
        n, r = g.steady(a); return (k % n == r if n else k == r) and ((some := g.values_of(a)) is None or k in some)

    def named(self, g, k, size):
        first = self.first
        for j in range(self.seen, len(self.items)): first.setdefault(g.value(self.items[j].address), j)
        self.seen = len(self.items); return size > 0 if k is None else min(first.get(k, size), first.get(None, size)) < size

    def joined(self, size, other, more):
        """the first `size` of this one and the first `more` of the other. The paths of an `if` ask for the same one"""
        if not self.whole or self.whole[0] != size or self.whole[1] is not other or self.whole[2] != more: self.whole = size, other, more, Segment([*self.items[:size], *other.items[:more]])
        return self.whole[3]


class Log:
    """writes one after the other. Adding one gives a new Log, but what is behind is the same: a loop over a whole memory costs a step for each element. When two paths go on from the same Log the first one keeps the list and the other starts a new
    piece after it: with an `if` inside the loop, copying what is behind at each round would take a time that grows with the square of the array. A piece as long as the one before is put together with it, so the pieces are few"""
    __slots__ = ("closed", "last", "base", "size")   # closed: ((Segment, how many of its items), ...), base of them in all; and then the first `size` of `last`

    def __init__(self, items=(), closed=(), base=0, last=None, size=None): self.closed, self.base, self.last = closed, base, last or Segment(list(items)); self.size = len(self.last.items) if size is None else size

    def add(self, x):
        items = self.last.items
        if len(items) == self.size and (self.size or self.base): items.append(x); return Log((), self.closed, self.base, self.last, self.size + 1)
        if not self.base and self.size <= SHORT: return Log([*items[:self.size], x])   # somebody else has already gone on from here
        closed = [*self.closed, (self.last, self.size)] if self.size else [*self.closed]
        while len(closed) > 1 and closed[-1][1] >= closed[-2][1]: (a, n), (b, m) = closed[-2:]; closed[-2:] = [(a.joined(n, b, m), n + m)]
        return Log((x,), tuple(closed), self.base + self.size)

    def parts(self): return *self.closed, (self.last, self.size)

    def key(self):
        """the same for the logs that one more write at a time makes from this one, as long as nobody else goes on from it. It holds as long as this log is kept"""
        return *((id(x), n) for x, n in self.closed), id(self.last)

    def touching(self, g, k):
        """the writes that may change the element at the constant address k"""
        return [y for x, n in self.parts() for y in x.touching(g, k, n)] if self.closed else self.last.touching(g, k, self.size)

    def around(self, g, k, low, end): return [y for x, n in self.parts() for y in x.around(g, k, n, low, end)]

    def named(self, g, k):
        """there is a write at the constant address k, or at one that changes; with None, any write"""
        return any(x.named(g, k, n) for x, n in self.parts())

    def common(self, other):
        """how many writes the two have in common at the beginning"""
        one, two, done = self.parts(), other.parts(), 0
        for (x, n), (y, m) in zip(one, two):
            if x is not y: break
            done += min(n, m)
            if n != m: break
        a, b = self[done:], other[done:]; low, high = 0, min(len(a), len(b))
        while low < high:   # comparing two lists of the same objects is quick, going through them is not
            k = (low + high + 1) // 2
            if a[low:k] == b[low:k]: low = k
            else: high = k - 1
        return done + low

    def upto(self, k):
        """the first k"""
        closed, base = [], 0
        for x, n in self.parts():
            if base + n >= k: return Log((), tuple(closed), base, x, k - base)
            closed.append((x, n)); base += n
        return self

    def __add__(self, other):
        out = self
        for x in other: out = out.add(x)
        return out

    def __len__(self): return self.base + self.size

    def __iter__(self): return itertools.chain.from_iterable(x.items[:n] for x, n in self.parts())

    def __getitem__(self, k):
        if isinstance(k, slice):
            first, end, _ = k.indices(len(self)); out, at = [], len(self)
            for x, n in reversed(self.parts()):
                at -= n
                if at < end: out.append(x.items[max(first - at, 0):min(end - at, n)])
                if at <= first: break
            return [y for z in reversed(out) for y in z] if len(out) != 1 else out[0]
        if k < 0: k += len(self)
        at = len(self)
        for x, n in reversed(self.parts()):
            at -= n
            if at <= k: return x.items[k - at]
        raise IndexError(k)


NOTHING = Log()


def together(a, b):
    """two places of a process may be on the same path: they are not in the two branches of the same `if` (Runner.side)"""
    for (x, y), (z, u) in zip(a, b):
        if x != z: return True
        if y != u: return False
    return True


def abreast(g, x, y):
    """[(first bit, bits, their value in x, in y)] for two rows of parts (first bit, bits, node), each one in order: the bits that one of them has, or both, cut where a part of any of the two begins or ends. None: it does not have them"""
    ends = sorted({e for low, w, _ in x + y for e in (low, low + w)}); out, i, j = [], 0, 0
    for low, end in zip(ends, ends[1:]):
        i += i < len(x) and x[i][0] + x[i][1] <= low; j += j < len(y) and y[j][0] + y[j][1] <= low; here = [g.extract(z[k][2], low - z[k][0], end - low) if k < len(z) and z[k][0] <= low else None for z, k in ((x, i), (y, j))]
        if here != [None, None]: out.append((low, end - low, *here))
    return out


class Row:
    """the parts (first bit, bits, node) of a vector that wait, in order; they do not touch each other. They are kept in lists, one for each `size` bits, each part in the one where it begins. A list never changes, another one takes its place: the two
    paths of an `if` share those where nobody has written, and only the others are looked at when they come together"""
    __slots__ = ("cells", "size", "reach")   # reach: the most bits that a part has ever had

    def __init__(self, cells, size, reach=1): self.cells, self.size, self.reach = cells, size, reach

    @staticmethod
    def empty(width):
        """with lists so long that to copy the row of lists, and to look at one of them, takes more or less the same time"""
        size = CELL or 1 << max(width.bit_length() // 2 - 1, 2); return Row([[]] * ((width - 1) // size + 1), size)

    def copy(self): return Row([*self.cells], self.size, self.reach)

    def __iter__(self): return itertools.chain.from_iterable(self.cells)

    def among(self, low, end):
        """the parts that touch the bits from `low` to `end`"""
        return [x for cell in self.cells[max(low - self.reach + 1, 0) // self.size:(end - 1) // self.size + 1] for x in cell if x[0] < end and x[0] + x[1] > low]

    def put(self, g, low, w, x):
        """these bits have a new value; what sticks out of the parts that had them stays"""
        size, most = self.size, max(self.size, LONG)
        if w > most:   # one part as long as the vector would make `reach` useless
            for k in range(low, low + w, most): self.put(g, k, min(most, low + w - k), g.extract(x, k - low, min(most, low + w - k)))
            return
        end, first = low + w, max(low - self.reach + 1, 0) // size; row = list(itertools.chain.from_iterable(self.cells[first:end // size + 1])); self.reach = max(self.reach, w); new = [(low, w, x)]
        i = j = bisect.bisect_left(row, (end,))
        while i and row[i - 1][0] + row[i - 1][1] > low: i -= 1
        if i < j:
            (a, n, y), (b, m, z) = row[i], row[j - 1]
            if a < low: new.insert(0, (a, low - a, g.extract(y, 0, low - a)))
            if b + m > end: new.append((end, b + m - end, g.extract(z, end - b, b + m - end)))
        self.lay(first, end // size + 1, row[:i] + new + row[j:])

    def lay(self, first, last, row):
        """these parts are now all those of the lists from `first` to `last`, that is not one of them"""
        i = 0
        for k in range(first, min(last, len(self.cells))):
            j = bisect.bisect_left(row, ((k + 1) * self.size,), i)
            if row[i:j] != self.cells[k]: self.cells[k] = row[i:j]
            i = j

    def joined(self, g, c, other, under):
        """(the row for two paths, this one if c, the nodes made for it). under: what is worth a bit that has no part"""
        out, made, reach, mine, theirs = Row([*self.cells], self.size, max(self.reach, other.reach)), [], max(self.reach, other.reach) // self.size + 1, self.cells, other.cells
        changed = [k for at in range(0, len(mine), 64) if mine[at:at + 64] != theirs[at:at + 64] for k in range(at, min(at + 64, len(mine))) if mine[k] is not theirs[k] and mine[k] != theirs[k]]   # two lists of the same objects are compared quickly
        for a, last in enumerate(changed):
            if not a or last > changed[a - 1] + reach: first = last
            if a + 1 < len(changed) and changed[a + 1] <= last + reach: continue
            k = last + reach + 1; x, y = (list(itertools.chain.from_iterable(z.cells[first:k])) for z in (self, other)); start = end = 0; most = min(len(x), len(y))   # up to there some part that begins before may be cut in two
            while start < most and x[start] == y[start]: start += 1   # most of them are the same: one `if` writes little
            while end < most - start and x[-1 - end] == y[-1 - end]: end += 1
            row = [(low, w, g.mux(c, *(g.extract(under, low, w) if p is None else p for p in here))) for low, w, *here in abreast(g, x[start:len(x) - end], y[start:len(y) - end])]
            out.lay(first, k, x[:start] + row + x[len(x) - end:]); made += [x for _, _, x in row]
        return out, made


class Values(dict):
    """{variable: node}. What is written at constant places of a vector waits here until somebody looks at the whole of it: a vector written one bit at a time in a loop would otherwise be made again, as long as it is, at every bit.
    A matrix of 128 x 128 requests is 16,384 bits: 2 GB. The parts that wait are in order and do not touch each other, whatever the order they are written in, and a part is read without putting the others in their place: test_values.py"""
    __slots__ = ("g", "waiting", "sure")   # waiting: {variable: Row of the parts to be put in its value}; sure: the variables of which nothing here comes from their own old value, see `own`

    def __init__(self, g, given=()): self.g, self.waiting, self.sure = g, {}, set(); super().__init__(given)

    def below(self, v): return super().__getitem__(v)   # the value without what waits

    def put(self, v, old, low, w, x, mine):
        """x in w bits of v. old: the value of v, when there is none; mine(node): it comes from the old value of v"""
        super().setdefault(v, old)
        if v not in self.waiting: self.waiting[v] = Row.empty(self.g.width(self.below(v)))
        self.waiting[v].put(self.g, low, w, x)
        if v in self.sure and mine(x): self.sure.discard(v)

    def part(self, v, low, w):
        """w bits of v from `low` up"""
        row, under, g = self.waiting.get(v), self.below(v), self.g
        if not row: return g.extract(under, low, w)
        found, parts, top = row.among(low, low + w), [], low + w
        if len(found) == 1 and found[0][:2] == (low, w): return found[0][2]
        for a, n, x in reversed(found):
            if a + n < top: parts.append(g.extract(under, a + n, top - a - n)); top = a + n
            a, k = max(a, low), max(low - a, 0); parts.append(g.extract(x, k, top - a)); top = a
        return g.concat([*parts, g.extract(under, low, top - low)] if low < top else parts)

    def own(self, v, mine):
        """something of v comes from its old value"""
        if v in self.sure: return False
        if mine(self.below(v)) or any(mine(x) for _, _, x in self.waiting.get(v, ())): return True
        self.sure.add(v); return False

    def joined(self, c, other, v, old, mine):
        """the value of v for two paths, this one if c: (the value without what waits, the parts that wait, if it is one of those of `sure`). None if the two are not the same below the parts, or if nothing waits. An `if` in a loop over
        a large vector asks for it at every round: what the two have in common is the same, and only the rest is looked at. old: the value on a path that has not written it"""
        g, a, b = self.g, self.waiting.get(v), other.waiting.get(v); under = self.below(v) if v in self else old
        if not (a or b) or under != (other.below(v) if v in other else old) or g.width(under) < WIDE: return None
        none = Row([[]] * len((a or b).cells), (a or b).size); row, made = (a or none).joined(g, c, b or none, under)
        return under, row, (v in self.sure or v in other.sure) and not any(map(mine, made))   # what is not made here is in both of them

    def __getitem__(self, v):
        old, row = super().__getitem__(v), self.waiting.pop(v, None)
        if not row: return old
        g, parts, top = self.g, [], self.g.width(old)
        for low, w, x in reversed([*row]): parts += [g.extract(old, low + w, top - low - w), x] if low + w < top else [x]; top = low
        old = g.concat(parts + [g.extract(old, 0, top)] if top else parts); super().__setitem__(v, old); return old

    def __setitem__(self, v, x): self.waiting.pop(v, None); self.sure.discard(v); super().__setitem__(v, x)

    def __iter__(self): return iter(list(super().keys()))   # with this, dict() and {**x} ask for each value

    def get(self, v, other=None): return self[v] if v in self else other

    def pop(self, v, other=None): x = self.get(v, other); self.sure.discard(v); super().pop(v, None); return x

    def items(self): return [(v, self[v]) for v in self]

    def values(self): return [self[v] for v in self]

    def large(self, v): return bool(self.waiting.get(v)) and self.g.width(self.below(v)) >= WIDE

    def copy(self):
        out = Values(self.g); out.sure = set(self.sure)
        for v in self:
            if self.large(v): dict.__setitem__(out, v, self.below(v)); out.waiting[v] = self.waiting[v].copy()
            else: dict.__setitem__(out, v, self[v])
        return out

    def take(self, v, found):
        dict.__setitem__(self, v, found[0]); self.waiting[v] = found[1]
        if found[2]: self.sure.add(v)


class State:
    """what the process has written so far on one path"""

    def __init__(self, path, g):
        self.path = path              # node: 1 when the process is on this path
        self.now, self.later = Values(g), Values(g)   # variable -> value after `=` and after `<=`
        self.array_now, self.array_later = {}, {}   # array -> Log of Write
        self.bound = frozenset()      # variables that every path has written with =

    def copy(self, path):
        s = State(path, self.now.g); s.now, s.later, s.array_now, s.array_later = self.now.copy(), self.later.copy(), dict(self.array_now), dict(self.array_later); s.bound = self.bound; return s


class Runner:
    def __init__(self, tree, graph, junk=False):
        """junk: the bits that have no value of their own in the C++ of Verilator become leaves, so that the bench can tell which results depend on them. They are:
        - bits read past the end of a vector at a position that changes (x for the standard, 0 here; Verilator reads what lies beyond, or shifts by more than the C++ allows);
        - a value of 32 bits shifted left by 32 or more for a wider result (undefined in C++, 0 here);
        - `~(a != b) >> n` and `-(a != b) < c` on 32 bits, where Verilator 5.054 is wrong: in its C++ such a value is an `int`, and when it is negative ones come in from
          the left and it is less than zero (the standard wants a number without sign, as here)"""
        self.junk, self.asked, self.made, self.led, self.called, self.inside = junk, {}, (None, ()), {}, {}, {}   # asked: see `grown`; made: see `surely`; led: see `makes`; called: {name in the source: the variables that have it}, see `uncut`; inside: see `middle`
        self.tree, self.g, self.exits, self.steps = tree, graph, {}, 0
        self.writes = {}      # variable -> set of (low, width) that some path may write, in bits from the start of the variable
        self.columns = {}     # Netlist.columns
        self.strides = {}     # vector -> set of (n, r, width): written at positions that are r more than a multiple of n, or at r if n is 0
        self.lanes = {}       # array -> set of (low, width) that some path may write inside any of its elements
        self.kinds = {}       # variable -> set of "=" and "<="
        self.taken = set()    # arrays with an element that has been read, not only written
        self.reads = set()    # variables that were read before being written here
        self.sooner = set()   # arrays with an element read before this process has written it
        self.risks = []       # only for the tree of -O0: (node, "divs" or "zero", dividend, divisor, 0, path), (node, "power", base, exponent, 0, path) and (node, "sel", position, width, bits of the vector, path), see Netlist.unfolded
        self.partial = set()  # arrays with an element read and written again to change only some bits
        self.unordered = set()   # arrays written with <= all at once, or in a loop: Verilator commits these writes in the order its processes run
        self.given = None   # Given: see `here`
        self.conditional, self.covered, self.sure, self.folds, self.scans, self.samples = 0, {}, {}, {}, {}, False   # folds: see `folded`; samples: it has a $sampled (also $past, $rose, $fell, $stable, $changed)
        self.clean = {}       # {variable: the nodes where `read` has already found that its old value is not there}
        self.loops, self.turning = [], {}   # the loops that are running: (label, place); {place of a loop: (variables read inside, variables written inside with <=)}
        self.after = {}       # {variable read here: {those that had already been written with = at that moment: self.moves then}}
        self.moves = 0   # how many times this process has written (not self.steps, that has a limit)
        self.side, self.sides = (), 0   # the branches where we are: (number of the `if`, which of the two)
        self.puts, self.looks = {}, {}   # {variable: [(self.moves, self.side, element of an array if it is only one) of each =]}, {variable: the same for each time that it is read}: see `between`
        self.placed = set()   # arrays with an element written with <= at a position that changes: the rest of the element is the one of that moment
        self.touched = {}     # {variable: which nodes come from its old value}
        self.settled = None   # see Netlist.settled
        self.jumped, self.halfway = set(), set()   # halfway: variables read when only some paths had written them
        self.elsewhere = set()   # read here, and written before in the text, but on another path
        self.partly, self.pieces = set(), set()   # partly: those that combinational logic has read as a whole when it had written only some of their bits; pieces: the nodes read only for a constant part of them
        self.common = set()   # variables that other processes write too
        self.lost = set()     # variables that only one side of an `if` had written with =, when the two sides came together
        self.unsure = {}   # {a place, or a text of `odd`: [(path, position, the last one that it may be)]}: Netlist.remarks looks at them again with what the wires are made of (Netlist.stays)
        self.against = {}     # {where Verilator, and we with it, do not do what the standard says: places}: see standard.py
        self.spots = {}         # array -> the elements written with =, on any path; None: one that changes
        self.rewritten = set()   # variables written with = again after the same path had already written them
        self.rewritten_later = set()   # the same bits, with <=
        self.found, self.read_parts = {}, []   # found: the bits that has_written has found, for each node (first bit, value); read_parts: (variable, first bit, value) of those of a variable that is written only in part
        self.odd = set()      # forms where the C++ of Verilator may give another value: Netlist.notes
        self.logic = False    # it runs a combinational process
        self.leaving = {}     # `if` -> it has a jump out of itself
        self.frames, self.calls = [], 0   # functions that Verilator has not put inside their caller: {address of a local variable: its name here}

    # ---------- variables
    def shape(self, var):
        if isinstance(var, Local): return self.tree.shape(var.dtype) or self.not_bits(var.name)
        s = self.tree.shape(self.tree.variables[var][1]["dtypep"])
        return s or self.not_bits(self.tree.variables[var][0])

    @staticmethod
    def not_bits(name): raise Stop(f"variable {name}: its type is not made of bits (real, string, class, queue, unpacked struct)")

    def variable(self, n):
        """the variable of a VARREF: one of the circuit, or a local one of the function that is running"""
        if self.frames and n.get("varp") in self.frames[-1]: return self.frames[-1][n["varp"]]
        if n.get("varScopep") in self.tree.variables: return n["varScopep"]
        raise Stop(f"{place(n)}: {n['name']} is not a variable of the circuit")

    def ref(self, var, low, w): return self.g.make("ref", w, (), (var, low))

    def before(self, var, later):
        """what the bits that an assignment does not touch are worth: for `<=` it is "keep", because another process may write them at the same edge"""
        return self.g.make("keep" if later else "ref", self.shape(var).width, (), (var, 0))

    def value(self, state, var):
        """a plain vector as this process sees it now"""
        v = state.now.get(var)
        if v is None and isinstance(var, Local): raise Stop(f"{var.name}: read before anything has written it")
        return v if v is not None else self.ref(var, 0, self.shape(var).width)

    def element(self, state, var, address):
        """an element of an array as this process sees it now"""
        s, g = self.shape(var), self.g
        v, log = g.value(address), state.array_now.get(var, ())
        if v is None and len(log) >= 2 * LATE and (found := self.folded(log, state.path, s, var)): return after(g, self.choose(found[0], address), address, found[1])
        if v is None and len(log) >= s.words():
            values, log = self.all_written(log, state.path, s)
            if values: return after(g, self.choose(values, address), address, log)
        if v is None and len(log) >= 4 * LATE:   # the writes at fixed places that this read never gets to, those of the other columns of a table, do not count
            (n, r), some = g.steady(address), g.values_of(address); log = [x for x in log if (k := g.value(x.address)) is None or (k % n == r if n else k == r) and (some is None or k in some)]
        items = log if v is not None and log else None
        if items is not None: log = log.touching(g, v)
        for k in range(len(log) - 1, -1, -1) if v is not None else ():   # the last write of the whole element on this path: what it was worth before does not count any more
            x = log[k]
            if g.value(x.address) == v and self.entire(x, state.path, s): return self.grown(items, k + 1, x.data, address, log, state.path)
        if var in state.array_now: self.halfway.add(var)
        if isinstance(var, Local): raise Stop(f"{var.name}: an element of an array of a function, read before the whole array has a value")
        out = self.ref(var, v * s.width, s.width) if v is not None and v < s.words() else g.make("aref", s.width, (address,), (var,))
        return after(g, out, address, log) if items is None else self.grown(items, 0, out, address, log, state.path)

    def element_part(self, state, var, address, low, w):
        """w bits from `low` up of an element at a constant address: as `element`, but only the writes that touch those bits count. A loop that reads and writes the lanes of a wide row would otherwise make the whole row again at each lane"""
        s, g, log = self.shape(var), self.g, state.array_now.get(var, ()); v = g.value(address); log = log.around(g, v, low, low + w) if log else log; over, tried, entire = [], 0, False
        for k in range(len(log) - 1, -1, -1):
            x = log[k]; a, n = max(x.low, low), g.width(x.data); end = min(x.low + n, low + w)
            if a >= end: continue
            part = g.extract(x.data, a - x.low, end - a) if end - a < n else x.data
            if end - a == w and g.value(x.address) == v and tried < FEW:
                tried += 1
                if self.surely(x.cond, state.path): value, entire = part, n == s.width; break
            over.append(Write(x.cond, address if g.value(x.address) == v else x.address, a - low, part))
        else: value = None
        if not entire and var in state.array_now and not any(self.entire(x, state.path, s) for x in log if g.value(x.address) == v): self.halfway.add(var)
        if value is None:
            if isinstance(var, Local) and not any(self.entire(x, state.path, s) for x in log if g.value(x.address) == v): raise Stop(f"{var.name}: an element of an array of a function, read before the whole array has a value")
            value = self.ref(var, v * s.width + low, w)
        return after(g, value, address, over[::-1], (lambda cond: self.surely(cond, state.path)) if len(over) <= FEW else None)

    def grown(self, items, k, value, address, log, path):
        """value after the writes from the k-th on. An element that a loop writes a bit at a time is read again after every bit: only what is new since the last time is worked out.
        A field that this path has surely written is worth that, whatever the element was worth before: `n[i].x = q[i].x; n[i].x = n[i].x + 1`"""
        if len(log) - k > FEW: path = None
        key = items.key(), k, value, address, path; known = self.asked.get(key); done, now = known[1:] if known and known[1] <= len(log) else (k, value)   # the log is kept, so that the ids in its key stay its own
        now = after(self.g, now, address, log[done:], path and (lambda cond: self.surely(cond, path))); self.asked[key] = items, len(log), now; return now

    def all_written(self, log, path, shape):
        """(value of every element, writes that come after) if on this path every element of the array has been written: what it was worth before does not count any more"""
        key = log.key(), len(log), path
        if key not in self.covered:
            asked = self.scans[key[:2]] = self.scans.get(key[:2], 0) + 1; one = self.g.const(1, 1)
            if asked > LATE and path != one and len(log) > 2 * LATE and (found := self.all_written(log, one, shape))[0]: self.sure[key] = self.sure[key[0], key[1], one]; return found   # many paths read it: what happens on all of them is enough, without asking each of them about every write
            for conds, before in self.sure.get(key[:2], ()):
                if all(self.surely(c, path) for c in conds): self.covered[key] = self.covered[before]; self.sure[key] = self.sure[before]; break
        if key not in self.covered:
            g, k, bits, full = self.g, len(log), {}, 0; words, w = shape.words(), shape.width
            always, used = set(), set()
            while k and full < words:   # every bit of every element, also a field at a time: `t[i].valid = 0; t[i].tag = q[i].tag`
                k -= 1; x = log[k]; a = g.value(x.address); always |= {x.cond} if a is not None and g.value(x.cond) != 1 else set()
                if a is None or a >= words or bits.get(a) == ones(w) or not self.surely(x.cond, path): continue
                bits[a] = bits.get(a, 0) | ones(g.width(x.data)) << x.low; full += bits[a] == ones(w); used.add(x.cond)
            if full == words:
                values, end = [None] * words, k
                while end < len(log) and (a := g.value((x := log[end]).address)) is not None:   # one that may not happen is a choice between two values of its element: left for later, every read at a place that changes would make all of them again
                    if a < words: values[a] = x.data if self.entire(x, path, shape) else after(g, g.const(0, w) if values[a] is None else values[a], x.address, [x])
                    end += 1
                conds = {x for x in used | {x.cond for x in log[k:end]} if g.value(x) != 1 and self.surely(x, path)}; bits, full, whole = {}, 0, k
                while full < words:   # from here on every element has been written
                    x = log[whole]; a = g.value(x.address); whole += 1
                    if a is None or a >= words or bits.get(a) == ones(w) or g.value(x.cond) != 1 and x.cond not in conds: continue
                    bits[a] = bits.get(a, 0) | ones(g.width(x.data)) << x.low; full += bits[a] == ones(w)
                self.sure[key] = conds, end, whole
                self.covered[key] = log, ([g.const(0, w) if x is None else x for x in values], log[end:])
                if len(always) < 3: self.sure.setdefault(key[:2], []).append((always, key))   # the same on every path where all these are true
                # what is still 0 here is written by one of those that come after. The log is kept, so that its id stays its own
            else: self.covered[key] = log, (None, log)
        return self.covered[key][1]

    def folded(self, log, path, shape, var):
        """as `all_written`, but also the writes at places that change are part of the values of the elements that they may reach, but for the last ones. An arbiter with its grants in an array of bits (`logic g [N][N]`) makes N x N of them
        and reads them N x N times: a read that goes through all of them would make a graph that grows with the fourth power of N. What is worked out for a log holds for those that go on from it"""
        g, parts, words, base = self.g, log.parts(), shape.words(), len(log); start, whole = None, 0
        for i in range(len(parts) - 1, -1, -1):
            x, n = parts[i]; base -= n; key = *((id(y), m) for y, m in parts[:i]), id(x)
            start = next(((base + m, values, conds) for m, values, conds, _ in reversed(self.folds.get(key, ())) if m <= n and all(self.surely(c, path) for c in conds)), None)
            if start: break
        if not start:
            values, rest = self.all_written(log, path, shape) if len(log) >= words else (None, log)
            if len(rest) < 2 * LATE: return None
            if values: conds, end, whole = self.sure[log.key(), len(log), path]; start = end, values, conds
            elif isinstance(var, Local) or words > ONE_BY_ONE or len(log) < 4 * LATE: return None
            else: start = 0, [self.ref(var, k * shape.width, shape.width) for k in range(words)], set(); self.halfway.add(var)
        done, values, conds = start; end = len(log) - LATE   # whole: an older log, that somebody may go on from, may not have written all of them yet
        if end - done >= LATE:
            base = 0
            for i, (x, n) in enumerate(parts):   # kept at the end of every part too: the last ones, that are short, are soon put together into another one
                if base + n >= done and base < end:
                    values = [*values]; stop = min(base + n, end)
                    for y in log[done:stop]: self.fold(values, y, words, conds)
                    if stop >= whole: self.folds.setdefault((*((id(y), m) for y, m in parts[:i]), id(x)), collections.deque(maxlen=8)).append((stop - base, values, conds, log))   # the log is kept, so that the ids stay its own
                    done = stop
                base += n
        return values, log[done:]

    def fold(self, values, x, words, conds):
        """the write x in the values of the elements that it may reach"""
        g = self.g
        for k in g.reached(x.address, words): values[k] = after(g, values[k], g.const(k, g.width(x.address)), [x], conds.__contains__)

    def entire(self, x, path, shape): return x.low == 0 and self.g.width(x.data) == shape.width and self.surely(x.cond, path)

    def decided(self, path, c):
        """1 or 0 if a path has just looked at the condition c, otherwise None: `for (i ...) begin if (j > last) break; ...` leaves at the first round or never, and N ways out would be put together one by one"""
        g, sure, ways = self.g, set(), []; no, todo = g.invert(c), [path]
        for _ in range(2 * FEW):   # a grid in one loop, `if (k % N > col) break;`, looks again at each round at one of the N conditions that it has already looked at: if they were not found, the path would have one more each time
            if not todo:   # `if (!rst) ... else begin if (j > last) break; ... end`: the path is `!rst | !(j > last)`, and in the `else` of the next round only the second one is left
                k = next((k for k, i in enumerate(ways) if sum(not self.excluded(a, sure) for a in g.nodes[i][2]) == 1), None)
                if k is None: return None
                todo = [a for a in g.nodes[ways.pop(k)][2] if not self.excluded(a, sure)]
            i = todo.pop()
            if i in (c, no): return int(i == c)
            sure.add(i); op, _, args, _ = g.nodes[i]
            if op == "and": todo += args
            if op == "or": ways.append(i)
        return None

    def excluded(self, i, sure):
        """condition i cannot be true together with those that are sure"""
        g = self.g; op, _, args, _ = g.nodes[i]; return g.invert(i) in sure or op == "and" and any(g.invert(a) in sure for a in args)

    def surely(self, cond, path):
        """cond is one of the conditions that make up the path"""
        if self.g.value(cond) == 1 or cond == path or self.g.value(path) == 0: return True
        if self.made[0] != path: self.made = path, self.makes(path)   # the same path asks for many conditions, one after the other: the writes of `busy[k]` in an allocator
        return cond in self.made[1]

    def makes(self, path):
        """the conditions that are true where the path is. What two paths have done is on `a | b`, or on `c ? a : b`"""
        g, known, left = self.g, self.led, [400]
        if len(known) > 3000: known.clear()

        def leads(i):
            if i in known: return known[i]
            left[0] -= 1; op, _, args, _ = g.nodes[i]; own = frozenset((i,))
            if left[0] <= 0: return own   # not kept: the next path may have the time for it
            if op not in ("and", "or", "mux"): known[i] = own; return own
            ways = [leads(a) for a in (args[1:] if op == "mux" else args) if g.value(a) != 0]; found = own.union(*ways) if op == "and" else own | (frozenset.intersection(*ways) if ways else own)
            if left[0] > 0: known[i] = found   # most of a path is the one before it: a loop with a `break` adds one condition each time
            return found
        return leads(path)

    def choose(self, values, address):
        """the value at an address that changes; 0 past the end"""
        g = self.g; bits = min(g.width(address), (len(values) - 1).bit_length()); zero = g.const(0, g.width(values[0])); some = g.reached(address, 1 << bits); count = len(some)

        def pick(low, bits):
            if low >= len(values): return zero
            if bits and count < len(values):   # `22 * row + column`: only the halves where it may be
                here = [bisect.bisect_left(some, low + (half << bits - 1)) for half in range(3)]; full = [here[k] < here[k + 1] for k in (0, 1)]
                if not all(full): return pick(low + (full[1] << bits - 1), bits - 1) if any(full) else zero
            return g.mux(g.extract(address, bits - 1, 1), pick(low + (1 << bits - 1), bits - 1), pick(low, bits - 1)) if bits else values[low]
        r = pick(0, bits) if count > 1 else values[some[0]] if some and some[0] < len(values) else zero
        return g.mux(g.true(g.extract(address, bits, g.width(address) - bits)), zero, r) if g.width(address) > bits else r

    # ---------- expressions
    def width(self, n):
        s = self.tree.shape(n.get("dtypep"))
        if s is None or s.dims: raise Stop(f"{place(n)}: {n['type']} with a type that is not a vector")
        return s.width

    def expr(self, n, st):
        t, g = n["type"], self.g
        if t == "CONST":
            if id(n) not in g.numbers:
                v = {"'0": 0, "'1": -1}.get(n["name"], number(n))
                if v is None: raise Stop(f"{place(n)}: constant {n.get('name')} is not a number of two values")
                g.numbers[id(n)] = g.const(v, self.width(n))
            return g.numbers[id(n)]
        if t == "VARREF": return self.read(n, st)
        if t in SAME_WIDTH:
            a, w, before = self.expr(n["lhsp"][0], st), self.width(n), self.given
            if w == 1 and t in ("AND", "OR"): self.given = Given(before, a if t == "AND" else g.invert(a))   # Verilator makes this of `&&` and `||` too
            b = self.expr(n["rhsp"][0], st); self.given = before
            self.check(n, w, a, b)
            if t == "DIVS" and w in (32, 64) and not self.tree.folder: self.risks.append((n, "divs", a, b, 0, st.path))
            if t in ("DIV", "DIVS", "MODDIV", "MODDIVS") and not self.tree.folder: self.risks.append((n, "zero", a, b, 0, st.path))
            if t == "DIVS" and overflows(g, a, b): self.strange(n, SMALLEST); return a
            if t not in ("DIV", "DIVS"): return g.op(SAME_WIDTH[t], w, [a, b])
            return (g.make if g.value(a) == g.value(b) == 0 else g.op)(SAME_WIDTH[t], w, [a, b], (n["loc"],))   # with its place: Verilator may make 1 of 0 / 0, Netlist.division decides
        if t in COMPARE:
            a, b = self.expr(n["lhsp"][0], st), self.expr(n["rhsp"][0], st)
            if g.width(a) != g.width(b): raise Stop(f"{place(n)}: {t} between {g.width(a)} and {g.width(b)} bits")
            r = g.op(COMPARE[t], 1, [a, b])
            if t in ("GT", "LT", "GTE", "LTE") and g.width(a) == 32 and is_int(n["lhsp"][0], self) and is_int(n["rhsp"][0], self) and self.junk: r = g.mux(g.op("xor", 1, [g.extract(a, 31, 1), g.extract(b, 31, 1)]), self.unknown(1), r)
            return self.out(n, r)
        if t in SHIFT:
            a, b, w = self.expr(n["lhsp"][0], st), self.expr(n["rhsp"][0], st), self.width(n)
            left = n["lhsp"][0]; bits = int(left["name"].split("'")[0]) if left["type"] == "CONST" else g.width(a)   # the constant 32'h1 may stand for one of 40 bits
            if t == "SHIFTL" and g.width(a) < w: a = g.extend(a, w)
            self.check(n, w, a)
            if t in ("SHIFTRS", "SHIFTRSOVR") and w > 64 and (1 << g.width(b) if g.value(b) is None else g.value(b) + 1) > w: self.strange(n, "a signed value of more than 64 bits shifted right by more than its width")
            if t in ("SHIFTRS", "SHIFTRSOVR") and g.width(b) > 32: self.strange(n, "a signed value shifted right by an amount of more than 32 bits, that Verilator gets wrong when only some bits of the result are used")   # VL_SHIFTRS_IIW looks at the bits of the output, not of the value
            r = g.op(SHIFT[t], w, [a, b])
            if t == "SHIFTL" and bits <= 32 < w and g.width(b) > 5 and g.value(b) is None and self.strange(n, "a value of 32 bits that may be shifted left by 32 or more"): r = g.mux(g.op("uge", 1, [b, g.const(32, g.width(b))]), self.unknown(w), r)
            if t == "SHIFTR" and w == 32 and is_int(left, self) and self.junk:
                high = g.op("and", w, [g.op("repl", w, [g.extract(a, w - 1, 1)]), g.invert(g.op("shru", w, [g.const(ones(w), w), b]))]); r = g.op("or", w, [r, g.op("and", w, [high, self.unknown(w)])])
            return r
        if t == "SEL": return self.select(n, st)
        if t == "ARRAYSEL":
            inside = n
            while inside["type"] == "ARRAYSEL": inside = inside["fromp"][0]
            var, address = self.array(n, st)
            if inside["type"] != "SAMPLED": return self.element(st, var, address)
            if g.support(address, sampled=False): raise Stop(f"{place(n)}: element of a $sampled array at a position that is not sampled")
            self.samples = True; x = self.element(State(g.const(1, 1), g), var, g.plain(address)); return x if g.value(x) is not None else g.make("sampled", g.width(x), (x,))
        if t in ("EXTEND", "EXTENDS"):
            a, w = self.expr(n["lhsp"][0], st), self.width(n)
            if g.width(a) > w: raise Stop(f"{place(n)}: extension from {g.width(a)} to {w} bits")
            return g.extend(a, w, t == "EXTENDS")
        if t == "NOT": return self.same(n, g.invert(self.expr(n["lhsp"][0], st)))
        if t == "NEGATE": a = self.expr(n["lhsp"][0], st); return self.same(n, g.op("sub", g.width(a), [g.const(0, g.width(a)), a]))
        if t == "LOGNOT": return self.out(n, g.invert(self.bool(n["lhsp"][0], st)))
        if t in ("LOGAND", "LOGOR", "LOGEQ"):
            a = self.bool(n["lhsp"][0], st)
            with Conditional(self, None if own_guard(n) else a if t == "LOGAND" else g.invert(a) if t == "LOGOR" else None): b = self.bool(n["rhsp"][0], st)
            return self.out(n, g.both(a, b) if t == "LOGAND" else g.either(a, b) if t == "LOGOR" else g.op("eq", 1, [a, b]))
        if t == "REDOR": return self.out(n, g.true(self.expr(n["lhsp"][0], st)))
        if t == "REDAND": a = self.expr(n["lhsp"][0], st); w = g.width(a); return self.out(n, g.op("eq", 1, [a, g.const(ones(w), w)]))
        if t == "REDXOR":
            a = self.expr(n["lhsp"][0], st); r = g.extract(a, 0, 1)
            for k in range(1, g.width(a)): r = g.op("xor", 1, [r, g.extract(a, k, 1)])
            return self.out(n, r)
        if t == "CONCAT": return self.same(n, g.concat([self.expr(n["lhsp"][0], st), self.expr(n["rhsp"][0], st)]))
        if t == "REPLICATE":
            a, k = self.expr(n.get("srcp", n.get("lhsp"))[0], st), g.value(self.expr(n.get("countp", n.get("rhsp"))[0], st))
            if not k: raise Stop(f"{place(n)}: repetition by a number that is not a positive constant")
            return self.same(n, g.op("repl", g.width(a) * k, [a]))
        if t == "COND":
            c = self.bool(n["condp"][0], st)
            if g.value(c) is not None: return self.same(n, self.expr(n["thenp" if g.value(c) else "elsep"][0], st))
            own = own_guard(n)
            with Conditional(self, None if own else c): a = self.expr(n["thenp"][0], st)
            with Conditional(self, None if own else g.invert(c)): b = self.expr(n["elsep"][0], st)
            self.check(n, self.width(n), a, b)
            return g.mux(c, a, b)
        if t in ("ONEHOT", "ONEHOT0"):
            a = self.expr(n["lhsp"][0], st); w = g.width(a); low = g.op("eq", 1, [g.op("and", w, [a, g.op("sub", w, [a, g.const(1, w)])]), g.const(0, w)])
            return self.out(n, low if t == "ONEHOT0" else g.both(low, g.true(a)))
        if t == "COUNTONES":
            a, w = self.expr(n["lhsp"][0], st), self.width(n); size = max(w, g.width(a).bit_length()); r = g.const(0, size)
            for k in range(g.width(a)): r = g.op("add", size, [r, g.extend(g.extract(a, k, 1), size)])
            return g.fit(r, w)
        if t == "CLOG2":   # position of the highest one of a-1, plus one; 0 for 0
            a, w = self.expr(n["lhsp"][0], st), self.width(n); wa = g.width(a); m, r = g.op("sub", wa, [a, g.const(1, wa)]), g.const(0, w)
            for k in range(wa): r = g.mux(g.extract(m, k, 1), g.const(k + 1, w), r)
            return g.mux(g.true(a), r, g.const(0, w))
        if t == "MOSTSETBITP1":   # the position of the highest 1, plus one; 0 if there is none
            a, w = self.expr(n["lhsp"][0], st), self.width(n); r = g.const(0, w)
            for k in range(g.width(a)): r = g.mux(g.extract(a, k, 1), g.const(k + 1, w), r)
            return r
        if t == "EXPRSTMT" and not self.conditional:   # some statements, then a value
            self.apart(n); r = self.block(n.get("stmtsp", []), st)
            if r is None or r.path != st.path: raise Stop(f"{place(n)}: a jump inside an expression")
            if r is not st: st.now, st.later, st.array_now, st.array_later, st.bound = r.now, r.later, r.array_now, r.array_later, r.bound
            return self.expr(n["resultp"][0], st)
        if t in ("POW", "POWSU", "POWUS", "POWSS"): return self.power(n, st)
        if t in ("STREAML", "STREAMR"):
            a, k, w = self.expr(n["lhsp"][0], st), g.value(self.expr(n["rhsp"][0], st)), self.width(n)
            self.check(n, w, a)
            if t == "STREAMR": return a
            if not k: raise Stop(f"{place(n)}: {{<<}} with a size that is not a positive constant")
            return g.concat([g.extract(a, low, min(k, w - low)) for low in range(0, w, k)])
        if t == "SAMPLED":   # the value when Verilator began this evaluation: Moment.sampled
            self.samples = True; x = self.expr(n["exprp"][0], State(g.const(1, 1), g)); return x if g.value(x) is not None else g.make("sampled", g.width(x), (x,))
        if t == "MATCHMASKED": return self.first_match(n, st)
        if t == "CMETHODHARD" and n.get("name") == "inside" and self.tree.shape(n["fromp"][0].get("dtypep")) and len(n.get("pinsp", [])) == 1:   # `v inside {ARRAY}`: equal to one of its elements
            values, x = self.whole(n["fromp"][0], st), self.expr(n["pinsp"][0], st)
            if any(g.width(v) != g.width(x) for v in values): raise Stop(f"{place(n)}: `inside` with an array of another width")
            return self.out(n, functools.reduce(g.either, [g.op("eq", 1, [x, v]) for v in values]))
        if t == "CEXPR": return self.assertion(n)
        if t == "CRESET": return g.const(0, self.width(n))   # --x-initial 0
        raise Stop(f"{place(n)}: {t} is not supported")

    def assertion(self, n):
        """a question that Verilator puts around the assertions: are they on? They are, from the beginning (verilated.h: m_assertOn...), unless the circuit turns them off"""
        text = " ".join(x.get("text", x.get("name", "")) for x in n.get("nodesp", [])); asked = re.findall(r"ASSERT_CTL_\w+", text) or ["ASSERT_CTL_ON"] * ("assertOn()" in text)
        if len(asked) != 1: raise Stop(f"{place(n)}: CEXPR is not supported")
        if self.tree.controlled: raise Stop(f"{place(n)}: an assertion in a circuit that turns them on and off")
        return self.g.const(asked[0] != "ASSERT_CTL_KILL", self.width(n))

    def strange(self, n, what): self.odd.add(f"{place(n)}: {what}"); return self.junk

    def beyond(self, n, what, path, at, last):
        """a part of a vector that seems to start after the last place where it fits, where path is 1"""
        text = f"{place(n)}: {what}"; seen = self.unsure.get(text, None if text in self.odd else []); self.odd.add(text)
        if seen is not None and len(seen) < FEW and at is not None and last >= 0: self.unsure[text] = [*seen, (path, at, last)]
        else: self.unsure.pop(text, None)

    def unknown(self, w): self.g.unknown += 1; return self.g.make("junk", w, (), (self.g.unknown,))

    def bool(self, n, st): return self.g.true(self.expr(n, st))

    def out(self, n, bit): return self.g.extend(bit, self.width(n))

    def check(self, n, w, *nodes):
        for x in nodes:
            if self.g.width(x) != w: raise Stop(f"{place(n)}: {n['type']} on {w} bits with an operand of {self.g.width(x)}")

    def same(self, n, x): self.check(n, self.width(n), x); return x

    def read(self, n, st):
        g = self.g; var = self.variable(n); name, v = self.tree.variables.get(var, (n["name"], {})); s = self.shape(var)
        if s.dims: raise Stop(f"{place(n)}: whole array {name} used as a value")
        if v.get("valuep") and v.get("isParam"): raise Stop(f"{place(n)}: parameter {name} that is not a constant")
        for _, where in self.loops: self.turning[where][0].add(var)
        if var not in st.now:
            self.seen(var)
            if self.logic and var in self.writes: self.elsewhere.add(var)
        elif g.value(st.now[var]) is not None and var not in self.halfway: return st.now[var]
        elif var not in self.halfway and any(self.g.nodes[i][0] == "ref" and self.g.nodes[i][3][0] == var for i in self.g.support(st.now[var], self.clean.setdefault(var, set()))):
            if self.settled and (x := self.settled(var, st.now[var])) is not None: st.now[var] = x
            else: self.halfway.add(var)
        if self.logic and var in self.halfway and var not in self.partly and (id(n) not in self.pieces or id(n) in self.found) and (var not in st.now or self.g.touches(st.now[var], self.own(var), self.touched.setdefault(var, {}))):   # only some of its bits are written
            if id(n) not in self.pieces: self.partly.add(var)
            else: self.read_parts.append((var, *self.found.pop(id(n))))
        return self.value(st, var)

    def mine(self, var):
        """does this node come from the old value of var?"""
        own, memo = self.own(var), self.touched.setdefault(var, {}); return lambda x: self.g.touches(x, own, memo)

    def own(self, var): return lambda i: self.g.nodes[i][0] == "ref" and self.g.nodes[i][3][0] == var   # a leaf that is what var had before the process

    def seen(self, var, k=None):
        """variable var is read; k: which element of it, when it is only one"""
        self.reads.add(var)
        if not isinstance(var, Local): was = self.after.setdefault(var, {}); was.update((v, self.moves) for v, k in self.kinds.items() if v not in was and "=" in k and not isinstance(v, Local))
        if self.logic and not isinstance(var, Local) and (self.moves, self.side, k) not in self.looks.setdefault(var, [])[-1:]: self.looks[var].append((self.moves, self.side, k))

    def between(self, var, others, parts):
        """those of the others that are written with = before `var` is read and again after it, on the same path. parts: a function that gives the elements of one of them that `var`, or its element k, is made of, None for all"""
        def around(puts, b, u): return any(a <= b and together(s, u) for a, s, _ in puts) and any(c > b and together(t, u) for c, t, _ in puts)

        def one(x, k):   # `s[1] = u; s[2] = w;` with a w made of s[1]; `o[0] = s[k][0]; o[1] = s[k][1];` where only s[k + 1] is made of o
            some = parts((var, k), x); return self.puts[x] if some is None else [y for y in self.puts[x] if y[2] in some or some and y[2] is None]
        return {x for x in others if any(around(one(x, k), b, u) for b, u, k in self.looks[var] if around(self.puts[x], b, u))}

    def array(self, n, st, writing=False):
        """(variable, address of the element) of an ARRAYSEL, whatever the number of dimensions"""
        g, index = self.g, []
        while n["type"] == "ARRAYSEL":
            index.append(self.expr(n["bitp"][0], st))
            if writing: self.wraps(n, n["bitp"][0], st)
            n = n["fromp"][0]
        if n["type"] == "SAMPLED": n = n["exprp"][0]
        if n["type"] != "VARREF": raise Stop(f"{place(n)}: element of a {n['type']}")
        var = self.variable(n); s = self.shape(var); index = index[::-1]
        if len(index) != len(s.dims): raise Stop(f"{place(n)}: {n['name']} used with {len(index)} indexes of {len(s.dims)}")
        fixed = [*map(g.value, index)]; self.seen(var, None if None in fixed or any(i >= d for i, d in zip(fixed, s.dims)) else functools.reduce(lambda x, y: x * y[1] + y[0], zip(fixed, s.dims), 0))
        if self.logic and var in self.writes and var not in st.array_now: self.elsewhere.add(var)
        if len(index) == 1: address = self.shorter(index[0], s.dims[0])
        else:
            w = s.words().bit_length() + 1; address = g.const(0, w)
            for i, d in zip(index, s.dims): address = g.op("add", w, [g.op("mul", w, [address, g.const(d, w)]), g.fit(self.shorter(i, d), w)])
            if writing and g.value(address) is None:   # the elements that it may be, when a condition keeps every index inside of its own dimension
                self.reach = 0, 0
                for i, d in zip(index, s.dims):
                    top = g.highest(i); top = d - 1 if top >= d and g.never(g.both(st.path, g.op("ugt", 1, [i, g.const(d - 1, g.width(i))]))) else top
                    self.reach = self.reach[0] * d + g.lowest(i), self.reach[1] * d + top
        if not writing: self.looked(var, (address,), st)
        return var, address

    def looked(self, var, places, st):
        """these elements of an array are read: one, or all of them when the array is used as a whole"""
        g, log = self.g, st.array_now.get(var); self.taken.add(var)
        if var not in self.sooner and (not log or (len(places) > 1 or len(log) < self.shape(var).words()) and not all((k := g.value(a)) is not None and any(g.value(x.address) == k for x in log.touching(g, k)) for a in places)): self.sooner.add(var)
        for _, where in self.loops: self.turning[where][0].add(var)

    def wraps(self, n, index, st):
        """n: an element or a bit that is written, index: its position. Verilator takes only the bits that the array needs, so a write past the end goes to another place; for the standard it does nothing"""
        if not self.tree.folder: return   # the tree of -O0, which is run only to see what it starts (netlist.lost_starts), and has no notes of its own
        g, here, places = self.g, None, self.against.setdefault(standard.CUT, set())
        if place(n) in places and place(n) not in self.unsure or n["loc"] not in standard.cuts(self.tree): return
        if index["type"] == "SEL" and not any(y["type"] in ("CCALL", "EXPRSTMT", "SAMPLED") for y in walk(index)): here = index["fromp"][0]   # those would be run twice
        swung, known = {}, {}   # swung: the same with a sign, `s[j + 1]` after `for (j = i - 1; j >= 0; j--) if (...) break;`. known: the variables that cannot have all their values here: the one that counts the rounds of a loop, or one that an `if` has looked at
        for y in walk(index):
            if y["type"] == "VARREF" and y["loc"] not in known and (s := self.shape(self.variable(y))) and not s.dims and ((v := g.within(st.path, self.expr(y, st))) != (0, ones(s.width)) or s.width > 1 and g.values_of(self.expr(y, st))):
                if s.width > 1 and v[0] < ones(s.width - 1) <= v[1] and (some := g.values_of(x := self.expr(y, st))) and len(some) <= FEW // 2 and (left := [k for k in some if v[0] <= k <= v[1] and (k < 1 << s.width - 1 or not g.never(g.both(st.path, g.op("eq", 1, [x, g.const(k, s.width)]))))]): v = min(left), max(left); some = [k - (k >> s.width - 1 << s.width) for k in left]; swung[y["loc"], s.width] = min(some), max(some)   # -1 says that nothing was found, and an `if` has looked at it
                known[y["loc"]] = v

        cut = {}   # the same for the pieces of a vector: `ds[i]`, that a function has made of a few numbers
        for y in walk(index):
            if y["type"] == "SEL" and y["fromp"][0]["type"] == "VARREF" and (low := g.value(self.expr(y["lsbp"][0], st))) is not None and low + (w := self.width(y)) <= self.width(y["fromp"][0]):
                x = g.extract(self.expr(y["fromp"][0], st), low, w); v = g.within(st.path, x); some = g.values_of(x)
                if some and (left := [k for k in some if v[0] <= k <= v[1]]): v = min(left), max(left)
                if v != (0, ones(w)): cut[y["loc"], w] = v

        def leaf(x, w, signed):
            v = known.get(x["loc"])
            if v and signed and v[0] < 1 << w - 1 <= v[1]: return swung.get((x["loc"], w))
            return v if v is None or not signed or v[1] < 1 << w - 1 else (v[0] - (1 << w), v[1] - (1 << w)) if v[0] >= 1 << w - 1 else None
        leaf.piece = lambda x, w: cut.get((x["loc"], w))   # with its width: of `v[u[3:0]]`, for a v of 5 bits, `u[2:0]` is left at the same place, inside an `if (u[2:0] <= 4)` that Verilator has added
        for w, always in standard.fitting(self.tree, n["loc"], standard.number(index), leaf, (*sorted(known.items()), *sorted(cut.items()), *sorted(swung.items())), standard.outline(self.tree, n)):
            if here and (bits := standard.signed_bits(self.tree, n["loc"])):   # a field with a sign (`m[f.i]`): it has no bits that are cut, and what is less than 0 is not there for the standard
                a = self.expr(here, st) if here["type"] == "VARREF" and bits[0] is not None and bits == (low := standard.number(index["lsbp"][0]), bits[1]) else None
                if a and low + bits[1] <= g.width(a) and g.within(st.path, g.extract(a, low, bits[1]))[1] < 1 << min(w, bits[1] - 1): continue
                places.add(place(n)); return
            if here and not always and standard.number(index["lsbp"][0]) == 0 and standard.intact(self.tree, n["loc"], here):   # Verilator may have simplified what it cuts (`4 + x` is x for an array of 4), and nothing of it is left to look at
                a = self.expr(here, st)
                if g.width(a) <= w or g.never(g.both(st.path, g.true(g.extract(a, w, g.width(a) - w)))) or g.within(st.path, a)[1] < 1 << w: continue
            if here and not always and here["type"] == "VARREF" and (low := standard.number(index["lsbp"][0])) and (many := standard.taken_from(self.tree, n["loc"], low)):
                a = self.expr(here, st); a = g.extract(a, low, min(many, g.width(a) - low))
                if g.width(a) <= w or g.within(st.path, a)[1] < 1 << w: continue
            if index["type"] == "CONST" and self.uncut(n, index, st): return
            if index["type"] == "CONST" and turns.fits(self.tree).get(n["loc"]): return   # a loop inside a function, whose index is already cut: its rounds are counted again in the tree where it is whole
            whole = self.expr(here, st) if here and standard.number(index["lsbp"][0]) == 0 and standard.intact(self.tree, n["loc"], here, True) else self.uncut_sum(n, index, st)
            seen = self.unsure.get(place(n), None if place(n) in places else []) if whole is not None else None
            if seen is not None and len(seen) < FEW:
                self.unsure[place(n)] = [*seen, (st.path, whole, (1 << w) - 1)]
                if here and standard.from_below(self.tree, n["loc"]): self.unsure[place(n)] += [(st.path, self.expr(y, st), ones(self.width(y) - 1)) for y in walk(here) if y["type"] == "VARREF"]   # and none of them is less than 0
            else: self.unsure.pop(place(n), None)
            places.add(place(n)); return

    def uncut_sum(self, n, index, st):
        """the index as the source writes it, on more bits than it can need, when it is a sum of variables and numbers (`q[p + 2]`, that by now is 2 plus some bits of p); None if it is not. What is less than 0 is a number much too large"""
        g, found, named = self.g, {id(x): x for x, *_ in standard.cuts(self.tree)[n["loc"]]}, {}; w = self.tree.wide
        for y in walk(index):
            if y["type"] == "VARREF": named.setdefault(y["name"].split(".")[-1], []).append(y)

        def one(x):
            op = x["type"]
            if op == "CONST": k = standard.number(x); return g.const(k, WHOLE) if k is not None and k < 1 << 31 else None
            y = x["lhsp"][0] if op in ("EXTEND", "EXTENDS") else x
            if y["type"] == "VARREF":
                ys = named.get(y["name"].split(".")[-1], []); s = self.shape(self.variable(ys[0])) if len(ys) == 1 else None
                if s is None or s.width > 32 or s.dims: return None
                a = self.expr(ys[0], st); minus = op == "EXTENDS" or op == "VARREF" and w.struct(w.at.get(y.get("dtypep"), {})).get("signed")
                return g.concat([g.op("repl", WHOLE - s.width, [g.extract(a, s.width - 1, 1)]), a]) if minus else g.extend(a, WHOLE)
            if op in ("EXTEND", "EXTENDS"): return one(y) if op == "EXTEND" else None   # with a sign: a sum of 8 bits that is 200 is less than 0
            if op not in ("ADD", "MUL", "MULS"): return None
            a, b = one(x["lhsp"][0]), one(x["rhsp"][0])
            if None in (a, b) or op != "ADD" and not any((k := g.value(y)) is not None and k < 1 << 12 for y in (a, b)): return None
            return g.op("add" if op == "ADD" else "mul", WHOLE, [a, b])
        return one(*found.values()) if len(found) == 1 else None

    def uncut(self, n, index, st):
        """the index is a number that Verilator has already cut, and the source writes a variable there (`n = 0; for (...) begin up[n] = ~w[l]; n = 2 * n + 1 + w[l]; end`): what that is worth here has not lost any bit"""
        cut, w = [x for x, *_ in standard.cuts(self.tree)[n["loc"]]], self.tree.wide; k = standard.number(index)
        for x in cut:   # `v[3'(i)]` with an i that has a sign: the cast keeps it, and 3'(4) is -4
            if x["type"] == "SEL" and x["loc"] in w.casts and w.struct(w.at.get(x["fromp"][0].get("dtypep"), {})).get("signed") and k >> standard.width(w, x) - 1 & 1: return False
        whole = [x["fromp"][0] if x["type"] == "SEL" and standard.number(x["lsbp"][0]) == 0 else x for x in cut]; names = {x["name"].split(".")[-1] if x["type"] == "VARREF" else None for x in whole}
        if len(names) != 1 or None in names: return False
        if (name := names.pop()) not in self.called: like = re.compile(rf"(?:.*(?:\.|__))?{re.escape(name)}(?:_\d+)?"); self.called[name] = [v for v, (full, _) in self.tree.variables.items() if like.fullmatch(full)]
        there = [self.g.value(st.now[v]) for v in self.called[name] if v in st.now]; return bool(there) and all(x == standard.number(index) for x in there)

    def turned(self, n, st):
        """the row and the bit are both in the position, and together they need more bits than it has: it starts again from 0"""
        g, places = self.g, self.against.setdefault(standard.AROUND, set()); k, w, sides = n["lsbp"][0], self.width(n["lsbp"][0]), []
        if place(n) in places or any(y["type"] in ("CCALL", "EXPRSTMT", "SAMPLED") for y in walk(k)): return
        todo = [k]
        while todo:
            x = todo.pop()
            if x["type"] == "EXTEND" and x["lhsp"][0]["type"] == "ADD": x = x["lhsp"][0]; w = min(w, self.width(x))   # a field at a fixed place, `v[r][i].d`: the position is cut before it
            if x["type"] == "ADD": todo += x["lhsp"], x["rhsp"]; todo[-2:] = [y[0] for y in todo[-2:]]
            else: sides.append(self.expr(x, st))
        if sum(map(g.highest, sides)) >> w == 0: return
        whole = functools.reduce(lambda x, y: g.op("add", w + 4, [x, y]), [g.fit(x, w + 4) for x in sides])   # two at a time: an addition of the graph has two sides
        if g.within(st.path, whole)[1] >> w and not g.never(g.both(st.path, g.true(g.extract(whole, w, 4)))): places.add(place(n))

    def middle(self, n, st, what):
        """as `outside`, for an index that is not the last one (`v[r][j].v = 1`, `v[r][j][0]`): the position of n has in it the one of each of them, that has its own place"""
        fields, g, places = standard.fields(self.tree), self.g, self.against.setdefault(standard.INNER[what], set())
        if id(n) not in self.inside:
            todo, found = [n["lsbp"][0]], []
            while todo:
                x = todo.pop()
                if x["type"] == "ADD" or x["type"] == "EXTEND" and x["lhsp"][0]["type"] == "ADD": todo += [x[k][0] for k in ("lhsp", "rhsp") if x.get(k)]   # Verilator gives the whole sum the place of the last index
                elif x["loc"] != n["loc"] and x["loc"] in fields and x["type"] != "CONST": found.append(x)
                elif x["type"] == "EXTEND": todo += x["lhsp"]
            self.inside[id(n)] = [x for x in found if not any(y["type"] in ("CCALL", "EXPRSTMT", "SAMPLED") for y in walk(x))]
        for x in self.inside[id(n)]:
            if place(n) in places: return
            k = x
            while k["type"] in ("SEL", "EXTEND"): k = k["fromp" if k["type"] == "SEL" else "lhsp"][0]
            each = standard.number(k["lhsp"][0]) or 1 if k["type"] in ("MUL", "MULS") else 1 << (standard.number(k["rhsp"][0]) or 0) if k["type"] == "SHIFTL" else 1
            if not (mine := [whole - many for whole, many, _ in fields[x["loc"]] if each % whole]): continue   # the row that it is in: Verilator may give it the place of the index after it
            last = max(mine); at = self.expr(x, st)
            if g.highest(at) > last and g.within(here := self.here(st) if what == "read" else st.path, at)[1] > last and not g.never(g.both(here, g.op("ugt", 1, [at, g.const(last, g.width(at))]))): places.add(place(n))

    def outside(self, n, at, st, what):
        """n: bits that are written, or read (what), at: their position in the variable, or in the element of an array. Verilator, and this circuit, look only at the end of that, not at the end of the field.
        Gives back (first bit, end) of what holds them, if they are proven to stay inside of it"""
        if not self.tree.folder: return
        if what == "write" and n["loc"] in standard.rows(self.tree): self.turned(n, st)
        if standard.fields(self.tree): self.middle(n, st, what)
        if n["loc"] not in standard.fields(self.tree): return
        g, places = self.g, self.against.setdefault(standard.INNER[what], set())
        if place(n) in places: return
        k = n["lsbp"][0]; found = standard.fields(self.tree)[n["loc"]]
        if len({b for *_, b in found}) > 1:   # the copies of a `generate` have the same place: this one is the one that starts where this sum starts
            if k["type"] == "CONST": found = [] if any(b is not None and b <= g.value(at) <= b + whole - many for whole, many, b in found) else found
            else: start = standard.number(k["lhsp"][0]) if k["type"] == "ADD" else 0; found = [x for x in found if x[2] in (None, start)] or found
        inside = None
        for whole, many, base in found:
            k, low, w = n["lsbp"][0], at, g.width(at)
            if base is None:   # where the field starts is a part of the sum
                if k["type"] == "ADD" and not any(y["type"] in ("CCALL", "EXPRSTMT", "SAMPLED") for y in walk(k)): low = self.expr(k["rhsp"][0], st); base, w = 0, g.width(low)
                elif g.value(at) is not None: continue
                elif k["type"] in ("EXTEND", "VARREF"): base = 0   # the row is the first one: Verilator has taken away the sum with 0
                else: places.add(place(n)); return
            if (self.width(n) != many or n["fromp"][0]["type"] in ("SHIFTL", "ADD", "SUB", "MUL")) and g.value(at) is not None and g.value(at) < base: continue   # not the field, but the bits of an index of it: Verilator gives them the same place
            last = base + whole - many; bad = g.const(0, 1)
            if base and g.lowest(low) < base: bad = g.op("ult", 1, [low, g.const(base, w)]) if base >> w == 0 else g.const(1, 1)
            if g.highest(low) > last: bad = g.either(bad, g.op("ugt", 1, [low, g.const(last, w)]))
            here = self.here(st) if what == "read" else st.path; ends = g.within(here, low)
            if not (base <= ends[0] and ends[1] <= last or g.never(g.both(here, bad))): places.add(place(n)); return
            if low == at and len(found) == 1: inside = base, base + whole
        return inside

    def shorter(self, i, size):
        """an index without the zeros that a wider type puts in front"""
        op, w, args, numbers = self.g.nodes[i]
        if op == "const": return self.g.const(numbers[0], max(numbers[0], size).bit_length())
        if op == "concat" and self.g.value(args[0]) == 0: return self.g.extract(i, 0, w - self.g.width(args[0]))
        return i

    def select(self, n, st):
        g, w = self.g, n.get("widthConst") or self.width(n); low = self.expr(n["lsbp"][0], st)
        (self.pieces.add if g.value(low) is not None or self.has_written(n["fromp"][0], g.lowest(low), g.highest(low) + w, st) else self.pieces.discard)(id(n["fromp"][0]))   # the index of a loop is a constant too
        if (part := self.read_part(n["fromp"][0], low, w, st)) is not None:
            self.outside(n, low, st, "read")
            if not self.tree.folder: self.risks.append((n, "sel", low, w, self.shape(self.variable(n["fromp"][0])).width, self.here(st)))
            return part
        if self.settled and g.value(low) is not None and n["fromp"][0]["type"] == "VARREF" and (var := self.variable(n["fromp"][0])) in st.now: self.settle_part(st, var, g.value(low), w)
        a, wa, inside = None, 0, n["fromp"][0]
        while inside["type"] == "ARRAYSEL": inside = inside["fromp"][0]
        if g.value(low) is not None and inside is not n["fromp"][0] and inside["type"] == "VARREF" and self.variable(inside) in st.array_now and (wa := self.shape(self.variable(inside)).width) >= ROW and g.value(low) + w <= wa:
            var, address = self.array(n["fromp"][0], st)
            if g.value(address) is None or g.value(address) >= self.shape(var).words(): a = self.element(st, var, address)
            else:   # a lane of a wide element that this process is still writing
                part = self.element_part(st, var, address, g.value(low), w); self.outside(n, low, st, "read")
                if not self.tree.folder: self.risks.append((n, "sel", low, w, wa, self.here(st)))
                return part
        a = self.expr(n["fromp"][0], st) if a is None else a; wa = g.width(a); self.outside(n, low, st, "read")
        if not self.tree.folder: self.risks.append((n, "sel", low, w, wa, self.here(st)))
        if g.value(low) is not None:   # `t.v[9:5]` with only 3 of them: with more than 64 bits the C++ gives all ones, also for the bits that are there (VL_SEL_WWII)
            beyond = g.value(low) + w > wa and g.value(self.here(st)) != 0 and self.strange(n, "bits that are read past the end of a vector")   # with less, V3Const.cpp may take them from what the vector has been cut from. here is 0: `k < 14 && !r[13 - k]` in the last round of a loop
            return g.extract(a, g.value(low), w) if not beyond else self.unknown(w) if wa > 64 else g.extract(g.concat([self.unknown(w), a]), g.value(low), w)
        beyond = g.highest(low) + w > wa and not (wa >= w and (g.never(g.op("ugt", 1, [low, g.const(wa - w, g.width(low))])) or g.within(self.here(st), low)[1] <= wa - w)) and self.strange(n, "bits that may be read past the end of a vector")
        if beyond and wa > 64: return g.mux(g.op("ugt", 1, [low, g.const(wa - w, g.width(low))]), self.unknown(w), g.extract_at(a, low, w)) if wa >= w else self.unknown(w)   # here too all ones, and not only for the bits that are not there
        wide = g.concat([self.unknown(w), a]) if beyond else g.fit(a, max(w, wa))
        r = g.extract_at(wide, low, w)
        return g.mux(g.op("ult", 1, [low, g.const(wa, g.width(low))]), r, self.unknown(w)) if beyond and g.highest(low) > wa else r   # further on nothing of `a` is left

    def read_part(self, n, low, w, st):
        """w bits from `low` up of a large vector that this process is still writing, without making the whole of it. None if `read` has something to say, about its old value"""
        g = self.g; k, wide = g.value(low), 0
        if n["type"] != "VARREF" or not isinstance(st.now, Values) or not st.now.large(var := self.variable(n)) or g.highest(low) + w > (wide := self.shape(var).width): return None
        spots = g.spots(low, w, wide, True) if k is None else None   # one of a few places
        if k is None and (spots is None or len(spots) > FEW) or var not in self.halfway and st.now.own(var, self.mine(var)): return None
        for _, where in self.loops: self.turning[where][0].add(var)
        return st.now.part(var, k, w) if k is not None else functools.reduce(lambda r, x: g.mux(x[1], st.now.part(var, x[0], w), r), spots, g.const(0, w))

    def has_written(self, n, low, end, st):
        """the process has already written the bits of the variable n from `low` to `end`: `rq[2][p]`, when it has written only rq[2]"""
        g = self.g; var = self.variable(n) if n["type"] == "VARREF" else None
        if var is None or var not in st.now or not low < end <= self.shape(var).width: return False
        if var not in self.halfway and isinstance(st.now, Values) and st.now.large(var) and not st.now.own(var, self.mine(var)): return True   # nothing of it is what it was before: nobody asks for `found`
        part = st.now.part(var, low, end - low) if isinstance(st.now, Values) and st.now.large(var) else g.extract(st.now[var], low, end - low); found = not g.touches(part, self.own(var), self.touched.setdefault(var, {}))
        if found: self.found[id(n)] = (low, part)
        return found

    def here(self, st):
        """the path of a process, with the conditions of the `?:`, `&&` and `||` that lead to the expression that is worked out: `i < 6 ? f[i] : 0`"""
        way, x = [], self.given
        while x is not None and st.path not in x.path: way.append(x); x = x.before
        path = st.path if x is None else x.path[st.path]
        for x in reversed(way): path = x.path[st.path] = self.g.both(path, x.when)
        return path

    def settle_part(self, st, var, low, w):
        """the same as `read` does for a whole variable, for the bits that are read: the others may still have to be written"""
        g, now = self.g, st.now[var]; w = min(w, g.width(now) - low)
        if w <= 0 or low == 0 and w == g.width(now) or g.value(now) is not None: return
        part = g.extract(now, low, w); mine = self.own(var)
        if not mine(part) and g.touches(part, mine, self.touched.setdefault(var, {})) and (x := self.settled(var, part, low)) is not None: st.now[var] = g.insert(now, x, low)

    def first_match(self, n, st):
        """number of the first pair (mask, bits) of a constant table with value & mask == bits (AstMatchMasked::fold); the last one always matches"""
        g, a = self.g, self.expr(n["lhsp"][0], st); w = g.width(a); size = (w + 31) // 32 * 32; out = self.width(n)
        table = number(self.tree.variables[n["matchp"][0]["varScopep"]][1]["valuep"][0]); pairs = []
        while not pairs or pairs[-1] != (0, 0): pairs.append((table & ones(w), table >> size & ones(w))); table >>= 2 * size
        r = g.const(len(pairs) - 1, out)
        for k in range(len(pairs) - 2, -1, -1): r = g.mux(g.op("eq", 1, [g.op("and", w, [a, g.const(pairs[k][0], w)]), g.const(pairs[k][1], w)]), g.const(k, out), r)
        return r

    def power(self, n, st):
        """VL_POW and VL_POWSS of Verilator; the name says which of the two operands is signed: base, exponent"""
        g, w = self.g, self.width(n); a, b = self.expr(n["lhsp"][0], st), self.expr(n["rhsp"][0], st); wb = g.width(b)
        self.check(n, w, a)
        if n["type"] in ("POWUS", "POWSS") and not self.tree.folder: self.risks.append((n, "power", a, b, 0, st.path))
        r, square = g.const(1, w), a
        for i in range(wb):   # square and multiply, one step for every bit of the exponent
            r = g.mux(g.extract(b, i, 1), g.op("mul", w, [r, square]), r)
            if i < wb - 1 and g.value(g.extract(b, i + 1, wb - i - 1)) != 0: square = g.op("mul", w, [square, square])
        if n["type"] not in ("POWUS", "POWSS"): return r
        negative = g.extract(b, wb - 1, 1)
        if g.value(negative) == 0: return r
        if w > 64: raise Stop(f"{place(n)}: power on {w} bits with an exponent that may be negative")
        one, all_ones = g.const(1, w), g.const(ones(w), w); is_one = g.op("eq", 1, [a, one]); below = g.mux(is_one, one, g.const(0, w))
        if n["type"] == "POWSS": below = g.mux(is_one, one, g.mux(g.op("eq", 1, [a, all_ones]), g.mux(g.extract(b, 0, 1), all_ones, one), g.const(0, w)))
        return g.mux(negative, below, r)

    # ---------- statements
    def block(self, stmts, st):
        """the state after the statements, or None if every path has jumped away"""
        for s in stmts:
            st = self.statement(s, st)
            if st is None: return None
        return st

    def statement(self, n, st):
        t, g = n["type"], self.g
        self.steps += 1
        if self.steps > MAX_STEPS: raise Stop(f"{place(n)}: more than {MAX_STEPS} steps in one process: a loop whose number of rounds is not constant, or loops with too many rounds")
        if t in ("ASSIGN", "ASSIGNW", "ASSIGNDLY"):
            s = self.tree.shape(n["lhsp"][0].get("dtypep"))
            if s and s.dims: self.assign_whole(n["lhsp"][0], self.whole(n["rhsp"][0], st), st, t == "ASSIGNDLY"); return st
            self.assign(n["lhsp"][0], self.expr(n["rhsp"][0], st), st, t == "ASSIGNDLY")
            return st
        if t == "IF":
            c = self.bool(n["condp"][0], st)
            if self.frames and g.value(c) is None and g.never(g.both(st.path, c)): c = g.const(0, 1)   # where a function that calls itself ends
            elif self.frames and g.value(c) is None and g.never(g.both(st.path, g.invert(c))): c = g.const(1, 1)
            known = self.decided(st.path, c) if g.value(c) is None and self.jumps(n) else None; c = c if known is None else g.const(known, 1)
            jump = f"{place(n)}: a jump (return, break, continue, disable) from inside an `if` that goes on for the other paths: the pass `dfg` of Verilator 5.054 gives it the wrong value"
            if g.value(c) == 0 and n.get("isBoundsCheck"):   # nothing is written because it starts below 0 (`v[j +: 2]` with j = 1 and a `logic [6:2] v`), but its last bits would be inside
                for x in (y for z in n.get("thensp", []) for y in walk(z) if y["type"] == "SEL" and y["loc"] == n["loc"] and (y.get("widthConst") or 1) > 1):
                    k = g.value(self.expr(x["lsbp"][0], st))
                    if k is not None and k + x["widthConst"] > 1 << self.width(x["lsbp"][0]): self.against.setdefault(standard.PARTLY, set()).add(place(x))
            if g.value(c) is not None:
                if n["condp"][0]["type"] != "CONST" and self.jumps(n) and (known != 1 or self.jumps({"addr": (n["addr"], "else"), "type": "BEGIN", "stmtsp": n.get("elsesp", [])})): self.jumped.add(jump)   # the pass `dfg` does not know yet that only one path is possible, or none
                return self.block(n.get("thensp" if g.value(c) else "elsesp", []), st)
            path = st.path
            here = self.side; self.sides += 1; which = self.sides; self.side = *here, (which, 1); a = self.block(n.get("thensp", []), st.copy(g.both(path, c)))
            self.side = *here, (which, 0); b = self.block(n.get("elsesp", []), st.copy(g.both(path, g.invert(c)))); self.side = here
            if a is None or b is None: return a or b
            whole = a.path == g.both(path, c) and b.path == g.both(path, g.invert(c))   # nobody has jumped away
            if not whole: self.jumped.add(jump)
            return self.merge(c, a, b, path if whole else g.either(a.path, b.path))
        if t in SILENT: return st
        if t == "JUMPBLOCK": return self.leave(self.label(n["addr"]), st.path, lambda: self.block(n["stmtsp"], st))
        if t == "JUMPGO": self.exits[self.label(n["blockp"])].append(st); return None
        if t == "LOOP":
            def rounds():
                s, count, end = st, 0, self.exits[self.label(n["addr"])]
                while s is not None:
                    s = self.block(n["stmtsp"], s); count += 1
                    if count > MAX_OPEN and len(end) > MAX_OPEN: raise Stop(f"{place(n)}: a loop whose number of rounds is not constant")
            self.loops.append((self.label(n["addr"]), n["loc"])); self.turning.setdefault(n["loc"], (set(), set()))
            r = self.leave(self.loops[-1][0], st.path, rounds); self.loops.pop()
            return r
        if t == "LOOPTEST":
            c = self.bool(n["condp"][0], st); v = 0 if g.value(c) is None and g.never(g.both(st.path, c)) else g.value(c)   # the last round of a loop that counts up to a small number
            if v: return st
            if v == 0: self.exits[self.loops[-1][0]].append(st); return None
            self.exits[self.loops[-1][0]].append(st.copy(g.both(st.path, g.invert(c))))
            st.path = g.both(st.path, c); return st
        if t == "STMTEXPR" and n["exprp"][0]["type"] == "CCALL": return self.call(n["exprp"][0], st)
        if t == "STMTEXPR": self.expr(n["exprp"][0], st); return st
        raise Stop(f"{place(n)}: {t} is not supported")

    def jumps(self, n):
        """an `if` has a jump out of itself"""
        if n["addr"] not in self.leaving:
            inside = [*walk(n)]; blocks = {x["addr"] for x in inside if x["type"] in ("JUMPBLOCK", "LOOP")}
            self.leaving[n["addr"]] = any(x["type"] == "JUMPGO" and x["blockp"] not in blocks for x in inside)
        return self.leaving[n["addr"]]

    def call(self, n, st):
        """a function that stays a function in the C++ (it calls itself, or the source asks for it): its arguments and variables get a new name at every call"""
        f = self.tree.at[n["funcp"]]; given, taken = n.get("argsp", []), f.get("argsp", [])
        if f["type"] != "CFUNC" or len(given) != len(taken): raise Stop(f"{place(n)}: call of a function that is not in the circuit")
        if len(self.frames) >= MAX_DEPTH: raise Stop(f"{place(n)}: functions inside functions without a constant end")
        self.calls += 1; frame = {}
        for x in (*taken, *f.get("varsp", []), *local_variables(f.get("stmtsp", []))): frame[x["addr"]] = Local(f"{x['name']}@{self.calls}", x["dtypep"])
        if any(x["addr"] in old for old in self.frames for x in taken if x.get("direction") in ("OUTPUT", "INOUT") and not x["name"].endswith("__Vfuncrtn")): self.strange(n, "an output of a task that calls itself: with -O0 all its calls share one variable")
        for x, a in zip(taken, given):
            v = frame[x["addr"]]
            if self.shape(v).dims: raise Stop(f"{place(n)}: array given to a function")
            if x.get("direction") in ("REF", "CONSTREF"): raise Stop(f"{place(n)}: `ref` argument of a function that stays a function (it calls itself, or it has `no_inline_task`)")
            if x.get("direction") in ("INPUT", "INOUT"): st.now[v] = g_fit(self.g, self.expr(a, st), self.shape(v).width, n)
        self.frames.append(frame); st = self.block(f.get("stmtsp", []), st); inside = self.frames.pop()
        if st is None: raise Stop(f"{place(n)}: jump out of a function")
        for x, a in zip(taken, given):
            if x.get("direction") in ("OUTPUT", "INOUT"): self.assign(a, self.value(st, inside[x["addr"]]), st, False)
        for v in inside.values(): st.now.pop(v, None); st.array_now.pop(v, None); self.writes.pop(v, None); self.kinds.pop(v, None)
        return st

    # ---------- whole arrays
    def whole(self, n, st):
        """value of an expression that is an array: the list of its elements"""
        t, g, s = n["type"], self.g, self.tree.shape(n.get("dtypep"))
        if s is None or not s.dims or s.words() > MAX_WHOLE: raise Stop(f"{place(n)}: whole array {n.get('name', t)} used as a value")
        if t == "CRESET": return [g.const(0, s.width)] * s.words()   # --x-initial 0
        if t == "VARREF" or t == "ARRAYSEL" and self.fixed(n):
            var, places = self.places(n); self.looked(var, places, st)
            if self.logic and var in self.writes and var not in st.array_now: self.elsewhere.add(var)
            return [self.element(st, var, a) for a in places]
        if t in ("CONSARRAY", "INITARRAY"):   # `'{default: '0}`: Verilator writes the elements one by one only in an array that is not large
            each = s.words() // s.dims[0]; rest = (n.get("defaultp") or [None])[0]; given = {x.get("index", 0): x["valuep"][0] for x in n.get("itemsp", n.get("initsp", []))}; made = {}

            def part(x):
                if x is None: raise Stop(f"{place(n)}: an array whose elements are not all given")
                if x["addr"] not in made: made[x["addr"]] = self.whole(x, st) if (y := self.tree.shape(x.get("dtypep"))) and y.dims else [g.extend(self.expr(x, st), s.width)]
                if len(made[x["addr"]]) != each: raise Stop(f"{place(n)}: arrays of different shapes")
                return made[x["addr"]]
            return [y for k in range(s.dims[0]) for y in part(given.get(k, rest))]
        raise Stop(f"{place(n)}: array made by a {t}")

    def fixed(self, n):
        """a row of an array that is always the same one (`m[1]` of a `logic [7:0] m [2][1024]`)"""
        while n["type"] == "ARRAYSEL" and number(n["bitp"][0]) is not None: n = n["fromp"][0]
        return n["type"] == "VARREF"

    def places(self, n):
        """(variable, address of every element) of a whole array, or of a row of it that is always the same one"""
        rows = []
        while n["type"] == "ARRAYSEL" and (k := number(n["bitp"][0])) is not None: rows.append(k); n = n["fromp"][0]
        if n["type"] != "VARREF": raise Stop(f"{place(n)}: whole array written through a {n['type']}")
        var = self.variable(n); s = self.shape(var); words = s.words(); self.seen(var); first, many = 0, words
        for k, d in zip(reversed(rows), s.dims):
            if k >= d: raise Stop(f"{place(n)}: a row past the end of an array")
            many //= d; first += k * many
        return var, [self.g.const(k, words.bit_length() + 1) for k in range(first, first + many)]

    def assign_whole(self, n, values, st, later):
        g, (var, places) = self.g, self.places(n); s = self.shape(var)
        if len(values) != len(places) or any(g.width(x) != s.width for x in values): raise Stop(f"{place(n)}: arrays of different shapes")
        log = st.array_later if later else st.array_now
        if later: self.unordered.add(var)
        elif var in st.array_now and (len(places) == s.words() or {g.value(x.address) for x in st.array_now[var]} & {None, *map(g.value, places)}): self.rewritten.add(var)
        for _, where in self.loops if later else (): self.turning[where][1].add(var)
        self.lanes.setdefault(var, set()).add((0, s.width))
        for a, x in zip(places, values):
            self.note(var, g.value(a) * s.width, s.width, later)
            log[var] = log.get(var, NOTHING).add(Write(st.path, a, 0, x))
        if not later: st.bound |= {var}

    def label(self, addr): return len(self.frames), addr   # a function may be running more than once

    def leave(self, label, path, run):
        """runs a block that some paths leave before the end, then joins them all"""
        outer = sum(map(len, self.exits.values())); self.exits[label] = []
        last = run(); ends = self.exits.pop(label) + ([last] if last else [])
        if not ends: return None
        if sum(map(len, self.exits.values())) != outer:
            if len(ends) > 1: self.jumped.add("a jump out of two blocks, or a `continue` with a `return`: the pass `dfg` of Verilator 5.054 may give it the wrong value")
            path = ends[0].path
            for e in ends[1:]: path = self.g.either(path, e.path)
        if len(ends) > FEW:   # a loop with a `break`: two by two, because what the first ones have in common is much more than what the first and the last one have
            while len(ends) > 1: ends = [self.merge(a.path, a, b, self.g.either(a.path, b.path)) for a, b in zip(ends[::2], ends[1::2])] + ends[len(ends) & ~1:]
        out = ends[-1]
        for k in reversed(range(len(ends) - 1)): e = ends[k]; out = self.merge(e.path, e, out, self.g.either(e.path, out.path) if k else path)   # what is joined so far is worth only on its own paths
        out.path = path
        return out

    def merge(self, c, a, b, path):
        """one state for two paths: a if c, otherwise b"""
        s, g = State(path, self.g), self.g; s.bound = a.bound & b.bound; self.lost |= a.bound ^ b.bound
        for name in ("now", "later"):
            x, y, z = getattr(a, name), getattr(b, name), getattr(s, name)
            for v in dict.fromkeys([*x, *y]):
                if isinstance(v, Local) and not (v in x and v in y): continue   # it has no value here: reading it stops the translation
                old = None if v in x and v in y else self.before(v, name == "later")
                if found := x.joined(c, y, v, old, self.mine(v)): z.take(v, found)
                else: z[v] = g.mux(c, x.get(v, old), y.get(v, old))
        for name in ("array_now", "array_later"):
            x, y, z = getattr(a, name), getattr(b, name), getattr(s, name)
            for v in {**x, **y}:
                p, q = x.get(v, NOTHING), y.get(v, NOTHING); k = p.common(q)
                z[v] = self.joined(c, v, p.upto(k), (p[k:], a.path), (q[k:], b.path), path) or self.queued(p, q, k, b.path)
        return s

    def queued(self, p, q, k, path):
        """log p and then what q has after its first k writes, that p has too. The two exclude each other, so the order between them does not matter; but a write that was made before
        the paths parted may be in both without being among those k, because p has others before it: here it is made again, only for the path of q"""
        both = {y for x in p[k:] for y in x.roots}
        return p + (Write(self.g.both(x.cond, path), x.address, x.low, x.data, x.roots) if x.roots & both else x for x in q[k:]) if k < len(q) else p

    def joined(self, c, v, log, one, other, path):
        """`log` and then what two paths write, when both only write at constant positions, whole elements or parts of them: the bits that both have written become one write, that surely happens"""
        g, found = self.g, []
        for tail, way in (one, other):
            rows, roots, places = {}, {}, {}
            for x in tail:
                a = g.value(x.address)
                if a is None: return None
                row, w = rows.setdefault(a, Row.empty(self.shape(v).width)), g.width(x.data)
                if self.surely(x.cond, way): row.put(g, x.low, w, x.data)
                else:   # an `if` inside this path writes over bits that already have a value: they keep it when it does not happen
                    here = [z for z in abreast(g, row.among(x.low, x.low + w), [(x.low, w, x.data)]) if z[3] is not None]
                    if any(z[2] is None for z in here): return None
                    for low, n, old, new in here: row.put(g, low, n, g.mux(x.cond, new, old))
                roots[a] = roots.get(a, frozenset()) | x.roots; places[a] = x.address
            found.append((rows, roots, places))
        (x, m, here), (y, n, there) = found
        if not x.keys() & y.keys(): return None
        def write(a, low, p, q): return Write(path, here[a], low, g.mux(c, p, q), m[a] | n[a]) if None not in (p, q) else Write(one[1], here[a], low, p, m[a]) if q is None else Write(other[1], there[a], low, q, n[a])
        return log + [write(a, low, p, q) for a in dict.fromkeys([*x, *y]) for low, _, p, q in abreast(g, [*x.get(a, ())], [*y.get(a, ())])]

    def note(self, var, low, w, later):
        self.moves += 1
        if not later: s = self.shape(var); self.puts.setdefault(var, []).append((self.moves, self.side, low // s.width if s.dims and low // s.width == (low + w - 1) // s.width else None))
        self.writes.setdefault(var, set()).add((low, w)); self.kinds.setdefault(var, set()).add("<=" if later else "=")

    def assign(self, n, value, st, later):
        t, g = n["type"], self.g
        low, w, at, inside = 0, g.width(value), None, None   # at: the position in the variable or in the element, when it is only a part. Verilator joins a part of a part
        if t == "SEL": at = self.expr(n["lsbp"][0], st); self.wraps(n, n["lsbp"][0], st); inside = self.outside(n, at, st, "write"); n = n["fromp"][0]; t = n["type"]
        if t == "VARREF":
            var = self.variable(n); s = self.shape(var)
            if not later and var in st.now: self.rewritten.add(var)
            if s.dims: raise Stop(f"{place(n)}: whole array {n['name']} written at once")
            values = st.later if later else st.now; k = g.value(at) if at is not None else None; waits = k is not None and k + g.width(value) <= s.width and isinstance(values, Values)
            spots = g.spots(at, w, s.width, True) if k is None and at is not None and isinstance(values, Values) and s.width >= WIDE else None   # one of a few places, as a bank that changes: only those are looked at
            old = values.below(var) if (waits or spots) and var in values else values.get(var)
            if old is not None and later and spots:
                if any(values.part(var, p, min(w, s.width - p)) != g.extract(self.before(var, later), p, min(w, s.width - p)) for p, _ in spots): self.rewritten_later.add(var)
            elif old is not None and later:
                first, end = (g.lowest(at), min(g.highest(at) + g.width(value), s.width)) if at is not None else (0, s.width)   # a position that changes may be any of them
                here = values.part(var, k, g.width(value)) if waits else None
                if first < end and var not in self.rewritten_later and not g.untouched(st.path, g.extract(old, first, end - first) if here is None else here, g.extract(self.before(var, later), first, end - first)): self.rewritten_later.add(var)
            if old is None: old = self.before(var, later) if at is not None or not isinstance(var, Local) else value
            if at is None: new, known = value, True
            elif waits: low, known = k, True; values.put(var, old, k, g.width(value), value, self.mine(var))
            elif spots:
                low, known, mine = 0, False, self.mine(var)
                for p, c in spots: n_ = min(w, s.width - p); values.put(var, old, p, n_, g.mux(c, g.extract(value, 0, n_), values.part(var, p, n_) if var in values else g.extract(old, p, n_)), mine)
            else: new, low, known = g.insert_at(old, value, at), g.value(at) or 0, g.value(at) is not None
            if at is None and w > s.width: raise Stop(f"{place(n)}: {w} bits written on {s.width}")
            if at is None and w < s.width: new, w = g.extend(new, s.width), s.width   # Verilator leaves it so for {<<{x}} = narrower
            if not inside and self.furthest(at, s.width - g.width(value), st.path) + g.width(value) > s.width: self.beyond(n, "bits that may be written past the end of a vector" + (", also past its last word, where Verilator writes over its other variables" if s.width > 64 and self.furthest(at, s.width - g.width(value), st.path) + g.width(value) > (s.width + 31) // 32 * 32 else ""), st.path, at, s.width - g.width(value))
            first, last = (low, low + w) if known else (g.within(st.path, at)[0], g.within(st.path, at)[1] + g.width(value)) if var in self.common else (self.g.lowest(at), self.furthest(at, s.width - g.width(value), st.path) + g.width(value))
            if inside and not known: first, last = max(first, inside[0]), min(last, inside[1])   # one row of a table for each process
            every, r = (0, low) if known else self.g.steady(at); self.strides.setdefault(var, set()).add((every, r, w))
            if self.logic and var in self.common and not known and w < every and last - first <= MAX_COLUMN:   # a column of a table: the bits in between may belong to other processes
                for x in range(first + (r - first) % every, min(last, s.width), every): self.note(var, x, min(w, s.width - x), later)
            elif spots and var in self.common:   # `x[i][bank][j]`: the same for the bits between one bank and the other
                for x, y in ((max(p, first), min(p + w, last, s.width)) for p, _ in spots):
                    if x < y: self.note(var, x, y - x, later)
            elif first < s.width: self.note(var, first, min(last, s.width) - first, later)
            if not waits and not spots: values[var] = new
            if not later: st.bound |= {var}
            for _, where in self.loops if later else (): self.turning[where][1].add(var)
        elif t == "ARRAYSEL":
            var, address = self.array(n, st, True); s = self.shape(var); v = g.value(address)
            if v is not None and v >= s.words(): return
            fixed = at is None or g.value(at) is not None; start = g.value(at) if fixed and at is not None else 0; size = min(w, s.width - start) if fixed and at is not None else s.width   # the bits of the element
            few = not fixed and (v is not None and s.width >= ROW or var in self.common) and g.spots(at, w, s.width, True) or ()   # one of a few places of the element, as the lane that a switch chooses: only those are written, each one with its condition
            for start, size in [(p, min(w, s.width - p)) for p, _ in few] or [(start, size)] * (size > 0):
                self.lanes.setdefault(var, set()).add((start, size)); split = v is None and size < s.width and self.logic and s.words() <= MAX_LANES
                first, last = g.within(st.path, address) if v is None and var in self.common else (g.lowest(address), g.highest(address)); last = min(last + 1, s.words())
                if v is None and len(s.dims) > 1: first, last = max(first, self.reach[0]), min(last, self.reach[1] + 1)
                for k in range(first, last) if split else (v,) if v is not None or first < last else (): self.note(var, *((k * s.width + start, size) if k is not None else (first * s.width, (last - first) * s.width)), later)   # for a latch or a wire the other bits of each element may belong to other processes
            log = st.array_later if later else st.array_now
            if not later: st.bound |= {var}
            seen = self.spots.setdefault(var, set())
            if not later and var in log and var not in self.rewritten and (v is None or v in seen or None in seen) and log[var].named(g, v): self.rewritten.add(var)
            if not later: seen.add(v)
            if later and var not in self.rewritten_later and var in log and log[var].named(g, v): self.rewritten_later.add(var)
            if later and self.loops: self.unordered.add(var)
            for _, where in self.loops if later and v is not None and all(x["bitp"][0]["type"] == "CONST" for x in walk(n) if x["type"] == "ARRAYSEL") else (): self.turning[where][1].add(var)   # with constant indexes, in the source, a small array is many plain variables for Verilator; otherwise the writes wait in a queue (`chooseScheme` in V3Delayed.cpp)
            if not fixed:   # a position that is not constant: the whole element is written, if the places are many
                if self.furthest(at, s.width - g.width(value), st.path) + g.width(value) > s.width: self.beyond(n, "bits that may be written past the end of a vector", st.path, at, s.width - g.width(value))
                if s.width > 64 and self.furthest(at, s.width - g.width(value), st.path) + g.width(value) > (s.width + 31) // 32 * 32: raise Stop(f"{place(n)}: bits that may be written past the end of an element of an array, where Verilator writes them in the next element")
                if few:
                    log[var] = log.get(var, NOTHING)
                    for p, c in few: log[var] = log[var].add(Write(g.both(st.path, c), address, p, g.extract(value, 0, min(w, s.width - p))))
                    return
                self.partial.add(var)
                if later: self.placed.add(var)
                old = after(g, self.element(st, var, address), address, st.array_later.get(var, ())) if later else self.element(st, var, address)
                value, position = g.insert_at(old, value, at), 0
            else:
                position = 0 if at is None else g.value(at)
                if at is not None and not inside and position + g.width(value) > s.width: self.strange(n, "bits that may be written past the end of a vector")
            if position < s.width: log[var] = log.get(var, NOTHING).add(Write(st.path, address, position, g.extract(value, 0, min(w if position else g.width(value), s.width - position))))
        else: raise Stop(f"{place(n)}: assignment to a {t}")

    def apart(self, n):
        """statements that stay inside of an expression may write only the variables of their own function. For any other one the C++ compiler chooses if the rest of the expression reads it before
        or after, and the pass `life` of Verilator 5.054 loses the change when the whole statement is written again. What a function that stays a function writes: Netlist.behind"""
        for x in walk(n):
            if x["type"] == "VARREF" and x.get("access") != "RD" and x.get("varScopep") and not re.search(r"__V(func|task)_", x.get("name", "")): raise Stop(f"{place(n)}: a function or an operator that changes {x['name']} inside of an expression: the C++ of Verilator does not say what comes first, and may lose the change")

    def furthest(self, at, last, path):
        """the highest position that a part of a variable may start from, where path is 1. last: the last one where it still fits: only past that it is worth looking better"""
        return 0 if at is None else high if (high := self.g.highest(at)) <= last else self.g.within(path, at)[1]


class Local:
    """a variable of one call of a function"""
    __slots__ = ("name", "dtype")

    def __init__(self, name, dtype): self.name, self.dtype = name, dtype


def local_variables(stmts):
    """VAR nodes declared inside a list of statements"""
    out, stack = [], list(stmts)
    while stack:
        x = stack.pop()
        if x["type"] == "VAR": out.append(x)
        stack += [y for v in x.values() if isinstance(v, list) for y in v if isinstance(y, dict)]
    return out


def is_int(n, runner):
    """the C++ that Verilator writes for this expression has the type `int`: it is made only of comparisons and of elements of arrays of 16 bits or fewer (see V3Cast.cpp:
    a plain variable has a cast, these do not). Only for the bench, that then compares all the other bits: the NOTE comes from cxx.py, that looks at the C++ itself"""
    t, side = n["type"], lambda k: is_int(n[k][0], runner)
    if t in COMPARE or t in ("REDOR", "REDAND", "LOGNOT", "LOGAND", "LOGOR", "LOGEQ"): return True
    if t == "ARRAYSEL": return runner.width(n) <= 16
    if t == "REPLICATE": x = n.get("srcp", n.get("lhsp"))[0]; return runner.width(x) == 1 and is_int(x, runner)   # VL_REPLICATE_IOI(x) is -(x)
    if t in ("EXTEND", "NOT", "NEGATE", "SHIFTL", "SHIFTR"): return side("lhsp")
    if t in ("AND", "OR", "XOR", "ADD", "SUB", "MUL"): return side("lhsp") and side("rhsp")
    return t == "COND" and side("thenp") and side("elsep")


def g_fit(g, a, w, n):
    if g.width(a) != w: raise Stop(f"{place(n)}: argument of {g.width(a)} bits for one of {w}")
    return a


def own_guard(n):
    """the condition that Verilator puts around a read that may be past the end (V3Unknown.cpp): it is not in the source, and has the place of the read"""
    return n["loc"] == (n.get("condp") or n["lhsp"])[0]["loc"]


class Given:
    """one more condition that leads to an expression, after those before it. path: {the path of the process: the same with all of these}, because each step of a long chain of `?:` asks for it"""
    __slots__ = ("before", "when", "path")

    def __init__(self, before, when): self.before, self.when, self.path = before, when, {}


class Conditional:
    """inside: an expression that is computed only on some paths; when: node, 1 on those paths, or None if they are not known"""

    def __init__(self, runner, when=None): self.r, self.when = runner, when

    def __enter__(self): self.before = self.r.given; self.r.conditional += 1; self.r.given = self.before if self.when is None else Given(self.before, self.when)

    def __exit__(self, *_): self.r.conditional -= 1; self.r.given = self.before


def overflows(g, a, b):
    """the smallest number of 32 or 64 bits divided by -1, both known: for the standard the result is again the smallest number, and so it is for Verilator when it does the division by itself"""
    w = g.width(a); return w in (32, 64) and g.value(a) == 1 << w - 1 and g.value(b) == ones(w)


def after(g, value, address, log, sure=None):
    """the element at `address`, worth `value` before, after the writes in log. sure(cond): where this is read cond is true"""
    a = g.value(address)
    if a is not None:
        log = log.touching(g, a) if isinstance(log, Log) else log
        for k in range(len(log) - 1, -1, -1):   # what came before a write that always happens and changes all the bits does not count
            x = log[k]
            if g.value(x.cond) == 1 and g.value(x.address) == a and x.low == 0 and g.width(x.data) == g.width(value): value, log = x.data, log[k + 1:]; break
    if a is not None and len(log) > 1 and g.width(value) >= ROW:   # what the writes leave is made of pieces: one inside the other, each of them would be as wide as the element
        ends = sorted({0, g.width(value), *(x.low for x in log), *(x.low + g.width(x.data) for x in log)}); ends = ends[:bisect.bisect_left(ends, g.width(value)) + 1]
        if len(ends) > 2:
            found = [[] for _ in ends[1:]]
            for x in log:
                for k in range(bisect.bisect_left(ends, x.low), bisect.bisect_left(ends, min(x.low + g.width(x.data), ends[-1]))): found[k].append(x)
            parts, k = [], 0
            while k < len(found):
                j = k + 1
                while j < len(found) and len(found[j]) == len(found[k]) and all(x is y for x, y in zip(found[j], found[k])): j += 1
                low, top = ends[k], ends[j]; k = j
                parts.append(after(g, g.extract(value, low, top - low), address, [Write(x.cond, x.address, max(x.low - low, 0), g.extract(x.data, max(low - x.low, 0), min(top, x.low + g.width(x.data)) - max(low, x.low))) for x in found[j - 1]], sure))
            return g.concat(parts[::-1])
    for x in log:
        w = max(g.width(address), g.width(x.address))
        hit = g.both(g.const(1, 1) if sure and sure(x.cond) else x.cond, g.op("eq", 1, [g.extend(address, w), g.extend(x.address, w)]))
        value = g.mux(hit, g.insert(value, x.data, x.low), value)
    return value
