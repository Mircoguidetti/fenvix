"""The translation against Verilator for all the states and all the inputs at once, not for some of them. The tree after the last pass of Verilator (`cast`) is what its C++ is written from, operator by operator: here it is run with
symbols, from any state at rest to the end of the next tick, and a solver (Bitwuzla) is asked if something of what comes out can differ from the netlist. Nothing of graph.py or execute.py is used on that side: a mistake there cannot
hide itself.

Both sides are written by the same `Machine`, in one form, so that what is the same becomes the same term and only the rest is asked. A mistake of the Machine could hide a difference: test_proof.py compares its rules with the
plain operations of the solver, on expressions made by chance.

It is a proof by induction. What is taken for granted at the beginning of a tick (no signal has changed and is still waited for; a bit that nobody writes has its first value; a register added by the translation is worth what it stands for)
is asked again at the end of it. A register added by the translation that does not stay so is taken with any value, and everything is asked again. The first state, the one after the `initial`, is not proved: the bench starts from there.

An answer "they differ" is only a state to try: the bench gives it to the C++ of Verilator, because the circuit may never get there. "They are the same" is worth for one tick from a state at rest, with inputs that stay as they are during
the tick; where the C++ is not worth what the tree says is the matter of cxx.py. What cannot be read here has any value: what depends on it, and what is too hard for the solver, is counted as not proved, and the bench tries it as before.

  python3 -I proof.py FILE.sv:TOP [CLOCK]"""
import bisect
import itertools
import collections
import functools
import glob
import math
import os
import random
import re
import shutil
import sys
import tempfile
import time

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import tree as T  # noqa: E402
from netlist import calendario, ports  # noqa: E402
import interprete2  # noqa: E402   the folder is in netlist.py
from solver import Formula, Kind, bitwuzla, used  # noqa: E402

WORK = 600_000   # operations that the C++ does with something that is not known
ROOM = 1500      # MB that they may take
ASKED = 2_000_000   # the same, to know if a loop of the C++ may go on
ROUNDS = 5000   # of a loop whose end is known
TURNS, FEW = 40, 4   # rounds of a loop that goes on until nothing changes, when nobody knows how long: at most, and before looking for another way (Model.settled)
LOOKED = 1 << 13   # words of an array times the places of the program that read any of them, for it to be kept one word at a time
SMALL, LARGE = 64, 1 << 14   # words of an array kept one by one: of any array, and of one that never changes, that holds registers or that is a port
PLAIN_WORDS = 4096   # the same, of an array whose elements are always called by a number
PIECES = 24   # that a value may be made of, where an operation is done on each one of them
BYTES = 256   # the same, where one chooses between two values: a vector register that is written a byte at a time has as many
SIDES = 3   # conditions of a pair of values, for what is too hard for the solver
STEPS, EFFORT = (20_000, 1_000_000), 2_000_000   # of the solver: for one question, the first time and the second one, and for a circuit
ONE, SECONDS = 8, 30   # seconds for one question, and for all those of a circuit: part of the work of the solver has no steps. Of the processor, so that the answer is the same on a machine that is doing something else too
WATCH = None   # function that is told about a rule that is not true, to look for it
VISIT, VISITED, VISITS = 1, 60, 24   # states where the circuit goes: seconds to find them, ticks from each beginning, and how many are tried in a tick
SPACE = 1200   # MB that the solver may take for the questions of one tick
GATES = 6_000_000   # that one question may need: while the solver writes them nothing can stop it, and each one takes some hundreds of bytes
HEAVY, SHIFTS, PLAIN = {Kind.BV_MUL, Kind.BV_UDIV, Kind.BV_UREM, Kind.BV_SDIV, Kind.BV_SREM, Kind.BV_SMOD}, {Kind.BV_SHL, Kind.BV_SHR, Kind.BV_ASHR}, {Kind.BV_CONCAT, Kind.BV_EXTRACT, Kind.BV_NOT, Kind.BV_SIGN_EXTEND, Kind.BV_ZERO_EXTEND}
EVALUATED = ("_eval_stl", "_eval_sample", "_eval_ico", "_eval_act", "_eval_inact", "_eval_nba", "_eval_obs", "_eval_react", "_eval_postponed")
SKIPPED = {"DUMPCTL", "TIMEFORMAT", "COMMENT", "CSTMT", "DISPLAY", "STOP", "FINISH", "VAR", "CRESET", "FFLUSH", "TEXT"}
CALCULATED = {"ADD": (Kind.BV_ADD, lambda a, b: a + b), "SUB": (Kind.BV_SUB, lambda a, b: a - b), "MUL": (Kind.BV_MUL, lambda a, b: a * b), "MULS": (Kind.BV_MUL, lambda a, b: a * b), "AND": (Kind.BV_AND, lambda a, b: a & b),
              "OR": (Kind.BV_OR, lambda a, b: a | b), "XOR": (Kind.BV_XOR, lambda a, b: a ^ b)}
COMPARED = {"EQ": (Kind.EQUAL, lambda a, b: a == b), "NEQ": (Kind.DISTINCT, lambda a, b: a != b), "LT": (Kind.BV_ULT, lambda a, b: a < b), "GT": (Kind.BV_UGT, lambda a, b: a > b), "LTE": (Kind.BV_ULE, lambda a, b: a <= b), "GTE": (Kind.BV_UGE, lambda a, b: a >= b),
            "LTS": (Kind.BV_SLT, lambda a, b: a < b), "GTS": (Kind.BV_SGT, lambda a, b: a > b), "LTES": (Kind.BV_SLE, lambda a, b: a <= b), "GTES": (Kind.BV_SGE, lambda a, b: a >= b)}
COMPARED.update(EQCASE=COMPARED["EQ"], NEQCASE=COMPARED["NEQ"])
DIVIDED = {"DIV": Kind.BV_UDIV, "MODDIV": Kind.BV_UREM, "DIVS": Kind.BV_SDIV, "MODDIVS": Kind.BV_SREM}
SHIFTED = {"SHIFTL": Kind.BV_SHL, "SHIFTLOVR": Kind.BV_SHL, "SHIFTR": Kind.BV_SHR, "SHIFTROVR": Kind.BV_SHR, "SHIFTRS": Kind.BV_ASHR, "SHIFTRSOVR": Kind.BV_ASHR}

PLAIN = {"and", "or", "xor", "add", "sub", "mul"}   # the operations of the netlist
ORDERED = {"eq": "EQ", "ne": "NEQ", "ult": "LT", "ule": "LTE", "ugt": "GT", "uge": "GTE", "slt": "LTS", "sle": "LTES", "sgt": "GTS", "sge": "GTES"}
QUOTIENTS = {"divu": "DIV", "divs": "DIVS", "modu": "MODDIV", "mods": "MODDIVS"}
MOVED = {"shl": "SHIFTL", "shru": "SHIFTR", "shrs": "SHIFTRS"}


class Unread(Exception):
    """something that is not read here: what it gives, or changes, becomes a value that nobody knows (Model.unread), and the rest is proved all the same"""


class Enough(Unread):
    """no more time for this circuit, or something without which nothing can be proved"""


def timed_solver(manager):
    options = bitwuzla.Options(); options.set(bitwuzla.Option.PRODUCE_MODELS, True); options.set(bitwuzla.Option.TIME_LIMIT_PER, 1000 * ONE); return bitwuzla.Bitwuzla(manager, options)


def ones(w): return (1 << w) - 1


def signed(x, w): return x - (x >> w - 1 << w)


LOST = object()   # what a queue, or something that is not made of bits, holds after a statement that is not read


def alike(a, b):
    """they are surely the same value; False says nothing"""
    if a.parts or b.parts: return len(a.parts) == len(b.parts) and all(x is y or x.w == y.w and (x.number == y.number if x.number is not None else alike(x, y)) for x, y in zip(a.parts, b.parts))
    return a.term is not None and b.term is not None and a.term == b.term


def needed(a): return a.needs | {a.term}


def opposite(negated, a, b): return any(x.term is not None and y.term is not None and x.term in negated and negated[x.term] == y.term for x, y in ((a, b), (b, a)))


class Round(Enough):
    """a loop of the scheduler that is not over after some rounds"""


class Bits:
    """a value of w bits: term, and what is already known of it (known: a mask, value: those bits); no term when all of it is known. parts: the values that it is made of when it is some of them one next to the other, the upper one first: none
    of them has parts, never two known ones or two pieces of the same value in a row, so that the same bits are always written in the same way (its term is made when it is asked). of: (value, first bit), when it is a piece of another one. ways: (condition, value, other value), when it is one of two. needs: of one bit,
    terms that are surely 1 when it is. how: (OR, XOR, ADD, SUB or MUL, value, value) or (NOT or SIGN, value), when it is made so. all_of: of one bit that is an AND, the terms that make it 1 when they are all 1; any_of: of one that is an OR, sets of such terms, and one set is enough. With these the loops of the C++, that go on until nothing changes, come to an end without asking the solver. cuts: {(first bit, how many): what `part` has already found}; tops: for each part, the bits above it"""
    __slots__ = ("all_of", "any_of", "cuts", "how", "known", "needs", "of", "parts", "term", "tops", "value", "w", "ways")

    def __init__(self, w, term=None, known=0, value=0, parts=(), of=None, ways=None, needs=frozenset()): self.w, self.term, self.known, self.value, self.parts, self.of, self.ways, self.needs, self.how, self.all_of, self.any_of, self.cuts, self.tops = w, term, known, value, parts, of, ways, needs, None, None, None, None, None

    @property
    def number(self): return self.value if self.known == ones(self.w) else None


class Machine:
    """the operations on Bits"""

    def __init__(self, manager): self.began = used(); self.m, self.count, self.negated, self.orders, self.values, self.end = manager, 0, {}, {}, {}, float("inf"); self.unequal, self.either, self.news = {}, {}, 0   # unequal: {one bit: two values that are the same when it is 0}; either: {a | b: (a, b)}; orders: {term: its number}, so that a + b and b + a are written in the same way; values: {term: Bits}

    def order(self, a): return self.orders.setdefault(self.term(a), len(self.orders))

    def value_of_term(self, x):
        if x not in self.values: self.values[x] = Bits(x.sort().bv_size(), x)
        return self.values[x]

    def term_of_value(self, a): x = self.term(a); self.values.setdefault(x, a); return x

    def added(self, a, b):
        """a + b: all the things that are summed, the known ones together, always in the same order"""
        full, todo, out, number = ones(a.w), [a, b], [], 0
        while todo:
            x = todo.pop()
            if x.number is not None: number += x.number
            elif x.how and x.how[0] == "ADD" and len(out) + len(todo) < PIECES: todo += x.how[1:]
            else: out.append(x)
        out.sort(key=self.order)
        if number & full: out.append(self.bits(a.w, number))
        if not out: return self.bits(a.w, 0)
        whole = out[0]
        for x in out[1:]:
            both = self.beside(whole, x)
            if both is None: both = self.make(a.w, Kind.BV_ADD, [whole, x]); both.how = "ADD", whole, x
            whole = both
        return whole

    def bits(self, w, x): return Bits(w, None, ones(w), x & ones(w))

    def counted(self):
        self.count += 1
        if self.count > WORK: raise Enough("too large")
        if self.count & 1023: return
        if time.process_time() > self.end: raise Enough("too long")
        if used() > self.began + ROOM: raise Enough("too large")

    def fresh(self, w): self.count += 1; self.news += 1; return Bits(w, self.m.mk_const(self.m.mk_bv_sort(w), f"dirty{self.count}"))

    def term(self, a):
        if a.term is None: a.term = self.m.mk_term(Kind.BV_CONCAT, [self.term(x) for x in a.parts]) if a.parts else self.m.mk_bv_value(self.m.mk_bv_sort(a.w), a.value)
        return a.term

    def make(self, w, kind, args, numbers=(), known=0, value=0):
        self.counted()
        if known == ones(w): return self.bits(w, value)
        return Bits(w, self.m.mk_term(kind, [self.term(a) for a in args], list(numbers)), known, value & known)

    def truth(self, kind, args): return Bits(1, self.m.mk_term(Kind.ITE, [self.m.mk_term(kind, [self.term(a) for a in args]), self.term(self.bits(1, 1)), self.term(self.bits(1, 0))]))

    def wider(self, a, w, sign=False):
        """a with w bits, more or less than it has"""
        if w == a.w: return a
        if w < a.w: return self.part(a, 0, w)
        if a.number is not None: return self.bits(w, signed(a.value, a.w) if sign else a.value)
        above = ones(w) ^ ones(a.w)
        if not sign: return self.joined(self.bits(w - a.w, 0), a)
        top = a.known >> a.w - 1 & 1
        if top: return self.joined(self.bits(w - a.w, -(a.value >> a.w - 1 & 1)), a)
        if a.how and a.how[0] == "SIGN": return self.wider(a.how[1], w, True)
        if a.parts: return self.joined(self.wider(a.parts[0], a.parts[0].w + w - a.w, True), *a.parts[1:])
        out = self.make(w, Kind.BV_SIGN_EXTEND, [a], [w - a.w], a.known, a.value & a.known); out.how = "SIGN", a; return out

    def part(self, a, low, w):
        if low >= a.w: return self.bits(w, 0)
        if low + w > a.w: return self.wider(self.part(a, low, a.w - low), w)
        if w == a.w: return a
        if a.cuts is None: a.cuts = {}
        if (out := a.cuts.get((low, w))) is None: out = a.cuts[low, w] = self.bits_of(a, low, w)
        return out

    def bits_of(self, a, low, w):
        if a.how and a.how[0] == "NOT": return self.flipped(self.part(a.how[1], low, w))
        if a.how and a.how[0] == "SIGN" and (low + w <= a.how[1].w or not low): return self.wider(self.part(a.how[1], low, min(w, a.how[1].w - low)), w, True)
        if a.ways and not a.parts: c, x, y = a.ways; return self.choice(c, self.part(x, low, w), self.part(y, low, w))   # so what is chosen here is not made of the bits that are not here
        if a.how and a.how[0] in ("OR", "XOR"): return self.calculated(a.how[0], *(self.part(x, low, w) for x in a.how[1:]))
        if a.how and a.how[0] in ("ADD", "SUB", "MUL") and low + w < a.w:   # the lowest bits of a sum are the sum of the lowest bits
            out = self.calculated(a.how[0], *(self.part(x, 0, low + w) for x in a.how[1:])); return self.part(out, low, w)
        if a.of and not a.known: return self.part(a.of[0], a.of[1] + low, w)
        if not a.parts:
            out = self.make(w, Kind.BV_EXTRACT, [a], [low + w - 1, low], a.known >> low & ones(w), a.value >> low & ones(w))
            if out.term is not None: out.of = a, low
            return out
        if a.tops is None: a.tops = [0, *itertools.accumulate(x.w for x in a.parts)]
        found = []
        for k in range(bisect.bisect_right(a.tops, a.w - low - w) - 1, len(a.parts)):
            x = a.parts[k]; at = a.w - a.tops[k] - x.w; start, end = max(low, at), min(low + w, at + x.w)
            if start >= end: break
            found.append(self.part(x, start - at, end - start))
        return self.joined(*found)

    def joined(self, *given):
        """one next to the other, the upper one first"""
        out = []
        for x in [y for x in given for y in x.parts or (x,)]:
            last = out[-1] if out else None; k = 0
            while k < len(out) and x.w > 1 and out[-1 - k].of and out[-1 - k].w == 1 and out[-1 - k].of[1] == x.w - 1 and alike(out[-1 - k].of[0], x): k += 1
            if k: out[-k:] = [self.wider(x, x.w + k, True)]; continue   # copies of its highest bit before it
            if last is not None and None not in (last.number, x.number): out[-1] = self.bits(last.w + x.w, last.value << x.w | x.value)
            elif last is not None and last.of and x.of and alike(last.of[0], x.of[0]) and last.of[1] == x.of[1] + x.w: out[-1] = self.part(x.of[0], x.of[1], last.w + x.w)
            elif last is not None and last.of and last.of[0].how and last.of[0].how[0] in ("ADD", "SUB", "MUL") and (at := self.below(*last.of, x)) is not None: out[-1] = self.part(last.of[0], at, last.w + x.w)
            else: out.append(x)
        if len(out) == 1: return out[0]
        self.counted(); w = known = value = 0
        for x in out: w, known, value = w + x.w, known << x.w | x.known, value << x.w | x.value & x.known
        return Bits(w, None, known, value, tuple(out))

    def below(self, a, k, x):
        """where x begins in the sum a, if it is what a has just below its bit k: `part` has written it as a shorter sum. None if it is something else"""
        if x.w == k: return 0 if alike(self.part(a, 0, k), x) else None
        return x.of[1] if x.of and x.of[1] + x.w == k and alike(self.part(a, 0, k), x.of[0]) else None

    def flipped(self, a):
        if a.parts: return self.joined(*(self.flipped(x) for x in a.parts))
        if a.how and a.how[0] == "NOT": return a.how[1]
        out = self.make(a.w, Kind.BV_NOT, [a], (), a.known, ~a.value)
        out.how = "NOT", a
        if out.term is not None and a.term is not None: self.negated[out.term] = a.term
        return out

    def pieces(self, *given, most=PIECES):
        """[(first bit, width)] so that every one of these values has only one piece there, from the lowest; None if they are too many"""
        cuts = {0}
        for a in given:
            at = 0
            for x in reversed(a.parts or (a,)): at += x.w; cuts.add(at)
        cuts = sorted(cuts); return [(x, y - x) for x, y in itertools.pairwise(cuts)] if len(cuts) <= most else None

    def most(self, *given): return max(PIECES, min(BYTES, max(len(a.parts) for a in given) + 8))   # pieces to work with: a chain of carries, one bit after the other, has as many as its bits

    def beside(self, a, b):
        """a | b where one of them is surely 0 in every place, as pieces of the two; None if it is not so"""
        full = ones(a.w); no_a, no_b = (x.known & ~x.value for x in (a, b))
        if no_a | no_b != full: return None
        out, at, most = [], 0, self.most(a, b)
        while at < a.w:   # from the lowest: a run where a is 0 and then one where it is not
            here = no_a >> at; from_b = here & 1; k = min(((~here if from_b else here) & -(~here if from_b else here)).bit_length() - 1 if (~here if from_b else here) else a.w - at, a.w - at)
            out.append(self.part(b if from_b else a, at, k)); at += k
            if len(out) > most: return None
        return self.joined(*out[::-1])

    def masked(self, a, mask):
        """a & mask, as pieces; None if they are too many"""
        out, at, most = [], 0, self.most(a)
        while at < a.w:
            here = mask >> at; on = here & 1; other = ~here if on else here; k = min((other & -other).bit_length() - 1 if other else a.w - at, a.w - at)
            out.append(self.part(a, at, k) if on else self.bits(k, 0)); at += k
            if len(out) > most: return None
        return self.joined(*out[::-1])

    def calculated(self, op, a, b):
        w, (kind, plain) = a.w, CALCULATED[op]
        if None not in (a.number, b.number): return self.bits(w, plain(a.value, b.value))
        for x, y in ((a, b), (b, a)):
            if x.number is None: continue
            if op == "XOR" and x.value == ones(w): return self.flipped(y)
            if op in ("ADD", "OR", "XOR") and not x.value or op == "AND" and x.value == ones(w) or op in ("MUL", "MULS") and x.value == 1: return y
            if op in ("MUL", "MULS") and not x.value & x.value - 1: return self.shifted("SHIFTL", y, self.bits(32, x.value.bit_length() - 1), w) if x.value else x
        if op == "SUB" and b.number == 0: return a
        if op == "AND":
            for x, y in ((a, b), (b, a)):
                if x.number is not None and (out := self.masked(y, x.value)) is not None: return out
        if op == "ADD": return self.added(a, b)
        if op in ("OR", "XOR") and (both := self.beside(a, b)) is not None: return both
        if None in (a.number, b.number):
            if alike(a, b): return a if op in ("AND", "OR") else self.bits(w, 0) if op in ("XOR", "SUB") else self.make(w, kind, [a, b])
            if op == "AND" and opposite(self.negated, a, b): return self.bits(w, 0)
            if w == 1 and op in ("AND", "OR") and a.number is None and b.number is None:
                for x, y in ((a, b), (b, a)):
                    if y.term in x.needs: return x if op == "AND" else y
                if op == "AND":
                    for x, y in ((a, b), (b, a)):
                        if y.any_of and any(q <= needed(x) for q in y.any_of): return x   # y is one condition or another one, and x is not there without the first
                if self.order(b) < self.order(a): a, b = b, a
                out = self.make(w, kind, [a, b]); out.needs = needed(a) | needed(b) if op == "AND" else needed(a) & needed(b)
                if op == "AND": out.all_of = (a.all_of or {a.term}) | (b.all_of or {b.term})
                else: self.either[out.term] = a, b; out.any_of = [q for x in (a, b) for q in (x.any_of or [x.all_of or {x.term}])][:PIECES * 8]
                return out
        if op in ("AND", "OR", "XOR") and (a.parts or b.parts) and (cuts := self.pieces(a, b, most=self.most(a, b))): return self.joined(*(self.calculated(op, self.part(a, at, k), self.part(b, at, k)) for at, k in cuts[::-1]))
        if op != "SUB" and self.order(b) < self.order(a): a, b = b, a
        zeros, set_ = (x.known & ~x.value for x in (a, b)), (x.known & x.value for x in (a, b))
        if op == "AND": z, q = zeros; s, t = set_; return self.make(w, kind, [a, b], (), z | q | s & t, s & t)
        if op == "OR": z, q = zeros; s, t = set_; out = self.make(w, kind, [a, b], (), z & q | s | t, s | t)
        else: out = self.make(w, kind, [a, b], (), a.known & b.known if op == "XOR" else 0, a.value ^ b.value)
        if op != "AND" and out.number is None: out.how = op.removesuffix("S") if op == "MULS" else op, a, b
        return out

    def compared(self, op, a, b):
        out = self.comparison(op, a, b)
        if op == "NEQ" and out.term is not None: self.unequal.setdefault(out.term, (a, b))
        return out

    def comparison(self, op, a, b):
        kind, plain = COMPARED[op]; sign = op[-1] == "S"
        if None not in (a.number, b.number): return self.bits(1, plain(*(signed(x.value, x.w) if sign else x.value for x in (a, b))))
        for x, y in ((a, b), (b, a)) if op in ("EQ", "NEQ") else ():   # what is written of the words of a large value: 0 != (a[0] ^ b[0] | a[1] ^ b[1] | ...)
            if y.number == 0 and x.how and x.how[0] in ("OR", "XOR"):
                if x.how[0] == "XOR": return self.compared(op, *x.how[1:])
                out = self.calculated("OR", *(self.compared("NEQ", z, y) for z in x.how[1:])); return out if op == "NEQ" else self.flipped(out)
            if y.number == 0 and x.parts and len(x.parts) <= PIECES:
                out = self.bits(1, 0)
                for z in x.parts: out = self.calculated("OR", out, self.compared("NEQ", z, self.bits(z.w, 0)))
                return out if op == "NEQ" else self.flipped(out)
        k = (ones(a.w) & ~(a.known & b.known & ~(a.value ^ b.value))).bit_length()   # above here they have the same bits
        if 0 < k < a.w: return self.compared(op[:-1] if sign else op, self.part(a, 0, k), self.part(b, 0, k))
        if op in ("EQ", "NEQ") and (a.parts or b.parts) and (cuts := self.pieces(a, b)):   # only where they can be different
            rows = [(self.part(a, at, k), self.part(b, at, k)) for at, k in cuts]; left = [(x, y) for x, y in rows if not (alike(x, y) or x.number is not None and x.number == y.number)]
            if any(opposite(self.negated, x, y) for x, y in left): return self.bits(1, op == "NEQ")
            if any(z.ways and any(alike(o, q) for q in z.ways[1:]) for x, y in left for z, o in ((x, y), (y, x))):   # some of them have changed only on a condition
                out = self.bits(1, 0)
                for x, y in left: out = self.calculated("OR", out, self.compared("NEQ", x, y))
                return out if op == "NEQ" else self.flipped(out)
            if len(left) < len(rows): return self.compared(op, *(self.joined(*x[::-1]) for x in zip(*left, strict=True))) if left else self.bits(1, op == "EQ")
        for x, y in ((a, b), (b, a)) if op in ("EQ", "NEQ") else ():
            if x.ways:
                c, one, other = x.ways
                for on, same, changed in ((c, other, one), (self.flipped(c), one, other)):
                    if alike(y, same) or y.number is not None and y.number == same.number: out = self.calculated("AND", on, self.compared("NEQ", changed, y)); return out if op == "NEQ" else self.flipped(out)
        if op in ("EQ", "NEQ") and opposite(self.negated, a, b): return self.bits(1, op == "NEQ")
        if alike(a, b): return self.bits(1, op in ("EQ", "EQCASE", "LTE", "GTE", "LTES", "GTES"))
        if (a.value ^ b.value) & a.known & b.known and op in ("EQ", "NEQ", "EQCASE", "NEQCASE"): return self.bits(1, op.startswith("N"))
        if a.w == 1 and op in ("EQ", "NEQ") and b.number is not None: return a if (op == "EQ") == b.value else self.flipped(a)
        if op[:2] == "GT" or op in ("EQ", "NEQ", "EQCASE", "NEQCASE") and self.order(b) < self.order(a): a, b, kind = b, a, {Kind.BV_UGT: Kind.BV_ULT, Kind.BV_UGE: Kind.BV_ULE, Kind.BV_SGT: Kind.BV_SLT, Kind.BV_SGE: Kind.BV_SLE}.get(kind, kind)
        return self.truth(kind, [a, b])

    def divided(self, op, a, b):
        sign = op[-1] == "S"
        if b.number == 0: return self.bits(a.w, 0)
        if None not in (a.number, b.number):
            x, y = (signed(v.value, v.w) if sign else v.value for v in (a, b)); q = abs(x) // abs(y); q = -q if (x < 0) != (y < 0) else q
            if op == "DIVS" and a.w in (32, 64) and q == 1 << a.w - 1: q = 0
            return self.bits(a.w, q if op.startswith("DIV") else x - q * y)
        none = self.compared("EQ", b, self.bits(b.w, 0)); smallest = 1 << a.w - 1
        if op == "DIVS" and a.w in (32, 64): none = self.calculated("OR", none, self.calculated("AND", self.compared("EQ", a, self.bits(a.w, smallest)), self.compared("EQ", b, self.bits(b.w, ones(b.w)))))   # as VL_DIVS_III and VL_DIVS_QQQ
        return self.choice(none, self.bits(a.w, 0), self.make(a.w, DIVIDED[op], [a, b]))

    def shifted(self, op, a, by, w):
        """a, that has its own bits, for a result of w"""
        right = op.startswith("SHIFTR"); arithmetic = op.startswith("SHIFTRS"); a = self.wider(a, max(w, a.w), arithmetic)
        if by.number is not None:
            k = min(by.value, a.w)
            if not right: out = a if not k else self.joined(self.part(a, 0, a.w - k), self.bits(k, 0)) if k < a.w else self.bits(a.w, 0)
            elif arithmetic: out = self.wider(self.part(a, min(k, a.w - 1), a.w - min(k, a.w - 1)), a.w, True)
            else: out = self.wider(self.part(a, k, a.w - k), a.w) if k < a.w else self.bits(a.w, 0)
            return self.wider(out, w)
        size = max(a.w, by.w); return self.wider(self.make(size, SHIFTED[op], [self.wider(a, size, arithmetic), self.wider(by, size)]), w)

    def choice(self, c, a, b):
        """a if c, otherwise b"""
        if c.number is not None: return a if c.value else b
        while a.ways and c.term is not None and a.ways[0].term in needed(c): a = a.ways[1]   # what is already known of the condition of each side
        while b.ways and c.term is not None and c.term in needed(b.ways[0]): b = b.ways[2]
        if a.number is not None and a.number == b.number or alike(a, b): return a
        if a.number == 0 and self.shows(c, b): return a
        if a.w == 1:
            if a.number is not None or alike(a, c): return self.calculated("OR", c, b) if a.number != 0 else self.calculated("AND", self.flipped(c), b)
            if b.number is not None or alike(b, c): return self.calculated("OR", self.flipped(c), a) if b.number == 1 else self.calculated("AND", c, a)
        elif None not in (a.number, b.number) and (a.value ^ b.value).bit_count() < PIECES:
            out, at = [], 0
            for k in [k for k in range(a.w) if (a.value ^ b.value) >> k & 1]: out += self.part(a, at, k - at) if k > at else None, c if a.value >> k & 1 else self.flipped(c); at = k + 1
            return self.joined(*[x for x in (*out, self.part(a, at, a.w - at) if at < a.w else None) if x is not None][::-1])
        if (a.parts or b.parts) and (cuts := self.pieces(a, b, most=max(PIECES, min(BYTES, len(a.parts) + 1, len(b.parts) + 1) if a.parts and b.parts else min(BYTES, len(a.parts or b.parts) + 1)))): return self.joined(*(self.choice(c, self.part(a, at, k), self.part(b, at, k)) for at, k in cuts[::-1]))
        if b.ways and alike(b.ways[1], a): return self.choice(self.calculated("OR", c, b.ways[0]), a, b.ways[2])
        if a.ways and alike(a.ways[2], b): return self.choice(self.calculated("AND", c, a.ways[0]), a.ways[1], b)
        self.counted(); same = a.known & b.known & ~(a.value ^ b.value)
        return Bits(a.w, self.m.mk_term(Kind.ITE, [self.m.mk_term(Kind.EQUAL, [self.term(c), self.term(self.bits(1, 1))]), self.term(a), self.term(b)]), same, a.value & same, ways=(c, a, b))

    def shows(self, c, a):
        """c is surely 1 where a is not 0"""
        todo = [c]
        for x in todo:
            if len(todo) > PIECES or x.term is None: return False
            p, q = self.unequal.get(x.term, (None, None)); todo += self.either.get(x.term, ())
            if p is not None and q.number == 0 and alike(p, a): return True
        return False

    def equal_without(self, c):
        """{term: term}: values that are the same when c is 0. For the loops of the C++, that go on while something has changed: `a != its value of before | ...`"""
        todo, seen, out = [c], set(), Same()
        while todo and len(seen) < 1000:
            x = todo.pop()
            if x.term is None or x.term in seen: continue
            seen.add(x.term); todo += self.either.get(x.term, ()); a, b = self.unequal.get(x.term, (None, None))
            if a is None: continue
            if b.number == 0: todo += [p for p in a.parts or (a,) if p.w == 1]; self.nothing(out, a)
            self.link(out, a, b)
        return out

    def nothing(self, same, a):
        """a is 0: so are both sides of an OR, and the two sides of a XOR are the same; this is how Verilator looks for what has changed in a wide vector"""
        todo = [a]
        for p in todo:
            if p.number is not None: continue
            if p.parts: todo += p.parts
            elif p.term in self.either: todo += self.either[p.term]
            elif p.how and p.how[0] == "OR": todo += p.how[1:]
            elif p.how and p.how[0] == "XOR": self.link(same, *p.how[1:])
            else: self.link(same, p, self.bits(p.w, 0))

    def link(self, same, a, b):
        """a and b are the same: the longer way to say it becomes the other one"""
        if a.parts or b.parts:   # one piece at a time, as the two are cut, and each piece of the first one whole
            for x, y in (*((self.part(a, at, w), self.part(b, at, w)) for at, w in self.pieces(a, b, most=1 << 20)), *zip(a.parts, self.cut(b, [p.w for p in a.parts]))):
                if not x.parts: self.link(same, x, y if not y.parts else self.solid(y))
            return
        x, y = self.term(a), self.term(b); same.pairs |= {(x, y), (y, x)}; self.tie(same, x, y)

    def tie(self, same, a, b):
        """the term that was made later becomes the other one: this way none of them can be inside of what it becomes"""
        for x, y in ((a, b), (self.under(same, a), self.under(same, b))):
            if hash(x) != hash(y): x, y = (x, y) if hash(x) > hash(y) else (y, x); same.terms.setdefault(x, y)

    def under(self, same, x):
        """a term with these put in its place: {term: term}"""
        for _ in range(20):
            y = self.m.substitute_term(x, same.terms) if same.terms else x
            if y == x: break
            x = y
        return x

    def cut(self, a, sizes):
        """the pieces of a, the upper one first, with these numbers of bits"""
        at, out = a.w, []
        for w in sizes: at -= w; out.append(self.part(a, at, w))
        return out

    def solid(self, a): return Bits(a.w, self.term(a))   # the same bits, as one piece

    def conditions(self, *terms):
        """those that choose between the values that these are made of, from the outside"""
        todo, out = [self.values[x] for x in terms if x in self.values], {}
        for a in todo:
            if len(out) >= SIDES or len(todo) > 100: break
            if a.parts: todo += a.parts
            elif a.ways: out[self.term(a.ways[0])] = 1; todo += a.ways[1:]
        return [*out]

    def any(self, a):
        """1 if a is not 0"""
        return self.bits(1, 1) if a.value & a.known else a if a.w == 1 else self.compared("NEQ", a, self.bits(a.w, 0))


class Repeated(Exception):
    """a module that the C++ has more than once: in its last tree nothing says any more to which one a variable belongs"""


def scoped(source, folder):
    """the tree of the last pass where each variable is still one of the whole circuit (`localize`): what comes after it only writes the same things as C++. Its variables take the place of those of the modules"""
    files, top, *defines = source; T.verilator(files, top, folder, *defines, passes=("V3Localize", "V3Global")); t = T.Tree(T.dumped(folder, "localize"), last=True)
    for v in [x for x in t.at.values() if x["type"] == "VARSCOPE"]: t.at[v["addr"]] = {**t.at[v["varp"]], "addr": v["addr"], "name": v["name"]}
    own = {x["addr"] for f in T.walk(t.root) if f["type"] == "CFUNC" for x in T.walk(f) if x["type"] == "VAR"}   # those of the functions stay as they are
    for x in T.walk(t.root):
        if x["type"] == "VARREF" and x["varp"] not in own and x.get("varScopep") in t.at: x["varp"] = x["varScopep"]
    t.variables = {v: x for v, x in t.variables.items() if x[1]["addr"] not in own}
    return t


def widths(tree, folder):
    """{node: the bits that its value has}, where the JSON only has the type of C++ that holds it: the file for people says so"""
    name, = glob.glob(os.path.join(folder, f"Vt_*_{'localize' if tree.variables else 'cast'}.tree"))
    with open(name, errors="replace") as h: rows = [(m[1], x) for x in h if (m := re.match(r"\s+[\d:]+\W+([A-Z0-9_]+) 0x", x))]
    nodes = [x for x in T.walk(tree.root) if x["type"] != "NETLIST"]
    if [x["type"] for x in nodes] != [x for x, _ in rows]: raise Enough("the two files of the tree do not go together")
    return {n["addr"]: int(m[1]) for n, (_, x) in zip(nodes, rows) if (m := re.search(r"@dt=\S*w[us]?(?:\d+/)?(\d+)\)", x))}


class Queue:
    """the writes that wait for the end of a process (VlNBACommitQueue): [(they happen, a mask if it writes a part, positions, value)]"""

    def __init__(self, items=()): self.items = tuple(items)


class Same:
    """what is the same where nothing has changed. pairs: the two terms, as they were found; terms: {term: the older one that takes its place}"""
    __slots__ = ("pairs", "terms")

    def __init__(self): self.pairs, self.terms = set(), {}

    def __bool__(self): return bool(self.pairs)


class Now(dict):
    """{variable, or (variable, element): what it is worth now}. watched: [({what has been read before it was written: its value}, how many levels of `undo` there were)], for `Model.awaken`"""
    __slots__ = ("undo", "watched")

    def __init__(self, undo): super().__init__(); self.undo, self.watched = undo, []

    def __getitem__(self, k):
        x = super().__getitem__(k)
        for reads, depth in self.watched:
            if k not in reads and not any(k in u for u in self.undo[depth:]): reads[k] = x
        return x

    def seen(self, k): return self[k] if k in self else None


class Model(Machine):
    """the program of Verilator. now: {variable, or (variable, element): what it is worth}; big arrays are one term of the solver"""

    def __init__(self, tree, folder, manager):
        super().__init__(manager); self.least = widths(tree, folder); self.tree, self.undo, self.alias, self.names = tree, [], {}, {}; self.now = Now(self.undo); self.functions, self.still = {}, set()
        if tree.variables: self.names = {n: v for v, (n, _) in tree.variables.items()}; self.functions = {x["name"]: x for x in T.walk(tree.root) if x["type"] == "CFUNC"}
        else: self.last_names(tree.root["modulesp"])
        self.moving = {y["varp"] for f in self.reached(EVALUATED) for y in T.walk(f) if y["type"] == "VARREF" and y.get("access") != "RD"}   # what changes after the beginning
        self.single = {*self.names.values()} - self.moving; self.plain = {*self.names.values()} - self.turned(); self.places = None; self.asked, self.path = 0, []   # path: the conditions of the branches where we are
        self.lost, self.sound, self.writes = {}, set(), {}   # lost: {a value that nobody knows: why}; sound: the terms with nothing of that inside; writes: {statement: `written`}
        self.watch, self.skip = None, False; self.here = None   # (array, position, number of the word that is there) while a word that is written is worked out for each place
        self.passing = {v for n, v in self.names.items() if n.startswith("__V") and ("Triggered" in n or "_Vtemp_" in n)} | {x["addr"] for f in self.functions.values() for x in T.walk(f) if x["type"] == "VAR"}   # what a round of the scheduler only keeps for itself
        self.done = "#done"; self.now[self.done] = self.bits(1, 0); self.now["#out"] = None; self.depth = 0

    def last_names(self, modules):
        """names and functions of the last tree"""
        root = modules[0]; cells = collections.defaultdict(list)
        for m in modules:
            for x in T.walk(m):
                if x["type"] == "CELL": cells[x["modp"]].append((m, x))

        def path(m):
            """the name of a module inside of the whole circuit, for those that have stayed modules"""
            if m is root or m["type"] == "PACKAGE": return ""
            above, x = cells[m["addr"]][0]; return f"{path(above)}{x['origName' if '.' not in x['name'] else 'name']}."
        for m in modules:
            own = [x for x in m.get("stmtsp", []) if x["type"] == "VAR"]
            if m is not root and own and m["type"] in ("MODULE", "IFACE") and len(cells[m["addr"]]) != 1: raise Repeated
            for x in own if m["type"] in ("MODULE", "IFACE", "PACKAGE") else (): self.names.setdefault(path(m) + x["name"], x["addr"])
        self.functions = {x["name"]: x for x in root.get("stmtsp", []) if x["type"] == "CFUNC"}

    def reached(self, names):
        """these functions and all those that they call"""
        todo = [self.functions[n] for n in names if n in self.functions]; seen = {}
        while todo:
            f = todo.pop()
            if f["addr"] not in seen: seen[f["addr"]] = f; todo += [self.tree.at[x["funcp"]] for x in T.walk(f) if x["type"] == "CCALL"]
        return [*seen.values()]

    def changes(self, element):
        """an element of an array is written after the beginning, too"""
        if self.places is None:
            self.places, whole, some = {}, collections.Counter(), collections.Counter()   # {variable: the elements that are written one by one, None: all of them}
            for f in self.reached(EVALUATED):
                for y in T.walk(f):
                    if y["type"] == "VARREF" and y.get("access") != "RD": whole[y["varp"]] += 1
                    if not y["type"].startswith("ASSIGN") or (n := y["lhsp"][0])["type"] != "ARRAYSEL": continue
                    at = []
                    while n["type"] == "ARRAYSEL": at.append(T.number(n["bitp"][0])); n = n["fromp"][0]
                    if n["type"] == "VARREF" and None not in at and len(at) == len((s := self.shape(self.tree.at[n["varp"]])).dims): some[n["varp"]] += 1; self.places.setdefault(n["varp"], set()).add(functools.reduce(lambda x, y: x * y[1] + y[0], zip(at[::-1], s.dims), 0))
            self.places = {v: x for v, x in self.places.items() if whole[v] == some[v]}
        v, k = element; return v not in self.places or k in self.places[v]

    def counters(self):
        """the variables that only ever get numbers of the program and other counters: `i` of a loop, that is a number when the loop is followed. Only the way an array is written in the proof depends on them, not what is proved"""
        made = collections.defaultdict(set)
        for f in self.functions.values():
            for n in T.walk(f):
                if n["type"].startswith("ASSIGN") and n["lhsp"][0]["type"] == "VARREF": made[n["lhsp"][0]["varp"]] |= {x["varp"] if x["type"] == "VARREF" else None for x in T.walk(n["rhsp"][0]) if x["type"] in ("VARREF", "ARRAYSEL", "CCALL", "RAND")}
                elif n["type"] == "VARREF" and n.get("access") != "RD": made[n["varp"]]   # noqa: B018
        written = collections.Counter(n["varp"] for f in self.functions.values() for n in T.walk(f) if n["type"] == "VARREF" and n.get("access") != "RD")
        whole = collections.Counter(n["lhsp"][0]["varp"] for f in self.functions.values() for n in T.walk(f) if n["type"].startswith("ASSIGN") and n["lhsp"][0]["type"] == "VARREF")
        out = {v for v in made if written[v] == whole[v]}
        while bad := {v for v in out if not made[v] <= out}: out -= bad
        return out

    def turned(self):
        """the arrays that are written at a place that is not a number of the program, or that are read so too many times for their size: the others are many plain variables, like the wires of a tree of adders. A memory is not one of them"""
        written, read, counters = set(), collections.Counter(), self.counters()
        for f in self.functions.values():
            for n in T.walk(f):
                if n["type"] != "ARRAYSEL": continue
                fixed = True
                while n["type"] == "ARRAYSEL": fixed = fixed and all(x["type"] == "VARREF" and x["varp"] in counters for x in T.walk(n["bitp"][0]) if x["type"] in ("VARREF", "ARRAYSEL", "CCALL")); n = n["fromp"][0]
                if fixed or n["type"] != "VARREF": continue
                if n.get("access") == "RD": read[n["varp"]] += 1
                else: written.add(n["varp"])
        return written | {v for v, k in read.items() if v not in written and (s := self.shape(self.tree.at[v])) and k * s.words() > LOOKED}

    def split(self, v, s): return s.words() <= SMALL or s.words() <= LARGE and v in self.single or s.words() <= PLAIN_WORDS and v in self.plain

    # ---------- variables
    def shape(self, n):
        s = self.tree.shape(n.get("dtypep"))
        if s is None or not s.width: raise Unread(f"{n['type']} {n.get('name', '')}: not made of bits")
        return s

    def write(self, key, value):
        if self.undo and key not in self.undo[-1]: self.undo[-1][key] = self.now.get(key)
        self.now[key] = value

    def initial(self, v):
        """the value of a variable that nobody has written, from its declaration"""
        d = self.tree.at[v]; s = self.shape(d); given = (d.get("valuep") or [None])[0]
        fresh = (lambda w: self.bits(w, 0)) if v in self.still else self.fresh   # what nobody ever writes
        if not s.dims: self.now[v] = fresh(s.width) if given is None else self.wider(self.value(given), s.width); return
        if not self.split(v, s): self.now[v] = self.m.mk_const(self.array(s), f"dirty{v}")
        if given is not None or self.split(v, s):
            for k, x in enumerate(self.elements(given, s, s.dims) if given is not None else [fresh(s.width) for _ in range(s.words())]):
                if self.split(v, s): self.now[v, k] = x
                else: self.put(v, s, self.bits(32, k), x)

    def array(self, s): return self.m.mk_array_sort(self.m.mk_bv_sort(max(1, (s.words() - 1).bit_length())), self.m.mk_bv_sort(s.width))

    def elements(self, n, s, dims):
        """the values of an array written with all its elements, one inside another when it has more than one dimension"""
        if not dims: return [self.wider(self.value(n), s.width)]
        if n is None or n["type"] not in ("INITARRAY", "CONSARRAY"): raise Unread("a whole array" if n is None else n["type"])
        given = {int(x.get("index", 0)): x["valuep"][0] for x in n.get("itemsp", n.get("initsp", []))}; rest = (n.get("defaultp") or [None])[0]; made = {}

        def part(k):
            x = given.get(k, rest)
            if x is None: raise Unread("an array whose elements are not all given")
            if x["addr"] not in made: made[x["addr"]] = self.elements(x, s, dims[1:])
            return made[x["addr"]]
        return [y for k in range(dims[0]) for y in part(k)]

    def of(self, n):
        """the variable that a VARREF means: its own, or the one that the caller has given for it"""
        v = n["varp"]; return self.alias.get(v, v)

    def whole(self, v):
        """all of a variable: {key: value}"""
        s = self.shape(self.tree.at[v])
        if s.dims and self.split(v, s): self.get(v, s, self.bits(32, 0)); return {(v, k): self.now[v, k] for k in range(s.words())}
        if v not in self.now: self.initial(v)
        return {v: self.now[v]}

    def get(self, v, s, at):
        if (v, 0) not in self.now and v not in self.now: self.initial(v)
        if not self.split(v, s): array = self.now[v]; return Bits(s.width, self.m.mk_term(Kind.ARRAY_SELECT, [array, self.term(self.wider(at, array.sort().array_index().bv_size()))]))
        if self.here and self.here[0] == v and alike(at, self.here[1]): return self.now[v, self.here[2]]
        if at.number is not None: return self.now[v, at.value] if at.value < s.words() else self.fresh(s.width)
        return self.chosen(at, [self.now[v, k] for k in range(s.words())])

    def chosen(self, at, elements):
        """the element number `at`; nobody knows what is past the last one, but the C++ has already looked at the bounds"""
        if len(elements) == 1: return elements[0]
        k = (len(elements) - 1).bit_length() - 1; low, up = elements[:1 << k], elements[1 << k:]
        return self.choice(self.part(at, k, 1), self.chosen(at, up), self.chosen(at, low))

    def word(self, a, k):
        """the word number `k` of a value with more of them. V3Expand looks at the bounds of the first bit that is taken, not of the last one: the word after may be the one past the end"""
        if k.number is not None and 32 * k.value < a.w: return self.part(a, 32 * k.value, 32)
        words = [self.part(a, x, 32) for x in range(0, a.w, 32)]; most = k.value | ones(k.w) ^ k.known; past = lambda: self.unread(32, "a word past the end of a vector")   # noqa: E731
        if k.number is not None: return past()
        return self.chosen(k, words) if most < len(words) else self.choice(self.compared("LT", k, self.bits(k.w, len(words))), self.chosen(k, words), past())

    def value_of(self, v, k=None):
        """what a variable, or an element of it, is worth now"""
        s = self.shape(self.tree.at[v])
        if k is not None: return self.get(v, s, self.bits(32, k))
        if v not in self.now: self.initial(v)
        return self.now[v]

    def put(self, v, s, at, value):
        if not self.split(v, s):
            if v not in self.now: self.initial(v)
            array = self.now[v]; self.write(v, self.m.mk_term(Kind.ARRAY_STORE, [array, self.term(self.wider(at, array.sort().array_index().bv_size())), self.term(value)])); return
        if (v, 0) not in self.now: self.initial(v)   # all of its elements are there, or none
        if at.number is not None:
            if at.value < s.words(): self.write((v, at.value), value)
            return
        self.get(v, s, self.bits(32, 0))
        for k in range(s.words()): self.write((v, k), self.choice(self.compared("EQ", at, self.bits(at.w, k)), value, self.now[v, k]))

    def place(self, n):
        """(variable, shape, position) of an ARRAYSEL, also of one inside another"""
        at = []
        while n["type"] == "ARRAYSEL":
            k = self.value(n["bitp"][0]); n = n["fromp"][0]
            while n["type"] == "CMETHODHARD" and n["name"] == "slice" and all(x.get("access") == "RD" for x in T.walk(n["fromp"][0]) if x["type"] == "VARREF"): k = self.calculated("ADD", self.wider(k, 32), self.wider(self.value(n["pinsp"][0]), 32)); n = n["fromp"][0]   # a part of an array, that begins there
            at.append(k)
        if n["type"] != "VARREF": raise Unread(f"an element of {n['type']}")
        v = self.of(n); return v, (s := self.shape(self.tree.at[v])), self.position(at[::-1], s)

    def row(self, n):
        """(variable, shape, position of the first element, how many) of a whole array, or of one of its rows"""
        at = []
        while n["type"] == "ARRAYSEL": at.append(self.value(n["bitp"][0])); n = n["fromp"][0]
        if n["type"] != "VARREF": raise Unread("a whole array")
        v = self.of(n); s = self.shape(self.tree.at[v]); left = len(s.dims) - len(at); return v, s, self.position([*at[::-1], *[self.bits(32, 0)] * left], s), math.prod(s.dims[len(at):])

    def position(self, at, s):
        if len(at) != len(s.dims): raise Unread("a row of an array")
        out = self.bits(32, 0)
        for a, n in zip(at, s.dims): out = self.calculated("ADD", self.calculated("MUL", out, self.bits(32, n)), self.wider(a, 32))
        return out

    # ---------- expressions
    def with_sign(self, n, w):
        """an operand as a number with sign of w bits: VL_EXTENDS_* repeats the last of its own bits and leaves what there is above them"""
        x = self.value(n); own = self.least.get(n["addr"], x.w); x = self.wider(x, max(x.w, own)); out = self.wider(self.part(x, 0, own), w, True); above = ones(x.w) ^ ones(own)
        return out if x.known & above == above and not x.value & above else self.calculated("OR", out, self.wider(x, w))

    def unread(self, w, why):
        """a value of w bits of something that is not read"""
        out = self.fresh(w); self.lost[out.term] = why; return out

    def reason(self, term):
        """why this term is not known in full: something that is not read is in it. None if there is nothing"""
        stack = [term] if self.lost else []
        while stack:
            x = stack[-1]
            if x in self.sound: stack.pop(); continue
            if x in self.lost: return self.lost[x]
            left = [y for y in x.children() if y not in self.sound]
            for y in left:
                if y in self.lost: return self.lost[y]
            if left: stack += left
            else: self.sound.add(stack.pop())
        return None

    def value(self, n):
        try: return self.worked(n)
        except Enough: raise
        except Unread as e:   # only this expression, if it changes nothing and is a number
            s = self.tree.shape(n.get("dtypep"))
            if s is None or s.dims or not s.width or any(x["type"] in ("CCALL", "EXPRSTMT") for x in T.walk(n)): raise
            return self.unread(s.width, str(e))

    def worked(self, n):
        op = n["type"]; inside = lambda k: self.value(n[k][0])   # noqa: E731
        if op == "VARREF":
            v = self.of(n)
            if v not in self.now:
                if self.shape(self.tree.at[v]).dims: raise Unread("a whole array")
                self.initial(v)
            if not isinstance(self.now[v], Bits): raise Unread("a whole array")
            return self.now[v]
        if op == "ARRAYSEL": return self.get(*self.place(n))
        if op == "CCALL": return self.call(n)
        if op == "CMETHODHARD": return self.looked(n)
        w = self.shape(n).width
        if op == "CONST":
            x = T.number(n)
            if x is None: raise Unread(f"a number with digits x: {n['name']}")
            return self.bits(w, x)
        if op == "CCAST": return self.wider(inside("lhsp"), w)
        if op == "EXTENDS": return self.with_sign(n["lhsp"][0], w)
        if op == "EXTEND": return self.wider(inside("lhsp"), w)
        if op == "NOT": return self.flipped(self.wider(inside("lhsp"), w))
        if op == "NEGATE": return self.calculated("SUB", self.bits(w, 0), self.wider(inside("lhsp"), w))
        if op in CALCULATED and op != "MULS": return self.calculated(op, *(self.wider(inside(k), w) for k in ("lhsp", "rhsp")))
        if op == "MULS": return self.calculated(op, *(self.with_sign(n[k][0], w) for k in ("lhsp", "rhsp")))
        if op in COMPARED and op[-1] == "S": size = max(64, *(self.shape(n[k][0]).width for k in ("lhsp", "rhsp"))); return self.wider(self.compared(op, *(self.with_sign(n[k][0], size) for k in ("lhsp", "rhsp"))), w)
        if op in COMPARED: a, b = inside("lhsp"), inside("rhsp"); size = max(a.w, b.w); return self.wider(self.compared(op, *(self.wider(x, size) for x in (a, b))), w)
        if op in DIVIDED: return self.divided(op, *(self.with_sign(n[k][0], w) if op[-1] == "S" else self.wider(inside(k), w) for k in ("lhsp", "rhsp")))
        if op.startswith("SHIFTRS"): return self.shifted(op, self.with_sign(n["lhsp"][0], w), inside("rhsp"), w)
        if op in SHIFTED: return self.shifted(op, inside("lhsp"), inside("rhsp"), w)
        if op == "COND": c = self.any(inside("condp")); return self.wider(inside("thenp" if c.value else "elsep"), w) if c.number is not None else self.choice(c, *(self.wider(inside(k), w) for k in ("thenp", "elsep")))
        if op == "WORDSEL": a, k = inside("fromp"), inside("bitp"); return self.word(a, k)
        if op == "SEL": a, k, own = inside("fromp"), inside("lsbp"), min(self.least.get(n["addr"], w), w); return self.wider(self.part(a, k.value, own) if k.number is not None else self.part(self.shifted("SHIFTR", a, k, a.w), 0, own), w)
        if op == "CONCAT": return self.wider(self.joined(inside("lhsp"), inside("rhsp")), w)
        if op == "REPLICATE":
            a, k = inside("srcp"), T.number(n["countp"][0]); out = a
            for _ in range(k - 1): out = self.joined(out, a)
            return self.wider(out, w)
        if op in ("REDOR", "LOGNOT", "REDAND", "REDXOR"):
            a = inside("lhsp")
            if op == "REDXOR":
                out = self.part(a, 0, 1)
                for k in range(1, a.w): out = self.calculated("XOR", out, self.part(a, k, 1))
                return self.wider(out, w)
            return self.wider(self.any(a) if op == "REDOR" else self.flipped(self.any(a)) if op == "LOGNOT" else self.compared("EQ", a, self.bits(a.w, ones(a.w))), w)
        if op in ("LOGAND", "LOGOR"):
            a, b = (self.any(inside(k)) for k in ("lhsp", "rhsp")); return self.wider(self.calculated(op[3:], a, b), w)
        if op in ("COUNTONES", "ONEHOT", "ONEHOT0"):
            a = inside("lhsp"); out = self.bits(32, 0)
            for k in range(a.w): out = self.calculated("ADD", out, self.wider(self.part(a, k, 1), 32))
            return self.wider(out if op == "COUNTONES" else self.compared("EQ" if op == "ONEHOT" else "LTE", out, self.bits(32, 1)), w)
        if op == "TRIGGERED":
            v = self.of(n["trigRefp"][0]); s = self.shape(self.tree.at[v]); out = self.bits(1, 0)
            for k in map(int, str(n["indices"]).replace(",", " ").split()): out = self.calculated("OR", out, self.part(self.get(v, s, self.bits(32, k // 64)), k % 64, 1))
            return self.wider(out, w)
        if op == "CLOG2":
            a = inside("lhsp"); less = self.calculated("SUB", a, self.bits(a.w, 1)); out = self.bits(32, 0)
            for k in range(a.w): out = self.choice(self.part(less, k, 1), self.bits(32, k + 1), out)
            return self.wider(self.choice(self.any(a), out, self.bits(32, 0)), w)
        if op == "MATCHMASKED": return self.wider(self.matched(inside("lhsp"), inside("matchp")), w)
        if op == "STREAML" and (k := T.number(n["rhsp"][0])):
            a = inside("lhsp"); own = min(self.least.get(n["lhsp"][0]["addr"], a.w), a.w); out = None
            for at in range(0, own, k): piece = self.part(a, at, min(k, own - at)); out = piece if out is None else self.joined(out, piece)
            return self.wider(out, w)
        if op == "STREAMR": x = inside("lhsp"); return self.wider(self.part(x, 0, min(self.least.get(n["lhsp"][0]["addr"], x.w), x.w)), w)
        if op in ("POW", "POWSS", "POWSU", "POWUS"): return self.power(op, inside("lhsp"), inside("rhsp"), w, self.least.get(n["addr"], w), self.least.get(n["rhsp"][0]["addr"], 32))
        if op == "EXPRSTMT": self.run(n.get("stmtsp", [])); return self.wider(inside("resultp"), w)
        if op == "CEXPR" and any("assertCtlGet" in x.get("text", "") or "assertOn" in x.get("text", "") for x in T.walk(n)): return self.bits(w, not any("ASSERT_CTL_KILL" in x.get("text", "") for x in T.walk(n)))   # nobody has asked Verilator not to look at the assertions
        raise Unread(op)

    def power(self, op, a, by, w, own, bits):
        """VL_POW_* and VL_POWSS_*: own, bits: those of the result and of the exponent"""
        a = self.wider(a, w); one, zero, bits = self.bits(w, 1), self.bits(w, 0), min(bits, by.w); out, p = one, a
        for k in range(bits):
            if by.number is not None and not by.value >> k: break
            if k: p = self.calculated("MUL", p, p)
            out = self.choice(self.part(by, k, 1), self.calculated("MUL", out, p), out)
        if op[-2:] in ("SS", "US"):   # one divided by it
            less = self.choice(self.compared("EQ", a, self.bits(w, ones(own))), self.choice(self.part(by, 0, 1), self.bits(w, ones(own)), one), zero) if op == "POWSS" else zero
            out = self.choice(self.part(by, bits - 1, 1), self.choice(self.compared("EQ", a, one), one, less), out)
        return out

    def looked(self, n):
        """what a method of an array gives: something about all its elements"""
        elements = lambda x: (lambda v, s, first, k: [self.get(v, s, self.calculated("ADD", first, self.bits(32, j))) for j in range(k)] if k <= LARGE else [])(*self.row(x)); mine = elements(n["fromp"][0]); name, args = n["name"], n.get("pinsp", [])   # noqa: E731
        w = self.shape(n).width
        if name == "neq" and mine and args[0]["type"] in ("VARREF", "ARRAYSEL"):
            out = self.bits(1, 0)
            for a, b in zip(mine, elements(args[0]), strict=True): out = self.calculated("OR", out, self.compared("NEQ", a, b))
            return self.wider(out, w)
        raise Unread(f"the method {name}")

    def matched(self, a, table):
        """the first row {what counts, how much it is} of a table that a value has (VL_MATCHMASKED_*)"""
        w = a.w if a.w > 64 else 64 if a.w > 32 else 32; a = self.wider(a, w); rows = []
        if table.number is None: raise Unread("a table that is not a constant")
        for k in range(table.w // (2 * w)):
            mask, bits = (self.part(table, w * (2 * k + j), w) for j in (0, 1)); found = self.compared("EQ", self.calculated("AND", a, mask), bits); rows.append((found, k))
            if found.number == 1: break
        else: raise Unread("a table without a last row")
        out = self.bits(32, rows[-1][1])
        for found, k in rows[-2::-1]: out = self.choice(found, self.bits(32, k), out)
        return out

    # ---------- statements
    def branch(self, c, one, other):
        """one() if c, otherwise other()"""
        if c.number is not None: return one() if c.value else other()
        ways = []
        for x, work in enumerate((other, one)):
            self.undo.append({}); self.path.append((c, x)); work(); self.path.pop(); back = self.undo.pop(); ways.append({k: self.now.get(k) for k in back}); self.back(back)
        b, a = ways
        for k in dict.fromkeys((*a, *b)):
            x = self.merged(c, *(way[k] if k in way else self.now.seen(k) for way in (a, b))); self.write(k, x)
            if x is None and k != "#out": del self.now[k]   # it was of a function that has ended

    def alone(self, n):
        """what `if (something has changed) {...}` reads and what it writes: {variable: value}, twice. The state stays as it was"""
        reads = {}; self.undo.append({}); self.now.watched.append((reads, len(self.undo) - 1))
        try: self.run(n.get("thensp", []))
        finally: self.now.watched.pop()
        back = self.undo.pop(); out = {k: self.now.get(k) for k in back}; self.back(back); return reads, {k: x for k, x in out.items() if x is not None and k[0] != "#" and (k[0] if isinstance(k, tuple) else k) not in self.passing}

    def back(self, old):
        """the values of before"""
        self.now.update({k: x for k, x in old.items() if x is not None})
        for k in [k for k, x in old.items() if x is None]: self.now.pop(k, None)
        self.now.setdefault("#out", None)

    def awaken(self, n, c):
        """`if (something has changed) {work it out again}`: as any other one; `settled` wants to know what it has done"""
        if self.skip: return
        if self.watch is None: self.branch(c, lambda: self.run(n.get("thensp", [])), lambda: None); return
        reads, wrote = self.alone(n) if c.number != 0 else ({}, {}); self.watch.setdefault(id(n), []).append((n, c, wrote))
        self.branch(c, lambda: [self.write(k, x) for k, x in wrote.items()], lambda: None)

    def merged(self, c, a, b):
        if a is LOST or b is LOST: return LOST
        if isinstance(a, Queue) or isinstance(b, Queue): a, b = a or Queue(), b or Queue()
        if a is None or b is None: return b if a is None else a   # a variable of only one of the two ways: outside of it nobody reads it
        if isinstance(a, Queue): k = next((k for k, (x, y) in enumerate(zip(a.items, b.items)) if x is not y), min(len(a.items), len(b.items))); return Queue([*a.items[:k], *((self.calculated("AND", c, x[0]), *x[1:]) for x in a.items[k:]), *((self.calculated("AND", self.flipped(c), x[0]), *x[1:]) for x in b.items[k:])])
        if isinstance(a, Bits): return self.choice(c, a, b)
        return a if a == b else self.m.mk_term(Kind.ITE, [self.m.mk_term(Kind.EQUAL, [self.term(c), self.term(self.bits(1, 1))]), a, b])

    def run(self, list_, then=lambda: None):
        """the statements, and then what follows them, if nothing has left the list before: inside the same branch, because there the counters of a loop are still numbers"""
        for k, n in enumerate(list_):
            self.statement(n); done = self.now[self.done]
            if done.number == 1: return
            if done.number is None: self.unless(done, lambda: self.run(list_[k + 1:], then)); return   # noqa: B023
        then()

    def unless(self, done, work):
        """what is left of a list or of a loop, where it has not been left already"""
        def go_on(): self.write(self.done, self.bits(1, 0)); work()
        self.branch(done, lambda: self.write(self.done, self.bits(1, 1)), go_on)

    def statement(self, n):
        deep, turns, alias, depth, done, out = len(self.undo), len(self.path), self.alias, self.depth, self.now[self.done], self.now["#out"]
        try: self.do(n)
        except Enough: raise
        except Unread as e:   # what it writes has values that nobody knows; if it may also leave a loop or a function, it is the loop or the function that is not read
            wrote = self.written(n)
            if wrote is None: raise
            while len(self.undo) > deep:
                for k, x in self.undo.pop().items():
                    if x is None: self.now.pop(k, None)
                    else: self.now[k] = x
            del self.path[turns:]; self.alias, self.depth = alias, depth; self.write(self.done, done); self.write("#out", out)
            for v in wrote: self.lose(self.alias.get(v, v), str(e))

    def written(self, n):
        """the variables that a statement, and what it calls, may write; None if it may leave something that it is inside of"""
        if n["addr"] not in self.writes:
            found, seen, todo, out = set(), set(), [n], False
            while todo:
                x = todo.pop(); own = {y["addr"] for y in T.walk(x) if y["type"] == "JUMPBLOCK"}; rounds = {id(z) for y in T.walk(x) if y["type"] == "LOOP" for z in T.walk(y)}
                for y in T.walk(x):
                    if y["type"] == "VARREF" and y.get("access") != "RD": found.add(y["varp"])
                    if y["type"] == "CCALL" and y["funcp"] not in seen: seen.add(y["funcp"]); todo.append(self.tree.at[y["funcp"]])
                    if y["type"] == "JUMPGO" and y["blockp"] not in own or y["type"] == "LOOPTEST" and id(y) not in rounds or y["type"] == "CRETURN" and x is n: out = True
            self.writes[n["addr"]] = None if out else found
        return self.writes[n["addr"]]

    def lose(self, v, why):
        s = self.tree.shape(self.tree.at[v].get("dtypep"))
        if s is None or not s.width: self.write(v, LOST)
        elif s.dims and self.split(v, s):
            if (v, 0) not in self.now: self.initial(v)
            for k in range(s.words()): self.write((v, k), self.unread(s.width, why))
        elif s.dims: self.count += 1; size = self.now[v].sort() if v in self.now else self.array(s); x = self.m.mk_const(size, f"dirty{self.count}"); self.lost[x] = why; self.write(v, x)
        else: self.write(v, self.unread(s.width, why))

    def do(self, n):
        op = n["type"]
        if op == "VAR" and "varp" not in n: self.forget(n)
        elif op in SKIPPED:
            if op == "CSTMT" and not any("VL_DEBUG" in x.get("text", "") for x in T.walk(n) if x["type"] == "TEXT"): raise Unread("C++ written as it is")
        elif op.startswith("ASSIGN"): self.assign(n["lhsp"][0], n["rhsp"][0])
        elif op == "IF" and not n.get("elsesp") and any("Triggered" in x.get("name", "") for x in T.walk(n["condp"][0])): self.awaken(n, self.any(self.value(n["condp"][0])))
        elif op == "IF": self.branch(self.any(self.value(n["condp"][0])), lambda: self.run(n.get("thensp", [])), lambda: self.run(n.get("elsesp", [])))
        elif op == "CLOCALSCOPE": self.run(n.get("stmtsp", []))
        elif op == "STMTEXPR":
            x = n["exprp"][0]
            if x["type"] == "CMETHODHARD": self.method(x)
            elif x["type"] == "CCALL": self.call(x)
            else: raise Unread(x["type"])
        elif op == "LOOP": self.loop(n)
        elif op == "LOOPTEST": self.branch(self.any(self.value(n["condp"][0])), lambda: None, lambda: self.leave("#loop"))
        elif op == "CRETURN": self.write("#out", self.value(n["lhsp"][0])); self.leave("#return")
        elif op == "JUMPGO": self.leave("#" + n["blockp"])
        elif op == "JUMPBLOCK": self.within("#" + n["addr"], lambda: self.run(n.get("stmtsp", [])))
        else: raise Unread(op)

    def leave(self, name):
        """what follows is not done, up to the end of the loop or of the block"""
        self.write(self.done, self.bits(1, 1)); self.write(name, self.bits(1, 1))

    def within(self, name, work):
        """a loop or a block: what has left it goes on after it, what has left more than it does not"""
        old = self.now.seen(name) or self.bits(1, 0); self.write(name, self.bits(1, 0)); work(); self.write(self.done, self.calculated("AND", self.now[self.done], self.flipped(self.now[name]))); self.write(name, old)

    def forget(self, d):
        """a variable of a function begins again with nothing in it, or with 0 where the C++ is written with `= 0` (AstVar::needsCReset, V3CCtors.cpp)"""
        s = self.tree.shape(d.get("dtypep"))
        for k in (d["addr"], *((d["addr"], k) for k in range(s.words() if s and s.dims and self.split(d["addr"], s) else 0))):
            if k in self.now: self.write(k, None); del self.now[k]
        if s and s.width and not (d.get("noReset") or d.get("noCReset") or d.get("isParam") or d.get("varType") == "STMTTEMP"):
            if not s.dims: self.write(d["addr"], self.bits(s.width, 0))
            elif self.split(d["addr"], s):
                for k in range(s.words()): self.write((d["addr"], k), self.bits(s.width, 0))

    def loop(self, n):
        turns = [0]

        def again():
            while True:
                turns[0] += 1; deep, here = len(self.undo), []
                if turns[0] > ROUNDS: raise Unread("a loop that does not end")
                if self.path and turns[0] % TURNS == 0 and not self.possible(self.bits(1, 1)): return
                self.run(n.get("stmtsp", []), lambda: here.append(1) if len(self.undo) == deep else again())   # noqa: B023
                if not here: return
        self.within("#loop", again)

    def assign(self, to, given):
        if given["type"] == "CRESET": self.reset(to); return
        if to["type"] == "VARREF":
            v = self.of(to); s = self.shape(self.tree.at[v])
            if s.dims:
                if given["type"] in ("INITARRAY", "CONSARRAY"):
                    for k, x in enumerate(self.elements(given, s, s.dims)): self.put(v, s, self.bits(32, k), x)
                    return
                if given["type"] != "VARREF" or self.split(v, s) != self.split(self.of(given), s):
                    u, r, first, n = self.row(given)
                    if n > LARGE: raise Unread("a large row of an array")
                    for k, x in enumerate([self.get(u, r, self.calculated("ADD", first, self.bits(32, k))) for k in range(n)]): self.put(v, s, self.bits(32, k), x)
                    return
                u = self.of(given); other = self.whole(u); mine = self.whole(v)
                if not self.split(v, s) and other[u].sort() != mine[v].sort(): raise Unread("a copy between two memories with addresses of different sizes")
                for k, x in other.items(): self.write((v, k[1]) if isinstance(k, tuple) else v, x)
                return
            self.write(v, self.wider(self.value(given), s.width)); return
        if to["type"] == "ARRAYSEL" and self.shape(to).dims:
            v, s, start, n = self.row(to); u, r, first, _ = self.row(given)
            if n > LARGE: raise Unread("a large row of an array")
            for k, x in enumerate([self.get(u, r, self.calculated("ADD", first, self.bits(32, k))) for k in range(n)]): self.put(v, s, self.calculated("ADD", start, self.bits(32, k)), x)
            return
        if to["type"] == "ARRAYSEL" and not any(x["type"] in ("CCALL", "EXPRSTMT", "CMETHODHARD", "CNEW") for x in T.walk(given)):
            v, s, at = self.place(to)
            if at.number is None and self.split(v, s) and any(x["type"] == "ARRAYSEL" and x["fromp"][0]["type"] == "VARREF" and self.of(x["fromp"][0]) == v for x in T.walk(given)):   # each word keeps its own bits, not those of the word that is there
                self.get(v, s, self.bits(32, 0)); new = []
                for n in range(s.words()): self.here = v, at, n; new.append(self.wider(self.value(given), s.width))
                self.here = None
                for n, x in enumerate(new): self.write((v, n), self.choice(self.compared("EQ", at, self.bits(at.w, n)), x, self.now[v, n]))
                return
        x = self.value(given)
        if to["type"] == "ARRAYSEL": v, s, at = self.place(to); self.put(v, s, at, self.wider(x, s.width)); return
        if to["type"] in ("WORDSEL", "SEL"):
            f = to["fromp"][0]; k = self.value(to["bitp" if to["type"] == "WORDSEL" else "lsbp"][0]); w = 32 if to["type"] == "WORDSEL" else self.least.get(to["addr"], self.shape(to).width); k = self.calculated("MUL", self.wider(k, 40), self.bits(40, w)) if to["type"] == "WORDSEL" else k; x = self.wider(x, w)

            def changed(old, w=w):
                """the value with x in its place"""
                if k.number is None and to["type"] == "WORDSEL":
                    new = None
                    for j in range(0, old.w, 32): word = self.part(old, j, min(32, old.w - j)); word = self.choice(self.compared("EQ", k, self.bits(40, j)), self.part(x, 0, word.w), word); new = word if new is None else self.joined(word, new)
                    return new
                if k.number is not None:
                    low = k.value; w = min(w, old.w - low)
                    if w <= 0: return old
                    new = self.wider(x, w)
                    if low: new = self.joined(new, self.part(old, 0, low))
                    return self.joined(self.part(old, low + w, old.w - low - w), new) if low + w < old.w else new
                mask = self.shifted("SHIFTL", self.bits(old.w, ones(w)), k, old.w); return self.calculated("OR", self.calculated("AND", old, self.flipped(mask)), self.shifted("SHIFTL", self.wider(x, old.w), k, old.w))
            if f["type"] == "VARREF": self.write(self.of(f), changed(self.value(f)))
            elif f["type"] == "ARRAYSEL":
                v, s, at = self.place(f)
                if at.number is not None or not self.split(v, s): self.put(v, s, at, changed(self.value(f))); return
                self.get(v, s, self.bits(32, 0))
                for n in range(s.words()): self.write((v, n), self.choice(self.compared("EQ", at, self.bits(at.w, n)), changed(self.now[v, n]), self.now[v, n]))   # each word keeps its own bits, not those of the word that is there
            else: raise Unread(f"a write in {f['type']}")
            return
        raise Unread(f"a write in {to['type']}")

    def reset(self, to):
        """a variable takes its first value, that is 0 unless one asks Verilator for something else; those of a function may be left as they are"""
        if to["type"] != "VARREF": raise Unread(f"a first value for {to['type']}")
        v = self.of(to); d = self.tree.at[v]; s = self.shape(d); first = self.fresh(s.width) if d.get("noReset") else self.bits(s.width, 0)
        if s.dims and not self.split(v, s): raise Unread("the first value of a large array")
        for k in range(s.words()) if s.dims else (None,): self.write(v if k is None else (v, k), first)

    def call(self, n):
        f = self.tree.at[n["funcp"]]; given, ports = n.get("argsp", []), f.get("argsp", [])
        if self.depth > 100 or len(given) != len(ports): raise Unread("a call")
        old, self.alias = self.alias, dict(self.alias); values = []
        for p, a in zip(ports, given):
            if p.get("direction") in ("REF", "CONSTREF", "OUTPUT", "INOUT") or self.shape(p).dims:
                if a["type"] != "VARREF": raise Unread("a call that gives a part of a variable")
                values.append((p, old.get(a["varp"], a["varp"])))
            else: self.alias, inner = old, self.alias; values.append((p, self.wider(self.value(a), self.shape(p).width))); self.alias = inner
        for p, x in values:
            if isinstance(x, Bits): self.alias.pop(p["addr"], None); self.write(p["addr"], x)
            else: self.alias[p["addr"]] = x
        for d in f.get("varsp", []): self.forget(d)
        self.depth += 1; done, out = self.now[self.done], self.now["#out"]; self.write(self.done, self.bits(1, 0)); self.write("#out", None); self.run([*f.get("initsp", []), *f.get("stmtsp", []), *f.get("finalsp", [])]); found = self.now["#out"]
        self.write(self.done, done); self.write("#out", out); self.depth -= 1; self.alias = old; return found

    def commit(self, v, s, at, parts):
        """parts of the element number `at` are written. Each element keeps its own bits, not those of the one that is there: this way what a vector register file writes, a byte at a time, has the same form as in our netlist"""
        if not parts: return
        there = self.get(v, s, at); many = at.number is None and self.split(v, s)
        for n in range(s.words()) if many else (None,):
            old = self.now[v, n] if many else there; here = self.compared("EQ", at, self.bits(at.w, n)) if many else self.bits(1, 1); new, end = [], 0
            for low, (on, w, x) in sorted(parts.items()):
                if low > end: new.append(self.part(old, end, low - end))
                new.append(self.choice(self.calculated("AND", on, here), x, self.part(old, low, w))); end = low + w
            if end < s.width: new.append(self.part(old, end, s.width - end))
            new = self.joined(*new[::-1])
            if many: self.write((v, n), new)
            else: self.put(v, s, at, new)

    def method(self, n):
        """the queue of the writes with <= to an array in a loop"""
        q = self.of(n["fromp"][0]); name, args = n["name"], n.get("pinsp", []); old = self.now.seen(q) or Queue()
        if old is LOST: raise Unread("a queue of writes with something in it that is not read")
        if name == "enqueue": x, *at = args; self.write(q, Queue([*old.items, (self.bits(1, 1), [self.value(a) for a in at], self.value(x))]))
        elif name == "commit" and args[0]["type"] == "VARREF":
            v = self.of(args[0]); s = self.shape(self.tree.at[v])
            waits, spot = {}, None   # {first bit: (on, bits, value)}, the parts of one element that are written one after the other
            for on, (*at,), x in old.items:
                mask = self.wider(at.pop(0), s.width) if len(at) > len(s.dims) else self.bits(s.width, ones(s.width)); k = self.position(at, s); x = self.wider(x, s.width)   # a mask: only a part of the element is written
                low = (mask.value & -mask.value).bit_length() - 1 if mask.number else 0; w = mask.value.bit_length() - low if mask.number else 0
                if not w or mask.value != ones(w) << low:   # not one part
                    self.commit(v, s, spot, waits); waits = {}; there = self.get(v, s, k); self.put(v, s, k, self.choice(on, self.calculated("OR", self.calculated("AND", x, mask), self.calculated("AND", there, self.flipped(mask))), there)); continue
                if waits and (not alike(k, spot) or any(low < a + b and a < low + w for a, (_, b, _) in waits.items())): self.commit(v, s, spot, waits); waits = {}
                spot = k; waits[low] = on, w, self.part(x, low, w)
            self.commit(v, s, spot, waits)
            self.write(q, Queue())
        elif name == "assign" and n["fromp"][0]["type"] == args[0]["type"] == "VARREF": self.assign(n["fromp"][0], args[0])
        elif name == "fill" and n["fromp"][0]["type"] == "VARREF" and self.split(q, s := self.shape(self.tree.at[q])):
            x = self.wider(self.value(args[0]), s.width)
            for k in range(s.words()): self.write((q, k), x)
        else: raise Unread(f"the method {name}")

    # ---------- the program: VerilatedEvalLoop::evalImpl
    def function(self, name, *given):
        f = self.functions.get(name)
        if f is None: return self.bits(1, 0)
        for p, x in zip(f.get("argsp", []), given): self.write(p["addr"], self.wider(x, self.shape(p).width))
        for d in f.get("varsp", []): self.forget(d)
        self.write(self.done, self.bits(1, 0)); self.write("#out", None); self.run([*f.get("initsp", []), *f.get("stmtsp", []), *f.get("finalsp", [])]); self.write(self.done, self.bits(1, 0)); out = self.now["#out"]; return self.bits(1, 0) if out is None else self.any(out)

    def possible(self, c):
        """c can be 1 where we are"""
        return self.found(*(self.is_(a, x) for a, x in self.path), self.is_(c, 1))

    def is_(self, a, x): return self.m.mk_term(Kind.EQUAL, [self.term(a), self.term(self.bits(1, x))])

    def found(self, *facts):
        """there may be a state with all these facts"""
        solver, count = timed_solver(self.m), [0]

        def enough(): count[0] += 1; return count[0] > STEPS[0]
        if time.process_time() > self.end: raise Round("too long")
        if self.asked > ASKED: raise Round("the program of Verilator goes round too many times")
        solver.configure_terminator(enough); found = solver.check_sat(*facts); self.asked += count[0] + 1; return found != bitwuzla.Result.UNSAT

    def until(self, work):
        """do {...} while (work(first time))"""
        start = dict(self.now), len(self.undo), len(self.path)

        def rounds(most):
            try: self.rounds(work, most); return True
            except Round:
                for u in self.undo[start[1]:][::-1]: self.back(u)
                del self.undo[start[1]:], self.path[start[2]:]; self.become(start[0]); return False
        if rounds(FEW): return
        for turns in (1, 2, 4):
            closed = self.settled(work, turns)
            if closed: return
            known = dict(self.now) if closed is not None else None; self.become(start[0])
        if rounds(TURNS): return
        if known is None: raise Enough("a loop of the scheduler with no known end")
        self.become(known)   # what it writes may have any value

    def rounds(self, work, most):
        """a round after the other, until it is sure that nothing changes; the solver is asked only when there is no other way"""
        turns = [0]

        def again(first):
            more = work(first); turns[0] += 1
            if most > FEW and more.number is None and turns[0] > 1 and not self.possible(more): return
            if turns[0] > most and more.number != 0: raise Round("a loop of the scheduler with no known end")
            self.branch(more, lambda: again(False), lambda: None)
        again(True)

    def become(self, state):
        """the state is this one: {variable: value}"""
        for k in [k for k in self.now if k not in state]:
            if self.undo: self.undo[-1].setdefault(k, self.now[k])
            del self.now[k]
        for k, x in state.items():
            if self.now.get(k) is not x: self.write(k, x)

    def equal(self, a, b):
        """the same value, for what is known without the solver"""
        if a is b: return True
        if isinstance(a, Bits) and isinstance(b, Bits): return a.w == b.w and self.term(a) == self.term(b)
        if isinstance(a, Queue) and isinstance(b, Queue): return a.items == b.items
        return not isinstance(a, (Bits, Queue)) and not isinstance(b, (Bits, Queue)) and not any(x is None or x is LOST for x in (a, b)) and a == b

    def settled(self, work, turns):
        """the state that a loop of the scheduler leaves, found without its rounds. In each round, `if (what this block reads has changed) {block}`. After `turns` rounds: any value for whatever changes from there on, and one more round from there, that
        stands for all of them. For each block it is proved that (1) `nothing that wakes it up has changed since the last round -> doing it again changes nothing` is so after every round, if it is so before it. The loop ends when nothing wakes up:
        so in what it leaves every one of these blocks can be done again, in any order and as many times as one likes, and nothing changes. Done until the values are no longer made of the `any value`, they are the values that the loop leaves,
        without the story of how it got there: a chain of 32 carries has one form instead of one for each round.
        True: everything is known; False: something still has any value; None: not even this can be said"""
        start, states, seen = dict(self.now), [], []; old = self.watch, self.skip; self.skip = False

        def one(first=False): states.append(dict(self.now)); self.watch = {}; work(first); seen.append(self.watch)
        try:
            for k in range(turns): one(not k)
            begin = dict(self.now); one(); any_, loose = {}, set()
            for _ in range(FEW * 20):
                self.become({**begin, **any_}); one(); before, new = states[-1], False
                for k, x in self.now.items():
                    if k[0] == "#" or self.equal(y := before.get(k), x): continue
                    if isinstance(x, Queue) or x is LOST or x is None: return None
                    if isinstance(x, Bits):   # only the bits that change
                        if y is None: y = x
                        out = [p if self.equal(p, q) and y is not x or p.term in loose else self.unread(w, "a loop of the scheduler") for at, w in self.pieces(x, y, most=1 << 20)[::-1] for p, q in [(self.part(y, at, w), self.part(x, at, w))]]
                        if all(p.term in loose for p, (at, w) in zip(out, self.pieces(x, y, most=1 << 20)[::-1]) if not self.equal(p, self.part(x, at, w))) and k in any_ and self.equal(self.joined(*out), y): continue
                        loose |= {p.term for p in out if p.term in self.lost}; any_[k] = self.joined(*out); new = True
                    elif k not in any_: any_[k] = self.any_array(x.sort(), "a loop of the scheduler"); loose.add(any_[k]); new = True
                if not new: break
                del states[-1], seen[-1]
            else: return None
            one(); chain = [*range(turns + 1)]; general = turns + 1; good = []
            for i, done in seen[general].items():
                if all(c.number == 0 for _, c, _ in done): continue
                holds = self.idle(i, None, 0, states, seen, False)
                for k in chain[1:]: holds = self.idle(i, k - 1, k, states, seen, holds)
                if holds and self.idle(i, general, general + 1, states, seen, True): good.append(done[0][0])
            self.watch = None; self.become(states[general]); reads, stale, free = {}, {id(n) for n in good}, set()
            for _ in range(FEW * 10 + 100 * len(good)):
                n = next((n for n in good if id(n) in stale), None)
                if n is None or time.process_time() > self.end: break
                stale.discard(id(n)); reads[id(n)], wrote = self.alone(n); new = []
                for k, x in wrote.items():
                    y = self.now.get(k); x = self.clear(y, x, loose, free)
                    if not self.equal(y, x): new.append(k); self.write(k, x)
                stale |= {i for i, x in reads.items() if any(k in x for k in new)}
            self.skip = True; work(False); work(False)
            return not any(self.made_of(self.now[k], loose, free) for k in any_ if k in self.now and (k[0] if isinstance(k, tuple) else k) not in self.passing)
        finally: self.watch, self.skip = old

    def idle(self, i, k, to, states, seen, holds):
        """in the state number `to`, if nothing wakes up the block i, doing it again changes nothing. k: the state of the round before, None at the beginning; holds: it was so there"""
        done = [x for x in seen[to].get(i, ()) if x[1].number != 0] or seen[to].get(i, ()); last = [x for x in seen[k].get(i, ()) if x[1].number != 0] or seen[k].get(i, ()) if k is not None else ()
        if not done or done[0][1].number == 1: return bool(done)   # it is done in any case
        if len(done) > 1 or len(last) > 1: return False
        n, c, _ = done[0]; now = dict(self.now); self.become(states[to]); reads, wrote = self.alone(n); same = self.equal_without(c); was = states[k] if k is not None else {}
        term = lambda x: self.term(x) if isinstance(x, Bits) else x; ways = []   # noqa: E731

        def alike_(a, b):
            """the same value, where nothing has changed. Verilator looks for what has changed as (a[0] ^ b[0]) | (a[1] ^ b[1]) | ..., word by word: all the words are cut in the same places"""
            if self.equal(a, b): return True
            if a is LOST or b is LOST or a is None or b is None or isinstance(a, Queue) or isinstance(b, Queue): return False
            if not isinstance(a, Bits) or not isinstance(b, Bits): return isinstance(a, Bits) == isinstance(b, Bits) and self.under(same, a) == self.under(same, b)
            if a.w != b.w: return False
            words = [[self.part(x, u, min(32, a.w - u)) for x in (a, b)] for u in range(0, a.w, 32)]; cuts = sorted({y for p, q in words for at, w in self.pieces(p, q, most=99) for y in (at, at + w)})
            for p, q in words:
                for at, to_ in itertools.pairwise(cuts):
                    if at >= p.w: break
                    x, y = (term(self.part(z, at, to_ - at)) for z in (p, q))
                    if x != y and (x, y) not in same.pairs and self.under(same, x) != self.under(same, y): return False
            return True
        if back := {v: was[v] for v, x in reads.items() if v in was and not self.equal(x, was[v]) and self.equal(x, states[to].get(v)) and alike_(x, was[v])}:   # what it reads has not changed: it is done on what was there before, that is written in the same way
            for v, x in back.items(): self.write(v, x)
            wrote = self.alone(n)[1]
        if last and (last[0][1].number == 1 or holds):
            if last[0][1].number != 0: ways.append(last[0][2])
            if last[0][1].number != 1: self.become(states[k]); ways.append(self.alone(n)[1])
        self.become(now)
        for v, x in wrote.items():
            y = states[to].get(v)
            if self.equal(x, y): continue
            if y is None or isinstance(x, Queue) or x is LOST or y is LOST: return False
            if ways and all(v in w and alike_(x, w[v]) for w in ways) and self.left(last[0], v, was, y): continue
            facts = [self.is_(c, 0), self.m.mk_term(Kind.DISTINCT, [term(x), term(y)])]
            if last and holds and last[0][1].number is None and all(isinstance(was.get(u), Bits) and isinstance(z, Bits) for u, z in ways[-1].items()):
                facts.append(functools.reduce(lambda a, b: self.m.mk_term(Kind.OR, [a, b]), [self.is_(last[0][1], 1), functools.reduce(lambda a, b: self.m.mk_term(Kind.AND, [a, b]), [self.m.mk_term(Kind.EQUAL, [term(was[u]), term(z)]) for u, z in ways[-1].items()], self.m.mk_true())]))
            if self.found(*(self.is_(a, x) for a, x in self.path), *facts): return False
        return True

    def left(self, last, v, was, y):
        """after the round, v has what this block has left there, or what was there before if the block has not been done"""
        _, c, wrote = last; return v in wrote and self.equal(self.merged(c, wrote[v], was.get(v)), y)

    def any_array(self, sort, why): self.count += 1; x = self.m.mk_const(sort, f"dirty{self.count}"); self.lost[x] = why; return x

    def clear(self, old, new, terms, free):
        """two forms of the same value: the bits of the old one where none of these terms is left stay as they are, so that it does not go on from a form to another one"""
        if old is None or not isinstance(old, Bits) and not self.made_of(old, terms, free): return new if old is None else old
        if not isinstance(old, Bits) or not isinstance(new, Bits) or old.w != new.w: return new
        return self.joined(*(self.part(new if self.made_of(x := self.part(old, at, w), terms, free) else old, at, w) for at, w in self.pieces(old, new, most=1 << 20)[::-1]))

    def made_of(self, x, terms, free):
        """one of these terms is inside of this value. free: those where it has been seen that there is none"""
        if isinstance(x, Bits) and x.number is not None: return False
        if isinstance(x, Queue) or x is LOST or x is None: return True
        if isinstance(x, Bits) and x.parts: return any(self.made_of(p, terms, free) for p in x.parts)
        todo, seen = [self.term(x) if isinstance(x, Bits) else x], set()
        while todo:
            y = todo.pop()
            if y in terms: return True
            if y not in seen and y not in free: seen.add(y); todo += y.children()
        free |= seen; return False

    def settle(self): self.until(lambda first: self.function("_eval_stl", self.bits(1, first)))

    def before(self, name):
        """gives every __Vtrigprevexpr of a function, where Verilator keeps what a signal was worth, the value of now, and returns them"""
        if name not in self.functions: return set()
        wanted = {y["varp"] for f in self.reached({name}) for y in T.walk(f) if y["type"] == "VARREF" and y.get("access") != "RD" and "__Vtrigprev" in self.tree.at[y["varp"]]["name"]}
        self.undo.append({}); self.function(name, self.bits(1, 1)); back = self.undo.pop(); kept = {k: self.now[k] for k in back if (k[0] if isinstance(k, tuple) else k) in wanted}
        for k, x in back.items():
            if x is None: self.now.pop(k, None)
            else: self.now[k] = x
        self.now.update(kept); return set(kept)

    def another(self, a):
        """a value that is surely not this one; a large array is one term, and one word of it is enough"""
        if isinstance(a, Bits): return self.flipped(a)
        first = self.m.mk_bv_value(a.sort().array_index(), 0); return self.m.mk_term(Kind.ARRAY_STORE, [a, first, self.m.mk_term(Kind.BV_NOT, [self.m.mk_term(Kind.ARRAY_SELECT, [a, first])])])

    def step(self):
        """one call of eval()"""
        self.function("_eval_sample"); self.until(lambda first: self.function("_eval_ico", self.bits(1, first)))

        def active(_): return self.function("_eval_act")

        def inactive(_): self.until(active); return self.function("_eval_inact")

        def later(_): self.until(inactive); return self.function("_eval_nba")

        def observed(_): self.until(later); return self.function("_eval_obs")

        def reactive(_): self.until(observed); return self.function("_eval_react")
        self.until(reactive); self.function("_eval_postponed")


class Written(Formula):
    """the operations of the netlist, written by a Machine: what is the same on the two sides becomes the same term, and there is nothing left to ask. Its operations are tried one by one against ops.py by test_proof.py"""
    machine = None

    def made(self, op, w, args, numbers, tick, term=None):
        k = self.machine; term = term or self.terms[tick].get
        if op == "memr" and isinstance(words := self.memories[tick][args[0]], list): return self.word_of(words, term(args[1]))
        if op == "memr" or k is None: return super().made(op, w, args, numbers, tick, term)
        count, k.count = k.count, 0; t = [k.value_of_term(term(a)) for a in args]
        if op == "const": out = k.bits(w, numbers[0])
        elif op in PLAIN: out = k.calculated(op.upper(), *t)
        elif op in ORDERED: out = k.compared(ORDERED[op], *t)
        elif op in QUOTIENTS: out = k.divided(QUOTIENTS[op], *t)
        elif op == "mux": out = k.choice(*t)
        elif op == "extract": out = k.part(t[0], numbers[0], w)
        elif op == "concat": out = k.joined(*t)
        elif op == "repl": out = k.joined(*t * (w // t[0].w))
        else: out = k.shifted(MOVED[op], t[0], t[1], w)
        k.count = count; return k.term_of_value(out)

    def word_of(self, words, at):
        """the word at this address of a memory that is given word by word ([Bits]), chosen as Model.chosen does; 0 past the end"""
        k = self.machine; count, k.count = k.count, 0; at = k.value_of_term(at); need = max(1, (len(words) - 1).bit_length())
        out = k.chosen(k.part(at, 0, need) if at.w > need else k.wider(at, need), words)
        if 1 << at.w > len(words): out = k.choice(k.compared("LT", at, k.bits(at.w, len(words))), out, k.bits(out.w, 0))
        k.count = count; return k.term_of_value(out)

    def written(self, j, words, on, at, x, term):
        """the words of memory j after a write, one by one. at, x: nodes. What the new value takes from the word that was there (a byte that is not written) is, for each word, its own"""
        k = self.machine; nodes = self.fnx.nodi; begin = self.memories[0][j]; own = lambda i: i in nodes and nodes[i][0] == "memr" and list(nodes[i][2]) == [j, at]   # noqa: E731
        after, order, todo = {}, [], [(x, False)]   # after: {node: it is made from such a word}
        while todo:
            i, done = todo.pop()
            if done:
                after[i] = own(i) or any(after.get(a, False) for a in nodes[i][2][nodes[i][0] == "memr":])
                if after[i] and not own(i): order.append(i)
            elif i not in after: after[i] = False; todo += [(i, True), *((a, False) for a in nodes[i][2][nodes[i][0] == "memr":])] if i in nodes else []
        every = after.get(x, False) and len(order) * len(words) < WORK // 10; reads = [i for i in after if own(i)]; count, k.count = k.count, 0; on, at_, out = k.value_of_term(on), k.value_of_term(term(at)), []
        for n, old in enumerate(words):
            if n >> at_.w: out.append(old); continue
            new = term(x)
            if every:
                memo = {i: k.term(begin[n]) for i in reads}
                for i in order: op, w, args, numbers = nodes[i]; memo[i] = self.made(op, w, args, numbers, 0, lambda a, memo=memo: memo[a] if a in memo else term(a))
                new = memo[x]
            out.append(k.choice(on, k.choice(k.compared("EQ", at_, k.bits(at_.w, n)), k.value_of_term(new), old), old))
        k.count = count; return out


class Ours(Written):
    """the netlist, for the same solver"""

    def __init__(self, net, fnx, manager, machine=None): super().__init__(net, fnx, manager); self.machine = machine

    def tick(self, inputs, state, memories):
        """function that gives the term of a node, from the terms of the inputs, of the registers and of the memories"""
        known = {**inputs, **state}; fnx = self.fnx; self.memories = (memories, {})

        def term(i):
            todo = [i]
            while todo:
                x = todo[-1]
                if x in known: todo.pop(); continue
                op, w, args, numbers = fnx.nodi[x]; missing = [a for a in args[op == "memr":] if a not in known]
                if missing: todo += missing
                else: known[x] = self.made(op, w, args, numbers, 0, known.get)
            return known[i]
        return term

    def words(self):
        """{memory: any content}, with addresses as wide as the widest one that is used"""
        out, m, fnx = {}, self.manager, self.fnx
        for j, d in fnx.mems.items():
            at = max(1, (d["profondita"] - 1).bit_length(), *(fnx.larghezze[a] for _, a, _ in d["scritture"]), *(fnx.larghezze[a[1]] for op, _, a, _ in fnx.nodi.values() if op == "memr" and a[0] == j))
            out[j] = m.mk_const(m.mk_array_sort(m.mk_bv_sort(at), m.mk_bv_sort(d["larghezza"])), f"m{j}")
        return out

    def after(self, term, state, edges):
        """({register: term}, {memory: term}) at the end of a tick where these edges of the clocks happen. term: what `tick` has given back"""
        m, fnx = self.manager, self.fnx; on = lambda i: m.mk_term(Kind.EQUAL, [term(i), self.one]); later, stored = {}, dict(self.memories[0]); mux = lambda *x: self.made("mux", 0, x, (), 0, lambda y: y)   # noqa: E731
        for i, d in fnx.regs.items():
            (domain, gate), reset = fnx.dom_reg[i], fnx.areset.get(i); new = state[i]
            if domain in edges:
                new = mux(term(reset[0]), term(reset[1]), term(d["next"])) if reset else term(d["next"])
                if gate is not None: new = mux(term(gate), new, state[i])
            later[i] = mux(term(reset[2]), term(reset[1]), new) if reset else new
        for j, d in fnx.mems.items():
            for (en, at, x), (domain, gate) in zip(d["scritture"], fnx.dom_memw.get(j, [])):
                if domain in edges and isinstance(stored[j], list): stored[j] = self.written(j, stored[j], term(en) if gate is None else self.made("and", 1, (term(en), term(gate)), (), 0, lambda y: y), at, x, term)
                elif domain in edges: stored[j] = m.mk_term(Kind.ITE, [on(en) if gate is None else m.mk_term(Kind.AND, [on(en), on(gate)]), m.mk_term(Kind.ARRAY_STORE, [stored[j], self.wider(term(at), stored[j].sort().array_index().bv_size()), term(x)]), stored[j]])
        return later, stored

    def late(self, j, stored, writes, term):
        """memory j with the writes that a clock made inside is still about to do, as Side.values counts them. writes: [(condition, address, value)], nodes"""
        m = self.manager
        for on, at, x in writes:
            if isinstance(stored, list): stored = self.written(j, stored, term(on), at, x, term); continue
            a = term(at); size = stored.sort().array_index().bv_size(); w = a.sort().bv_size(); wide = max(w, size, 32) + 1
            inside = m.mk_term(Kind.BV_ULT, [self.wider(a, wide), m.mk_bv_value(m.mk_bv_sort(wide), self.fnx.mems[j]["profondita"])]); a = m.mk_term(Kind.BV_EXTRACT, [a], [size - 1, 0]) if w > size else self.wider(a, size)
            stored = m.mk_term(Kind.ITE, [m.mk_term(Kind.AND, [m.mk_term(Kind.EQUAL, [term(on), self.one]), inside]), m.mk_term(Kind.ARRAY_STORE, [stored, a, term(x)]), stored])
        return stored


class Widths:
    """the widths of the nodes of a graph, as those of a circuit"""

    def __init__(self, g): self.g = g

    def __getitem__(self, i): return self.g.width(i)


class Rest(Written):
    """what a node of the graph of the translator is worth in a circuit at rest, as Netlist.reader says it for numbers"""

    def __init__(self, net, fnx, m, k, before, inputs, state, memories, marks=None):
        """marks: {name of a register of Netlist.helpers: its value}, instead of the one of Netlist.rest"""
        super().__init__(net, fnx, m.m); self.machine, m = m, m.m; self.marks = marks or {}; self.k, self.before, self.state, self.kept, self.done = k, before, state, memories, {}; self.given = {n: inputs[i] for i, n, _ in fnx.ingressi}; self.larghezze, self.fnx = Widths(net.g), self   # `made` only asks for the widths
        self.senses = {s.index: s for s in net.senses.values()}

    def under(self, i):
        """(the nodes that this one needs, what it is worth once they are known)"""
        net, m = self.net, self.manager; op, w, args, numbers = net.g.nodes[i]; bits = lambda x: m.mk_bv_value(m.mk_bv_sort(w), x)   # noqa: E731
        if op in ("in", "was", "clock"): n = numbers[0]; return (), lambda: bits(self.before[n]) if n in self.before else self.given[n] if n in self.given else m.mk_const(m.mk_bv_sort(w), f"{n}~old")
        if op == "state": j = net.state_ids.get(tuple(numbers)); return (), lambda: m.mk_const(m.mk_bv_sort(w), f"unknown{i}") if j is None else self.state[j]
        if op == "level": return (), lambda: self.marks[numbers[0]] if numbers[0] in self.marks else bits(net.rest(numbers[0], self.before, self.k))
        if op == "past": x = net.free.resolve(numbers[0]); return (x,), lambda: self.done[x]
        if op == "memr" and numbers[0] in net.memory_ids:
            j = net.memory_ids[numbers[0]]; memory = self.kept[j]
            if isinstance(memory, list): return (args[0],), lambda: self.word_of(memory, self.done[args[0]])
            size = memory.sort().array_index().bv_size(); wide = net.g.width(args[0]) + 32
            return (args[0],), lambda: m.mk_term(Kind.ITE, [m.mk_term(Kind.BV_ULT, [self.wider(self.done[args[0]], wide), m.mk_bv_value(m.mk_bv_sort(wide), net.shape(numbers[0]).words())]), m.mk_term(Kind.ARRAY_SELECT, [memory, self.cut(self.done[args[0]], size)]), bits(0)])
        if op in ("junk", "aref", "memr"): return (), lambda: m.mk_const(m.mk_bv_sort(w), f"unknown{i}")
        if not args and op != "const": x = self.senses[numbers[0]].free; return (x,), lambda: self.done[x]
        return args, lambda: self.made(op, w, args, numbers, 0, self.done.get)

    def cut(self, x, w): n = x.sort().bv_size(); return self.wider(x, w) if n <= w else self.manager.mk_term(Kind.BV_EXTRACT, [x], [w - 1, 0])

    def term(self, i, when=0):
        stack = [i]
        while stack:
            needs, work = self.under(stack[-1]); missing = [x for x in needs if x not in self.done]
            if len(stack) > 100_000: raise Unread("a signal made from itself")
            if missing: stack += missing
            else: self.done[stack.pop()] = work()
        return self.done[i]


class Proof:
    """same: how many outputs, registers and memories can never differ, in one of the ticks of the pattern of the clocks; differ: {name: (ours, theirs)} for those where the solver has found that they do, wrong: those of them where what Verilator gives has nothing in it that is not known, open: {name: why} for those where
    it has not answered, or that have something in them that is not read. scenes: [(number of the tick, {leaf: value})], where they differ, as solver.Limits calls the leaves; ("old", name): what an input was worth before.
    reason: why something has not been asked at all.

    It is a proof by induction. What is taken for granted of a state at rest (the bits that nobody writes have their first value, an open latch has the value of what enters, a register added by the translation remembers what it has to) comes
    from the translator, that may be wrong: so all of it is asked again of the state that the tick leaves. Only a register added by the translation may be behind by
    one tick, because what comes out of the circuit makes up for it: those that are found so (loose) are then taken with any value, and all is asked again. The first state of all is not looked at here: the bench starts from there every time"""

    def __init__(self, net, fnx, folder, clocks, end=None):
        """end: when to stop, for a circuit that is looked at with more than one pattern of its clocks (check.py)"""
        self.net, self.fnx, self.end = net, fnx, end or time.process_time() + SECONDS; self.loose, self.unsettled = set(), set(); own = tempfile.mkdtemp(prefix="proof_"); self.reason = None
        self.reached = self.visited()
        try:
            try: self.run(T.last(folder), folder, clocks)
            except Repeated: self.run(scoped(net.tree.source, own), own, clocks)
        except (Unread, T.Stop) as e: self.reason = str(e)
        except RecursionError: self.reason = "too deep"
        finally: shutil.rmtree(own, ignore_errors=True)

    def visited(self):
        """[(tick, {node of an input or register: value}, {memory: words})]: states at rest where our circuit really goes from its beginning, each one just before the edges of this tick. What the proof takes for granted has to be true in all of them
        (ask): a rule that is not would take away the states that count, and everything after it would be `proved` of a circuit that does not exist"""
        out, fnx, stop = [], self.fnx, time.process_time() + VISIT
        if not fnx.domini_usati(): return out
        for seed in range(2):
            i, r, now = interprete2.Interprete2(fnx), random.Random(seed), {}
            for k in range(VISITED):
                if time.process_time() > stop: break
                if k: out.append((i.tick_reale(), {**i.I, **i.R}, {j: list(x) for j, x in i.M.items() if len(x) <= SMALL}))   # with the inputs of the tick before
                for _, n, w in fnx.ingressi:
                    if n not in now or r.random() < 0.3: now[n] = r.choice((0, 0, 1, (1 << w) - 1, r.getrandbits(w), r.getrandbits(w)))
                i.imposta(now); i.fronte()
        random.Random(0).shuffle(out); return out

    def run(self, tree, folder, clocks):
        fnx = self.fnx; self.left_out = False; self.same, self.differ, self.wrong, self.open, self.scenes, self.effort = 0, {}, set(), {}, [], EFFORT; used = fnx.domini_usati(); names = {n for _, n, _ in fnx.ingressi}
        levels = lambda t: {n: int(t >= f and (t - f) // (p // 2) % 2 == 0) for n, (p, f) in clocks.items()}   # noqa: E731
        if any(n.startswith("junk~") for n in names): raise Enough("a translation with values that nobody knows")
        if not used and clocks: pattern, used = clocks, {x for n in clocks for x in (n, n + "~")}   # our circuit follows no clock: Verilator may, if something has been lost
        else: pattern = fnx.clocks
        if not used: self.tick(tree, folder, None, 0, 0, (), [{}] * 2); return
        whole, turns = calendario.tick_attivi(pattern, used); last = turns[-1][0] - whole; added = {fnx.regs[r]["nome"] for r in self.net.added_ids.values()} - self.loose
        for turn, (t, edges) in enumerate(turns):   # from the tick before, when everything was at rest, up to this one
            way = [levels(u + whole if u < 0 else u) for u in range(last, t + 1)]; last = t; self.tick(tree, folder, turn, t, turns[(turn + 1) % len(turns)][0], edges, [x for k, x in enumerate(way) if not k or k > len(way) - 3 or x != way[k - 1]], whole)
            if behind := added & {*self.differ, *self.open}: self.loose |= behind; return self.run(tree, folder, clocks)
            if late := {n.removesuffix("~reset") for n in (*self.differ, *self.open) if n.endswith("~reset")}: self.unsettled |= late; return self.run(tree, folder, clocks)   # a reset that is itself a register, and goes up at the end of a tick: the register that it clears has not been cleared yet
        if self.left_out: raise Enough("WRONG RULE: a state where the circuit goes is left out")   # not one of those that are found at the end and taken away

    def sure(self, n):
        """is this output, register or memory proved in all the ticks?"""
        whole = lambda x: x.partition("[")[0]   # noqa: E731
        return not self.reason and self.same > 0 and whole(n) not in map(whole, (*self.differ, *self.open))

    def said(self):
        """for the result of the comparison"""
        if self.reason: return f", NOT PROVED: {self.reason}"
        left = {**{n: "" for n in self.differ}, **{n: f" ({why})" if why != "too hard" else "" for n, why in self.open.items()}}; total = self.same + len(left)
        return "" if not total else ", proved for all the states" if not left else f", proved {self.same} of {total}, NOT PROVED {', '.join(n + why for n, why in [*left.items()][:3])}"

    def tick(self, tree, folder, turn, k, following, active, way, whole=1):
        """tick number k. A state at rest with some inputs, the edges that start nothing, new inputs, then the edges of this tick. way: the levels of the clocks in all these moments; following: the number of the tick after this one"""
        before, after = way[0], way[-1]; visits = [x[1:] for x in self.reached if turn is not None and (x[0] - k) % whole == 0][:VISITS]
        net, fnx, halves = self.net, self.fnx, self.net.tree.halves; m = bitwuzla.TermManager(); model = Model(tree, folder, m); model.end = self.end; names = model.names; const = lambda w, n: m.mk_const(m.mk_bv_sort(w), n)   # noqa: E731
        number = lambda w, x: m.mk_bv_value(m.mk_bv_sort(w), x); same = lambda a, b: m.mk_term(Kind.EQUAL, [a, b])   # noqa: E731
        old, inputs = ({i: number(w, level[n]) if n in level else const(w, f"{n}{when}") for i, n, w in fnx.ingressi} for when, level in (("~old", before), ("", way[-2]))); state = {i: const(d["larghezza"], f"r{i}") for i, d in fnx.regs.items()}
        size = {j: max(1, (d["profondita"] - 1).bit_length()) for j, d in fnx.mems.items()}; memories = Ours(net, fnx, m).words(); address = {j: x.sort().array_index().bv_size() for j, x in memories.items()}
        toggles = {x[3][0]: r for i, r in net.added_ids.items() if (x := net.g.nodes[i])[0] == "level"}; toggles = [(up, state[r], down, toggles[down], up[2:].strip(":") or next(iter(net.period))) for up, r in toggles.items() if up.startswith("up") and (down := "down" + up[2:]) in toggles]
        flip = lambda a, n, levels: m.mk_term(Kind.BV_XOR, [a, number(1, levels[n])])   # noqa: E731   the two registers that say the level of a clock, one written on each of its edges: only if they are the same or not counts
        marks = {x: y for up, a, down, _, n in toggles for x, y in ((up, a), (down, flip(a, n, before)))}; worth = Rest(net, fnx, model, k, before, old, state, memories, marks).term
        state.update({r: worth(i) for i, r in net.added_ids.items() if fnx.regs[r]["nome"] not in self.loose})
        first = Ours(net, fnx, m).tick(old, state, memories)

        # Verilator: what its first instructions leave, then any state, then everything that follows from it
        model.still = {*names.values()} - model.moving
        for v, n in (*net.inputs.items(), *net.outputs.items()):   # a port that is called `\y[0] ` is y_0_ for us
            if n not in names and net.names[v].strip() in names: names[n] = names[net.names[v].strip()]
        places = {v: names[net.names[v]] for v in {*(v for v, _ in net.state_ids), *net.memory_ids} if net.names[v] in names}
        model.single |= {places[v] for v, _ in net.state_ids if v in places} | {names[n] for n in (*net.inputs.values(), *net.outputs.values()) if n in names}; kept = {places[v] for v in net.memory_ids if v in places}; model.single -= kept; model.plain -= kept
        for x in ("_eval_static", "_eval_initial"): model.function(x)
        started = dict(model.now); begun = {x: y for x, y in model.now.items() if (x[0] in model.moving and model.changes(x) if isinstance(x, tuple) else x in model.moving)}
        for x in begun: del model.now[x]
        for x in {x[0] for x in begun if isinstance(x, tuple)} & {x[0] for x in model.now if isinstance(x, tuple)}:   # an array where some elements never change
            for j in range((s := model.shape(tree.at[x])).words()): model.now.setdefault((x, j), model.fresh(s.width))
        for x in [x for x in model.now if (x[0] if isinstance(x, tuple) else x) in kept]: del model.now[x]   # its words are those of our memory

        def send(leaves):
            """the values of the inputs that are not clocks"""
            given = {n: leaves[i] for i, n, _ in fnx.ingressi}
            for v, n in net.inputs.items():
                s, to = net.shape(v), names.get(n)
                if to is None: raise Enough("an input that is not there")
                if s.dims and not model.split(to, s): raise Enough("a port that is a large array")
                for j, x in enumerate(ports(n, s)):
                    if n not in before: model.now[(to, j) if s.dims else to] = Bits(s.width, given[x]) if x in given else model.fresh(s.width)

        def clocks(levels):
            for n, x in levels.items():
                if n in names: model.now[names[n]] = model.bits(1, x)
        for name, v in names.items():
            if name.startswith("__V") and "Triggered" in name or name.startswith(("__Vdly_Set", "__Vdly_Mask")):
                for x in model.whole(v): y = model.now[x]; model.now[x] = model.bits(y.w, 0) if isinstance(y, Bits) else m.mk_const_array(y.sort(), number(y.sort().array_element().bv_size(), 0))   # nothing waits
        send(old); clocks(before)
        for (v, j), i in net.state_ids.items():
            s = net.shape(v)
            if v not in places: continue
            if not model.split(places[v], s): raise Enough("a large array of registers")
            model.now[(places[v], j) if s.dims else places[v]] = Bits(s.width, state[i]) if (v, j) not in net.views else model.fresh(s.width)
        for v in {v for v in net.registers if v not in net.memory_ids and net.names[v] in names}:
            s, to = net.shape(v), names[net.names[v]]
            for j in range(s.words()) if model.split(to, s) else ():
                if (v, j) not in net.live and v not in halves: model.now[(to, j) if s.dims else to] = model.bits(s.width, net.initial_value(v, j))   # an element that no process writes is a constant
        apart = dict(memories)   # those of a few words, word by word: so the two sides choose among the same terms
        for v, j in net.memory_ids.items():
            if v not in places: raise Enough("a memory that is not there")
            s = net.shape(v)
            if model.split(places[v], s): apart[j] = [Bits(s.width, m.mk_term(Kind.ARRAY_SELECT, [memories[j], number(address[j], x)])) for x in range(s.words())]
        outs = dict(fnx.uscite); ours = Ours(net, fnx, m, model); term = ours.tick(old, state, apart)
        shown = lambda ours, term, words, v: ours.late(net.memory_ids[v], words[net.memory_ids[v]], [[outs[n] for n in w] for w in net.late_writes.get(v, ())], term)   # noqa: E731   what Verilator has already written
        for v in net.memory_ids:
            words = shown(ours, term, apart, v); model.now.update({(places[v], x): y for x, y in enumerate(words)} if isinstance(words, list) else {places[v]: words})
        idle = {v for p in net.edge + net.comb if not p.runner for v in net.written(p.node)}   # nothing that is compared needs them, and the translator has not looked at what writes them
        read = {v for p in net.edge + net.comb for v in net.written(p.node, "RD")}; idle |= {v for v, n in net.names.items() if n.split(".")[-1].startswith("__V") and v not in read}   # what Verilator adds for an assertion (Netlist.drop)
        rules, fixed = [], []; zero = lambda w: model.bits(w, 0)   # noqa: E731   fixed: [(variable of Verilator, ours, element, the bits that nobody writes)]
        late = {v for p in net.initial if p.runner for v, how in p.runner.kinds.items() if "<=" in how}   # an `initial` writes it with <=: `started` has the value from before, and the last one is there only at the end of time 0. If ours is wrong, the bench sees it from the beginning
        for v, n in net.names.items():   # a bit that nobody writes never changes
            if (to := names.get(n)) not in model.moving or v in net.memory_ids or not (s := net.shape(v)).width or s.dims and not model.split(to, s): continue
            for j in range(s.words()):
                left = ones(s.width) ^ net.driven_bits(v, j); x = (to, j) if s.dims else to
                if not left or v in net.inputs or v in idle or v in halves: continue
                first_ = model.calculated("AND", model.bits(s.width, net.initial_value(v, j)) if v in late else y if isinstance(y := started.get(x), Bits) else zero(s.width), model.bits(s.width, left)); now = model.now.get(x); fixed.append((x, v, j, left))
                if now is None: model.now[x] = model.calculated("OR", model.calculated("AND", model.fresh(s.width), model.bits(s.width, ones(s.width) ^ left)), first_)
                else: rules.append(same(model.term(model.calculated("AND", now, model.bits(s.width, left))), model.term(first_)))
        for v, n in net.names.items():   # the same for the elements of an array that is one term
            if (to := names.get(n)) not in model.moving or v in net.memory_ids or v in idle or v in net.inputs or v in halves or not self.array(net, v, model, to): continue
            s = net.shape(v); wide = model.array(s).array_index().bv_size(); full = ones(s.width); left = [full ^ net.driven_bits(v, j) for j in range(s.words())]; begin = started.get(to); some = [j for j, x in enumerate(left) if x != full]; few = 2 * len(some) <= len(left)
            begin = begin if begin is not None and not isinstance(begin, Bits) else m.mk_const_array(model.array(s), number(s.width, 0))
            for j, x in sorted(net.init_array.get(v, {}).items()) if v in late else (): begin = m.mk_term(Kind.ARRAY_STORE, [begin, number(wide, j), number(s.width, x)])
            now = begin if few else m.mk_const(model.array(s), f"any{to}")
            if not any(left) or min(len(some), len(left) - len(some)) > LARGE // 4: continue
            for j in range(s.words()):
                at = number(wide, j); first_ = Bits(s.width, m.mk_term(Kind.ARRAY_SELECT, [begin, at]))
                if left[j] == full if few else not left[j]: continue
                now = m.mk_term(Kind.ARRAY_STORE, [now, at, first_.term if left[j] == full else model.term(model.calculated("OR", model.calculated("AND", model.fresh(s.width), model.bits(s.width, full ^ left[j])), model.calculated("AND", first_, model.bits(s.width, left[j]))))])
            model.now[to] = now
        for v, to in places.items():
            s = net.shape(v)
            for j in range(s.words()) if s.dims and v not in net.memory_ids else (): model.now.setdefault((to, j), model.fresh(s.width))
        for v in {x[0] for x in model.now if isinstance(x, tuple)}:   # a wire where only some elements are known already
            for j in range((s := model.shape(tree.at[v])).words()): model.now.setdefault((v, j), model.fresh(s.width))
        for name, v in names.items():
            if name.startswith("__V") and name.endswith("DidInit"): model.now[v] = model.bits(1, name != "__VstlDidInit")   # these are only for the first time
        for x in model.before("_eval_stl"): model.now[x] = model.another(model.now[x])   # at the beginning everything is worked out
        model.settle(); clocked = model.before("_eval_act"); model.before("_eval_ico"); big = {v: model.now[to] for v, n in net.names.items() if (to := names.get(n)) in model.moving and v not in net.memory_ids and v not in halves and to in model.now and isinstance(to, str) and self.array(net, v, model, to)}   # nothing has just changed
        fixed = [(x, v, j, left, model.calculated("AND", model.now[x], model.bits(model.now[x].w, left))) for x, v, j, left in fixed]

        def resets(term, worth, state):
            """[(register, when a reset is active, what it is worth then)]: a reset that is active has already done what it does"""
            out = [(i, same(term(on), number(1, 1)), term(value)) for i, (_, value, on) in fnx.areset.items()]
            for s in [s for s in net.senses.values() if s.level]:
                for i in {i for p in net.edge if s in p.senses for v in p.runner.writes for j in net.elements(p, v) if v not in net.memory_ids and (i := net.state_ids.get((v, j))) is not None}: out.append((i, same(worth(s.free), number(1, int(s.kind == "POS"))), term(fnx.regs[i]["next"])))
            return [x for x in out if fnx.regs[x[0]]["nome"] not in self.unsettled]
        rules += [m.mk_term(Kind.IMPLIES, [on, same(state[i], x)]) for i, on, x in resets(first, worth, state)]
        there = lambda v, j: model.term_of_value(model.value_of(places[v], j if net.shape(v).dims else None)); worn = {(v, j): there(v, j) for v, j in net.state_ids if v in places}   # noqa: E731
        rules += [same(first(outs[net.views[x]]) if x in net.views else state[i], worn[x]) for x, i in net.state_ids.items() if x in worn and (x in net.views or x[0] in net.latches)]   # a latch that is open has the value of what enters. Where there is a view, the register of the netlist may have anything as long as the view is right
        pairs, terms = [], {}

        def look(level, inputs):
            """what comes out, with these levels of the clocks: ours and theirs"""
            key = (inputs is old, *(level.get(n) for _, n, _ in fnx.ingressi))
            if key not in terms: terms[key] = Ours(net, fnx, m, model).tick({i: number(w, level[n]) if n in level else inputs[i] for i, n, w in fnx.ingressi}, state, apart)
            for v, n in net.outputs.items():
                if v in net.clock_outputs and level is not way[-2]: continue   # only the clock: ours is worth the level before the edge, always
                s = net.shape(v)
                if names.get(n) is None or s.dims and not model.split(names[n], s): raise Unread("an output that is a large array")
                for j, x in enumerate(ports(n, s)):
                    pair = x, terms[key](outs[x]), model.term_of_value(model.value_of(names[n], j if s.dims else None))
                    if pair not in pairs: pairs.append(pair)
        look(before, old)
        for level in way[1:-1]: clocks(level); model.step(); look(level, old)   # the edges that start nothing: if the translation has lost what an output does with the level of a clock, this is the only place where it is seen
        send(inputs)
        for x in model.before("_eval_ico") - clocked: model.now[x] = model.another(model.now[x])   # as if every input had changed: this only chooses what is worked out again
        model.step(); look(way[-2], inputs); ours = Ours(net, fnx, m, model); term = ours.tick(inputs, state, apart)
        clocks(after); model.step(); edges = {*active, "*"}
        later, stored = ours.after(term, state, edges)
        ours = Ours(net, fnx, m, model); end = ours.tick(inputs, later, stored); label = lambda v, j: net.names[v] + (f"[{j}]" if net.shape(v).dims else "")   # noqa: E731
        for (v, j), i in net.state_ids.items():
            if v in places: pairs.append((label(v, j), end(outs[net.views[v, j]]) if (v, j) in net.views else later[i], there(v, j)))
        # what has been taken for granted at the beginning holds again: for the bits that nobody writes, for what only Verilator writes, for the registers added by the translation and for those with a reset
        pairs += [(label(v, j), model.term(x), model.term(model.calculated("AND", model.now[to], model.bits(x.w, left)))) for to, v, j, left, x in fixed if (v, j) not in net.state_ids]
        for v in {v for v in net.registers if v not in net.memory_ids and net.names[v] in names}:
            s, to = net.shape(v), names[net.names[v]]
            pairs += [(label(v, j), number(s.width, net.initial_value(v, j)), model.term_of_value(model.value_of(to, j if s.dims else None))) for j in (range(s.words()) if model.split(to, s) and v not in idle and v not in halves else ()) if (v, j) not in net.live and (v, j) not in net.state_ids]
        for v, x in big.items():   # only the elements that nobody writes
            still = [j for j in range(net.shape(v).words()) if not net.driven_bits(v, j)] if v not in idle else []; runs = [(k, len([*same_])) for k, same_ in ((next(z), [0, *z]) for _, z in itertools.groupby(still, key=lambda j, c=itertools.count(): j - next(c)))]
            if still and model.now[names[net.names[v]]] != x:
                any_ = const(x.sort().array_index().bv_size(), f"any{v}"); rules.append(functools.reduce(lambda a, b: m.mk_term(Kind.OR, [a, b]), [m.mk_term(Kind.BV_ULT, [m.mk_term(Kind.BV_SUB, [any_, number(any_.sort().bv_size(), k)]), number(any_.sort().bv_size(), n)]) if n < 1 << any_.sort().bv_size() else m.mk_true() for k, n in runs])); pairs.append((net.names[v], *(m.mk_term(Kind.ARRAY_SELECT, [y, any_]) for y in (x, model.now[names[net.names[v]]]))))
        ids = {fnx.regs[r]["nome"][1:]: r for r in net.added_ids.values()}; marks = {x: y for up, _, down, _, n in toggles for x, y in ((up, later[ids[up]]), (down, flip(later[ids[up]], n, after)))}
        worth = Rest(net, fnx, model, following, after, inputs, later, stored, marks).term; pairs += [(fnx.regs[r]["nome"], later[r], worth(i)) for i, r in net.added_ids.items() if fnx.regs[r]["nome"] not in self.loose]
        pairs += [(fnx.regs[i]["nome"] + "~reset", later[i], m.mk_term(Kind.ITE, [on, x, later[i]])) for i, on, x in resets(end, worth, later)]
        spots = {j: {term(a[1]) for op, _, a, _ in fnx.nodi.values() if op == "memr" and a[0] == j} | {term(a) for _, a, _ in d["scritture"]} for j, d in fnx.mems.items()}   # the words that a scene has to say
        for v, j in net.memory_ids.items():
            s = net.shape(v)
            words = shown(ours, end, stored, v)
            if model.split(places[v], s): pairs += [(f"{net.names[v]}[{x}]", model.term(words[x]), model.term(model.now[places[v], x])) for x in range(s.words())]; continue
            any_ = const(address[j], f"any{j}"); spots[j].add(any_); rules.append(m.mk_term(Kind.BV_ULE, [any_, number(address[j], s.words() - 1)])); pairs.append((net.names[v], *(m.mk_term(Kind.ARRAY_SELECT, [x, any_]) for x in (words, model.now[places[v]]))))
        self.ask(m, model, rules, pairs, turn, memories, spots, {**{("old", n): old[i] for i, n, _ in fnx.ingressi if n not in before}, **{n: inputs[i] for i, n, _ in fnx.ingressi if n not in before}, **{x: worn.get(x, state[i]) for x, i in net.state_ids.items()}}, {**{i: old[i] for i, n, _ in fnx.ingressi if n not in before}, **state}, visits)

    @staticmethod
    def array(net, v, model, to):
        """a variable that is one term of the solver: an array too large to be looked at word by word"""
        s = net.shape(v); return bool(s and s.width and s.dims) and not model.split(to, s)

    def ask(self, m, model, rules, pairs, turn, memories, spots, leaves, known, visits):
        """can one of these pairs be different? leaves: {name: term} of what a scene has to say"""
        solver, least, sizes = None, used(), {}; count = [0]; most = STEPS[1]; words = [(v, j) for v, j in self.net.memory_ids.items()]

        def enough(): count[0] += 1; return count[0] > most or not count[0] % 256 and used() > least + SPACE

        def begin():
            """a solver that knows the rules and nothing else: what it has learned for one question stays, and with wide multiplications it takes gigabytes"""
            nonlocal solver
            solver = None; solver = timed_solver(m); solver.configure_terminator(enough)
            for x in rules: solver.assert_formula(x)

        def value(x): return int(solver.get_value(x).value(10))

        def gates(*terms):
            """about how many gates the solver writes for these, before it can be stopped; it does not go on after GATES"""
            todo, seen, size = [*terms], set(), 0
            while todo and size <= GATES:
                x = todo.pop()
                if x in seen: continue
                seen.add(x); kids = x.children(); todo += kids; k = x.kind()
                if not kids: continue
                w = max((y.sort().bv_size() for y in (x, *kids) if y.sort().is_bv()), default=1); size += 8 * w * w if k in HEAVY else w * w.bit_length() if k in SHIFTS else 0 if k in PLAIN else w
            return size

        def different(a, b, ways, known):
            """the answer for this pair, where the conditions in `known` are so. What is too hard is asked again on the two sides of each condition that chooses between two values: there most of it becomes the same term"""
            if self.effort <= 0 or time.process_time() > self.end: return None
            if (a, b) not in sizes: sizes[a, b] = gates(a, b)
            if sizes[a, b] > GATES: return None
            if used() > least + SPACE // 2: begin()
            count[0] = 0; answer = solver.check_sat(m.mk_term(Kind.DISTINCT, [a, b]), *known); self.effort -= count[0] + 1
            if answer != bitwuzla.Result.UNKNOWN or not ways: return answer
            answers = []
            for x in (0, 1):
                worth = m.mk_bv_value(m.mk_bv_sort(1), x); answers.append(different(*(m.substitute_term(t, {ways[0]: worth}) for t in (a, b)), ways[1:], (*known, m.mk_term(Kind.EQUAL, [ways[0], worth]))))
                if answers[-1] != bitwuzla.Result.UNSAT: break
            return answers[-1]

        def sure(a, b):
            """is ours different from what Verilator gives also where this does not follow from the values that nobody knows? A bit that is the same with all of them at 0, at 1 and at two values made by chance does not"""
            lost, todo, seen, r = [], [b], set(), random.Random(0)
            while todo:
                if (x := todo.pop()) not in seen: seen.add(x); todo += x.children(); lost += [x] * (x in model.lost)
            if any(x.sort().is_array() for x in lost): return False
            tried = [m.substitute_term(b, {x: m.mk_bv_value(x.sort(), y(x.sort().bv_size())) for x in lost}) for y in (lambda w: 0, ones, r.getrandbits, r.getrandbits)]
            if not b.sort().is_bv(): return False
            moves = functools.reduce(lambda x, y: m.mk_term(Kind.BV_OR, [x, y]), [m.mk_term(Kind.BV_XOR, [tried[0], x]) for x in tried[1:]]); found = m.mk_term(Kind.BV_AND, [m.mk_term(Kind.BV_XOR, [a, tried[0]]), m.mk_term(Kind.BV_NOT, [moves])])
            count[0] = 0; answer = solver.check_sat(m.mk_term(Kind.DISTINCT, [found, m.mk_bv_value(b.sort(), 0)])); self.effort -= count[0] + 1; return answer == bitwuzla.Result.SAT
        begin()
        if solver.check_sat() != bitwuzla.Result.SAT: raise Enough("no state at rest has been found")
        for values, stored in visits:
            if self.effort <= 0 or time.process_time() > self.end: break
            eq = lambda x, y: m.mk_term(Kind.EQUAL, [x, m.mk_bv_value(x.sort(), y)])   # noqa: E731
            count[0] = 0; facts = [eq(x, values[i]) for i, x in known.items()] + [eq(m.mk_term(Kind.ARRAY_SELECT, [memories[j], m.mk_bv_value(memories[j].sort().array_index(), k)]), y) for j, w in stored.items() for k, y in enumerate(w)]
            answer = solver.check_sat(*facts); self.effort -= count[0]
            if answer == bitwuzla.Result.UNSAT: self.left_out = True; WATCH and WATCH(solver, rules, facts, values); break
        hard = [x for x in pairs if x[1] != x[2]]; self.same += len(pairs) - len(hard); left = [(most, x) for most in STEPS for x in hard]; done = set()
        for most, x in left:
            if id(x) in done: continue
            name, a, b = x; answer = different(a, b, model.conditions(a, b), ())
            if answer in (bitwuzla.Result.UNSAT, bitwuzla.Result.SAT): done.add(id(x))
            if answer == bitwuzla.Result.UNSAT: self.same += 1; continue
            if answer != bitwuzla.Result.SAT:
                if most == STEPS[1]: self.open.setdefault(name, "too hard")
                continue
            if why := model.reason(a) or model.reason(b): self.open.setdefault(name, why)
            if name not in self.differ:
                self.differ[name] = value(a), value(b); scene = {n: value(x) for n, x in leaves.items()}
                for v, j in words:
                    memory = memories[j]; at = memory.sort().array_index(); n = self.fnx.mems[j]["profondita"]
                    for k in {value(x) for x in spots[j]} | set(range(n if n <= SMALL else 0)):
                        if k < n: scene[v, k] = value(m.mk_term(Kind.ARRAY_SELECT, [memory, m.mk_bv_value(at, k)]))
                self.scenes.append((turn if self.fnx.domini_usati() else None, scene))   # without a clock in our circuit the bench does not count the ticks
            if name not in self.wrong and (not model.reason(b) or sure(a, b)): self.wrong.add(name)


def main(a):
    import check
    import netlist
    sys.setrecursionlimit(20000); path, top = a[0].rsplit(":", 1); folder = tempfile.mkdtemp(prefix="proof_"); T.verilator([path], top, folder); t = T.load(folder, ([path], top, ())); clocks = check.clocks(a[1]) if len(a) > 1 else check.periods(netlist.clocks_of(t)[0])[0]
    fnx, net = netlist.translate(t, clocks, lambda: T.divisions([path], top), False, True); p = Proof(net, fnx, folder, {net.port(n): x for n, x in clocks.items()})
    shutil.rmtree(folder, ignore_errors=True)
    print(top, "proved the same", p.same, "| differ", [(n, hex(x), hex(y)) for n, (x, y) in p.differ.items()][:6], "| not proved", [*p.open.items()][:6], "|", p.reason or "")


if __name__ == "__main__": main(sys.argv[1:])
