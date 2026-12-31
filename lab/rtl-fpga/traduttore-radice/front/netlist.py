"""From the processes of Verilator's tree to one FNX-IR circuit (version 2: one domain for every clock and edge).

Every variable is an input, a register (written by a process that starts on an edge), a wire (written by combinational processes) or a constant (written only by
`initial`). One tick of the circuit is followed step by step, as the model of Verilator does it, with nodes in place of numbers (see `tick`):
  start    what is left of the tick before: the registers have changed, so clocks and resets made from them may start other processes
  inputs   the inputs change, and with them the resets that come from outside
  edge     the clock moves: the outputs are read just before, the processes on that edge give the next values
In a circuit whose edges are all on inputs, `start` leaves everything as it is and costs nothing."""
import collections
import functools
import itertools
import os
import random
import re
import sys
from copy import copy
from math import gcd

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "..", "n5-clock", "fnxir2"))
import calendario  # noqa: E402
import fnx2  # noqa: E402
from early import early  # noqa: E402
from execute import NOTHING, SMALLEST, Runner, State, Values, after, overflows  # noqa: E402
from graph import DECIDED, Graph, ones  # noqa: E402
from moment import MAX_ARRAY_BITS, MAX_CHOICES, MAX_REGISTERS, Loop, Moment, Views  # noqa: E402
from schedule import TEMPORARY, Schedule, mark  # noqa: E402
import mixed  # noqa: E402
import standard  # noqa: E402
from tree import Stop, children, forgotten, number, place, walk  # noqa: E402

SAMPLES = 64      # values tried to tell two nodes apart
CHOICES = 8       # values tried to tell two registers apart, each time around
MAX_PORTS = 4     # above this an array of registers is not a memory
NO_CLOCK = "fnx_every_tick"
MAX_TURNS = 4096  # edges of all the clocks before their pattern starts again
MAX_BEGINNINGS = 81   # ways of choosing the values that some variables have at the very beginning
MAX_EMPTY = 10    # wires that are tried as still empty in every combination; when they are more the signal may start from anything
MAX_LOOKS = 6000   # wires worked out for the values that one signal may start from; after that it may start from anything
MAX_SURE = 12     # bits that something may depend on, when all their values are tried to see if it is always the same
MAX_AIMED = 64    # values looked for on purpose to change some bits of it, when its bits are more than that
MAX_ROUNDS = 32   # registers that start other registers, one after the other, in the same tick
EDGES = {"POS", "NEG", "BOTH", "CHANGED"}

EVERYWHERE = " (in all its models)"   # end of a remark


def some(names):
    """the first three, and how many others there are: who reads has to know that they are not all"""
    names = sorted(names); return ", ".join(names[:3]) + (f", and {len(names) - 3} more" if len(names) > 3 else "")


class Process:
    def __init__(self, node, senses): self.node, self.senses, self.end, self.runner, self.places = node, senses, None, None, None; self.logic, self.again = False, (); self.late = None   # late: the part that writes with <=, for the processes of Netlist.early

    def part(self, names):
        """this process, for some of the variables that it writes"""
        out = copy(self); out.runner = copy(self.runner)
        out.runner.writes, out.runner.kinds = ({v: x for v, x in d.items() if v in names} for d in (self.runner.writes, self.runner.kinds)); return out


class Sense:
    """one signal that starts processes. now: its node in Moment.resolve form is worked out at every moment; was: its value at the moment before"""

    def __init__(self, kind, node, condition, index):
        self.kind, self.node, self.condition, self.index, self.level = kind, node, condition, index, False; self.risks = []   # risks: as in Runner, of its condition too
        self.nodes = [x for x in (node, condition) if x is not None]   # all that decides if the processes start


class Tick:
    """what comes out of following one tick: moments at the start, before the clock edge, at the edge (the last one before the registers take their final values: a latch
    that is open there may keep what it sees), after it; value of the senses at the edge; first moment of the last evaluation of Verilator in the tick"""

    def __init__(self, start, before, edge, end, now, last): self.start, self.before, self.edge, self.end, self.now, self.last = start, before, edge, end, now, last


def ways(n): return ("RD", "WR") if n.get("access") == "RW" else (n.get("access"),)


class Old:
    """the old value of a variable, in what a process of logic has written: as a set of nodes, with what is already known of them for all the questions that come after. A `for` with a full `case` in it asks once for each bit"""

    def __init__(self, g, v): self.g, self.v, self.touches, self.zeros, self.seen = g, v, {}, {}, set(); self.keeps, self.reached = {"touches": self.touches}, {"touches": self.touches}

    def __contains__(self, i): op, _, _, numbers = self.g.nodes[i]; return op == "ref" and numbers[0] == self.v


class Netlist:
    def __init__(self, tree, clocks, fate=None, junk=False, watch=False, general=False):
        """fate: function that says what Verilator has made of the divisions, {place: word} (tree.divisions); it is called only if needed.
        junk: see Runner.junk. watch: adds outputs that show what registers and memories are worth at the end of a tick, also when a clock or a reset made inside is
        about to change them (Verilator has done it already, here it is the beginning of the next tick)"""
        self.known_driven, self.known_written = {}, None
        self.known_reads = self.readers = None; self.given, self.known_remarks, self.known_needs, self.known_same, self.kept_cones, self.ringed, self.known_plainest, self.known_flow, self.known_carried = clocks, None, None, None, {}, None, None, None, {}
        self.by_place = None; self.dropped, self.kept_clocks = set(), set()   # clocks that a translation did not need and that are ordinary inputs in the next one; those that have to be looked at as clocks all the same, though nothing comes from them (see emit)
        self.watch, self.general = watch, general   # general: the way that can do every circuit, but whose registers have no clock of their own
        self.tree, self.g, self.fate, self.junk = tree, Graph(), fate, junk
        self.edge, self.comb, self.initial, self.senses, self.statics, self.closed = [], [], [], {}, 0, {}
        self.names = {v: n for v, (n, _) in tree.variables.items()}; self.order = {v: i for i, v in enumerate(tree.variables)}
        self.inputs, self.outputs, taken = {}, {}, set()
        for v, (n, d) in tree.variables.items():
            if not d.get("isPrimaryIO"): continue
            if d.get("direction") not in ("INPUT", "OUTPUT"): raise Stop(f"port {n}: direction {d.get('direction')} is not supported")
            clean = re.sub(r"^(?=[\d$.])", "_", re.sub(r"[^\w$.]", "_", n.strip())); s = tree.shape(d["dtypep"]); mine = lambda x: ports(x, s) if s else [x]   # noqa: E731, B023   \\clk[0] becomes clk_0_: FNX-IR has no other characters
            while taken & set(mine(clean)): clean += "_"
            taken |= set(mine(clean)); (self.inputs if d["direction"] == "INPUT" else self.outputs)[v] = clean
        self.clocks = {self.port(n): x for n, x in clocks.items()}
        for n, (period, phase) in self.clocks.items():
            if n not in self.inputs.values(): raise Stop(f"clock {n}: it is not an input of the circuit")   # otherwise nothing would ever start on it, in silence
            if period < 2 or period % 2 or not 0 <= phase < period // 2: raise Stop(f"clock {n}: period {period} and phase {phase} (the period is even, the phase less than half of it: a clock does not start high)")
        for v, n in self.inputs.items():
            s = tree.shape(tree.variables[v][1]["dtypep"])
            if s is None: raise Stop(f"port {n}: its type is not made of bits")
            if n in self.clocks and (s.width != 1 or s.dims): raise Stop(f"clock {n}: it is wider than one bit")
        self.defaulted = []   # the variables that take the default of a port that is connected
        self.begun, self.begun_ids, self.leftover, self.unsure_starts, self.divided, self.smallest, self.zeros, self.overflowing = [], set(), [], set(), set(), set(), set(), set()   # overflowing: lines of those that are of the smallest number by -1 for sure; smallest: places of the divisions that may be of the smallest number by -1; zeros: (place, above, below) of those that may be 0 / 0
        self.looped = set()   # wires of a loop of logic, that keep their value like a latch
        self.starts_of, self.by_index, self.touched, self.ends = (None, {}), None, {}, {}   # ends: what `driven` has worked out
        self.olds = {}   # {variable: Old}
        self.shut, self.starts_on = {}, {}   # {latch: barred}, {Sense: the variables that it is made of}
        self.made_of, self.elements_of, self.needs = {}, {}, {}   # needs: see `needed_for`; {(variable, element): what its process makes it of}; {((variable, element), array): elements}: see `elements_behind`
        self.steady = {}   # {(name, place where it is declared): what `one_value` says of its copies}
        self.fine, self.latches, self.read_latches, self.checked, self.fates, self.push_memo, self.wires, self.looked = False, set(), set(), set(), None, {}, {}, {}
        for a in tree.active: self.sort(a)
        self.empty, self.nobody = set(), {}   # variables that Verilator reads and that nothing has written; the leaves in their place (Runner.junk)
        self.by_variable = {}
        for p in self.comb:
            for v in self.written(p.node): self.by_variable.setdefault(v, []).append(p)
        self.drop(); self.spread()
        self.start(); self.driven_twice()
        self.unset = {v for v, (_, d) in tree.variables.items() if (d.get("noCReset") or d.get("noReset")) and v not in self.init and v not in self.init_array}   # Verilator gives them no value before the first write
        self.registers, self.memories, self.shared = {v for p in self.edge for v in self.written(p.node)}, {}, set()
        self.mixed = {v for v in self.registers if v in self.by_variable}   # written both on a clock edge and by a combinational process: nobody may read them
        self.undecided, self.cycles = set(), set()   # variables whose last writer is not known, and that nobody may read; loops of logic found through a latch

    def port(self, name):
        """name in the circuit of a port of the source"""
        return next((x for ports in (self.inputs, self.outputs) for v, x in ports.items() if self.names[v].strip() == name.strip()), name)

    # ---------- processes
    def drop(self):
        """takes away the processes that only print, or that write only variables of Verilator that nobody else reads: assertions, for the most part"""
        own = lambda v: self.names[v].split(".")[-1].startswith("__V")   # noqa: E731
        what = {id(p): self.written(p.node) for p in self.edge}; seen, todo = set(), [v for v in self.names if not own(v)]; kept, makers = set(), {}
        for p in self.edge:
            for v in what[id(p)]: makers.setdefault(v, []).append(p)
        while todo:
            v = todo.pop()
            if v in seen: continue
            seen.add(v)
            for p in self.by_variable.get(v, ()): todo += self.written(p.node, "RD")
            for p in makers.get(v, ()):
                if id(p) in kept: continue
                kept.add(id(p)); todo += [*self.written(p.node, "RD"), *what[id(p)], *(self.g.nodes[i][3][0] for s in p.senses for x in s.nodes for i in self.g.support(x) if self.g.nodes[i][0] in ("ref", "aref"))]
        self.edge = [p for p in self.edge if id(p) in kept]; used = {s for p in self.edge for s in p.senses}
        self.senses = {k: s for k, s in self.senses.items() if s in used}
        strange = [p for p in self.initial if (made := self.written(p.node)) and all(self.tree.shape(self.tree.variables[v][1]["dtypep"]) is None for v in made if v in self.tree.variables)]   # the value of a `specparam` or of a real number
        if strange:
            read = {v for p in self.edge + self.comb + self.initial for v in self.written(p.node, "RD")}; gone = [p for p in strange if not self.written(p.node) & read]
            self.statics -= sum(p in gone for p in self.initial[:self.statics]); self.initial = [p for p in self.initial if p not in gone]

    def spread(self):
        """moving: what something else than an `initial` writes. changing: what comes from inputs and registers. ticking: what comes from registers and clocks, and may change on an edge"""
        reads, self.makers = {}, {}
        for p in self.edge + self.comb:
            for v in self.written(p.node): self.makers.setdefault(v, []).append(p)
        steps = {v for v, ps in self.makers.items() if any(p.senses for p in ps)}; self.several = {v for v, ps in self.makers.items() if len(ps) > 1} | {*self.tree.halves}   # several: written by more than one process
        for p in self.comb:
            made = self.written(p.node)
            for v in self.written(p.node, "RD"): reads.setdefault(v, []).append(made)

        def reached(todo):
            seen = set(); todo = [*todo]
            while todo:
                v = todo.pop()
                if v not in seen: seen.add(v); todo += [x for made in reads.get(v, ()) for x in made]
            return seen
        self.moving = {*self.inputs, *steps, *self.by_variable}; self.changing = reached({*self.inputs, *steps}); self.ticking = reached({*steps, *(v for v, n in self.inputs.items() if n in self.clocks)})

    def remarks(self):
        """`all_remarks`, worked out once"""
        if self.known_remarks is None: self.known_remarks = self.all_remarks()
        return self.known_remarks

    def all_remarks(self):
        """[(what whoever uses the circuit has to know, the variables it is about, the models of Verilator that it is about, as in Tree.doubts, or None for any of them)]: the places where the standard leaves a choice, or the C++ of Verilator is wrong, and a model made with other options may have other values"""
        everybody = [p for p in self.edge + self.comb + self.initial if p.runner]; out = []; first = some; written = lambda ps: {v for p in ps for v in p.runner.writes}   # noqa: E731
        called = lambda names: {v for v, n in self.names.items() if n in names}   # noqa: E731
        if self.raced: out.append((f"{len(self.raced)} values that depend on the order that Verilator gives to the processes: {first(self.names[v] for v in self.raced)}", self.raced))
        if self.begun: out.append((f"processes that start before the first clock edge, because their signal is active from the beginning: {some(self.begun)}", written(p for p in self.edge if place(p.node) in self.begun)))
        self.tree.doubts(); quiet = [p for p in self.edge if p.senses and id(p) not in self.begun_ids and any(s.kind == "CHANGED" for s in p.senses) and all(map(self.same_for_ever, p.senses)) and any(x["type"].startswith("ASSIGN") and x["loc"] in self.tree.at_once or x["type"] == "CONST" and x["loc"] in self.tree.given_once for x in walk(p.node))]
        if quiet: out.append((f"a process with a list of signals that never change (`wire w = a & !a; always @(w) ...`): the usual Verilator runs it once at the beginning (V3Const.cpp), with -O0 or with public variables it never does, and nor does this circuit: {some(place(p.node) for p in quiet)}", written(quiet), {""}))
        waits = [p for p in self.edge if p.senses and id(p) not in self.begun_ids and p not in quiet and any(s.kind == "CHANGED" for s in p.senses) and any(map(self.quiet, p.senses)) and all(self.quiet(s) or self.same_for_ever(s) for s in p.senses)]
        if waits: out.append((f"a process with a list of signals that never change (`wire w = a & !a; always @(w) ...`): for the standard it runs once at the beginning, when they get their value; for Verilator and here it never does: {some(place(p.node) for p in waits)}", set()))
        hasty = [p for p in self.edge if id(p) not in self.begun_ids and any(s.kind != "POS" and self.worked_out(s) and self.g.nodes[s.free][0] not in ("clock", "in") for s in p.senses)] if self.tree.hasty else ()
        if hasty: out.append((f"a process that starts when a signal made by logic changes, or goes down (`wire w = a != 0; always @(w) ...`): the usual Verilator may start it once more at the very beginning, because it looks at the signal before it has worked out all of it: {some(place(p.node) for p in hasty)}", written(hasty), {""}))
        if self.defaulted: out.append((f"a variable that where it is declared (`logic r = e;`) reads a port that is connected and has a default, or a variable that an instance drives: it starts from that default, or from the value written there, for Verilator and here; for the standard it never can: {first(self.defaulted)}", set()))
        shared, moved = self.shared_starts()
        if shared: out.append((f"variables connected through a port, and one of them has a value where it is declared, or in an `initial` (`logic w = 1'b1; sub u(.q(w));`, `input logic e = 1'b1`): for the usual Verilator, and with -O0, they are one variable, that starts from that value; with public variables, and here, each one starts from its own; for the standard the default of a port counts only when nothing is connected: {first(self.names[v] for v in shared)}", moved, {"", "only with -O0"}))
        lost, waiting = self.lost_starts()
        if lost: out.append((f"processes that start before the first clock edge with -O0, because their signal is active from the beginning; the usual Verilator knows that it never changes and takes them away: {first({x for x, _ in lost})}", {v for _, vs in lost for v in vs}, {"only with -O0"}))
        if never := [(x, vs) for x, vs, late in waiting if not late]: out.append((f"a process whose signals never change (`wire w = a & !a, z = 0; always @(w or posedge z) ...`): the usual Verilator, and this circuit, run it at the beginning, with -O0 it never runs: {first({x for x, _ in never})}", {v for _, vs in never for v in vs}, {"only with -O0"}))
        if later := [(x, vs) for x, vs, late in waiting if late]: out.append((f"a process with an edge of a signal that never changes in its list (`always @(a or posedge z) ...`, where z is tied to 0): the usual Verilator, and this circuit, take it for plain logic, worked out from the beginning; with -O0 it waits until one of the others changes: {first({x for x, _ in later})}", {v for _, vs in later for v in vs}, {"only with -O0"}))
        soon = self.early_reads()
        if soon: out.append((f"an `initial` that reads a wire that never changes: with -O0 it may run before the wire has its value: {first({x for x, _ in soon})}", {v for _, vs in soon for v in vs}, {"only with -O0"}))
        numbers = self.early_numbers()
        if numbers: out.append((f"a value read at the very beginning (`logic r = w;`, `initial r = w;`) from a wire that is always the same number: Verilator, and the standard, may find there what the wire was worth before: {first({x for x, _ in numbers})}", {v for _, vs in numbers for v in vs}))
        if self.unsure_starts: out.append((f"an `initial` that reads what another one writes later: {first(self.unsure_starts)}", called(self.unsure_starts) | written(p for p in self.initial if self.written(p.node, "RD") & called(self.unsure_starts))))
        blind = [(p, v) for p in self.edge for v in self.blind(p)]
        if blind: out.append((f"a process that an input starts, through logic or in a list of events, and that reads a wire: when both change together, it may see the old value of the wire: {first({f'{self.names[v]} at {place(p.node)}' for p, v in blind})}", written(p for p, _ in blind)))
        slow, close = {v for v in self.read_latches if self.closing(v)}, self.close()
        if slow: out.append((f"a latch that closes when more than one clock moves: what it keeps depends on which one comes first: {first(self.names[v] for v in slow)}", slow))
        if close: out.append((f"a latch in the same vector as the signal that closes it: Verilator may put them in one variable, go around twice and keep a passing value: {first(self.names[v] for v in close)}", close))
        passed = {v for v in self.read_latches if self.lets_through(v)}
        if passed: out.append((f"a latch that reads a register written with = and is closed by one written with <=, at the same time (`always @(posedge clk) t = d; always @(posedge clk) en <= !en; always @* if (en) q = t;`): for the standard the new value goes through before it closes; Verilator, and this circuit, may look at the latch only when both have changed: {first(self.names[v] for v in passed)}", passed))
        if self.looped: out.append((f"a loop of logic that keeps a value: when two of its signals change together, the value that stays depends on which wire is worked out first: {first(self.names[v] for v in self.looped)}", self.looped))
        late = {v for p in self.initial[self.statics:] for v in self.written(p.node)}; tried = {}; still = {v: x for v in late if v in self.by_variable and (x := self.fixed(v, tried))}
        if still: out.append((f"a variable with a value from an `initial` and another one from logic that never changes: Verilator may run the `initial` as the last: {first(self.names[v] for v in still)}", {v for v, x in still.items() if x == "sure"}))
        if self.divided:
            at = lambda p: {f"line {x.split(',')[1].split(':')[0]}" for x in self.places(p) if x and "," in x}   # noqa: E731
            out.append((f"a division of 0 by 0, or of the smallest number by -1, that Verilator works out in more than one way: {first(self.divided)}", written(p for p in everybody if at(p) & self.divided)))
        at = {}
        for p in everybody:
            for y in self.places(p):
                if y: at.setdefault(y, []).append(p)
        source = early(self.tree); lost = {p: found for p in everybody if (found := source.lost(p.node.get("loc"), self.inside(p)))} if source else {}
        if lost:
            bare = lambda vs: {self.names[v].split(".")[-1] for v in vs}   # noqa: E731
            made, near = source.followers({q for found in lost.values() for q, _ in found}); lines = {place({"loc": x}) for found in lost.values() for _, x in found}
            gone = [p for p in everybody if (near[x] - bare(self.written(p.node, "RD")) if (x := p.node.get("loc")) in near else x not in source.at and not self.written(p.node, "RD") and bare(self.written(p.node)) & made)]   # the last ones: the ports of the whole circuit, that the source does not write
            out.append((f"a division of a value by itself, that Verilator has written as 1 before the tree is read, also for 0; with -O0 it may give 0 there: {first(lines)}", written({*lost, *gone}), {"only with -O0"}))
        joined = {x: models for x, a, b in sorted(self.zeros) if x in at and (models := self.tree.gone(x)) and self.always_equal(a, b)}
        if joined: out.append((f"a division of two registers that always have the same value: Verilator may keep only one of them and write 1, also for 0 / 0, that here is 0: {first({place({'loc': x}) for x in joined})}", written(p for x in joined for p in at[x]), set().union(*joined.values())))
        for kind, found in self.unfolded().items():
            what = {"divs": "the smallest number divided by -1, at least one of the two never changing: Verilator may work it out by itself and give it back, with -O0 it is 0", "sel": "bits read past the end of a vector, at a position that never changes: Verilator works them out by itself, with -O0 it reads what lies beyond",
                    "zero": "a division by a 0 that never changes, or a comparison with a number that has digits x: Verilator may work it out by itself, and then all that is made from it in the same expression is 0, with -O0 only the division is"}[kind]
            out.append((f"{what}: {first({x for x, _ in found})}", set().union(*(vs for _, vs in found)), {"only with -O0"}))
        mine = [(p, n) for p in self.edge if p.runner and p.runner.samples for m in walk(p.node) if m["type"] == "LOOP" for n in walk(m) if n["type"] == "SAMPLED" and self.written(n, "RD") & self.written(m)]
        if mine: out.append((f"$sampled of something that has in it a variable that its loop writes (`for (...) q[i] <= $sampled(a[i])`): here it is the value from before the process, a Verilator that unrolls the loop takes the one of each round: {first({place(n) for _, n in mine})}", written(p for p, _ in mine)))
        whole = {place({"loc": x}) for x in self.smallest}
        if whole: out.append((f"a division with a sign, of numbers that change: the smallest number divided by -1 is 0 for Verilator and here, for the standard it is the smallest number again: {first(whole)}", set()))
        tables = {x: models for x in self.smallest if x in at and (models := self.tree.gone(x, True))}
        if tables: out.append((f"the smallest number divided by -1 in a process that Verilator turns into a table: there it gives the smallest number again, and here and in the C++ it is 0: {first({place({'loc': x}) for x in tables})}", written(p for x in tables for p in at[x]), set().union(*tables.values())))
        if self.leftover: out.append((f"a value that a function or a process leaves from the time before, because on some path it does not give one: {', '.join(self.leftover[:3])}", called(self.leftover)))
        if self.empty: out.append((f"a function that never gives its result: Verilator leaves there whatever was in memory: {first(self.empty)}", called(self.empty)))
        high = [(p, self.g.nodes[i][3][0]) for p in self.edge if len(p.senses) > 1 for s in p.senses if s.kind == "POS" and not s.clocks and not s.first for i in self.g.support(s.free) if self.g.nodes[i][0] == "in"]
        if high: out.append((f"resets that are active when high, or clocks that are a part of an input (a bit, a field, an element): they have to start from 0 ({first({n for _, n in high})})", set()))   # it explains nothing: on the bench every input starts from 0
        wide = {v for p in self.edge for v in p.runner.writes if self.shape(v).width > 64 and "<=" in p.runner.kinds[v] and v in (p.runner.taken if self.shape(v).dims else p.runner.reads) and any(low % self.shape(v).width or w % self.shape(v).width for low, w in p.runner.writes[v])}
        if wide: out.append((f"registers of more than 64 bits written in pieces that depend on themselves, where Verilator is wrong with some options: {first(self.names[v] for v in wide)}", wide))
        moved = {(v, place(n)) for p in everybody for n in walk(p.node) if n["type"] == "ASSIGN" and n.get("lhsp") for v in self.moving_place(n["lhsp"][0])}
        if moved: out.append((f"an element of more than 64 bits written with = at a place that is read from the same array (`m[m[k].next] = d`): the C++ of Verilator writes it 32 bits at a time and looks for the place again each time, with -O0 only once, as the standard says: {first({k for _, k in moved})}", {v for v, _ in moved}))
        again = [(where, v) for p in self.edge if p.runner for where, (read, late) in p.runner.turning.items() if late for v in late & self.seen_through(read)]
        left = self.tree.loops() if again else None; again = {v for where, v in again if left is None or where in left}
        late = {v for p in self.initial if p.runner for v, k in p.runner.kinds.items() if "<=" in k}; rounds = [(where, v) for p in self.edge + self.initial if p.runner and late for where, (_, wrote) in p.runner.turning.items() for v in wrote & late]
        left = self.tree.loops() if rounds else None; kept = {v for where, v in rounds if left is None or where in left}; public = {v for _, v in rounds} - kept   # V3Delayed.cpp keeps one place only for what such a register is about to take
        for vs, models in ((kept, None), (public, {"only with public variables"})):
            if vs: out.append((f"a register that an `initial` writes with <=, and a clocked process, or the `initial` itself, with <= in a loop that Verilator leaves as a loop{'' if models is None else ' with public variables'}: it writes only the last round: {first(self.names[v] for v in vs)}", vs, models))
        if again: out.append((f"a register written with <= and read again in a loop that Verilator leaves as a loop: its pass `life-post` may write it at once, and the next round reads the new value: {first(self.names[v] for v in again)}", again))
        stale = [(p, v) for p in self.edge if p.runner for v, w in p.runner.after.items() if w and v not in p.runner.writes and w.keys() & (self.seen_through({v}) - {v})]
        middle = [(p, v) for p in self.comb if p.runner and (again := {x for x, k in p.runner.puts.items() if len(k) > 1}) for v in p.runner.looks if v not in p.runner.writes and (found := again & (self.seen_through({v}, exact=True) - {v})) and any(self.bits_behind(p, v, x) for x in p.runner.between(v, found, self.elements_behind))]
        if middle: out.append((f"a wire that a process reads between two = to something that the wire is made of: the pass `dfg` of Verilator 5.054 may put the logic of the wire in its place, and give the value of the first one: {first({f'{self.names[v]} at {place(p.node)}' for p, v in middle})}", written(p for p, _ in middle), {""}))
        before = [(p, v) for p in self.edge if p.runner and (mine := {x for x, k in p.runner.kinds.items() if "=" in k and x in self.names}) for v, w in p.runner.after.items() if v in self.by_variable and v not in p.runner.writes and any(v in self.reaches(x) for x in mine - w.keys() - {v})]
        if before: out.append((f"a wire that a clocked process reads before it writes with = something that the wire is made of: the pass `split` of Verilator may cut the process in two and run the second part first, and give the new value: {first({f'{self.names[v]} at {place(p.node)}' for p, v in before})}", written(p for p, _ in before), {""}))
        meanwhile = [p for p in self.edge if self.meanwhile(p)]
        if meanwhile: out.append((f"a process with an `iff` whose condition may change in the same instant as the signal that starts it, because the same process writes both, or two that start together: Verilator may look at it before or after it changes, and the standard lets it: {first({place(p.node) for p in meanwhile})}", written(meanwhile)))
        twins = [p for p in self.edge if self.twins(p)]
        if twins: out.append((f"a process that starts on two edges of the same clock, that has more than one name there, with different `iff` conditions: Verilator may keep only one of them: {first({place(p.node) for p in twins})}", written(twins)))
        if stale: out.append((f"a wire that a clocked process reads after it has written with = something that the wire is made of: Verilator may put the logic of the wire in its place, and give the new value: {first({f'{self.names[v]} at {place(p.node)}' for p, v in stale})}", written(p for p, _ in stale)))
        never = [p for p in self.comb if p.runner and p.node.get("keyword") == "always" and forgotten(self.tree, p.node)]
        if never: out.append((f"a process that reads more than what is in its list of signals, and that Verilator takes for plain logic all the same, because it knows that one of its signals never changes; the standard and Verilator with -O0 do not: {first({place(p.node) for p in never})}", written(never)))
        ended = [p for p in self.comb if p.end]; lost = {v for p in ended for v in self.lost(p)}; foreign = [(p, v) for p in ended for v in self.foreign(p)]
        twice = [p for p in ended if p.again]
        reopened = self.reopened()
        if reopened: out.append((f"a latch that is closed by a wire made in the same process as something that reads the latch: Verilator may leave the process in one piece or cut it, and with some options the latch is looked at once more while it is still open: {first(self.names[v] for v in reopened)}", {*reopened, *set().union(*reopened.values())}))
        found = {v: ws for v, ws in self.reopened(True).items() if v not in reopened}
        if found: out.append((f"a latch that is closed by a wire made in the same process as something that reads the latch, through something that never changes and that only -O0 leaves in its place: with -O0 the latch is looked at once more while it is still open: {first(self.names[v] for v in found)}", {*found, *set().union(*found.values())}, {"only with -O0"}))
        if twice: out.append((f"a variable that a process reads on one path and writes before, in the text, on another one: Verilator may not run the process again when its old value changes: {first({f'{self.names[v]} at {place(p.node)}' for p in twice for v in p.again})}", written(twice)))
        if lost: out.append((f"a latch in a vector or an array of which the same process always writes other bits: the pass `dfg` of Verilator 5.054 loses what the latch takes: {first(self.names[v] for v in lost)}", lost))
        if foreign: out.append((f"a vector or an array that a process writes in part and then reads as a whole, or in bits that it does not write itself: Verilator may take them from before, or lose them: {first({f'{self.names[v]} at {place(p.node)}' for p, v in foreign})}", written(p for p, _ in foreign)))
        lines, wrong = {}, {}   # number of the line -> processes that have something there; variable -> the models of Verilator that get it wrong, each for a reason of its own
        bare = lambda n: re.split(r"\.|__DOT__|__PVT__", re.sub(r"__V[dD]ly__(.*)_\d+$", r"\1", n))[-1]   # noqa: E731   the name of the source, without what Verilator puts around it
        for p in everybody:
            for x in {place({"loc": y}) for y in self.places(p) if y}: lines.setdefault(x, []).append(p)
        called_so, spoken = {}, lambda n: re.sub(r"__KET__", "]", n.replace("__DOT__", ".").replace("__PVT__", "").replace("__BRA__", "["))   # noqa: E731
        for v, n in self.names.items(): called_so.setdefault(bare(n), []).append(v)

        def meant(x, line):
            """the variables of the circuit that this one of the last tree is. Its name alone may be that of many others: first those with the same path, then those declared in the same place, then those written on that line"""
            name, where = x; found = called_so.get(bare(name), ()); path = "." + spoken(name)
            return {v for v in found if "." in path[1:] and ("." + self.names[v]).endswith(path)} or {v for v in found if where and self.tree.variables[v][1].get("loc") == where} or {v for v in found if v in written(lines.get(line, ()))} or set(found)
        for (line, what), (models, names, copies) in self.tree.doubts().items():
            known = {x for x in names if x}; about = set().union(*(meant(x, line) for x in known)); about = about.union(*map(self.other_names, about)); alike = set().union(*(meant(x, line) for x in copies)) if copies else set()
            if alike: alike -= self.downstream(about or written(lines.get(line, ())), False)   # what is made from the wrong value is known already; what is left are other calculations equal to this one
            if alike: what += f"; the same calculation is also in {first(self.names[v] for v in alike)}"; about = (about or written(lines.get(line, ()))) | alike
            for v in about: wrong.setdefault(v, set()).update(models)
            out.append((f"{line}: {what}" + (EVERYWHERE if len(models) == 3 else f" ({', '.join(sorted(models))})" if "" not in models else ""), about or (written(lines.get(line, ())) if known else about), set(models)))   # names: None is what goes into no variable, as what is printed. The line only for the variables that Verilator has made for itself: other things may be written on it
        self.wrong = {v for v, models in wrong.items() if len(models) == 3} | kept | set(close) | set(reopened) | {v for v, x in still.items() if x == "sure"}; texts = {}   # these latches may keep a passing value in all of them
        for p in everybody:
            if any(x.endswith(SMALLEST) for x in p.runner.odd) or any(x and place({"loc": x}) in self.overflowing for x in self.places(p)): self.wrong |= p.runner.writes.keys()
        apart = {}   # where Verilator and this circuit do the same thing, and the standard says another one: these explain no difference
        for p in everybody:
            whole = {x for x, seen in p.runner.unsure.items() if all(self.stays(*y) for y in seen)}
            for x, where in p.runner.against.items(): apart.setdefault(x, set()).update(where - whole if x == standard.CUT else where)
        out += [(f"{x}: {first(where)}", set()) for x, where in sorted(apart.items()) if where] + [(x, set()) for x in standard.against(self.tree, self.alone())]
        loose = self.undriven()
        if loose: out.append((f"a wire, or some of its bits, that nothing gives a value to: it is z, or x, for the standard, 0 for Verilator and here: {first(self.names[v] for v in loose)}", set()))
        twice = set().union(*(p.runner.rewritten for p in self.edge + self.comb if p.runner)); pulses = twice & self.starters(True) if twice else set()
        again = set().union(*(p.runner.rewritten_later for p in self.edge if p.runner)); flashes = again & self.starters(True) if again else set()
        if flashes: out.append((f"a signal that starts processes and that a process writes with <= more than once (`p <= 0; if (a) p <= 1;` and `always @(posedge p)`): for the standard it takes the values one after the other, and that may be one more edge; Verilator, and this circuit, see only the last one: {first(self.names[v] for v in flashes)}", set()))
        sooner = [(p, v) for p in self.comb if p.runner and p.node.get("keyword") != "cont_assign" for v in p.runner.writes.keys() & self.names.keys() if self.shape(v) and v in (p.runner.sooner if self.shape(v).dims else p.runner.reads) and not self.in_other_bits(p, v)]
        waits = {x["loc"] for x in walk(self.tree.written()) if x["type"] == "ASSIGNDLY"} if self.comb else set()
        late = [(p, v) for p in self.comb for x in (walk(p.node) if waits else ()) if x["type"] == "ASSIGN" and x["loc"] in waits for v in self.tree.touches(x["lhsp"][0], "WR")]; woken = {v for v in self.starters(True) if v not in self.latches and v not in self.listed() or not self.barred(v)} if late else ()
        late = [(p, v) for p, v in late if v in woken or v in self.written(p.node, "RD")]
        if late: out.append((f"a process of logic that writes with <= something that it reads itself, or that starts other processes: Verilator, and this circuit, take it for =, for the standard it changes later, after the registers: {first({f'{self.names[v]} at {place(p.node)}' for p, v in late})}", set()))
        if sooner: out.append((f"a variable that a process of logic reads before, in the text, it writes it: for the standard it has the value of the time before there, for Verilator and here the new one: {first({f'{self.names[v]} at {place(p.node)}' for p, v in sooner})}", set()))
        if pulses: out.append((f"a signal that starts processes and that a process writes with = more than once: if it goes up and down again in the same instant, for the standard it is an edge, for Verilator and here it is not: {first(self.names[v] for v in pulses)}", set()))
        for p in everybody:
            for x in {x for x in p.runner.odd if x not in p.runner.unsure or not all(self.stays(*y) for y in p.runner.unsure[x])} | (p.runner.jumped if not p.senses else set()): texts.setdefault(x, []).append(p)
        return [(*x, None)[:3] for x in out] + [(x, written(ps), None) for x, ps in sorted(texts.items(), key=lambda x: x[0])]

    def fixed(self, v, tried):
        """some bits of a wire never change, as far as many values of what they are made of can say, and they are not worth what the `initial` has given them: "sure", or "maybe" if that is said only by values
        tried out on something that this translator does not know how to go back through (a multiplication, a memory): then it explains nothing"""
        g = self.g
        for low, w in {x for p in self.by_variable[v] if p.runner for x in p.runner.writes.get(v, ())}:
            try: x = self.free.resolve(g.make("ref", w, (), (v, low)))
            except (Stop, Loop): return None   # nobody reads it, or the translation would have stopped
            at = low + w
            for y in g.nodes[x][2] if g.nodes[x][0] == "concat" else (x,):
                at -= g.width(y)
                k = g.value(y); bits = g.spread(leaves := tuple(sorted(g.support(y))))[1] if k is None else 0
                began = g.value(self.constant_bits(v, at, g.width(y)))
                if k is not None: same = ones(g.width(y))
                elif bits <= MAX_SURE: found = g.table(y, leaves, bits); k = found[0]; same = functools.reduce(lambda a, b: a & ~(b ^ k), found, ones(g.width(y)))   # `en ? 0 : en`: always the same, but not written as a number
                else:   # too many to try them all: the bits that some values have never changed
                    k, same = 0, ones(g.width(y))
                    for n in range(2 * SAMPLES + MAX_AIMED):
                        if n < 2 * SAMPLES:
                            known, r = tried.setdefault(n, ({}, random.Random(n)))   # what the other variables have already worked out with the same values

                            def leaf(i, n=n, r=r): w = g.width(i); a, b = r.getrandbits(w), r.getrandbits(w); return (0, ones(w), a, b, a & b, a | b)[n if n < 2 else n % 6]   # noqa: E704
                        else:   # `a == 32'hdeadbeef`: no number at random is that one
                            r = random.Random(n); bit = r.choice([m for m in range(g.width(y)) if (k ^ began) & same & 1 << m]); known, leaf = {}, g.aimed(y, ~k & 1 << bit, 1 << bit, r).__getitem__
                        x = g.compute(y, known, leaf); k = x if n == 0 else k; same &= ~(x ^ k)
                        if not (k ^ began) & same: break
                if (k ^ began) & same: hard = k is None or bits > MAX_SURE and any(g.nodes[i][0] in ("mul", "divu", "divs", "modu", "mods", "memr") or g.nodes[i][0] in ("shl", "shru", "shrs") and g.value(g.nodes[i][2][1]) is None for i in known); return "maybe" if hard else "sure"
        return None

    def notes(self): return [x for x, *_ in self.remarks()]

    def beyond(self, names):
        """these signals depend on bits read past the end of a vector: every model of Verilator finds there what it has put next to it"""
        good = self.affected({v for x, vs, _ in self.remarks() if "read past the end of a vector" in x for v in vs}); return all(n in good or re.sub(r"\[\d+\]$", "", n) in good for n in names)

    def plainest(self):
        """the circuit made from the tree of -O0, as far as the first evaluation, or None if it stops: the wires that never change are still there, where the usual Verilator has already put their value"""
        if self.known_plainest is None:
            try: other = made(self.tree.plain, self.given, None, False, False, True); other.attempt(other.prepare); self.known_plainest = [other]
            except (Stop, Loop, RecursionError): self.known_plainest = [None]
        return self.known_plainest[0]

    def unfolded(self):
        """{what: [(place, variables)]} for what Verilator has worked out by itself, following the wires that never change, while with -O0 the C++ of the circuit does it, and finds something else: the smallest number divided
        by -1, a division by 0, 0 to a negative power, and the bits past the end of a vector. The values are those that this translator finds in the tree of -O0, not what can be read in a single expression"""
        self.tree.doubts(); plain = self.tree.plain
        if plain is None: return {}
        divides = {"DIV", "DIVS", "MODDIV", "MODDIVS"}

        def moves(t, x):
            """what may give something else when Verilator works it out by itself"""
            if x["type"] == "SEL": return number(x["lsbp"][0]) is None
            if x["type"] in divides: return (k := number(x["rhsp"][0])) in (None, 0) or x["type"] == "DIVS" and k == ones(t.shape(x["dtypep"]).width)
            return x["type"] in ("POWSS", "POWUS") and number(x["lhsp"][0]) in (None, 0)

        def count(t): return collections.Counter((x["type"], x["loc"]) for x in t.at.values() if moves(t, x))   # the copies of a module, or of a `generate`, have the same place: one may be lost and the others not
        left = count(self.tree); lost = {k for k, n in count(plain).items() if n > left[k]}; early = standard.still(self.tree, self.worth_always)   # early: what neither of the two trees has any more
        if not lost and not early: return {}
        other = self.plainest(); out = {}
        there = {}   # {place: the statements that have something of it}
        for n in (n for a in plain.active for n in a.get("stmtsp", [])) if early else ():
            for x in {x.get("loc") for x in walk(n)}: there.setdefault(x, []).append(n)
        for kind, at, around, read, *any_value in dict.fromkeys(early):   # the copies of a module, or of a `generate`, have the same place
            if not all(self.never_moves(x, not any_value and kind == "zero" and len(read) == 1) for x in read): continue
            for n in next((there[x] for x in around if x in there), ()): out.setdefault(kind, []).append((at, self.carried(n)))
        if other is None:   # not known: it may be any of them
            for a in plain.active:
                for n in a.get("stmtsp", []):
                    for x in (x for y in (n, *plain.senses(a)) for x in walk(y)):
                        if (x["type"], x.get("loc")) not in lost: continue
                        kinds = ["sel"] if x["type"] == "SEL" else ["divs"] * (x["type"] == "DIVS") + ["zero"]
                        for kind in kinds: out.setdefault(kind, []).append((place(x), self.carried(n)))
            return {k: x for k, x in out.items() if x}
        g, ours = other.g, {n: v for v, n in self.names.items()}; standard.cuts(self.tree); wide = {}   # wide: the bits that are read, before Verilator keeps only those that somebody needs
        chosen = [x for x in walk(self.tree.wide.root) if x["type"] == "SEL" and number(x["lsbp"][0]) is None]; inner = {id(y) for x in chosen for y in standard.chain(x)}   # g[i][j]: the position goes on with j, and what is read is the bit j
        field = {id(x["fromp"][0]): x for x in walk(self.tree.wide.root) if x["type"] == "SEL" and number(x["lsbp"][0]) is not None}   # g[i].a: Verilator adds the place of the field to the position, and what is read is only the field
        for x in chosen:
            if id(x) in inner: continue
            what = x
            while id(what) in field: what = field[id(what)]
            within = {id(z) for y in walk(x["lsbp"][0]) if y["type"] == "SEL" for z in walk(y)}   # another selection inside of the position reads bits of its own
            for y in (y for y in walk(x["lsbp"][0]) if id(y) not in within): wide[y["loc"]] = max(wide.get(y["loc"], 0), self.tree.wide.shape(what["dtypep"]).width)   # what is written as the position is the only thing that Verilator leaves in its place

        def always(x):
            try: return g.value(x) if g.value(x) is not None else g.value(other.free.resolve(x))
            except (Stop, Loop): return None
        everybody = other.edge + other.comb + other.initial; other.known_needs = None   # downstream has to see also those that nobody has needed yet
        for p in everybody:
            try: other.run(p) if p.end is None and p.runner is None else None
            except (Stop, Loop, RecursionError): pass
        for p in everybody:
            for n, kind, a, b, size, path in (*(p.runner.risks if p.runner else ()), *(x for s in p.senses for x in s.risks)):
                if (n["type"], n["loc"]) not in lost or kind == "sel" and number(n["lsbp"][0]) is not None or always(path) == 0: continue
                x = always(a)
                if kind == "sel":
                    if x is None or x + max(b, *(wide.get(y["loc"], 0) for y in walk(n["lsbp"][0]))) <= size: continue
                elif kind == "zero":
                    if always(b) != 0: continue
                elif kind == "power":
                    y = always(b)
                    if x != 0 or y is None or not y >> g.width(b) - 1: continue
                    kind = "zero"
                else:
                    w = g.width(a); y = always(b)
                    if x is None and y is None or x not in (None, 1 << w - 1) or y not in (None, (1 << w) - 1): continue
                out.setdefault(kind, []).append((place(n), self.same_writes(p.node) | {ours[y] for v in other.downstream(other.written(p.node), False) if (y := other.names.get(v)) in ours}))
        return out

    def other_names(self, v):
        """v, and what it is only another name of (an output, a wire between two modules): Verilator keeps one variable for all of them, and may call it with any of their names"""
        out = []
        while v is not None and v not in out and (s := self.shape(v)):
            out.append(v)
            try: node = self.g.nodes[self.definition(v, 0, s.width * s.words())]
            except (Stop, Loop): break
            v = node[3][0] if node[0] == "ref" and node[3][1] == 0 and (r := self.shape(node[3][0])) and r.width * r.words() == s.width * s.words() else None
        return out

    def called(self, name, at):
        """the variables with this name that are declared there: more than one if the module has copies"""
        if self.by_place is None:
            self.by_place = {}
            for v, x in self.names.items():
                try: made = self.shape(v)
                except Stop: continue   # a string, a class
                if made: self.by_place.setdefault((x.split(".")[-1], self.tree.at[self.tree.at[v]["varp"]]["loc"]), []).append(v)
        return self.by_place.get((name, at), ())

    def worked_out(self, s):
        """a signal that starts processes is made by logic: it is not an input or a register"""
        g = self.g; op, _, args, numbers = g.nodes[s.node]; return bool(args) or op == "ref" and numbers[0] in self.by_variable

    def quiet(self, s):
        """a signal that starts processes, made by logic, has always the same value"""
        g = self.g; x = self.signal(self.free, s); seen = {i for i in g.support(x)}
        return any(g.nodes[i][0] == "ref" and self.by_variable.get(g.nodes[i][3][0]) for i in g.support(s.node)) and g.never(g.op("ne", 1, [x, g.const(g.compute(x, dict.fromkeys(seen, 0), None), g.width(x))]))

    def same_for_ever(self, s):
        """a signal that starts processes is always worth the same, whatever the registers, clocks and inputs that it is made of are worth: a reset connected to 0, `r & ~r`. Another copy of the same process may have one that is not"""
        g = self.g; x = self.signal(self.free, s)
        if g.value(x) is not None: return True
        leaves = sorted(g.support(x)); first = g.compute(x, dict.fromkeys(leaves, 0), None); other = g.op("ne", 1, [x, g.const(first, g.width(x))])
        if g.never(other): return True
        if g.few(other) is not None: return False
        r = random.Random(1); same = [r.getrandbits(4096) for _ in range(32)]; tries = [{i: k & ones(g.width(i)) for i in leaves} for k in (-1, 1, *same)] + [{i: r.getrandbits(g.width(i)) for i in leaves} for _ in range(64)]   # too many bits to try them all. The same number everywhere: `a == b`
        return all(g.compute(x, t | off, None) == first for t in tries for off in ({}, {r.choice(leaves): 0}))

    def moving_place(self, to):
        """[the array that is written], if it has elements of more than 64 bits and its index is made of the same array, also through wires"""
        while to["type"] in ("SEL", "WORDSEL"): to = to["fromp"][0]
        read = set()
        while to["type"] in ("ARRAYSEL", "SEL"): read |= {y["varScopep"] for y in walk((to.get("bitp") or to["lsbp"])[0]) if y["type"] == "VARREF"}; to = to["fromp"][0]
        v = to.get("varScopep"); return [v] if to["type"] == "VARREF" and read and v in self.names and self.shape(v).dims and self.shape(v).width > 64 and (v in read or v in self.seen_through(read, exact=True)) else []

    def worth_always(self, n, w, signed):
        """(value, value) of a variable that is worth always the same, for standard.span; None if it changes, or if its copies are not all equal"""
        name = n["name"].split(".")[-1], self.tree.wide.at.get(n.get("varp"), {}).get("loc")
        if name not in self.steady: self.steady[name] = self.one_value(self.called(*name))
        x = self.steady[name]; x = x - (x >> w - 1 << w if signed else 0) if x is not None else None; return None if x is None else (x, x)

    def one_value(self, copies):
        """what all these variables are worth, always; None if it is not so"""
        found = set()
        for v in copies:
            if (s := self.shape(v)).dims: return None
            before = set(self.empty)
            try: found.add(self.g.value(self.free.resolve(self.g.make("ref", s.width, (), (v, 0)))))
            except (Stop, Loop): return None
            finally: self.empty = before   # nobody reads it because of this question
            if None in found or len(found) > 1: return None
        return found.pop() if found else None

    def never_moves(self, name, zero=False, inside=()):
        """name: (name, place where it is declared). One of these variables is worth always the same (zero: always 0), or nobody can say"""
        found = self.called(*name)
        for v in found:
            s = self.shape(v)
            try: x = self.free.resolve(self.g.make("ref", s.width * s.words(), (), (v, 0)))
            except (Stop, Loop): return True
            if self.g.value(x) is not None and not (zero and self.g.value(x)): return True
        if found or name in inside: return not found
        given = standard.arguments(self.tree).get(name); return not given or any(all(self.never_moves(x, zero, (*inside, name)) for x in read) for read in given)   # an input of a function: what it is given

    def unwitnessed(self, names):
        """True if every one of these is, or is made from, a variable that all the models of Verilator get wrong: then nobody can say from them if our value is right"""
        self.remarks(); good = self.affected(self.wrong, False); return all(n in good or re.sub(r"\[\d+\]$", "", n) in good for n in names)

    def explained(self, names, model=None):
        """True if every one of these outputs, registers and memories (as the bench calls them) depends on something that a remark is about: a remark on one part of a circuit says nothing about the others.
        model: the one where they are different (as in Tree.doubts): a remark on another model says nothing about this one"""
        good = self.affected({v for _, vs, models in self.remarks() if None in (model, models) or model in models for v in vs}); return all(n in good or re.sub(r"\[\d+\]$", "", n) in good for n in names)

    def affected(self, about, whole=True):
        """the outputs, registers and memories (as the bench calls them) that depend on one of these variables. whole: and on what the same processes write"""
        return {x for v in self.downstream(about, whole) for x in (*(ports(self.outputs[v], self.shape(v)) if v in self.outputs else ()), self.names[v])}

    def stays(self, path, position, last):
        """where path is 1 the position is never more than `last`, looking also at what the wires are made of: `int p; assign p = base + off;` and `if (p < 40) q[p] <= d;`"""
        g = self.g
        try: path, position = self.free.resolve(path), self.free.resolve(position)
        except (Stop, Loop): return False
        return g.within(path, position)[1] <= last or g.never(g.both(path, g.op("ugt", 1, [position, g.const(last, g.width(position))])))

    def starters(self, pulses=False):
        """the variables that the signals of the processes are made of. pulses: only those that make them go up and down when they do it themselves: not what enters a latch that is closed when it counts (`always_latch if (!clk) l = en;`, and a process that
        starts on `clk & l`)"""
        g = self.g; stops = {v for v in {*self.latches, *self.listed()} if self.barred(v)} if pulses else ()
        if shut := {id(p) for v, p in (self.listed() if stops else {}).items() if p.runner.writes.keys() <= stops}: senses = {s: 0 for p in self.edge if id(p) not in shut for s in p.senses}
        else: senses = self.senses.values()
        return self.seen_through({g.nodes[i][3][0] for s in senses for x in s.nodes for i in g.support(x) if g.nodes[i][0] in ("ref", "aref")}, stops)

    def listed(self):
        """{variable: its process} for those written with <= by one process that starts on any change of what it lists: `always @(ck or e) if (!ck) l <= e;` is how many write a latch"""
        some = [p for p in self.edge if p.runner and p.end and p.senses and all(s.kind == "CHANGED" for s in p.senses)]; times = collections.Counter(v for p in self.edge if some and p.runner for v in p.runner.writes)
        return {v: p for p in some for v in p.runner.writes if times[v] == 1 and v in p.end.later}

    def barred(self, v):
        """`_barred`, worked out once"""
        if v not in self.shut: self.shut[v] = self._barred(v)
        return self.shut[v]

    def _barred(self, v):
        """the latch v lets something in only when no process that starts on a signal made of it can see it"""
        g, s = self.g, self.shape(v)
        if s is None: return False
        try: x = self.free.resolve(self.definition(v, 0, s.width * s.words()) if v in self.latches else self.listed()[v].end.later[v])
        except (Stop, Loop): return False
        own = lambda i: g.nodes[i][0] == "state" and g.nodes[i][3][0] == v; inside = {i for i in g.support(x) if not own(i) and g.nodes[i][0] != "clock"}; enters = self.reached(x, inside, {}, True)   # noqa: E731
        for q in self.senses.values():
            if q not in self.starts_on: self.starts_on[q] = self.seen_through({g.nodes[i][3][0] for n in q.nodes for i in g.support(n) if g.nodes[i][0] in ("ref", "aref")})
            if v not in self.starts_on[q]: continue
            held = {i for i in g.support(q.free) if own(i)}   # nothing: where the process looks at it the latch is open, and lets everything through
            if not held or not g.never(g.both(enters, self.reached(q.free, held, {}, True))): return False
            if (straight := inside & g.support(q.free)) and not g.never(g.both(enters, self.reached(q.free, straight, {}, True))): return False   # the process starts on the latch itself: what enters goes straight to it
        return True

    def meanwhile(self, p):
        """process p starts on a signal `iff` a condition that is written in the same instant. Verilator (V3SchedPartition.cpp) runs what makes the signal before it looks at what starts, and not what makes the condition alone: this one is
        looked at before it changes, unless one process, that has not been cut in two (V3Split.cpp, V3SplitVar.cpp), writes both"""
        g = self.g; names = lambda x: self.seen_through({g.nodes[i][3][0] for i in g.support(x) if g.nodes[i][0] in ("ref", "aref")})   # noqa: E731
        clocks = lambda s: {i for i in g.support(s.free) if g.nodes[i][0] == "clock"}   # noqa: E731
        for s in p.senses:
            if s.condition is None or not (held := names(s.condition)): continue
            moved = names(s.node); late = [q for q in self.edge if self.written(q.node) & held]; make = [q for q in self.edge if self.written(q.node) & moved]
            if any(q is m or {(x.kind, x.free) for x in q.senses} & {(x.kind, x.free) for x in m.senses} for q in late for m in make): return True
            for q in late:   # the signal is the clock itself, or is made of it
                if q.runner and any("=" in q.runner.kinds.get(v, ()) for v in held) and any(clocks(x) & clocks(s) and (x.free != s.free or x.kind == s.kind) for x in q.senses): return True
        return False

    def twins(self, p):
        """process p starts more than once on the same signal, with other conditions (V3Const.cpp looks only at the signal when it takes away the edges that are there twice)"""
        senses = [*dict.fromkeys(p.senses)]; one = lambda s: next(iter(self.facts(s.free, s.kind)), s.free)   # noqa: E731
        return any(s.condition != q.condition and one(s) == one(q) for k, s in enumerate(senses) for q in senses[:k])

    def reopened(self, plain=False):
        """{latch: the wires that close it and that a process makes together with something that reads the latch}: as they are, the processes go around (this one, the latch, this one again), and the latch may be
        looked at first, while it is still open. plain: in the tree of -O0. Where Verilator cuts the process in parts there is no loop any more: it often does with the usual options and never with -O0, but the other way round has been seen too"""
        g, out, some = self.g, {}, self.latches - self.looped - self.private(); ring, crowded = self.rings() if some and not plain else {}, self.crowded if some and not plain else ()
        if some and plain and self.tree.plain:
            try: other = made(self.tree.plain, self.given, None, False, False, True); names = {n: v for v, n in self.names.items()}; ring = {names[n]: k for v, k in other.rings().items() if (n := other.names.get(v)) in names}; crowded = other.crowded
            except (Stop, RecursionError): return {}
        for v in some:
            if ring.get(v) not in crowded or self.shape(v) is None: continue
            s = self.shape(v)
            try: x = self.definition(v, 0, s.width * s.words())
            except (Stop, Loop): continue   # the work variable of more than one process: nobody reads its old value, or the translation would have stopped
            own = {i for i in g.support(x) if g.nodes[i][0] == "ref" and g.nodes[i][3][0] == v}
            if found := {w for w in self.cone(self.reached(x, own, {})) if ring.get(w) == ring[v]} - {v}: out[v] = found
        return out

    def alone(self):
        """everything that starts on an edge starts on the same clock, as it comes in"""
        nodes = [self.g.nodes[s.free] for s in self.senses.values() if s.clocks]; return len(nodes) == len({s for s in self.senses.values() if s.clocks or s.inside}) and len({n for n in nodes}) == 1 and nodes[0][0] == "clock"

    def undriven(self):
        """the wires that somebody reads and that no process writes, or not in all their bits"""
        everybody = self.edge + self.comb + self.initial; kept = set().union(*(self.written(p.node) for p in self.edge + self.initial))   # a register is x at the beginning for everybody
        wires = {v for v, (_, d) in self.tree.variables.items() if (d.get("varType") in ("WIRE", "PORT") or d.get("varType") == "VAR" and v not in kept and not d.get("isParam") and not d.get("hasUserInit")) and not d.get("isFuncLocal") and self.tree.shape(d["dtypep"])} - self.inputs.keys(); done = {v: [] for v in wires}
        for p in everybody:
            for v in self.written(p.node) & wires: done[v] += p.runner.writes.get(v, ()) if p.runner else [(0, self.shape(v).width * self.shape(v).words())] if self.shape(v) else ()
        read = set().union(self.outputs, self.conditions(), *(self.written(p.node, "RD") - (self.written(p.node) - p.runner.reads - p.runner.writes.keys() if p.runner else set()) for p in everybody)); out = set()   # what a process writes too, and does not read on any path that it can take, is the counter of a loop that never starts
        for v in wires & read:
            if not self.shape(v): continue
            at = 0
            for low, w in sorted(done[v]): at = max(at, low + w) if low <= at else at
            if at < self.shape(v).width * self.shape(v).words(): out.add(v)
        return out

    def reaches(self, x):
        """the variables that are made from x through logic: the other way of seen_through, because a variable that a clocked process writes with = mostly goes nowhere"""
        if x not in self.kept_cones:
            if None not in self.kept_cones:
                to = self.kept_cones[None] = {}
                for p in self.comb:
                    for v in self.written(p.node, "RD") - self.its_own(p): to.setdefault(v, []).append(self.written(p.node))
            seen, todo = set(), [x]
            while todo:
                for made in self.kept_cones[None].get(todo.pop(), ()): todo += made - seen; seen |= made
            self.kept_cones[x] = seen
        return self.kept_cones[x]

    def rings(self):
        """{variable that logic makes: a number}: two variables with different numbers are never made from each other, both ways. All the variables of a process count as one (Kosaraju's strongly connected
        components, on the processes)"""
        if self.ringed is None:
            comb = self.comb; makers = {}
            for k, p in enumerate(comb):
                for v in self.written(p.node): makers.setdefault(v, []).append(k)
            back = [{j for v in self.written(p.node, "RD") for j in makers.get(v, ())} for p in comb]; to = [[] for _ in comb]; left, order, group = set(range(len(comb))), [], {}
            for made in makers.values(): back[made[0]].update(made); back[made[-1]].update(made); [back[k].add(made[0]) for k in made]   # who writes the same variable goes together
            for k, x in enumerate(back): [to[j].append(k) for j in x]
            for first in range(len(comb)):
                todo = [(first, False)]
                while todo:
                    k, done = todo.pop()
                    if done: order.append(k)
                    elif k in left: left.discard(k); todo.append((k, True)); todo += [(j, False) for j in to[k] if j in left]
            for first in reversed(order):
                todo = [first]
                while todo:
                    k = todo.pop()
                    if k not in group: group[k] = first; todo += [j for j in back[k] if j not in group]
            self.ringed = {v: group[made[0]] for v, made in makers.items()}; many = sorted(group.values()); self.crowded = {a for a, b in zip(many, many[1:]) if a == b}
        return self.ringed

    def lost_starts(self):
        """([(place, variables)] of the processes that with -O0 start before the first clock edge, and that are not in this tree any more, or not with all their signals: Verilator has seen that a signal never
        changes; and of those that here are plain logic, because none of their signals ever changes, and that with -O0 wait for those signals for ever). The tree of the same circuit with -O0 still has them, and there
        the same rules as for ours say which ones start"""
        self.tree.doubts(); plain = self.tree.plain
        if plain is None: return [], []   # the third thing in the second list: one of its signals does change

        def starts(t):
            out = {}
            for a in t.active:
                n = sum(s["edgeType"] in EDGES for s in t.senses(a))
                for p in a.get("stmtsp", []): out.setdefault(p.get("loc"), []).append(n)
            return out
        ours = starts(self.tree); theirs = {x: ns for x, ns in starts(plain).items() if any(ns)}; gone = {x for x, ns in theirs.items() if sum(ours.get(x, ())) < sum(ns)}
        if not gone: return [], []
        still = {x for x in gone if 0 in ours.get(x, ()) and 0 not in theirs[x]}
        other = self.plainest(); begun = None if other is None else set(other.begun)   # None: it may be any of them
        late = {p.node.get("addr") for p in other.edge if not all(map(other.same_for_ever, p.senses))} if other else set()   # with -O0 it waits for something that does change
        awake = {p.node.get("addr") for p in other.edge if p.node.get("addr") in late and all(s.kind == "CHANGED" for s in p.senses)} if other else ()   # and it runs at the beginning too: a list written by hand with the elements of an array, that here is plain logic
        ps = [n for a in plain.active for n in a.get("stmtsp", []) if n.get("loc") in gone]; about = lambda ns: [(place(n), self.same_writes(n)) for n in ns]   # noqa: E731
        return about(n for n in ps if begun is None or place(n) in begun), [(x, vs, n["addr"] in late) for n in ps if n["loc"] in still and n["addr"] not in awake and (begun is None or place(n) not in begun) for x, vs in about([n])]

    def carried(self, n):
        """what this process of the tree of -O0 writes, and what is made from it there: in this tree some of them are numbers by now, and nobody can see what they come from"""
        plain = self.tree.plain
        if n["addr"] in self.known_carried: return self.known_carried[n["addr"]]
        if self.known_flow is None:
            self.known_flow = {}
            for a in plain.active:
                asked = frozenset().union(*(plain.touches(x, "RD") for x in plain.senses(a)))   # also what starts it, or says after `iff` if it does
                for p in a.get("stmtsp", []):
                    for v in plain.touches(p, "RD") | asked: self.known_flow.setdefault(v, []).append(plain.touches(p, "WR"))
        todo = [*plain.touches(n, "WR")]; reached = set(todo)
        while todo: more = {w for wrote in self.known_flow.get(todo.pop(), ()) for w in wrote} - reached; reached |= more; todo += more
        names = {n: v for v, n in self.names.items()}; self.known_carried[n["addr"]] = r = self.same_writes(n) | {names[x] for v in reached if (x := plain.variables[v][0]) in names}; return r

    def same_writes(self, n):
        """the variables of this circuit that process n of the tree of -O0 writes. There it may write the port and here the variable inside the module, or the other way round"""
        plain = self.tree.plain
        if self.known_same is None:
            self.known_same = {n: v for v, n in self.names.items()}, {}
            for p in self.edge + self.comb + self.initial: self.known_same[1].setdefault(p.node.get("loc"), set()).update(self.written(p.node))
        names, here = self.known_same; return here.get(n.get("loc"), set()) | {names[x] for v in plain.touches(n, "WR") if (x := plain.variables[v][0]) in names}

    def driven_twice(self):
        """stops if a true `initial` gives a value to bits that a port, or an `assign`, drives too: the standard does not allow it, and Verilator takes one or the other depending on its options."""
        if not self.tree.folder: return   # the tree of -O0, where more wires are written by something that Verilator puts among the `initial`
        true = {x["loc"] for x in walk(self.tree.written()) if x["type"] == "INITIAL"}; numbers = [p for p in self.initial[self.statics:] if p.node["loc"] not in true]   # `assign w = 5` is an INITIAL in the tree of Verilator, among the others
        top = self.tree.root.get("resolvedTopModuleName", "top") + "."; inner = {n: v for v, n in self.names.items()}; one = lambda v: inner.get(top + self.names[v], v) if self.tree.variables[v][1].get("isPrimaryIO") else v   # noqa: E731   a port of the circuit is two variables
        always = {one(v) for p in numbers for v in self.written(p.node)}
        given = [(p, v, places) for p in self.initial[self.statics:] if p not in numbers for v, places in p.runner.writes.items() if v in self.names and (self.init.get(v) or self.init_array.get(v) or one(v) in always)]; asked = {one(v) for _, v, _ in given}
        drives = {}   # {variable: [(first bit, how many)] of what drives it}, for those that are asked for: the others may have a type that nothing here can say the bits of
        for x in (x for p in self.comb + numbers for x in (walk(p.node) if asked and (p in numbers or p.node.get("keyword") == "cont_assign") else ()) if x["type"].startswith("ASSIGN")):
            if not any(one(v) in asked for v in self.written(x["lhsp"][0])): continue
            for v, low, w in self.places_of(x["lhsp"][0]):
                if one(v) == v or x["rhsp"][0].get("varScopep") != one(v): drives.setdefault(one(v), []).append((low, w))   # what is between the two does not count
        for p, v, places in given:
            if any(a < low + w and low < a + n for a, n in places for low, w in drives.get(one(v), ())):
                raise Stop(f"{place(p.node)}: an `initial` gives a value to {self.names[v]}, that something else drives (a port, or an `assign`): the standard does not allow it, and Verilator takes one or the other")

    def shared_starts(self):
        """the variables that a port connects, whole, with one that has another value at the beginning: Verilator makes one variable of them, unless they are public. Logic writes over that value before anybody reads it,
        but not where nothing drives the bits; and what starts a process remembers the value from before the logic. Second: the variables where it can be seen"""
        side = lambda x: x[0]["varScopep"] if x and x[0]["type"] == "VARREF" else None   # noqa: E731
        ports = {x["loc"] for x in walk(self.tree.written()) if x["type"] == "VAR" and x.get("direction") in ("INPUT", "OUTPUT", "INOUT")}; sources = {}   # with public variables a port stays a variable of its own
        above = lambda v: self.names[v].rpartition(".")[0]   # noqa: E731
        for p in self.comb:
            for x in p.node.get("stmtsp", []) if p.node.get("keyword") == "cont_assign" else ():
                a, b = (side(x.get(k)) for k in ("lhsp", "rhsp"))
                if x["type"].startswith("ASSIGN") and a and b and self.of_bits(a) and self.of_bits(b) and above(a) != above(b) and self.tree.variables[max(a, b, key=lambda v: len(above(v)))][1].get("loc") in ports: sources[a] = b   # the port is the one of the module below
        groups = {}
        for v in sources:
            path = [v]
            while path[-1] in sources and sources[path[-1]] not in path: path.append(sources[path[-1]])
            groups.setdefault(path[-1], set()).update(path)

        def begins(v):
            """its value at the beginning, None if it has none"""
            if self.shape(v).dims: x = self.init_array.get(v, self.declared_array.get(v)); return x and {k: y for k, y in x.items() if y}
            return self.init.get(v, self.declared.get(v))
        loose = self.undriven()

        def other(root, v):
            """v starts from something else than what drives it. An input of the circuit is written over, at the first call of eval()"""
            return v != root and (x := begins(v)) is not None and (root in self.inputs or x != (begins(root) or ({} if self.shape(v).dims else 0)))
        groups = {root: vs for root, vs in groups.items() if any(other(root, v) for v in vs)}; g = self.g
        kept = set().union(*(vs for root, vs in groups.items() if root in self.inputs or root in self.registers or root in self.latches or root not in self.by_variable or root in loose)); made = set().union(*groups.values()) - kept; begun, seen = set(), set()
        for p in self.edge if made else ():
            if id(p) in self.begun_ids: continue   # it starts in all of them, and there is a note
            asked = self.seen_through({g.nodes[i][3][0] for s in p.senses for i in g.support(s.node) if g.nodes[i][0] in ("ref", "aref")}, exact=True) & made
            if asked: begun |= set(p.runner.writes); seen |= {v for vs in groups.values() if vs & asked for v in vs}
        return kept | seen, kept | begun

    def early_reads(self):
        """[(place, variables)] of the `initial` that with -O0 read a wire: Verilator has seen that it never changes, and has put its value there, but with -O0 the `initial` may run before the wire has it"""
        self.tree.doubts(); plain = self.tree.plain
        if plain is None: return []
        wires = {v for a in plain.active if not {s["edgeType"] for s in plain.senses(a)} & {*EDGES, "INITIAL", "STATIC", "FINAL"} for n in a.get("stmtsp", []) for v in plain.touches(n, "WR")}
        first = [n for a in plain.active for n in a.get("stmtsp", []) if n["type"].startswith("INITIAL")]
        return [(place(n), self.same_writes(n)) for n in first if plain.touches(n, "RD") & wires]

    def early_numbers(self):
        """the same for a wire that is always the same number, when a declaration reads it (`logic [3:0] r = w;`), or when the wire has another value where it is declared (`logic [3:0] w = 6; sub u(.q(w));`), or is a port
        of the circuit or a variable of a package: there also the usual Verilator may read what was there before, because it has kept the wire as a variable"""
        self.tree.doubts(); plain = self.tree.plain
        if plain is None: return []
        first = [n for a in plain.active for n in a.get("stmtsp", []) if n["type"].startswith("INITIAL")]; true = {x["loc"] for x in walk(self.tree.written()) if x["type"] in ("INITIAL", "INITIALSTATIC")}
        numbers = {v for n in first if n["type"] == "INITIAL" and n["loc"] not in true for v in plain.touches(n, "WR")}; valued = numbers & {v for n in first if n["loc"] in true for v in plain.touches(n, "WR")}
        top = plain.root.get("resolvedTopModuleName", "top") + "."; ports = {top + n for n, d in plain.variables.values() if d.get("isPrimaryIO")}; valued |= {v for v in numbers if (n := plain.variables[v][0]) in ports or not n.startswith(top)}
        return [(place(n), self.same_writes(n)) for n in first if n["loc"] in true and plain.touches(n, "RD") & (numbers if n["type"] == "INITIALSTATIC" else valued)]

    def downstream(self, about, whole):
        """these variables and those that depend on them"""
        g = self.g; everybody = [p for p in self.edge + self.comb + self.initial if p.runner]
        seen = about.union(*(p.runner.writes for p in everybody if whole and about & p.runner.writes.keys())); todo = set(seen)   # inside a process the other variables may be made from it
        leaves = lambda xs: {g.nodes[i][3][0] for x in xs for i in g.support(x) if g.nodes[i][0] in ("ref", "aref", "keep")}   # noqa: E731
        if self.known_needs is None:
            self.known_needs, first = {}, set(self.initial)   # an `initial` reads the values of those before it, not the variables
            for p in everybody:
                for v in p.runner.reads | p.runner.halfway | leaves(x for s in p.senses for x in s.nodes) | (self.written(p.node, "RD") if p in first else set()): self.known_needs.setdefault(v, []).append(p.runner.writes)
        while todo: todo = {v for x in todo for writes in self.known_needs.get(x, ()) for v in writes} - seen; seen |= todo
        return seen

    def blind(self, p):
        """the wires that process p reads when a signal starts it that is neither a clock nor made only of registers"""
        g, out = self.g, set(); named = lambda x: {g.nodes[i][3][0] for i in g.support(x) if g.nodes[i][0] in ("ref", "aref", "keep")} & self.by_variable.keys()   # noqa: E731
        plain = lambda x: g.nodes[x][0] == "in" or g.nodes[x][0] == "extract" and plain(g.nodes[x][2][0])   # noqa: E731   some bits of an input
        for s in p.senses:
            if s.kind != "CHANGED" and (s.clocks or not s.outside or plain(s.free)): continue   # the edge of one bit of an input (`posedge clks[0]`) is as that of a clock: the wires are worked out before it is looked at
            known = self.facts(s.node, s.kind); out |= {v for x in self.nodes_of(p, known, self.passing(p)) for v in named(g.replace(x, known) if known else x)}
        return out - {v for s in p.senses for v in named(s.node)}

    def passing(self, p):
        """what process p, and nobody else, writes and reads, always after writing it, as the result of a function that it calls: what is made from it is in the other things that p writes"""
        g = self.g
        if self.readers is None: self.readers = collections.Counter(v for q in self.edge + self.comb + self.initial for v in [*self.written(q.node, "RD"), *self.written(q.node), *{g.nodes[i][3][0] for s in q.senses for y in s.nodes for i in g.support(y) if g.nodes[i][0] in ("ref", "aref")}])
        return {v for v in self.its_own(p) if self.readers[v] == 2 and v in self.written(p.node, "RD") and v in self.written(p.node) and not self.tree.variables[v][1].get("isPrimaryIO")}

    def seen_through(self, variables, stops=(), exact=False):
        """these variables and those that they are made from through logic; stops: where not to go on; exact: a process that writes two of them may need a third one for only one of the two"""
        seen, opened, todo = set(), set(), [*variables]
        while todo:
            v = todo.pop()
            if v in seen: continue
            seen.add(v)
            for p in self.by_variable.get(v, ()) if v not in stops else ():
                if exact and p.runner and p.end and (v in p.end.now or v in p.end.array_now): todo += self.needed_for(p, v)
                elif id(p) not in opened: opened.add(id(p)); todo += self.written(p.node, "RD") - self.its_own(p)   # whatever it writes, it reads the same things
        return seen

    def elements_behind(self, start, x):
        """the elements of array x that a variable, or one of its elements, is made of, through logic; None if it may be any of them. start: (variable, element or None)"""
        if (start, x) not in self.elements_of: self.elements_of[start, x] = self.look_behind(start, x)
        return self.elements_of[start, x]

    def look_behind(self, start, x):
        g, seen, todo = self.g, set(), [start]
        while todo:
            at = todo.pop()
            if at in seen: continue
            seen.add(at); y, k = at
            if y == x and k is None or len(seen) > 5000: return None
            if at not in self.made_of:   # the same for every process that asks
                found = set()
                for p in self.by_variable.get(y, ()):
                    if not p.end: return None
                    for i in {i for e in [*([p.end.now[y]] if y in p.end.now else ()), *(e for w in p.end.array_now.get(y, ()) if k is None or g.value(w.address) in (k, None) for e in (w.cond, w.address, w.data))] for i in g.support(e)}:
                        op, _, _, z = g.nodes[i]
                        if op == "ref": s = self.shape(z[0]); found.add((z[0], z[1] // s.width if s.dims and g.width(i) <= s.width else None))
                        elif op == "aref": found.add((z[0], None))
                self.made_of[at] = found
            todo += self.made_of[at] - seen
        return {k for y, k in seen if y == x}

    def bits_behind(self, p, v, x):
        """the bits of v that process p reads may be made of x, through logic: of `o = c[1]; o[0] = c[1][1];`, where only c[2] is made of o, they are not"""
        g, seen = self.g, set(); refs = lambda nodes: {(g.nodes[i][3], g.width(i)) if g.nodes[i][0] == "ref" else (g.nodes[i][3][:1], None) for e in nodes for i in g.support(e) if g.nodes[i][0] in ("ref", "aref", "memr")}   # noqa: E731
        todo = [k for k in refs([*p.end.now.values(), *(e for log in p.end.array_now.values() for w in log for e in (w.cond, w.address, w.data))]) if k[0][0] == v]
        if not todo or self.shape(v).dims: return True
        while todo:
            (y, *low), w = at = todo.pop()
            if at in seen: continue
            seen.add(at)
            if y == x or len(seen) > 2000 or w is None or self.shape(y).dims: return True
            for q in self.by_variable.get(y, ()):
                if not q.end: return True
                if y in q.end.now: todo += refs([g.extract(q.end.now[y], low[0], w)])
        return False

    def needed_for(self, p, v):
        """the variables that make what process p gives to v"""
        g, end = self.g, p.end; known = self.needs.get((end, v))   # asked again for each process that reads something made of it
        if known is None: known = self.needs[end, v] = {g.nodes[i][3][0] for x in [*([end.now[v]] if v in end.now else ()), *(y for x in end.array_now.get(v, ()) for y in (x.cond, x.address, x.data))] for i in g.support(x) if g.nodes[i][0] in ("ref", "aref")} - {v}
        return known

    @staticmethod
    def its_own(p): r = p.runner; return r.writes.keys() - r.reads - r.halfway - r.elsewhere if r else set()   # what process p always writes before it reads it, as the variable of a loop: nothing comes in through it

    def hidden(self, node):
        """{(variable of the circuit, "RD" or "WR")}: what a process does inside of the functions that it calls"""
        stack = [n["funcp"] for n in walk(node) if n["type"] == "CCALL"]; called, out = set(), set()
        while stack:
            f = stack.pop()
            if f in called: continue
            called.add(f)
            for n in walk(self.tree.at[f]):
                if n["type"] == "CCALL": stack.append(n["funcp"])
                elif n["type"] == "VARREF":
                    about = self.tree.variables.get(n.get("varScopep"), (0, {"isFuncLocal": True}))[1]
                    if not about.get("isFuncLocal") and about.get("varType") != "BLOCKTEMP": out |= {(n["varScopep"], x) for x in ways(n)}
        return out

    def behind(self, p):
        """the variables of the circuit that the functions called by process p write, or read when something else than an `initial` gives them a value. No exceptions, not even for what the process
        uses by itself too: three readings in a row have found one that gave a wrong value (order of the logic, `life-post`, what is read before it is written)"""
        hidden = self.hidden(p.node)
        if not hidden: return ()
        here = {(n.get("varScopep"), x) for n in walk(p.node) if n["type"] == "VARREF" for x in ways(n)}
        moving = self.moving if p.senses or any(v in self.changing for v, x in here if x == "RD") else self.moving.union(*(self.written(q.node) for q in self.initial[self.statics:]))   # logic that reads nothing by itself: Verilator works it out only once, and before the `initial`
        return {v for v, x in hidden if x == "WR" or v in moving}

    def lost(self, p):
        """the latches of process p that the pass `dfg` of Verilator loses (V3DfgSynthesize.cpp, joinSymbolTables): when two paths come together it forgets a variable that only one of
        them has written, and if the process then writes other bits of it on every path, those are the only ones left. Not when the process may read it before it has written it whole: then the
        pass has its old value from the beginning (V3CfgLiveVariables.cpp)"""
        return (p.runner.lost & p.end.bound & self.latches) - {v for v in (p.runner.reads | p.runner.halfway) & self.latches if not self.shape(v).dims or v in self.written(p.node, "RD")}   # writing an element puts the array in `reads`

    def foreign(self, p, others=False):
        """others: only those of which it uses bits that another process writes. Otherwise the variables that process p writes and then reads, for Verilator only its own business (see written_first), of which it uses bits that belong to others, or to nobody. And those that
        it reads as a whole when it has written only some of their bits: the pass `dfg` of Verilator 5.054 may read a copy of them that it never fills. When it has written all those that it reads (`rq[2] = a; y = rq[2][p]`), only if it writes them again later"""
        g, end, seen, out = self.g, p.end, set(), set() if others else {*p.runner.partly, *(v for v, low, x in p.runner.read_parts if v not in p.end.now or self.g.extract(p.end.now[v], low, self.g.width(x)) != x)}; mine = self.written_first(p) & {*end.now, *end.array_now} & self.written(p.node, "RD")
        nodes = [y for v, x in end.now.items() for y in self.looked_at(x, p.runner.writes.get(v, ()))] + [y for log in end.array_now.values() for x in log for y in (x.cond, x.address, x.data)] if mine else []
        whole = {v: self.joined(p.runner.writes.get(v, ())) for v in mine}
        for i in {i for x in nodes for i in g.support(x, seen)}:
            op, w, _, (v, *low) = g.nodes[i]
            if op not in ("ref", "aref") or v not in mine or v in out: continue
            low, w = (low[0], w) if low else (0, self.shape(v).width * self.shape(v).words())
            if not any(a <= low and low + w <= b for a, b in whole[v]) and (not others or any(a < low + w and low < a + n for q in self.by_variable.get(v, ()) if q is not p and q.runner for a, n in q.runner.writes.get(v, ()))): out.add(v)
        return out

    def looked_at(self, x, ranges):
        """those bits of x, as nodes. When one of the ranges holds another one, and x is made of pieces, only the first piece and the last one of the second are missing"""
        g = self.g; most = max(ranges, key=lambda r: r[1], default=None)
        for low, w in ranges:
            if (low, w) != most and most[0] <= low and low + w <= sum(most) and g.nodes[x][0] == "concat" and (at := g.span(x, low, w))[1] > at[0] + 1:
                first, last, ends = at; yield g.extract(x, low, ends[first] - low); yield g.extract(x, ends[last - 1], low + w - ends[last - 1])
            else: yield g.extract(x, low, w)

    @staticmethod
    def joined(ranges):
        """[(from, to)] of some (low, width), those that touch each other as one"""
        out = []
        for a, n in sorted(ranges):
            if out and a <= out[-1][1]: out[-1] = (out[-1][0], max(out[-1][1], a + n))
            else: out.append((a, a + n))
        return out

    def closers(self, v):
        """the leaves (clocks, inputs, registers, other latches) that decide when latch v closes"""
        if v not in self.closed:
            g, seen, todo, out, walked = self.g, {v}, [], set(), set(); s = self.shape(v); x = self.definition(v, 0, s.width * s.words()); own = {i for i in g.support(x) if g.nodes[i][0] == "ref" and g.nodes[i][3][0] == v}
            todo.append(self.free.resolve(self.reached(x, own, {})))
            while todo:
                for i in g.support(todo.pop(), walked):   # only what has not been seen yet
                    op, _, _, numbers = g.nodes[i]; out.add(i)
                    if op == "state" and numbers[0] in self.latches and numbers[0] not in seen: u = numbers[0]; seen.add(u); s = self.shape(u); todo.append(self.free.latch(u, 0, s.width * s.words()))
            self.closed[v] = out
        return self.closed[v]

    def closing(self, v):
        """True if two clocks that may move together decide when latch v closes, or decide it together with another latch"""
        clocks = {self.g.nodes[i][3][0] for i in self.closers(v) if self.g.nodes[i][0] == "clock"}
        return len(clocks) > 1 and any(self.meet({a + x, b + y}) for a in clocks for b in clocks if a < b for x in ("", "~") for y in ("", "~"))

    def lets_through(self, v):
        """True if something that latch v reads is written with = by a clocked process, and something that closes it with <= by a process that may start at the same time"""
        g, s = self.g, self.shape(v); kinds = lambda x, k: [p for p in self.owners.get(x, ()) if p.senses and p.runner and k in p.runner.kinds.get(x, ())]   # noqa: E731
        states = lambda nodes: {g.nodes[i][3][0] for i in nodes if g.nodes[i][0] in ("state", "memr")}; late = [p for x in states(self.closers(v)) for p in kinds(x, "<=")]   # noqa: E731
        return bool(late) and any(self.may_meet(p, q) for x in states(g.support(self.free.latch(v, 0, s.width * s.words()))) for p in kinds(x, "=") for q in late)

    def may_meet(self, p, q):
        """two clocked processes may start at the same time"""
        def starts(p):
            """the edges of the clocks, and None for anything else that changes when it wants"""
            for s in p.senses: yield from ((n + x for n in s.clocks for x in ("", "~") if s.kind not in ("NEG", "POS") or s.inside or (x == "") == (s.kind == "POS")) if s.clocks else (None,))
        a, b = ({*starts(x)} for x in (p, q)); return p is q or bool(a & b) or None in a | b or any(self.meet({x, y}) for x in a for y in b)

    def upstream(self, v):
        """the wires that the logic behind v reads, one after the other, up to the registers"""
        if self.known_reads is None:
            self.known_reads = {}
            for p in self.comb:
                for w in self.written(p.node): self.known_reads.setdefault(w, set()).update(self.written(p.node, "RD"))
        todo, out = [v], set()
        while todo: more = self.known_reads.get(todo.pop(), set()) - out; out |= more; todo += more
        return {w for w in out if w in self.known_reads}

    def side_by_side(self, x, m, kept):
        """the parts that the vector x is made of, one next to the other"""
        if x not in kept:
            g, s = self.g, self.shape(x); node = m.resolve(g.make("ref", s.width, (), (x, 0))) if not s.dims else g.const(0, 1); kept[x] = g.nodes[node][2] if g.nodes[node][0] == "concat" else (node,)
        return kept[x]

    def comes_back(self, x, parts, wires, m, kept):
        """the logic behind a latch, that reads these wires, comes back to the vector x: through x itself, or through a wire that has the same bits as some of these parts of it, because then the pass `dfg` may read them from x"""
        g = self.g; plain = lambda i: (g.nodes[i][0], g.nodes[i][3][0]) if g.nodes[i][0] in ("ref", "state", "input") else i   # noqa: E731
        if x in wires: return True
        wanted = {plain(i) for i in parts}; given = {plain(i) for i in parts if all(g.nodes[k][0] == "in" for k in g.support(i))}
        for y in wires:
            try:
                made = self.side_by_side(y, m, kept)
                if any(plain(i) in (wanted if len(made) > 1 else wanted - given) for i in made): return True   # what is only an input, or some bits of it, is read from there
            except (Stop, Loop): return True
        return False

    def close(self):
        """the latches that share a vector with something that closes them. For Verilator a vector is one variable: it looks like a loop of logic, that goes around twice"""
        g, out, m, latches, kept = self.g, set(), self.free, set(self.read_latches), {}
        for x in self.by_variable if latches else ():
            try:
                s = self.shape(x)
                if s.width * s.words() < 2 or s.dims or self.drivers(x) and sum(len(p.runner.writes.get(x, ())) for p in self.by_variable.get(x, ())) > 1 and x in self.latches: continue
                node = m.resolve(g.make("ref", s.width, (), (x, 0)))
            except (Stop, Loop): m = Moment(self, self.free.clock, "in"); m.sample = m; continue   # a wire that nobody reads, otherwise the translation would have stopped
            whole = g.nodes[node][2] if g.nodes[node][0] == "concat" else (); parts = [g.support(i) for i in whole]
            for v in {g.nodes[i][3][0] for p in parts for i in p if g.nodes[i][0] == "state"} & latches - out:
                mine = [k for k, p in enumerate(parts) if any(g.nodes[i][0] == "state" and g.nodes[i][3][0] == v for i in p)]; closers = {i for i in self.closers(v) if g.nodes[i][0] != "clock"}
                if any(p & closers for k, p in enumerate(parts) if mine != [k]) and self.comes_back(x, [whole[k] for k, p in enumerate(parts) if p & closers and mine != [k]], self.upstream(v), m, kept): out.add(v)
        self.read_latches = latches; return out   # not those of the wires that nobody reads

    def sort(self, active):
        items = next((s for s in active.get("senTreeStorep", []) or active.get("sentreep", []) if isinstance(s, dict)), None)
        if items is None: items = self.tree.at[active["sentreep"]]
        senses = items.get("sensesp", []); kinds = {s["edgeType"] for s in senses}
        for n in active.get("stmtsp", []):
            if n["type"] in ("CFUNC",): continue
            if n["type"] not in ("ALWAYS", "INITIAL", "INITIALSTATIC", "FINAL", "ALWAYSPUBLIC", "INITIALAUTOMATIC"): raise Stop(f"{place(n)}: process {n['type']} is not supported")
            p = Process(n, [])
            if kinds <= {"FINAL"}: continue
            if kinds <= {"STATIC", "INITIAL"}: self.initial.insert(self.statics, p) if kinds == {"STATIC"} else self.initial.append(p); self.statics += kinds == {"STATIC"}   # the values in the declarations come first
            elif kinds == {"COMBO"}: self.comb.append(p); p.logic = True
            elif kinds <= EDGES: p.senses = [self.sense(s) for s in senses]; self.edge.append(p)
            else: raise Stop(f"{place(n)}: a process that starts on {'/'.join(sorted(kinds))} is not supported")

    def runner(self): r = Runner(self.tree, self.g, self.junk); r.settled = self.settled; return r

    def sense(self, s):
        r, nowhere = self.runner(), State(self.g.const(1, 1), self.g); hidden = {v for v, _ in self.hidden(s)}
        if hidden: raise Stop(f"{place(s)}: a function that stays a function (it calls itself, or it has `no_inline_task`) reads or writes {min(self.names[v] for v in hidden)} by itself, in a condition that starts a process")
        condition = r.bool(s["condp"][0], nowhere) if s.get("condp") else None
        if r.samples: raise Stop(f"{place(s)}: a condition with $sampled, $past or $rose that starts a process")
        node = r.expr(s["sensp"][0], nowhere)
        if r.samples: raise Stop(f"{place(s)}: a process that starts on $sampled, $past or $rose")
        if s["edgeType"] != "CHANGED": node = self.g.extract(node, 0, 1)   # an edge of a vector is an edge of its lowest bit
        out = self.senses.setdefault((s["edgeType"], node, condition), Sense(s["edgeType"], node, condition, len(self.senses))); out.risks += r.risks; return out

    def run(self, p):
        if p.end is not None: return p
        behind = self.behind(p) if p.senses or p.logic else ()
        if behind: raise Stop(f"{place(p.node)}: a function that stays a function (it calls itself, or it has `no_inline_task`) reads or writes {min(self.names[v] for v in behind)} by itself: Verilator does not see it when it puts the logic in order")
        r = p.runner = self.runner(); r.logic = not p.senses; r.common = self.several
        end = r.block(p.node.get("stmtsp", []), State(self.g.const(1, 1), self.g))
        if end is None: raise Stop(f"{place(p.node)}: a process that never ends")
        if r.samples and not p.senses: raise Stop(f"{place(p.node)}: $sampled, $past or $rose outside of the processes that start on an edge")
        p.end = end; end.now, end.later = dict(end.now.items()), dict(end.later.items())
        for v in set(end.now) & set(end.later): end.later[v] = self.over(end.later[v], end.now[v], v)   # the bits written with <= win over those written with =
        for v in set(end.array_now) & set(end.array_later):
            if v in r.unordered | r.placed: raise Stop(f"{place(p.node)}: {self.names[v]} is written with both = and <=")   # placed: the <= brings the rest of the element too, as it was before the =
            end.array_later[v] = end.array_now.pop(v) + end.array_later[v]
        return p

    def over(self, later, now, v):
        """value pending for v with, in the bits that no <= has written, what the process has left there with ="""
        g = self.g; return g.replace(later, {i: g.extract(now, g.nodes[i][3][1], g.width(i)) for i in g.support(later) if g.nodes[i][0] == "keep" and g.nodes[i][3][0] == v})

    # ---------- initial values
    def unjoined(self, v, x, joined):
        """the value x of v, where the bits of `joined`, {(first, how many)}, are those of the wire that is connected there"""
        for low, w in joined: x = self.g.insert(x, self.g.make("ref", w, (), (v, low)), low)
        return x

    def rejoined(self, v, x, joined):
        """what is left of v as its own value, 0 where it is only the wire; None if it is all wire"""
        g = self.g; whole = g.width(x)
        if g.nodes[x][0] == "ref" and g.nodes[x][3] == (v, 0) and whole == self.shape(v).width: return None
        for low, w in joined:
            if low < whole and g.extract(x, low, min(w, whole - low)) == g.make("ref", w, (), (v, low)): x = g.insert(x, g.const(0, w), low)
        return x

    def places_of(self, n):
        """(variable, first bit, how many) of what is on the left of a continuous assignment, from the start of the variable; all of the variable where the place is not a number; nothing for what is not made of bits (a struct that is not packed, a `real`)"""
        if not all(map(self.of_bits, self.written(n))): return
        if n["type"] == "VARREF": s = self.shape(v := n["varScopep"]); yield v, 0, s.width * s.words()
        elif n["type"] in ("SEL", "ARRAYSEL") and (x := n["fromp"][0])["type"] == "VARREF" and (k := number(n["lsbp" if n["type"] == "SEL" else "bitp"][0])) is not None: w = self.tree.shape(n["dtypep"]); yield x["varScopep"], k * (1 if n["type"] == "SEL" else w.width), w.width * w.words()
        else:
            for v in self.written(n): yield v, 0, self.shape(v).width * self.shape(v).words()

    def in_other_bits(self, p, v):
        """process p reads only fixed bits of v, and none that it writes, but where it has already written them: the node of a tree in a vector, `t[k] = t[2 * k + 1] + t[2 * k + 2]`, and `s.ready = r | ~s.valid; s.fire = s.valid & s.ready;`"""
        size = lambda n: (s := self.tree.shape(n.get("dtypep"))) and s.width * s.words(); fixed = lambda n: standard.number(n) if n["type"] == "CONST" else None; found = [0, 0]   # noqa: E731   the bits that it reads, and those that it reads before it writes them
        own = functools.reduce(lambda x, y: x | (1 << y[1]) - 1 << y[0], p.runner.writes[v], 0)

        inside = lambda n: [x for y in n.values() if isinstance(y, list) for x in y if isinstance(x, dict) and "type" in x]   # noqa: E731

        def zeros(n):
            """how many of the last bits of a position are certainly 0: `{i, 2'd0}`, `i << 2`"""
            x, k = n["type"], standard.number(n) if n["type"] == "CONST" else None
            if x == "CONST": return 64 if k == 0 else (k & -k).bit_length() - 1 if k else 0
            if x == "EXTEND" or x == "SEL" and standard.number(n["lsbp"][0]) == 0: return zeros(n["lhsp" if x == "EXTEND" else "fromp"][0])
            if x == "SHIFTL": return zeros(n["lhsp"][0]) + (standard.number(n["rhsp"][0]) or 0)
            if x == "CONCAT": k = zeros(n["rhsp"][0]); return k if k < size(n["rhsp"][0]) else size(n["rhsp"][0]) + zeros(n["lhsp"][0])
            return min(zeros(n[y][0]) for y in ("lhsp", "rhsp")) if x in ("ADD", "OR", "SUB") else max(zeros(n[y][0]) for y in ("lhsp", "rhsp")) if x == "MUL" else 0

        def place(n):
            """(first bit, how many, True) of a selection of v at a fixed place, or None. False: it is somewhere there, `s[1][i]`"""
            low, w, exact = 0, size(n), True
            while n["type"] in ("SEL", "ARRAYSEL"):
                k = fixed(n["lsbp" if n["type"] == "SEL" else "bitp"][0])
                if not size(n): return None
                if k is None:   # `s[1][i]` is by now `s[{1, i}]`
                    unit = 1 if n["type"] == "SEL" else size(n); a, b = standard.span(self.tree, n["lsbp" if n["type"] == "SEL" else "bitp"][0], lambda *_: None); whole = size(n["fromp"][0]); step = 1 << min(zeros(n["lsbp" if n["type"] == "SEL" else "bitp"][0]), 64); a, b = a + -a % step, b - b % step   # `64 - (i << 2)`: the bounds may be places where it never falls
                    low, w, exact = (low + a * unit, w + (b - a) * unit, False) if 0 <= a and b * unit + low + w <= whole else (0, whole, False)
                else: low += k * (1 if n["type"] == "SEL" else size(n))
                n = n["fromp"][0]
            return (low, w, exact) if w and n["type"] == "VARREF" and v in (n["varp"], n.get("varScopep")) else None

        def look(n, done):
            """goes through n as it runs; done: the bits that are certainly written there. Returns those that are after it"""
            kind = n["type"]
            if kind in ("FUNCREF", "TASKREF", "CCALL", "METHODCALL"): raise Stop(kind)
            if kind in ("SEL", "ARRAYSEL", "VARREF"):
                where = place(n)
                if where:
                    x = (1 << where[1]) - 1 << where[0]; found[0] |= x; found[1] |= x & own & ~done
                    while not where[2] and n["type"] != "VARREF": look(n["lsbp" if n["type"] == "SEL" else "bitp"][0], done); n = n["fromp"][0]
                elif kind == "VARREF": found[1] |= own if v in (n["varp"], n.get("varScopep")) else 0
                else:
                    for x in inside(n): look(x, done)
                return done
            if kind.startswith("ASSIGN") and n.get("lhsp"):
                to = n["lhsp"][0]; where = place(to)
                for x in n.get("rhsp", []): look(x, done)
                if where and where[2]: return done | (1 << where[1]) - 1 << where[0]
                for x in walk(to):
                    if x["type"] in ("SEL", "ARRAYSEL"): look(x["lsbp" if x["type"] == "SEL" else "bitp"][0], done)
                return done
            now = done
            for y in n.values():
                if not isinstance(y, list): continue
                if kind not in ("BEGIN", "ALWAYS", "ALWAYSPOST", "ACTIVE"): now = done   # one of the ways that it may go
                for x in y:
                    if isinstance(x, dict) and "type" in x: now = look(x, now)
            return now if kind in ("BEGIN", "ALWAYS", "ACTIVE") else done
        try: look(p.node, 0)
        except Stop: return False
        return bool(found[0]) and not found[1]

    def driven_bits(self, v, k):
        """the bits of the element k of v that some process writes, as a mask. Not those that a process without a clock always makes the same number: Verilator writes them only once, at the beginning"""
        if (v, k) not in self.known_driven:
            w = self.shape(v).width; low, out = k * w, 0; still = lambda p, a, n: p in self.comb and p.end and (v in p.end.now or v in p.end.array_now and n <= w) and self.g.value(self.driven(p, v, a, n)) is not None   # noqa: E731
            if self.known_written is None:   # {variable: ({element: what is written in it}, what is written in many of them at once)}: looking at all the processes and all the writes for every element takes a time that grows with the square
                self.known_written = {}
                for p in self.edge + self.comb:
                    for x, places in p.runner.writes.items() if p.runner else ():
                        each, wide = self.known_written.setdefault(x, ({}, [])); one = self.shape(x).width
                        for a, n in places:
                            if not one or n > 64 * one: wide.append((p, a, n))
                            else:
                                for y in range(a // one, (a + n - 1) // one + 1): each.setdefault(y, []).append((p, a, n))
            each, wide = self.known_written.get(v, ({}, ()))
            for p, a, n in (*each.get(k, ()), *wide):
                first, last = max(a, low), min(a + n, low + w)
                if first < last and not still(p, a, n): out |= (1 << last - low) - (1 << first - low)
            self.known_driven[v, k] = out
        return self.known_driven[v, k]

    def start(self):
        """value of every variable after the `initial` blocks, which Verilator runs in the order of its tree; the `<=` come after all of them"""
        g, late = self.g, []
        values, arrays, declared, waiting, joined = {}, {}, ({}, {}), set(), {}   # joined: the bits of each variable that a port, or an `assign`, drives.   waiting: written with <= by the ones before
        ends = {v: k for k, p in enumerate(self.initial) for v in self.written(p.node)}   # the last `initial` that writes each variable
        for k, p in enumerate(self.initial):
            r = p.runner = self.runner(); s = State(g.const(1, 1), g); s.now, s.array_now = Values(g, values), dict(arrays)
            s = r.block(p.node.get("stmtsp", []), s)
            if s is None: raise Stop(f"{place(p.node)}: an `initial` that never ends")
            if r.samples: raise Stop(f"{place(p.node)}: $sampled, $past or $rose in an `initial`")
            s.now, s.later = dict(s.now.items()), dict(s.later.items()); values, arrays = s.now, s.array_now
            later = {v for v in self.written(p.node, "RD") if ends.get(v, 0) > k or v in waiting}
            if later: self.unsure_starts |= {self.names[v] for v in later}   # its value here is the one from before, but Verilator may already have put the last one in its place
            late.append((r, s)); waiting |= {*s.later, *s.array_later}
            if k < self.statics: declared = values, arrays   # what the signals that start processes had before
            if k + 1 == self.statics:   # the default of a port that is connected counts for nothing: who reads the port reads the wire
                for q in self.comb if values or arrays else ():
                    for x in walk(q.node) if q.node.get("keyword") == "cont_assign" else ():
                        for v, low, w in self.places_of(x["lhsp"][0]) if x["type"].startswith("ASSIGN") else ():
                            if "__Vstatic__" not in self.names.get(v, ""): joined.setdefault(v, set()).add((low, w))   # not those of a function that is called there: they keep what they are worth
                self.defaulted = [self.names[v] for q in self.initial[:self.statics] if any(y in joined and (y in declared[0] or y in declared[1]) for y in self.written(q.node, "RD")) for v in self.written(q.node)]
                values = {v: self.unjoined(v, x, joined[v]) if v in joined else x for v, x in values.items()}; read = {v for p in self.initial[self.statics:] for v in self.written(p.node, "RD") & joined.keys()}; arrays = {v: x for v, x in arrays.items() if v not in read and sum(w for _, w in joined.get(v, ())) < self.shape(v).width * self.shape(v).words()}   # who reads one that something drives stops: the elements are not kept apart
        values = {v: y for v, x in values.items() if (y := self.rejoined(v, x, joined[v]) if v in joined else x) is not None}
        driven = {v for p in self.comb + self.edge for v in self.written(p.node)}
        wires = {v for p in self.comb for v in self.written(p.node)}

        def settle(node, what, own=None):
            """a constant: at time 0 a register that no `initial` has written yet is 0 (--x-initial 0). own: this is the value of that variable; None if it has not been written, and has no value of its own (what a function
            called in the other branch of an `if` works with)"""
            memo = {}

            def go(i):
                if i in memo: return memo[i]
                op, w, args, numbers = g.nodes[i]
                if op == "junk": r = g.const(0, w)
                elif op == "mux" and (c := g.value(go(args[0]))) is not None: r = go(args[1] if c else args[2])   # the other path may read what it has not written
                elif op in ("ref", "aref"):
                    v = numbers[0]
                    if v in self.inputs or v in wires: raise Stop(f"{what}: an `initial` that reads {self.names[v]}, which is not a register")
                    if op == "ref" and (self.tree.variables[v][1].get("noCReset") or self.tree.variables[v][1].get("noReset")): raise Stop(f"{what}: an `initial` that reads {self.names[v]} before it has a value")
                    size = self.shape(v).width
                    if op == "aref": r = self.constant_element(v, go(args[0]), w)
                    else: r = g.const((tables[v].get(numbers[1] // size, 0) >> numbers[1] % size if v in tables else constants.get(v, 0) >> numbers[1]) & (1 << w) - 1, w)   # an element of a table at a constant position
                else: r = self.division(i, [go(a) for a in args]) if op in ("divu", "divs") else g.op(op, w, [go(a) for a in args], numbers) if args else i
                memo[i] = r; return r
            while own is not None and g.nodes[node][0] == "mux" and (c := g.value(go(g.nodes[node][2][0]))) is not None: node = g.nodes[node][2][1 if c else 2]
            if own is not None and g.nodes[node][0] == "ref" and g.nodes[node][3][0] == own and any(self.tree.variables[own][1].get(k) for k in ("noCReset", "noReset")): return None
            r = go(node)
            if g.value(r) is None: raise Stop(f"{what}: initial value that is not a constant")
            return g.value(r)
        self.init, self.init_array = {}, {}
        for v, (n, d) in self.tree.variables.items():   # parameters and tables
            value = (d.get("valuep") or [None])[0]
            if value and value["type"] == "CONST" and v not in driven and v not in values and self.tree.shape(d["dtypep"]) and number(value) is not None: self.init[v] = number(value)
            if value and value["type"] in ("CONSARRAY", "INITARRAY") and v not in driven:
                words = {}
                if self.flat_array(value, d["dtypep"], 0, words): self.init_array[v] = words
        tables = self.tables = {v: dict(x) for v, x in self.init_array.items()}   # they have their value from the very beginning
        constants = self.constants = dict(self.init)   # and so have these: a `case` that Verilator has turned into a table is one long number
        for v, x in values.items():
            if (x := settle(x, self.names[v], v)) is not None: self.init[v] = x

        def fill(log, v, target=self.init_array):
            shape = self.shape(v); words = target.setdefault(v, {})
            for x in log:
                if not settle(x.cond, self.names[v]): continue
                a, d = settle(x.address, self.names[v]), settle(x.data, self.names[v])
                if a < shape.words(): m = (1 << g.width(x.data)) - 1; words[a] = words.get(a, 0) & ~(m << x.low) | d << x.low
        self.declared, self.declared_array = {**constants, **{v: settle(x, self.names[v]) for v, x in declared[0].items()}}, {}   # only what the declarations say
        for v, log in declared[1].items(): fill(log, v, self.declared_array)
        for v, log in arrays.items(): fill(log, v)
        early = {v: self.init.get(v, 0) for _, s in late for v in s.later}, {v: dict(self.init_array.get(v, {})) for _, s in late for v in s.array_later}
        for r, s in late:
            for v, x in s.later.items():
                if v in r.reads: raise Stop(f"{self.names[v]}: read and written with <= in the same `initial`")
                self.init[v] = settle(self.replace_ref(x, v, self.init.get(v, 0)), self.names[v])
            for v, log in s.array_later.items(): fill(log, v)
        self.postponed = {v for v, x in early[0].items() if self.init[v] != x} | {v for v, x in early[1].items() if any(self.init_array[v].get(k, 0) != x.get(k, 0) for k in self.init_array[v].keys() | x.keys())}   # what a `<=` of an `initial` changes

    def check_postponed(self):
        """a variable that an `initial` changes with <=: at the beginning everything looks at its value from before (the one written with =, or 0), and only later at the last one. Here there is only the last one, so
        nobody that acts at the beginning may look at it: a signal that starts processes, a latch, a process that starts then or because of one that has"""
        if not self.postponed: return
        first = [p for p in self.edge if place(p.node) in self.begun]; first += [p for p in self.edge if first and any(s.inside for s in p.senses)]
        found = self.postponed & (self.starters() | self.seen_through(self.latches | self.looped | {v for p in first for v in self.written(p.node, "RD")}))
        if found: raise Stop(f"{min(self.names[v] for v in found)}: an `initial` changes it with <=, and a latch, or a process that may start at the beginning, looks at it before that")

    def check_constants(self):
        """`wire w = 0; assign w = a;`: Verilator makes an `initial` of an assignment of a constant, and then nobody sees that the wire is driven twice"""
        steps = {v for p in self.edge for v in self.written(p.node)}; seen, found = {}, []
        for p in self.initial:
            for v in self.written(p.node):
                if v in self.by_variable or v in steps or v in seen: found += [(v, p), *((v, q) for q in seen.get(v, ()))]
                seen.setdefault(v, []).append(p)
        if not found: return
        wires = {x for n in walk(self.tree.written()) if n["type"] == "ASSIGNW" or n["type"] == "PIN" for x in (n["loc"], *(y.get("loc") for z in (n.get("exprp", []) if n["type"] == "PIN" else []) for y in walk(z)))}
        for v in {v for v, p in found if p.node["type"] == "INITIAL" and p.node["loc"] in wires}:
            if v in self.by_variable or v in steps or len({id(p) for x, p in found if x == v and p.node["loc"] in wires}) > 1: raise Stop(f"{self.names[v]}: driven more than once, and one of the values is a constant")

    def replace_ref(self, node, var, value):
        """bits of `var` inside its own pending value are its value before"""
        g, memo = self.g, {}

        def go(i):
            if i not in memo:
                op, w, args, numbers = g.nodes[i]
                memo[i] = g.const(value >> numbers[1], w) if op in ("ref", "keep") and numbers[0] == var else g.op(op, w, [go(a) for a in args], numbers) if args and op != "aref" else i
            return memo[i]
        return go(node)

    def flat_array(self, n, dtype, base, words):
        d = self.tree.struct(self.tree.at[dtype]); s = self.tree.shape(dtype)
        if s is None: return False
        size = s.words() // s.dims[0]
        rest = (n.get("defaultp") or [None])[0]; given = {x.get("index", 0): x["valuep"][0] for x in n.get("itemsp", n.get("initsp", []))}
        for k in range(s.dims[0]):
            x = given.get(k, rest)
            if x is None: continue
            if x["type"] == "CONST":
                if number(x) is None or size != 1: return False
                words[base + k] = number(x)
            elif x["type"] in ("CONSARRAY", "INITARRAY"):
                if not self.flat_array(x, d["refDTypep"], base + k * size, words): return False
            else: return False
        return True

    def constant_element(self, v, address, w):
        a = self.g.value(address)
        if a is None: raise Stop(f"{self.names[v]}: element that is not constant in an `initial`")
        return self.g.const(self.tables.get(v, {}).get(a, 0), w)   # not init_array, that may already have what the `initial` leaves at the end

    def written(self, n, access="WR"):
        """variables that a process may write (or read, with "RD"), without running it"""
        if (n["addr"], access) not in self.touched: self.touched[n["addr"], access] = self.tree.touches(n, access)
        return self.touched[n["addr"], access]

    def of_bits(self, v): return self.tree.shape(self.tree.variables[v][1]["dtypep"]) is not None   # not a `real`, a string, a struct that is not packed

    def shape(self, v):
        s = self.tree.shape(self.tree.variables[v][1]["dtypep"])
        if s is None: raise Stop(f"variable {self.names[v]}: its type is not made of bits (real, string, class, queue, unpacked struct)")
        return s

    # ---------- divisions
    def division(self, i, args):
        """division i with the operands already resolved. Verilator writes 1 for x / x, also when x may be 0, as soon as its own simplifications make the two
        operands equal: when they always have the same value, only its trees can say whether that has happened"""
        g = self.g; op, w, _, numbers = g.nodes[i]
        if not numbers: return g.op(op, w, args)   # decided already: what is inside an index is resolved twice
        a, b = args; x, y = g.value(a), g.value(b)
        if op == "divs" and w in (32, 64) and x in (None, 1 << w - 1) and y in (None, (1 << w) - 1) and (x is None or y is None) and g.extract(a, w - 1, 1) != g.extract(a, w - 2, 1) and not g.never(g.both(g.op("eq", 1, [a, g.const(1 << w - 1, w)]), g.op("eq", 1, [b, g.const((1 << w) - 1, w)]))): self.smallest.add(numbers[0])   # one with fewer bits, made wider, never is
        if op == "divs" and overflows(g, a, b): x = re.sub(r"\w+,(\d+):.*", r"line \1", numbers[0]); self.divided.add(x); self.overflowing.add(x); return a
        if x != y and None not in (x, y) or x == y and x: return g.op(op, w, args)
        common = self.common(a, b)
        if common is None:
            if x is None and y is None and not g.never(g.both(g.op("eq", 1, [a, g.const(0, w)]), g.op("eq", 1, [b, g.const(0, w)]))): self.zeros.add((numbers[0], a, b))
            return g.op(op, w, args)
        self.divided.add(re.sub(r"\w+,(\d+):.*", r"line \1", numbers[0]))
        if self.fates is None: self.fates = self.fate() if self.fate else {}
        found = self.fates.get(numbers[0], "mixed")
        if found == "one" and common: return g.const(1, w)
        if found in ("kept", "zero"): return g.op(op, w, args)
        raise Stop("division of a value by itself, which Verilator writes as 1 in some places and not in others" if common else "division of 0 by 0, which may be 0 or 1 for Verilator")   # the trees do not say if it was x / x or 0 / x

    def common(self, a, b):
        """None if a and b are different for some values of their leaves, otherwise one of their values, not 0 if there is one"""
        g, r, found = self.g, random.Random(1), 0
        if a == b and g.nodes[a][0] in ("in", "state", "was"): return 1
        for k in range(SAMPLES):
            def leaf(i):   # half of the bits on, or few of them, or almost all: a value like &a is 0 for almost all the others
                w = g.width(i); return r.getrandbits(w) if k % 4 < 2 else r.getrandbits(w) & r.getrandbits(w) & r.getrandbits(w) ^ ((1 << w) - 1) * (k % 4 - 2)
            memo = {}; x = g.compute(a, memo, leaf)
            if x != g.compute(b, memo, leaf): return None
            found = found or x
        return found

    def always_equal(self, a, b):
        """True if a and b are always the same, as far as SAMPLES values can say, when the registers that begin from the same value and take the same next one are taken for one: Verilator joins them (V3Gate.cpp).
        The registers begin all together in one group for each kind; a group is split when its next values are different, and then only those that read what has moved are looked at again"""
        g, r = self.g, random.Random(1); mine = lambda i: g.nodes[i][3][:2] if g.nodes[i][0] in ("state", "was") and g.nodes[i][3][:2] in self.nexts else None   # noqa: E731
        cone, todo = {}, [a, b]
        while todo:
            for x in {mine(i) for i in g.support(todo.pop())} - {None} - cone.keys(): cone[x] = self.nexts[x][1]; todo.append(cone[x])
        if not cone: return False   # `common` has looked at it already
        begin, ids = {}, {}
        for v, k in cone: begin.setdefault((self.shape(v).width, self.nexts[v, k][0], self.first_value(v, k) if v in self.owners else None), []).append((v, k))
        for n, xs in enumerate(begin.values()): ids.update(dict.fromkeys(xs, n))
        readers = {}
        for x, node in cone.items():
            for y in {mine(i) for i in g.support(node)} - {None}: readers.setdefault(y, []).append(x)
        wanted = {mine(i) for y in (a, b) for i in g.support(y)} - {None}; count = len(begin); size = {n: len(xs) for n, xs in enumerate(begin.values())}

        def values(nodes, given):
            """their values when all the registers of a group have the same one"""
            memo = {}

            def leaf(i):
                x = mine(i); key = (g.nodes[i][0], ids[x]) if x in ids else i; w = g.width(i)
                if key not in given: given[key] = r.getrandbits(w) if r.random() < 0.6 else r.getrandbits(w) & r.getrandbits(w) & r.getrandbits(w)
                return given[key]
            return [g.compute(n, memo, leaf) for n in nodes]
        while True:
            given = [{} for _ in range(CHOICES)]; todo, last = [*cone], {}; moved = False   # last: the next values of each group. Every time around with other numbers, until nothing moves
            tests = [{} for _ in range(SAMPLES)]
            while todo:
                found = [values([cone[x] for x in todo], z) for z in given]; parts = {}
                for n, x in enumerate(todo): parts.setdefault(ids[x], {}).setdefault(tuple(f[n] for f in found), []).append(x)
                changed = []
                for n, groups in parts.items():
                    if sum(map(len, groups.values())) == size[n]: last[n] = max(groups, key=lambda y: len(groups[y]))   # all of them are here: the largest part keeps the number
                    for y, xs in groups.items():
                        if y == last[n]: continue
                        last[count] = y; size[count] = len(xs); size[n] -= len(xs)
                        for x in xs: ids[x] = count
                        count += 1; changed += xs
                moved |= bool(changed); todo = [*dict.fromkeys(y for x in changed for y in readers.get(x, ()))]
                if changed and wanted & set(changed) and any(x != y for x, y in (values((a, b), z) for z in tests)): return False
            if any(x != y for x, y in (values((a, b), z) for z in tests)): return False
            if not moved: return True

    # ---------- wires
    def drivers(self, v):
        if v not in self.wires:
            found = []
            for p in self.by_variable.get(v, []):
                if p.end is None: self.run(p); self.find_latches(p)
                if p.end.later or p.end.array_later: raise Stop(f"{place(p.node)}: <= in a combinational process")
                found += ((a, b, p) for a, b in self.joined(p.runner.writes.get(v, ())))   # who asks for a part looks at all of them
            self.wires[v] = found
        return self.wires[v]

    def cuts(self, v, low, w):
        """[(from, to, process or None)] that covers the bits asked"""
        found = sorted(((max(a, low), min(b, low + w), p) for a, b, p in self.drivers(v) if a < low + w and b > low), key=lambda x: x[0])[::-1]
        points = sorted({low, low + w, *(x for a, b, _ in found for x in (a, b))}); out, near = [], []   # near: those that have begun and not ended
        for a, b in zip(points, points[1:]):
            while found and found[-1][0] <= a: near.append(found.pop())
            near = [x for x in near if x[1] >= b]; who = {id(p): p for _, _, p in near}
            if len(who) > 1: raise Stop(f"{self.names[v]}: bits {a} to {b - 1} are driven by {len(who)} processes")
            p = next(iter(who.values()), None)
            if out and out[-1][2] is p: out[-1] = (out[-1][0], b, p)
            else: out.append((a, b, p))
        return out

    def garbage(self, v, low, w):
        """bits of a variable that nothing writes and that Verilator does not even start from 0: the result of a function that never gives one. In its C++ it is whatever was in memory"""
        g = self.g; self.empty.add(self.names[v])
        if not re.search(r"__VlefCall_|__Vfuncrtn$", self.names[v]): raise Stop(f"{self.names[v]}: a function that never gives its result: Verilator leaves there whatever was in memory")   # not even the bits past its width are 0, and they go into what is next to it. Those two are written by each call, before they are read
        if self.junk and (v, low, w) not in self.nobody: g.unknown += 1; self.nobody[v, low, w] = g.make("junk", w, (), (g.unknown,))
        return self.nobody[v, low, w] if self.junk else g.const(0, w)

    def constant_bits(self, v, low, w):
        g, s, out = self.g, self.shape(v), []
        if v in self.unset: return self.garbage(v, low, w)
        if not s.dims: return g.const(self.init.get(v, 0) >> low, w)
        for k in range(low // s.width, (low + w - 1) // s.width + 1):
            a, b = max(low, k * s.width), min(low + w, (k + 1) * s.width); out.append(g.const(self.init_array.get(v, {}).get(k, 0) >> a - k * s.width, b - a))
        return g.concat(out[::-1])

    def driven(self, p, v, low, w):
        """what process p leaves on bits of a wire"""
        g, s, out = self.g, self.shape(v), []
        if not s.dims:
            x = p.end.now[v]
            return g.push(x, low, w, self.push_memo) if self.fine else g.extract(x, low, w)
        for k in range(low // s.width, (low + w - 1) // s.width + 1):
            a, b = max(low, k * s.width), min(low + w, (k + 1) * s.width)
            log = p.end.array_now.get(v, ()); key = id(p), v, k; known = self.ends.get(key)   # who asks for an element asks for it a piece at a time
            if known is None or known[0] is not log or known[1] != len(log): known = self.ends[key] = log, len(log), after(g, g.make("ref", s.width, (), (v, k * s.width)), g.const(k, max(k.bit_length(), 1)), self.touching(log, k))
            out.append(g.extract(known[2], a - k * s.width, b - a))
        return g.concat(out[::-1])

    def definition(self, v, low, w): return self.g.concat([self.constant_bits(v, a, b - a) if p is None else self.driven(p, v, a, b - a) for a, b, p in reversed(self.cuts(v, low, w))])

    # ---------- latches
    def settled(self, v, x, at=0):
        """x, the value that a process has given so far to v, or to its bits from `at` up, without the old value of v, if every path that would leave it there can never be taken (a `case` that lists every value). None if it may be needed"""
        old = self.olds.setdefault(v, Old(self.g, v)); return self.without(x, old) if self.keeps(x, old, v, at, old.keeps) and self.g.never(self.reached(x, old, old.reached)) else None

    def without(self, x, old):
        """x with 0 in place of the old value"""
        g = self.g; old.zeros.update((i, g.const(0, g.width(i))) for i in g.support(x, old.seen) if i in old); return g.replace(x, old.zeros)

    def find_latches(self, p):
        """a combinational process that on some path does not write a variable leaves its old value there. If that path can never be taken (a `case` that lists
        every value) the old value is not needed; otherwise the variable is a latch"""
        g = self.g
        for v in list(p.end.now):
            old = self.olds.setdefault(v, Old(g, v)); ranges = p.runner.writes.get(v, ()); most = max(ranges, key=lambda r: r[1], default=None)
            if len(ranges) > 2 and not g.touches(g.extract(p.end.now[v], *most), old.__contains__, old.touches): ranges = [r for r in ranges if r[0] < most[0] or sum(r) > sum(most)]   # `sn[~b][i][j] = ...`: each write may be in half of the vector
            for low, w in ranges:   # the other bits belong to other processes
                x = g.extract(p.end.now[v], low, w)
                if not g.touches(x, old.__contains__, old.touches) or not self.keeps(x, old, v, low, old.keeps): continue
                if g.never(self.reached(x, old, old.reached)): p.end.now[v] = g.insert(p.end.now[v], self.without(x, old), low)
                else: self.latches.add(v)
        for v in p.end.array_now:   # an array of latches (a register file made of latches): the elements that some path leaves alone keep their value
            s = self.shape(v)
            if s.words() > MAX_REGISTERS and s.words() * s.width > MAX_ARRAY_BITS: continue   # it is a memory, or nothing can read it (Moment.read_array)
            known = {}
            for low, w in self.pieces(p, v):
                x = self.driven(p, v, low, w)
                if not g.touches(x, lambda i: g.nodes[i][0] == "ref" and g.nodes[i][3][0] == v, known): continue   # noqa: B023
                own = [i for i in g.support(x) if g.nodes[i][0] == "ref" and g.nodes[i][3][0] == v]
                if own and self.keeps(x, own, v, low) and not g.never(self.reached(x, set(own), {})): self.latches.add(v); break

        self.check_again(p)

    def pieces(self, p, v):
        """[(low, width)] of the bits of array v that process p may write, element by element"""
        w = self.shape(v).width; return sorted({(max(a, k * w), min(a + n, (k + 1) * w) - max(a, k * w)) for a, n in p.runner.writes.get(v, ()) for k in range(a // w, (a + n - 1) // w + 1)})

    def written_first(self, p):
        """the variables that a process writes, in the order of its text, before it reads them: Verilator does not see that it also needs their old value ("dangerous assumption" in
        V3OrderGraphBuilder.cpp), so it does not run the process again when that changes"""
        first, stack, called = {}, [p.node], set()
        while stack:
            n = stack.pop()
            if n["type"] == "VARREF" and n.get("varScopep"): first.setdefault(n["varScopep"], n.get("access"))
            if n["type"] == "CCALL" and n["funcp"] not in called: called.add(n["funcp"]); stack.append(self.tree.at[n["funcp"]])
            stack += [*children(n)][::-1]
        return {v for v, access in first.items() if access != "RD"}

    def check_again(self, p):
        """a process that reads one of its latches, or a variable that not all the paths have written, and then writes it again gives other values when it runs twice with the same
        inputs, and how many times Verilator runs it depends on its options"""
        bound = {*p.end.now, *p.end.array_now}; held = {v for v in bound if v in self.latches or v in p.runner.halfway} | self.written_first(p) & bound; found = self.differs(p, held)
        if found: raise Stop(f"{place(p.node)}: a latch that is read and then written again in the same process ({self.names[found]} depends on how many times it runs)")
        more = p.runner.elsewhere & bound - held   # Verilator takes away the statements that nobody needs: a reading that comes first in the text may not be there any more, and then what it sees first is the writing
        if more and self.differs(p, held | more): p.again = more

    def differs(self, p, held):
        """a variable that has another value when process p runs a second time and finds in `held` what the first time has left"""
        g, end = self.g, p.end; small = lambda v: (s := self.shape(v)).words() <= MAX_REGISTERS or s.words() * s.width <= MAX_ARRAY_BITS   # noqa: E731

        def again(i):
            """a leaf of a variable in `held`, as the second time finds it; None if it is not known"""
            op, w, args, (v, *low) = g.nodes[i]
            if not self.shape(v).dims: return g.extract(end.now[v], low[0], w)
            if op == "aref": return None if any(g.nodes[x][0] in ("ref", "aref") and g.nodes[x][3][0] in held for x in g.support(args[0])) else after(g, i, args[0], end.array_now[v])
            return self.driven(p, v, low[0], w) if small(v) else None

        def changes(x, leaves):
            memo = {i: again(i) for i in leaves}
            if None in memo.values(): return True
            y = g.replace(x, memo) if memo else x
            return x != y and not g.never(g.op("ne", 1, [x, y])) and g.decided(x) != g.decided(y)
        values = [y for v, x in end.now.items() for y in ([(v, a, g.extract(x, a, b - a)) for a, b in self.joined(p.runner.writes.get(v, ()))] or [(v, None, x)])]
        for v, log in end.array_now.items() if held else (): values += [(v, low, self.driven(p, v, low, w)) for low, w in self.pieces(p, v)] if small(v) else [(v, 0, x) for y in log for x in (y.cond, y.address, y.data)]
        inside = {v for v in end.now if self.tree.variables[v][1].get("varType") == "BLOCKTEMP" and v not in p.runner.reads | p.runner.halfway | self.latches and self.by_variable.get(v) == [p]}   # nobody sees what it was worth before: what the others take from it is looked at in them
        known = {}
        for v, low, x in values if held else ():
            if v in inside or not g.touches(x, lambda i: g.nodes[i][0] in ("ref", "aref") and g.nodes[i][3][0] in held, known): continue
            leaves = {i for i in g.support(x) if g.nodes[i][0] in ("ref", "aref") and g.nodes[i][3][0] in held}; own = {i for i in leaves if g.nodes[i][3][0] == v}
            if low is None or own and all(g.nodes[i][0] == "ref" for i in own) and self.keeps(x, own, v, low): leaves -= own   # it keeps its value: the second time it is the same
            if leaves and changes(x, leaves) and changes(x, {i for i in leaves if not g.never(self.reached(x, {i}, {}, True))}): return v
        return None

    def reached(self, x, own, memo, choosing=False):
        """1 bit: the value of node x may come from one of the nodes in `own`; choosing: also when they only decide a choice"""
        g = self.g; seen = memo.setdefault("touches", {}); told = lambda x: g.const(0, 1) if g.nevers.get(memo[x]) else memo[x]   # noqa: E731   in a loop the answer for one step is often made of the one before, that `never` has already looked at
        touches = lambda y: g.touches(y, own.__contains__, seen); stack = [(x, choosing)]   # noqa: E731   by hand: a chain of choices may be thousands long
        while stack:
            x, deciding = stack[-1]
            if x in memo: stack.pop(); continue
            op, _, args, _ = g.nodes[x]; single = op in ("and", "or") and g.width(x) == 1
            if x in own: memo[x] = g.const(1, 1); continue
            if not touches(x): memo[x] = g.const(0, 1); continue
            if op == "mux": asked = [(y, deciding) for y in args[1:]] + [(args[0], True)] * deciding
            else: asked = [(y, deciding) for y in args if not single or touches(y)]
            if missing := [a for a in asked if a[0] not in memo]: stack += missing; continue
            if op == "mux":
                r = g.either(g.both(args[0], told(args[1])), g.both(g.invert(args[0]), told(args[2])))
                if deciding: r = g.either(told(args[0]), r)
            else:
                r = g.const(0, 1)
                for a, b in ((args, args[::-1]) if single and len(args) == 2 else [(y, None) for y in args]):
                    if single and len(args) == 2:   # `c ? x : 0` of one bit is c & x: the other operand says when it counts
                        if touches(a): r = g.either(r, g.both(told(a), g.const(1, 1) if touches(b) else b if op == "and" else g.invert(b)))
                    else: r = g.either(r, told(a))
            memo[x] = r
        return told(x)

    def blended(self, x, own):
        """the parts of node x that make a new value out of the nodes in `own`, instead of choosing between them and something else: y | w, not c ? w : y"""
        g, out, seen, todo = self.g, [], set(), [x]
        while todo:
            i = todo.pop(); op, _, args, _ = g.nodes[i]
            if i in seen or i in own or not g.support(i) & own: continue
            seen.add(i)
            if op in ("concat", "extract") or op == "mux" and not g.support(args[0]) & own: todo += args
            elif op in ("and", "or"): todo += args; out += [a for a in args if not g.support(a) & own]   # what is added; the choices of one bit are here too: a reset is not c ? 0 : y
            else: out.append(i)
        return out

    def keeps(self, x, own, v, at, memo=None):
        """every bit of x that depends on the old value of v (the leaves `own`) is that same bit of v, or a choice between that and something else. at: position of x in v"""
        g, s = self.g, self.shape(v); own, memo = (set(own), {"touches": {}}) if memo is None else (own, memo)   # own: a set of nodes, or an Old
        old = lambda i: g.touches(i, own.__contains__, memo["touches"]); stack = [(x, at)]   # noqa: E731   by hand: a function that a loop calls for each cell of a grid makes a chain of thousands of choices
        while stack:
            key = i, low = stack[-1]
            if key in memo: stack.pop(); continue
            op, _, args, numbers = g.nodes[i]; more = None
            if not old(i): r = True
            elif i in own: r = low == (numbers[1] if op in ("ref", "keep") else numbers[1] * s.width)
            elif op == "extract": more = [(args[0], low - numbers[0])]
            elif op in ("and", "or"): more = [(a, low) for a in args]
            elif op == "mux" and not old(args[0]): more = [(a, low) for a in args[1:]]
            elif op == "concat":
                more, up = [], low
                for a in reversed(args): more.append((a, up)); up += g.width(a)
            else: r = False
            if more is not None:
                known = [memo.get(k) for k in more]
                if None in known and False not in known: stack += [k for k, y in zip(more, known) if y is None]; continue
                r = False not in known
            memo[key] = r; stack.pop()
        return memo[x, at]

    def check_latch(self, v, free):
        """the value of a latch must not change when it is worked out twice with the same inputs, otherwise it would depend on how many times Verilator does it"""
        g, s = self.g, self.shape(v)
        x = free.latch(v, 0, s.width * s.words()); own = [i for i in g.support(x) if g.nodes[i][0] == "state" and g.nodes[i][3][0] == v]
        if not self.keeps(x, own, v, 0): raise Stop(f"{self.names[v]}: a loop of logic without a register")
        self.checked.add(v)

    # ---------- registers
    def elements(self, p, v):
        """elements of register v that process p may write"""
        s = self.shape(v)
        if (v, id(p)) not in self.touched: self.touched[v, id(p)] = sorted({k for a, w in p.runner.writes[v] for k in range(a // s.width, (a + w - 1) // s.width + 1)})
        return self.touched[v, id(p)]

    def touching(self, log, k):
        """the writes of a log that may touch element k. Looking at all of them for every element takes a time that grows with the square of the array"""
        return log.touching(self.g, k) if log else ()

    def next_value(self, p, v, k):
        """value of register v (element k) after process p"""
        g, s = self.g, self.shape(v)
        if not s.dims: return p.end.later[v] if v in p.end.later else self.left_alone(p, v) if v in self.shared else p.end.now.get(v)
        later = p.end.array_later.get(v, ()); log = self.touching(later or p.end.array_now.get(v, ()), k)
        return after(g, g.make("keep" if later or v in self.shared else "ref", s.width, (), (v, k * s.width)), g.const(k, max(k.bit_length(), 1)), log)

    def left_alone(self, p, v):
        """what process p gives to a vector with =, when others write it too: the bits that it does not touch are "keep", as with <=, worth what the processes before it have left"""
        if (id(p), v) not in self.leaving:
            g = self.g; stack, memo = [(p.end.now.get(v), 0)], {}
            while stack:
                x, at = stack[-1]
                if x is None or (x, at) in memo: stack.pop(); continue
                op, w, args, numbers = g.nodes[x]; todo = []
                if op == "concat":
                    low = w
                    for a in args: low -= g.width(a); todo.append((a, at + low))
                elif op == "mux": todo = [(a, at) for a in args[1:]]
                elif op in ("and", "or"): todo = [(a, at) for a in args]
                elif op == "extract": todo = [(args[0], at - numbers[0])]
                missing = [y for y in todo if y not in memo]
                if missing: stack += missing; continue
                new = [memo[y] for y in todo]
                memo[x, at] = g.make("keep", w, (), numbers) if op == "ref" and numbers == (v, at) else x if not todo or all(a == b for a, (b, _) in zip(new, todo)) else g.concat(new) if op == "concat" else g.mux(args[0], *new) if op == "mux" else g.extract(new[0], numbers[0], w) if op == "extract" else g.op(op, w, new)
                stack.pop()
            self.leaving[id(p), v] = memo.get((p.end.now.get(v), 0))
        return self.leaving[id(p), v]

    def initial_value(self, v, k): return self.init_array.get(v, {}).get(k, 0) if self.shape(v).dims else self.init.get(v, 0)

    def first_value(self, v, k): return self.first.get((v, k), self.initial_value(v, k))

    def by_port(self, log):
        """the same writes with those at the same address one after the other, where nothing that a write goes before is on its bits; None if they are at more than a few addresses, or already so"""
        groups = []
        for x in log:
            low, high = x.low, x.low + self.g.width(x.data); k = len(groups) - 1
            while k >= 0 and groups[k][0] != x.address and not any(a < high and low < b for a, b in groups[k][2]): k -= 1
            if k < 0 or groups[k][0] != x.address: groups.append((x.address, [], set())); k = len(groups) - 1
            if len(groups) > MAX_PORTS: return None
            groups[k][1].append(x); groups[k][2].add((low, high))
        found = [x for _, xs, _ in groups for x in xs]; return functools.reduce(lambda l, x: l.add(x), found, NOTHING) if found != [*log] else None

    def find_registers(self):
        """what every clocked process writes; which arrays are memories"""
        owners, self.touched, self.first, self.reading, self.directly, self.depends, self.viewing, self.origins, self.leaving, self.sources = {}, {}, {}, {}, {}, {}, {}, {}, {}, None
        for p in self.edge:
            self.run(p)
            for v in self.mixed: p.runner.writes.pop(v, None)
            for v in p.runner.writes: owners.setdefault(v, []).append(p)
        self.owners, self.whole = owners, {}
        self.shared = {v for v, ps in owners.items() if len(ps) > 1}
        self.assigned = {v for v, ps in owners.items() if any("=" in p.runner.kinds[v] for p in ps)}   # written with = on an edge
        for v, ps in owners.items():
            s = self.shape(v)
            if v in self.shared and any(v in p.runner.partial and any(a < c + d and c < a + b for q in ps if q is not p for a, b in p.runner.writes[v] for c, d in q.runner.writes[v]) for p in ps): raise Stop(f"{self.names[v]}: bits at a position that changes, written by more than one process")
            if not s.dims: continue
            logs = [p.end.array_later.get(v, ()) or p.end.array_now.get(v, ()) for p in ps]
            addresses = [x.address for l in logs for x in l]; ports = 1 + sum(a != b for a, b in zip(addresses, addresses[1:]))
            if ports > MAX_PORTS and (gathered := [self.by_port(l) for l in logs]) != [None] * len(logs):   # `for (i...) begin if (wa[i]) m[a][8*i +: 8] <= ...; if (wb[i]) m[b][8*i +: 8] <= ...; end`: two ports, and not two for each byte
                for p, l in zip(ps, gathered):
                    if l: (p.end.array_later if p.end.array_later.get(v) else p.end.array_now)[v] = l
                logs = [new or l for new, l in zip(gathered, logs)]; addresses = [x.address for l in logs for x in l]; ports = 1 + sum(a != b for a, b in zip(addresses, addresses[1:]))
            changing = sum(self.g.value(a) is None and a != b for a, b in zip(addresses, (None, *addresses)))   # a write at a fixed place is only of its own element, the others are looked at by each element
            moving = any(self.g.value(x.address) is None for l in logs for x in l); big = s.words() * s.width > MAX_ARRAY_BITS
            if (moving or big) and ports <= MAX_PORTS and v not in self.tree.halves and not any(self.init_array.get(v, {}).values()): self.memories[v] = ps
            elif big and (s.words() > MAX_REGISTERS or moving and (ports <= MAX_PORTS or s.words() * changing > MAX_CHOICES)): raise Stop(f"{self.names[v]}: array of {s.words()} x {s.width} bits " + ("written in too many ways" if ports > MAX_PORTS else "whose first contents are not all 0 (FNX-IR has no place for them)"))
        self.live = {(v, k) for v, ps in owners.items() if v not in self.memories for p in ps for k in self.elements(p, v)}   # the elements that some process writes

    def nodes_of(self, p, known=None, but=()):
        """all the nodes that say what process p does, but in the variables `but`. known: {node: constant}; the writes that then are not done do not count"""
        nodes = []
        for v in p.runner.writes:
            if v in but: continue
            if v in self.memories: nodes += [y for x in (*p.end.array_later.get(v, ()), *p.end.array_now.get(v, ())) if not known or self.g.value(self.g.replace(x.cond, dict(known))) != 0 for y in (x.cond, x.address, x.data)]
            else: nodes += [self.next_value(p, v, k) for k in self.elements(p, v)]
        return nodes

    def reads(self, p):
        """registers and memories that process p reads, directly or through wires, before it has written them, and not with $sampled"""
        if id(p) not in self.reading:
            m, g = self.unsampled, self.g; seen, out = set(), set()
            for x in self.nodes_of(p): out |= g.support(m.resolve(x), seen)
            self.reading[id(p)] = {g.nodes[i][3][0] for i in out if g.nodes[i][0] in ("state", "memr")}
        return self.reading[id(p)]

    def find_early(self):
        """Verilator runs some processes before the others of the same tick (its region `act`, V3SchedPartition.cpp): those that write with = something that starts processes or a loop of logic, and
        what else one of them writes or the logic in between may take others along. It may also have cut a process in two parts, one in each region: here they become two
        processes. drive: the variables written with = that start processes. early: the processes of the region act. unsure: those that may be there, but were not found"""
        g = self.g; self.drive = {g.nodes[i][3][0] for s in self.senses.values() for x in s.nodes for i in g.support(self.free.resolve(x)) if g.nodes[i][0] in ("state", "memr")} & self.assigned
        self.early, self.unsure, near, seen = set(), set(), set(), set(); self.kept = []   # kept: every process that has been asked about, so that its id stays its own
        if not self.assigned: return
        starts = {g.nodes[i][3][0] for s in self.senses.values() for x in s.nodes for i in g.support(x) if g.nodes[i][0] in ("ref", "aref")}
        todo = [*starts, *(v for v in self.by_variable if self.names[v] in self.schedule().cuts)]
        while todo:
            v = todo.pop()
            if v in seen: continue
            seen.add(v)
            for p in self.by_variable.get(v, ()): todo += self.written(p.node, "RD") | self.written(p.node)
            for p in self.owners.get(v, ()):
                if "=" in p.runner.kinds[v]: near.add(id(p)); todo += [x for x in p.runner.writes if "=" in p.runner.kinds[x]]
        for v in seen:
            if any(len(p.runner.kinds[v]) > 1 for p in self.owners.get(v, ())): raise Stop(f"{self.names[v]}: written with both = and <=, and it starts processes")
        edge = []
        for p in self.edge:
            races = any(q is not p for v in self.reads(p) & self.assigned for q in self.owners[v])
            if not races and not any("=" in x for x in p.runner.kinds.values()): edge.append(p); continue
            if any(len(x) > 1 for x in p.runner.kinds.values()) and any(q is not p for w in p.runner.reads if w in self.names for v in self.behind_wires(w) & self.assigned for q in self.owners[v]):
                raise Stop(f"{place(p.node)}: a register written with both = and <=, with a condition that another process writes with = on the same edge: Verilator may put it between the two halves")
            steps = {v: self.schedule().at(self.names[v], self.places(p), p.runner.kinds[v] == {"<="}) for v in p.runner.writes}; region = {}
            for v, ks in steps.items():
                found = self.schedule().regions(ks); region[v] = next(iter(found)) if len(found) == 1 else "act" if v in self.drive else None
            if id(p) not in near and "act" not in region.values(): region = dict.fromkeys(region, "nba")
            if len(set(region.values()) - {None}) == 1: only, = set(region.values()) - {None}; region = {v: x or (only if steps[v] is None and re.search(TEMPORARY, self.names[v]) else None) for v, x in region.items()}   # a variable of Verilator that its last passes have taken away
            if None in region.values(): (self.early if self.drive & set(region) else self.unsure).add(id(p)); self.unsure.add(id(p)); edge.append(p); continue
            groups = {}
            for v in p.runner.writes: groups.setdefault((region[v], steps[v] if races else None), set()).add(v)
            parts = [(x, p.part(names) if len(groups) > 1 else p) for (x, _), names in groups.items()]; edge += [q for _, q in parts]; first = [q for x, q in parts if x == "act"]
            self.early |= {id(q) for q in first}; self.kept += [p, *(q for _, q in parts)]
            if len(first) < len(parts) and any(v in q.runner.writes for x, r in parts if x == "nba" for v in self.direct(r) for q in first): raise Stop(f"{place(p.node)}: a process that Verilator cuts in two parts, with one that needs the other")
        for p in edge:
            if id(p) in self.early and any("<=" in x for x in p.runner.kinds.values()): p.late = p.part({v for v, x in p.runner.kinds.items() if "<=" in x})
        self.edge = edge; self.owners.clear(); self.whole.clear(); self.reading.clear(); self.directly.clear()
        for p in self.edge:
            for v in p.runner.writes: self.owners.setdefault(v, []).append(p)
        self.shared = {v for v, ps in self.owners.items() if len(ps) > 1}

    def together(self, jobs, m):
        """what some processes that run in the same passage do, each with the moment that it sees. jobs: {id(process): (process, node that is 1 when it starts, what is known then)}.
        A variable written with = may be read by another process of the same passage only if it is known which one runs first"""
        before, done = {}, {}; order = {v: self.turns(v) for v in self.shared & self.assigned if self.turns(v)}
        for p, _, _ in jobs.values() if self.assigned else ():
            shown = before[id(p)] = {}
            for v, sources in self.direct(p).items():
                others = {id(q) for x in sources & self.assigned for q in self.owners[x] if id(q) in jobs and self.apart(p, q, v)}
                if not others: continue
                self.raced.add(v)
                if v in p.runner.writes: turns = self.turns(v); found = None if not turns else {i for i in others if turns[i] < turns[id(p)]}   # the bits that p does not write are worth what the one before it has left
                else: found = self.read_of(p).get(v)
                if v in p.runner.writes and not turns: continue   # check_order stops, or sets the variable aside
                if found is None or any(not self.turns(x) and sum(id(q) in jobs for q in self.owners[x]) > 1 and any(id(q) in found for q in self.owners[x]) for x in sources & self.assigned):
                    raise Stop(f"{self.names[v]}: made with = by a clocked process and read by another one (the order is not defined)")
                if any(id(q) in found and len(q.runner.kinds[x]) > 1 for x in sources & self.assigned for q in self.owners[x]): raise Stop(f"{self.names[v]}: made with both = and <= by a clocked process and read by another one")
                if found & others: shown[v] = found & others

        def job(p):
            if id(p) not in done:
                done[id(p)] = None; views = {}
                for v, who in before.get(id(p), {}).items():
                    others = [job(q) for q in self.edge if id(q) in who]
                    if None in others: raise Stop(f"{place(p.node)}: processes that read each other's variables written with = (the order is not defined)")
                    views[v] = m.step(others, "=", order)
                done[id(p)] = (*jobs[id(p)], Views(m, views) if views else m)
            return done[id(p)]
        return [job(p) for p in self.edge if id(p) in jobs]   # in the order of the tree

    def apart(self, p, q, v):
        """what process q writes reaches p through variable v from outside: not when they are parts of one process and p names the variable itself, because then what p does is
        already written with the values from before both of them"""
        return p is not q and not (p.node is q.node and v in self.owners)

    def behind_wires(self, v):
        """registers and memories that the value of variable v depends on, or v itself if it is one"""
        if v not in self.depends:
            g, s = self.g, self.shape(v); self.depends[v] = {v} if v in self.owners else {g.nodes[i][3][0] for i in g.support(self.free.resolve(g.make("ref", s.width * s.words(), (), (v, 0)))) if g.nodes[i][0] in ("state", "memr")}
        return self.depends[v]

    def direct(self, p):
        """{variable that process p reads itself: registers and memories that its value depends on, through the wires}"""
        if id(p) not in self.directly:
            g, out, known = self.g, {}, set(); leaves = {i for x in self.nodes_of(p) for i in g.support(x, known, sampled=False)}
            for v in {g.nodes[i][3][0] for i in leaves if g.nodes[i][0] in ("ref", "aref", "keep")}:
                out[v] = self.behind_wires(v)
            for v in self.shared & self.assigned & p.runner.writes.keys():   # bits that it leaves alone are not read
                if v in out and not any(g.nodes[i][0] in ("ref", "aref") and g.nodes[i][3][0] == v for i in leaves): del out[v]
            self.directly[id(p)] = out
        return self.directly[id(p)]

    # ---------- the order chosen by Verilator
    def schedule(self):
        if self.tree.schedule is None: self.tree.schedule = Schedule(self.tree.folder or "")
        return self.tree.schedule

    def inside(self, p):
        """the nodes of the tree of a process, with those of the functions that it calls"""
        stack, called = [p.node], set()
        while stack:
            for n in walk(stack.pop()):
                yield n
                if n["type"] == "CCALL" and n["funcp"] not in called: called.add(n["funcp"]); stack.append(self.tree.at[n["funcp"]])

    def places(self, p):
        """where the statements of a process are in the source"""
        if p.places is None: p.places = {n.get("loc") for n in self.inside(p)}
        return p.places

    def turns(self, v):
        """{process: place} of all the processes that write variable v in the C++ of Verilator, None if it is not known"""
        if v not in self.seeing:
            ps = self.owners[v]; found = self.schedule().turns(self.names[v], [self.places(p) for p in ps], [{mark(n, self.names) for n in self.inside(p)} - {None} for p in ps]); self.seeing[v] = found and {id(p): k for p, k in zip(ps, found)}
        return self.seeing[v]

    def read_of(self, p):
        """{variable that process p reads: processes whose = it already shows, None if this is not known}: only what depends on variables written with = by clocked processes"""
        if id(p) not in self.viewing:
            s = self.schedule(); steps = [s.at(self.names[v], self.places(p), p.runner.kinds[v] == {"<="}) for v in p.runner.writes]
            steps += [k for q in self.kept if q is not p and q.node is p.node and q.runner for v in self.its_own(q) if v not in p.runner.writes and "=" in q.runner.kinds[v] for k in [s.at(self.names[v], self.places(p), False)] if k]   # `begin logic [3:0] n; n = z; y <= n; end`: Verilator may work out n in a step of its own, and it is that one that reads z
            if self.sources is None:
                taken = {v: [(q, s.of([self.names[v]], self.places(q)) or ()) for q in self.owners[v]] for v in self.assigned}; self.sources = {self.names[v]: {k: id(q) for q, ks in x for k in ks} for v, x in taken.items()}
                self.alike = {v for v, x in taken.items() if sum(len(ks) for _, ks in x) > len(self.sources[self.names[v]])}   # written by processes at the same place of the source (a `generate for`, a task): Verilator's tree does not say which of them has run
            found = s.views(set().union(*steps), {self.names[v] for v in self.by_variable}, self.sources) if None not in steps else {}
            self.viewing[id(p)] = {v: None if xs & self.alike else found[self.names[v]] for v, xs in self.direct(p).items() if self.names[v] in found}
        return self.viewing[id(p)]

    def check_order(self, fired, m, kind):
        """two processes that start together and write the same bits: the last one wins, and only Verilator knows which one it is. fired: as in Moment.step. kind: "=" or "<=",
        how the variables to look at are written. Gives {variable: {process: place}} for these variables"""
        g, out, on = self.g, {}, {}
        for p, f, *_ in fired: on[id(p)] = g.either(on[id(p)], f) if id(p) in on else f
        for v in self.shared:
            if (v in self.assigned) != (kind == "="): continue
            ps = [p for p in self.owners[v] if id(p) in on]
            pairs = self.meeting(ps, v) if len(ps) > 1 else ()
            if v not in self.raced and not self.swapped(v) and any(self.clash(p, q, v, on, m) for p, q in pairs): self.raced.add(v)
            if v in self.assigned:
                if len(set().union(*(p.runner.kinds[v] for p in self.owners[v]))) > 1: raise Stop(f"{self.names[v]}: written with = by a process and with <= by another one")
                turns = self.turns(v) if len(ps) > 1 else None
                if turns: out[v] = turns
                elif len(ps) > 1 and (v in self.raced or len({id(p.node) for p in ps}) < len(ps)): self.undecided.add(v)   # the others write bits of their own: any order will do
                continue
            turns = self.turns(v) if len(ps) > 1 and not {id(x) for x in ps} & self.early else None
            if turns and not self.shape(v).dims: out[v] = turns; continue
            ordered = pairs and self.shape(v).dims and not any(v in o.runner.unordered for o in self.owners[v])   # these writes are committed in the order of the source
            for p, q in pairs:
                if ordered and not {id(p), id(q)} & (self.early | self.unsure): continue
                if self.lanes(p, q, v) or g.never(g.both(on[id(p)], on[id(q)])): continue   # lanes: different bits of every element
                for low, w in p.runner.writes[v]:
                    for low2, w2 in q.runner.writes[v]:
                        a0, a1 = max(low, low2), min(low + w, low2 + w2)
                        if a0 >= a1 or v in out or not self.shape(v).dims and g.never(g.both(g.both(on[id(p)], on[id(q)]), g.both(self.touches(p, v, a0, a1 - a0, m), self.touches(q, v, a0, a1 - a0, m)))): continue
                        if not turns: raise Stop(f"{self.names[v]}: written by more than one process on the same edge (the order is not defined)")
                        out[v] = turns
        return out

    def divided_up(self, v):
        """a plain vector of which every process writes bits of its own, at places that never change"""
        if v not in self.whole: self.whole[v] = v in self.shared and not self.shape(v).dims and v not in self.memories and not self.meeting(self.owners[v], v)
        return self.whole[v]

    def swapped(self, v):
        """a variable that Verilator has made for `{a, b} = {x, a}` in a function: every process that calls it writes it before it reads it, and nobody else looks at it"""
        return "__Vconcswap_" in self.names[v] and all(v in self.its_own(p) for p in self.owners[v]) and all(p in self.owners[v] or not p.runner or v not in self.written(p.node, "RD") for p in self.edge + self.comb)

    def meeting(self, ps, v):
        """the pairs of these processes, in their order, that may write some of the same bits of v: a register file with a process for each row has none, and thousands of rows make millions of pairs"""
        ends, out = [], set()   # ends: (where a range ends, process) of those that are still open
        for low, end, k in sorted((low, end, k) for k, p in enumerate(ps) for low, end in self.joined(p.runner.writes[v])):
            ends = [x for x in ends if x[0] > low]; out |= {(min(k, j), max(k, j)) for _, j in ends if j != k}; ends.append((end, k))
        return [(ps[a], ps[b]) for a, b in sorted(out)]

    def clash(self, p, q, v, on, m):
        """two processes may write the same bits of v in the same tick: the standard does not say who is the last one"""
        g, both = self.g, None
        for low, end in self.joined(p.runner.writes[v]) if p.node is not q.node else ():
            for low2, end2 in self.joined(q.runner.writes[v]):
                a0, a1 = max(low, low2), min(end, end2)
                if a0 >= a1: continue
                if self.lanes(p, q, v): continue
                if both is None: both = g.both(on[id(p)], on[id(q)])
                if not g.never(both) and (self.shape(v).dims or not g.never(g.both(both, g.both(self.touches(p, v, a0, a1 - a0, m), self.touches(q, v, a0, a1 - a0, m))))): return True
        return False

    @staticmethod
    def columns(r, v):
        """Runner.strides of a vector, with the constant places that touch each other put together: a row written one bit at a time is one place"""
        if v not in r.columns: x = r.strides.get(v, ()); r.columns[v] = [(0, low, end - low) for low, end in Netlist.joined({(low, w) for n, low, w in x if n == 0})] + [y for y in x if y[0]]
        return r.columns[v]

    @staticmethod
    def lanes(p, q, v):
        """True if two processes write different bits of the elements of array v, whatever the elements are (a memory with a process for each byte), or different columns of a table made of one vector"""
        a, b = p.runner.lanes.get(v), q.runner.lanes.get(v); c, d = Netlist.columns(p.runner, v), Netlist.columns(q.runner, v)

        def far(n, r, w, n2, r2, w2):
            size = gcd(n, n2)
            if size: r %= size; r2 %= size
            else: size = r + w + r2 + w2
            return r + w <= r2 and r2 + w2 <= size or r2 + w2 <= r and r + w <= size
        if c and d and not a and not b: return all(far(*x, *y) for x in c for y in d)
        return bool(a and b) and (all(x + n <= y or y + m <= x for x, n in a for y, m in b) or Netlist.elsewhere(p, q, v))

    @staticmethod
    def elsewhere(p, q, v):
        """True if two processes never write the same element of an array: each one has its own column, or its own rows, of one with more than one dimension"""
        if not p.end or not q.end: return False
        g = p.runner.g; one, two = ({g.steady(x.address): g.values_of(x.address) for name in ("array_now", "array_later") for x in getattr(k.end, name).get(v, ())} for k in (p, q))

        def far(a, b, some, others): n = gcd(a[0], b[0]); return (a[1] - b[1]) % n != 0 if n else a[1] != b[1] or bool(some and others and not some & others)
        return bool(one and two) and all(far(a, b, some, others) for a, some in one.items() for b, others in two.items())

    def touches(self, p, v, low, w, m):
        """1 bit: process p, once started, writes some of these bits of a plain register with <= (it may be 1 when it does not)"""
        g = self.g

        def alone(x):
            """1 bit: x is made only of bits that nobody has written"""
            op, _, args, numbers = g.nodes[x]
            if op == "keep" and numbers[0] == v: return g.const(1, 1)
            if op == "mux": return g.mux(args[0], alone(args[1]), alone(args[2]))
            r = g.const(int(op == "concat"), 1)
            for a in args if op == "concat" else (): r = g.both(r, alone(a))
            return r
        return m.resolve(g.invert(alone(g.push(self.next_value(p, v, 0), low, w, {}))))

    # ---------- senses
    def signal(self, m, s):
        """what a signal that starts processes is worth at a moment. One bit of a register that changes in other bits (a ripple counter written as a vector) is seen to stay the same"""
        g, x = self.g, m.resolve(s.node); stack, memo, seen = [x], {}, set()
        if x in self.looked: return self.looked[x]   # at most moments it is what it was at another one
        while stack:
            i = stack.pop(); op, w, args, numbers = g.nodes[i]
            if i in seen: continue   # a node may have many readers: going through it once for each of them takes a time that doubles at every level
            seen.add(i)
            if op == "extract": memo[i] = g.push(args[0], numbers[0], w, self.push_memo)
            elif op in ("and", "or", "xor", "mux", "concat"): stack += args
        self.looked[x] = g.replace(x, memo) if memo else x; return self.looked[x]

    def event(self, s, was, now):
        g = self.g
        return g.const(0, 1) if was == now else g.both(now, g.invert(was)) if s.kind == "POS" else g.both(g.invert(now), was) if s.kind == "NEG" else g.op("ne", 1, [was, now])

    def study(self, s):
        """what a signal that starts processes depends on"""
        g = self.g; s.free = self.free.resolve(s.node); leaves = [g.nodes[i] for i in g.support(s.free)]
        s.clocks = {n[3][0] for n in leaves if n[0] == "clock"}; s.outside = any(n[0] == "in" for n in leaves)
        s.inside = any(n[0] == "memr" or n[0] == "state" and n[3][0] in self.owners for n in leaves)   # it may change after a clock edge. Not for the value that a closed latch holds, as in a clock gate
        s.memory = g.make("edge", g.width(s.node), (), (s.index,)); s.first = None

    def cone(self, node):
        """the wires that a node is made of, going back bit by bit as far as inputs and registers"""
        g, out, seen, todo, fine = self.g, set(), set(), [node], self.fine; self.fine = True
        try:
            while todo:
                for i in g.support(todo.pop()):
                    op, w, args, (v, *low) = g.nodes[i]
                    if op not in ("ref", "aref") or i in seen: continue
                    seen.add(i); todo += args
                    if v in self.by_variable: s = self.shape(v); out.add(v); todo.append(self.definition(v, low[0], w) if low else self.definition(v, 0, s.width * s.words()))
        finally: self.fine = fine
        return out

    def circles(self):
        """the wires that go around when the processes stay in one piece, as with -O0: the usual Verilator cuts a process in parts, and there the loop may not be there. What it says may be too much, not too little"""
        g = self.g; needs = {id(p): {g.nodes[i][3][0] for x in self.nodes_of(p) for i in g.support(x) if g.nodes[i][0] in ("ref", "aref")} for p in self.comb if p.runner}; left = [p for p in self.comb if p.runner]
        while True:
            made = {v for p in left for v in p.runner.writes}; used = set().union(*(needs[id(p)] for p in left)); rest = [p for p in left if needs[id(p)] & made and used & p.runner.writes.keys()]
            if len(rest) == len(left): return made & used
            left = rest

    def stale(self):
        """the wires that a process reads before it writes the same bits of them: the usual Verilator cuts the process in two and puts them in order, with -O0 it runs it twice, the first time with the old value"""
        g, out = self.g, set()
        for p in self.comb:
            for op, w, _, (v, *low) in {g.nodes[i] for x in (self.nodes_of(p) if p.runner else ()) for i in g.support(x) if g.nodes[i][0] in ("ref", "aref")}:
                if v in p.runner.writes and v not in self.latches and (op == "aref" or any(a < low[0] + w and low[0] < a + n for a, n in p.runner.writes[v])): out.add(v)
        return out

    def private(self):
        """the latches that are none: the arguments of a function, a counter or the variable of a block, that an `if` leaves as they were on some path, and whose old value nobody reads. They may belong to more than one process (`integer i` of the module, a function that is not `automatic`): each one writes them before it reads them"""
        found = {v for v in self.latches - self.read_latches - self.looped - self.outputs.keys() if self.names[v].split(".")[-1].startswith("__V") or (d := self.tree.variables[v][1]).get("varType") == "BLOCKTEMP" or any(d.get(x) for x in ("isFuncLocal", "isUsedLoopIdx", "noCReset")) or d.get("lifetime") == "VAUTOM"}
        for p in self.edge + self.comb + self.initial[self.statics:]:
            seen = self.written(p.node, "RD") & found
            if seen: found -= {v for v in seen if not p.runner or v in p.runner.reads | p.runner.halfway}
        return found

    def check_loops(self):
        """Verilator goes around a loop of logic more than once, and on the way its wires have passing values: something else that keeps its value, or a signal that starts
        processes, could catch one, and which one depends on the options of Verilator. For Verilator it is a loop also when only the variables go around, and not their bits"""
        g = self.g; states = lambda x: {g.nodes[i][3][0] for i in g.support(x) if g.nodes[i][0] == "state"}   # noqa: E731
        wired = [x for s in self.senses.values() for x in (s.nodes if s.inside or s.outside or not s.clocks else [s.node]) if any(g.nodes[i][0] in ("ref", "aref") and g.nodes[i][3][0] in self.by_variable for i in g.support(x))]
        # not the `iff` of an edge of a clock from outside: when that edge comes, the loop has already settled
        early = [p for p in self.edge if id(p) in self.early]; cuts = {v for v in self.by_variable if self.names[v] in self.schedule().cuts} if wired or self.latches or early else set()
        whole = cuts | self.circles() if early else cuts; stale = cuts | self.stale() if self.latches else cuts
        if not whole | stale: return
        moving = {v for p in early for v, k in p.runner.kinds.items() if "=" in k}   # they change while other processes of the same region still have to run; those of the other one come when the loop has settled
        for p in early:
            inner = any(s.inside for s in p.senses)   # it starts because a register has changed, and the loops that read registers have not settled yet
            for v in self.direct(p):
                if v not in self.by_variable: continue
                s = self.shape(v); x = g.make("ref", s.width * s.words(), (), (v, 0)); level = any(g.nodes[i][0] == "clock" for i in g.support(self.free.resolve(x)))   # a latch that the same edge opens
                found = self.cone(x) & whole if level or (self.depends[v] if inner else self.depends[v] & moving) else ()
                if found: raise Stop(f"{self.names[found.pop()]}: a loop of logic that changes in the middle of a tick, before a process that reads it")
        for v in sorted(self.latches - self.private(), key=self.names.get):
            s = self.shape(v); x = g.make("ref", s.width * s.words(), (), (v, 0)); found = states(self.free.resolve(x)) & self.looped - {v}
            if found: raise Stop(f"{self.names[found.pop()]}: a loop of logic that goes into another loop or into a latch")
            x = self.definition(v, 0, s.width * s.words()); own = {i for i in g.support(x) if g.nodes[i][0] == "ref" and g.nodes[i][3][0] == v}
            parts = [x] if v in self.looped else [self.reached(x, own, {}), *self.blended(x, own)]   # of a latch only what closes it, because while it is open the last value is the one that stays; and what is added to its old value, because that stays every time
            found = set().union(*map(self.cone, parts)) & stale - {v}
            if found: raise Stop(f"{self.names[found.pop()]}: a loop of logic that goes into another loop or closes a latch")
        for x in wired:
            found = self.cone(x) & cuts
            if found: raise Stop(f"{self.names[found.pop()]}: a loop of logic that starts a process")

    def settle(self, m, was, still=()):
        """runs the processes whose signals have changed, then those that start because of them, until nothing starts any more; (moment, value of the senses).
        still: signals that cannot have changed"""
        for _ in range(MAX_ROUNDS):
            now = {s: was[s] if s in still else self.signal(m, s) for s in was}; fired = self.fired(m, was, now)
            if not fired: return m, now
            m, was = self.turn(m, now, fired)
        raise Stop(f"registers that start each other more than {MAX_ROUNDS} times in the same tick")

    def turn(self, m, now, fired):
        """one turn of the loop of Verilator (`nba`): (moment after it, value of the senses when they were last looked at). First the passages of the `early` processes, which
        write with = the signals that start others, until nobody else starts; then all the others that have started run once, together, still with the old value
        of what is written with <=; at the end the values of all the <= arrive together"""
        g = self.g; first, rest, ran, begun, last, woken = [], {}, {}, {}, {}, {}   # begun, last: the passages where a process starts the first and the last time; woken: the signals that start it
        starts = {}   # {process: (process, [(passage where it starts, node that is 1 then)])}
        for passage in range(MAX_ROUNDS):
            for p, f, _ in fired: starts.setdefault(id(p), (p, []))[1].append((passage, f))
            for p, _, _ in fired: begun.setdefault(id(p), passage); last[id(p)] = passage; woken.setdefault(id(p), set()).update(self.causes[id(p)])
            early = {id(p): (p, f, facts) for p, f, facts in fired if id(p) in self.early}; ran.update({id(p): p for p, _, _ in fired})
            for p, f, facts in fired:
                if id(p) not in self.early: rest[id(p)] = (p, g.either(rest[id(p)][1], f), {}) if id(p) in rest else (p, f, facts)
            if not early: break
            for p, f, _ in early.values():
                if any("<=" in x for x in p.runner.kinds.values()) and any(p is q and not g.never(g.both(f, e)) for q, e, _, _ in first): raise Stop(f"{place(p.node)}: a process that may start twice in the same tick")
            early = self.together(early, m); first += early
            after = m.step(early, "=", self.check_order(early, m, "=")); was, now = now, {s: self.signal(after, s) for s in now}; m = after; fired = self.fired(m, was, now)
        else: raise Stop(f"registers that start each other more than {MAX_ROUNDS} times in the same tick")
        self.opposite([x for i, x in starts.items() if i in rest])
        for i in self.unsure & set(ran):
            for q in ran.values():
                if id(q) != i and {v for v in self.reads(q) & self.assigned if ran[i] in self.owners[v]} | {v for v in self.reads(ran[i]) & self.assigned if q in self.owners[v]}: raise Stop(f"{place(ran[i].node)}: a process that may run before the others of the same tick or together with them")
        follows = lambda p, q: all(id(q) in self.origin(s) for s in woken[id(p)])   # noqa: E731   p has started because q has run
        for p in ran.values() if first else ():   # something that p reads is written with = in the same tick, and it is not that which has started p: the standard does not say if p sees it
            for v, sources in self.direct(p).items():
                for q in {id(q): q for x in sources & self.assigned for q in self.owners[x] if id(q) in ran and self.apart(p, q, v)}.values():
                    if not follows(p, q) and not (id(p) in self.early and follows(q, p)) or id(p) in rest and id(q) in self.early and last[id(q)] >= begun[id(p)]: self.raced.add(v)
        rest = self.together(rest, m); order = {**self.check_order(rest, m, "="), **self.check_order(first + rest, m, "<=")}
        return m.step([(p.late, *x) for p, *x in first if p.late] + rest, order=order), now

    def opposite(self, jobs):
        """two processes on the two edges of a signal that goes up and down in the same tick, where one reads what the other writes with <=. For Verilator the two edges never come together
        (V3OrderMoveGraph.cpp, domainsExclusive), so it does not put the processes in order, and the second one may read the new value. jobs: [(process, [(passage, node that is 1 when it starts)])]"""
        g = self.g; level = lambda s: next(iter(self.facts(s.free, s.kind).items()), (s.free, None))   # noqa: E731   (signal, its level after the edge): @(posedge ~m) is @(negedge m)
        late = lambda p: {v for v, k in p.runner.kinds.items() if "<=" in k}   # noqa: E731
        single = [(p, xs, level(p.senses[0])) for p, xs in jobs if len(set(p.senses)) == 1]
        for a, (p, xs, s) in enumerate(single):
            for q, ys, t in single[a + 1:]:
                if s[0] != t[0] or s[1] == t[1]: continue
                shared = self.reads(q) & late(p) | self.reads(p) & late(q)
                if shared and any(i != j and not g.never(g.both(e, f)) for i, e in xs for j, f in ys):
                    raise Stop(f"{min(self.names[v] for v in shared)}: written on one edge and read on the other edge of a signal that goes up and down in the same tick (Verilator does not say which comes first)")

    def started(self):
        """{signal: the places in self.edge of the processes that it starts}. A design has as many signals as instances: going through all the processes for each one takes minutes"""
        if self.starts_of[0] is not self.edge:
            out = {s: [] for s in self.senses.values()}
            for k, p in enumerate(self.edge):
                for s in dict.fromkeys(p.senses): out.setdefault(s, []).append(k)
            self.starts_of = self.edge, out
        return self.starts_of[1]

    def fired(self, m, was, now):
        """[(process, node that is 1 when it starts, what is known then)] for the senses that go from `was` to `now`"""
        g, on = self.g, {}
        for s in was:
            e = self.event(s, was[s], now[s])
            if g.value(e) != 0 and s.condition is not None: e = g.both(e, m.resolve(s.condition))
            if g.value(e) != 0 and not g.never(e): on[s] = e
        out, self.causes, started = [], {}, self.started()
        for p in (self.edge[k] for k in sorted({k for s in on for k in started[s]})):
            f, causes = g.const(0, 1), [s for s in dict.fromkeys(p.senses) if s in on]; self.causes[id(p)] = causes
            for s in causes: f = g.either(f, on[s])
            out.append((p, f, self.facts(now[causes[0]], causes[0].kind) if len(causes) == 1 else {}))
        return out

    def origin(self, s):
        """the processes whose = changes signal s, directly or because it starts others that change it"""
        if s not in self.origins:
            self.origins[s] = out = set()
            for v in {self.g.nodes[i][3][0] for i in self.g.support(s.free) if self.g.nodes[i][0] in ("state", "memr")} & self.assigned:
                for q in self.owners[v]: out |= {id(q)}.union(*(self.origin(x) for x in q.senses if x.free is not None))
        return self.origins[s]

    def facts(self, node, kind):
        """what is known while a signal that has just changed is active: {node: constant}"""
        g, active = self.g, kind == "POS"
        if kind not in ("POS", "NEG") or g.value(node) is not None: return {}
        while g.nodes[node][0] == "xor" and g.value(g.nodes[node][2][1]) == 1: node, active = g.nodes[node][2][0], not active
        return {node: g.const(int(active), 1)}

    def first_evaluation(self):
        """Verilator evaluates the circuit once with all the inputs at 0. The signals go from the value of their declaration (0 for a wire) to the one they have after
        the `initial`, and that may already start some processes: `wire r = ~rst_n; always @(posedge clk or posedge r)` starts in reset"""
        g, was = self.g, {}
        for s in self.senses.values():
            was[s] = g.const(g.compute(s.node, {}, self.value_before), g.width(s.node))
        zero = Moment(self, {n: g.const(0, 1) for n in self.clocks}, "zero", first=True)
        now = {s: self.signal(zero, s) for s in was}; begun = [p for x in [was, *self.beginnings()] for p, _, _ in self.fired(zero, x, now)]; self.begun, self.begun_ids = list(dict.fromkeys(place(p.node) for p in begun)), {id(p) for p in begun}
        m, now = self.settle(zero, was)
        for s, x in now.items(): s.first = g.value(x)
        first = {x: g.value(y) for x, y in m.values.items()}
        if any(g.value(x.cond) != 0 for log in m.logs.values() for x in log): raise Stop("memory written before the first clock edge")
        self.first = first; self.first_moment = m

    def beginnings(self):
        """other values that the signals may start from. With other options Verilator looks at them before or after the declarations and the `initial`, and also through the wires"""
        g = self.g; names, made, empty, through, twice = {}, {}, set(), {}, set()   # empty: the wires that are still 0, as they are the first time for Verilator, if it keeps them as variables; through: the wires that are not 0 with some of the values, and the calculations written more than once (twice), as ("node", node), because Verilator may keep them as variables too.    names: the variables that have a value at the beginning, in the order they are found; made: what the wires are made of
        last = {0: lambda v, a: self.tables.get(v, {}).get(a, 0) if self.shape(v).dims else self.constants.get(v, 0), 1: lambda v, a: self.declared_array.get(v, self.tables.get(v, {})).get(a, 0) if self.shape(v).dims else self.declared.get(v, 0), 2: lambda v, a: self.init_array.get(v, {}).get(a, 0) if self.shape(v).dims else self.init.get(v, 0)}

        looks, shared = [0], {0: {}, 1: {}, 2: {}}; begun = {v for x in (self.declared, self.init) for v, y in x.items() if y} | {v for x in (self.declared_array, self.init_array) for v, y in x.items() if any(y.values())}   # they start from something

        def value(node, chosen, inside=(), known=None):
            known = {} if known is None else known   # a wire that has many readers is worked out once
            def leaf(i):
                op, w, args, numbers = g.nodes[i]
                if op not in ("ref", "aref"): return 0
                v = numbers[0]; s = self.shape(v); low = numbers[1] if op == "ref" else g.compute(args[0], memo, leaf) * s.width; which = chosen.get(v, chosen[None])
                if v in begun: names.setdefault(v)
                if looks[0] > MAX_LOOKS: return 0   # it does not matter any more
                if v in self.by_variable and not (which and v in begun):   # a latch, or a wire, that the declaration or an `initial` gives a value to may still have that one
                    if v in inside or op == "aref" or v in empty: return 0
                    if (v, low, w) not in made: made[v, low, w] = self.definition(v, low, w)
                    if (v, low, w) not in known: looks[0] += 1; known[v, low, w] = value(made[v, low, w], chosen, (*inside, v), known)
                    if known[v, low, w]: through.setdefault(v)
                    return known[v, low, w]
                names.setdefault(v); return last[which](v, low // s.width if s.dims else 0) >> (low % s.width if s.dims else low)
            memo = {x[1]: 0 for x in empty if isinstance(x, tuple)}; out = g.compute(node, memo, leaf); [through.setdefault(("node", x)) for x in twice if memo.get(x)]; return out
        rest = {False: {}, True: {}}   # wire -> its value whatever the variables start from, or None, as a clock that a gate stops while it is low. False: only the wires that are 0 also while some of the others are still empty

        def known(node, all_of_them):
            """the value of this node, if it can have only one: the wires that have more than one may be worth anything"""
            still = rest[all_of_them]; order, stack = [], [(None, node, False, False)]

            def leaf(i):
                """0 for an input or for a variable that starts from 0 in every way"""
                op, w, _, numbers = g.nodes[i]; v = numbers[0] if numbers else None
                if op not in ("ref", "aref"): return 0
                if op == "aref": return None
                return still.get((*numbers, w)) if v in self.by_variable else None if v in begun or self.shape(v).dims else 0

            def fixed(x):
                r = g.value(g.replace(x, {i: g.const(k, g.width(i)) for i in g.support(x) if (k := leaf(i)) is not None})); return r if all_of_them or r == 0 else None
            while stack:   # first the wires that it is made of, each one after its own
                key, x, itself, ready = stack.pop()
                if ready:
                    order.append((key, x, itself))
                    if not itself and key[0] not in begun: still[key] = fixed(x)
                    continue
                if key:
                    if key in still: continue
                    itself = key[0] in self.latches or any(g.nodes[y][0] == "ref" and g.nodes[y][3][0] == key[0] for y in g.support(x)); still[key] = 0 if itself and key[0] not in begun else None; stack.append((key, x, itself, True))
                for i in g.support(x):
                    k = *g.nodes[i][3], g.width(i)
                    if g.nodes[i][0] != "ref" or k[0] not in self.by_variable or k in still: continue
                    if k not in made: made[k] = self.definition(*k)
                    stack.append((k, made[k], False, False))
            again = True
            while again:   # a wire that depends on itself was taken for 0: it has to come out as 0. One after the other, in their order: a whole row of them goes in one round
                again = False
                for key, x, _ in order:
                    if still[key] is not None and fixed(x) != still[key]: still[key] = None; again = True
            return fixed(node)

        def repeated(node):
            """the calculations that more than one other one, of those that this value is made of through the wires, needs"""
            seen, needed, todo = set(), {}, [node]
            while todo:
                i = todo.pop()
                if i in seen: continue
                seen.add(i); op, w, args, numbers = g.nodes[i]
                if op == "ref" and numbers[0] in self.by_variable: k = *numbers, w; made[k] = made[k] if k in made else self.definition(*k); args = (made[k],)
                elif op in ("aref", "memr"): args = ()
                for x in args: needed.setdefault(x, set()).add(i); todo.append(x)
            return {x for x, by in needed.items() if len(by) > 1 and g.nodes[x][2] and g.nodes[x][0] not in ("aref", "memr")}

        for s in self.senses.values():
            if known(s.node, False) == 0: yield {s: g.const(0, g.width(s.node))}; continue
            at_rest = known(s.node, True) if g.width(s.node) == 1 else None
            if at_rest is not None and g.value(g.replace(s.node, {i: g.const(0, g.width(i)) for i in g.support(s.node)})) == 1 - at_rest: yield {s: g.const(0, 1)}; yield {s: g.const(1, 1)}; continue   # one value while its wires are still empty, the other one after
            top = 1 << g.width(s.node); found = {value(s.node, {None: k}, (), shared[k]) for k in shared}   # these three are worked out once for all the signals
            if len(found) == top:
                for x in found: yield {s: g.const(x, g.width(s.node))}
                continue
            names.clear(); through.clear(); twice.clear(); looks[0] = 0; found.add(value(s.node, {None: 0}))
            if names: found |= {value(s.node, {None: k}) for k in (1, 2)}
            twice |= repeated(s.node); [value(s.node, {None: k}) for k in (0, 1, 2) if twice]
            for ks in itertools.islice(itertools.product(last, repeat=len(names)), MAX_BEGINNINGS) if names else ():
                if len(found) == top or looks[0] > MAX_LOOKS: break
                found.add(value(s.node, {None: 0, **dict(zip(tuple(names), ks))}))
            tried = set(); many = False
            while len(through) > len(tried) and not many:   # with some of them empty other ones may be no more 0
                wires, before = [*through], frozenset(tried); many = len(wires) > MAX_EMPTY; tried |= {*wires}
                for some in () if many else (x for n in range(1, len(wires) + 1) for x in itertools.combinations(wires, n) if not before.issuperset(x)):
                    if len(found) == top or looks[0] > MAX_LOOKS: break   # nothing else can come out, or it would take too long to know
                    empty.update(some); found |= {value(s.node, {None: k}) for k in ((0, 1, 2) if names else (0,))}; empty.clear()
            for x in found | ({0, 1} if many or looks[0] > MAX_LOOKS else set()): yield {s: g.const(x, g.width(s.node))}

    def value_before(self, i):
        """value of a leaf before the first evaluation"""
        op, w, args, numbers = self.g.nodes[i]; v = numbers[0]; s = self.shape(v); low = numbers[1] if op == "ref" else self.g.compute(args[0], {}, self.value_before) * w
        x = (self.declared_array.get(v) or self.tables.get(v, {})).get(low // s.width, 0) >> low % s.width if s.dims else self.declared.get(v, 0) >> low
        return x & (1 << w) - 1

    def find_levels(self):
        """a reset that starts inactive, and under which every register it starts takes a constant value, needs no memory of its old level: while it is active the
        registers hold that value already"""
        g, started = self.g, self.started(); moving = {v for p in self.edge if id(p) in self.early for v in p.runner.writes}   # what may change between the start of a process and the moment when it runs
        for s in self.senses.values():
            s.constant = s.level = False
            if s.clocks or s.kind not in ("POS", "NEG") or s.condition is not None or g.value(s.free) is not None: continue
            constant, memo = True, {} if any(g.nodes[i][0] in ("state", "memr") and g.nodes[i][3][0] in moving for i in g.support(s.free)) else self.facts(s.free, s.kind)
            for p in (self.edge[k] for k in started[s]):
                for v in p.runner.writes:
                    if v in self.memories: constant = constant and all(g.value(g.replace(self.free.resolve(x.cond), memo)) == 0 for x in (*p.end.array_later.get(v, ()), *p.end.array_now.get(v, ())))
                    else: constant = constant and v not in self.shared and all(g.value(g.replace(self.free.resolve(self.next_value(p, v, k)), memo)) is not None for k in self.elements(p, v))
                    if not constant: break
                if not constant: break
            s.constant = constant; s.level = constant and s.first != (s.kind == "POS")
    # ---------- one tick
    def inactive(self, s): return self.g.const(int(s.kind == "NEG"), self.g.width(s.node))

    def begin(self, clock):
        """what is left of the tick before: (moment, value of the senses). The registers and memories hold what the clock edge gave them; the inputs are still the
        old ones. Only a signal that depends on registers can have changed: `was` of the others is their value now"""
        g, m, was, still = self.g, Moment(self, clock, "was", sample="before"), {}, set()
        for s in self.senses.values():
            if not s.inside or g.value(s.free) is not None: still.add(s)
            was[s] = s.free if g.value(s.free) is not None else self.inactive(s) if s.level else s.memory if s.inside or not s.clocks else self.signal(m, s)
        return self.settle(m, was, still) if len(still) < len(was) else (m, was)

    def tick(self, name, before, after, level):
        """one tick where clock `name` goes from `before` to `after`; level: node with the level that it had at the end of the tick before"""
        g = self.g; start, now = self.begin({name: level})
        m, now = self.settle(start.change({name: g.const(before, 1)}), now, {s for s in self.senses.values() if not s.clocks and not s.inside}) if g.value(level) != before else (start, now)
        m, was = self.settle(m.change(inputs="in"), now)
        edge = m.change({name: g.const(after, 1)}); now = {s: self.signal(edge, s) for s in was}; end, now = self.turn(edge, now, self.fired(edge, was, now))
        return Tick(start, m, end.earlier, end, now, edge)

    def directions(self, name):
        """edges of a clock that may start something: [(level before, level after)]"""
        g, out = self.g, []
        low, high = (Moment(self, {**self.free.clock, name: g.const(x, 1)}, "in") for x in (0, 1))
        for a, b, pair in ((low, high, (0, 1)), (high, low, (1, 0))):
            if any(not g.never(self.event(s, self.signal(a, s), self.signal(b, s))) for s in self.senses.values() if name in s.clocks): out.append(pair)
        return out

    def prepare(self):
        """what `translate` does first, as far as the first evaluation: the clocks, or None if some of them were not needed and it has to begin again"""
        g = self.g; self.known_remarks = self.known_needs = self.readers = None; self.kept_cones = {}; self.check_constants()
        self.closed = {}; self.clock_outputs = set(); self.memories, self.read_latches, self.checked, self.undecided, self.cycles, self.seeing, self.raced = {}, set(), set(), set(), set(), {}, set(); self.find_registers()
        self.free = Moment(self, {n: g.make("clock", 1, (), (n,)) for n in self.clocks}, "in"); self.free.sample = self.free
        self.unsampled = Moment(self, self.free.clock, "in", sample="before")
        for s in self.senses.values(): self.study(s)
        idle = set(self.clocks).difference(*(s.clocks for s in self.senses.values())); levels = idle & self.read_inputs()
        if idle - levels: self.clocks = {n: x for n, x in self.clocks.items() if n not in idle - levels}; return self.prepare()   # nobody looks at them
        if levels and not self.general: raise Stop(f"clock {min(levels)}: no process starts on its edges, but something reads its level")   # a latch: it has to see both levels, so every edge is a tick
        self.check_guards()
        self.find_early()
        self.first_evaluation(); return levels

    def translate(self):
        g = self.g; levels = self.prepare(); self.find_levels()
        clocks = sorted(levels.union(*(s.clocks for s in self.senses.values())))
        self.nexts, self.memory_writes, self.helpers, self.period, self.edge_helpers = {}, [], {}, {}, []
        if not clocks: self.no_clock()
        elif self.general: self.any_clocks(clocks)
        elif len(clocks) > 1: self.many_clocks(clocks)
        else:
            found = self.directions(clocks[0])
            if len(found) == 2 or self.follows_level(): self.two_edges(clocks[0])
            else: self.one_edge(clocks[0], *(found or [(0, 1)])[0])
        free = Moment(self, {n: g.make("clock", 1, (), (n,)) for n in self.clocks}, "in")   # one for all: the logic that they share is worked out once
        while self.read_latches - self.checked: self.check_latch(min(self.read_latches - self.checked), free)
        for v, others in self.cycles:   # Verilator keeps the old value of the wire where it cuts the loop: the others follow it
            if {self.names[x] for x in (v, *others)} & self.schedule().cuts != {self.names[v]}: raise Stop(f"{self.names[v]}: a loop of logic through a latch, that Verilator cuts somewhere else")
        for v, ps in self.owners.items():   # the same bits, written at the same edge by two processes: the standard does not say who is the last one
            if not self.swapped(v) and any(p.node is not q.node and set(p.senses) & set(q.senses) and not self.lanes(p, q, v) and any(a < c + d and c < a + b for a, b in p.runner.writes[v] for c, d in q.runner.writes[v]) for p, q in self.meeting(ps, v)): self.raced.add(v)
        f = self.emit(); self.check_loops(); self.check_postponed()
        for p in self.comb:
            taken = self.foreign(p, True) if p.end else ()
            if taken: raise Stop(f"{place(p.node)}: a process that writes some bits of {min(self.names[v] for v in taken)} and then reads others, that another process writes: Verilator takes them all for its own, and may read the value from before")
        return f

    def conditions(self):
        """variables that the conditions of the events (`@(posedge clk iff ok)`) read"""
        return {self.g.nodes[i][3][0] for s in self.senses.values() if s.condition is not None for i in self.g.support(s.condition) if self.g.nodes[i][0] in ("ref", "aref")}

    def read_inputs(self):
        """names of the inputs that something may read, directly or through wires and latches: an output, a process with a clock, the condition of an `iff`, or a signal that starts a process"""
        g = self.g; seen, todo = set(), [*self.outputs, *(v for p in self.edge for v in self.written(p.node, "RD")), *self.conditions()]
        todo += [g.nodes[i][3][0] for s in self.senses.values() for x in s.nodes for i in g.support(x) if g.nodes[i][0] in ("ref", "aref")]
        while todo:
            v = todo.pop()
            if v not in seen: seen.add(v); todo += [x for p in self.by_variable.get(v, ()) for x in self.written(p.node, "RD")]
        return {self.inputs[v] for v in seen if v in self.inputs}

    def check_guards(self):
        """Verilator 5.054 puts together the edges of all the processes that write a variable with <=, to know when to copy the new value into it, and there it keeps only the first
        of two that are the same signal with different conditions (`iff`): V3Const.cpp, visit(AstSenTree). What the others write is lost, or comes later"""
        for v, ps in self.owners.items():
            if len(ps) < 2 or not any("<=" in p.runner.kinds[v] for p in ps): continue
            guards = {}
            for s in {s for p in ps if "<=" in p.runner.kinds[v] for s in p.senses}: guards.setdefault((s.kind == "CHANGED", s.free), set()).add(s.condition if s.condition is None else self.free.resolve(s.condition))
            if any(len(x) > 1 for x in guards.values()): raise Stop(f"{self.names[v]}: written by more than one process, on the same signal with different `iff` conditions (Verilator loses some of the writes)")

    def follows_level(self):
        """an output depends on the level of the clock and on something else (the clock of an SPI bus: `sclk = clk & busy`): its value is wanted in both halves of the period.
        clock_outputs: those that are only the clock, or its opposite"""
        g = self.g; self.clock_outputs = set()
        for v in self.outputs:
            s = self.shape(v); leaves = {g.nodes[i][0] for i in g.support(self.free.resolve(g.make("ref", s.width * s.words(), (), (v, 0))))}
            if "clock" in leaves and len(leaves) > 1: self.clock_outputs = set(); return True
            if "clock" in leaves: self.clock_outputs.add(v)
        return False

    def all_registers(self): return sorted(self.live, key=lambda x: (self.order[x[0]], x[1]))

    def one_edge(self, name, before, after):
        """every tick is the same edge of the only clock"""
        g = self.g; domain = name if after else name + "~"; self.period = {name: self.clocks[name]}
        t = self.tick(name, before, after, g.make("level", 1, (), ("started",)) if after else g.const(0, 1))   # before the first rising edge the clock has never been high
        self.helpers["started"] = domain, g.const(1, 1), 0
        self.every(domain, t.start, lambda f: f(t))
        for v, k in self.all_registers(): self.nexts[v, k] = domain, t.end.value(v, k), None
        self.memory_writes = [(v, domain, x) for v, log in t.end.logs.items() for x in log]

    def every(self, domain, start, pair):
        """what is the same function of the tick for all kinds of circuit; pair(f): the node f(tick), whatever the tick is; start: moment where every tick starts"""
        self.late = start.logs   # writes that the tick before has left to do
        self.outs = {x: pair(lambda t: t.before.resolve(self.g.make("ref", self.shape(v).width, (), (v, k * self.shape(v).width)))) for v, n in self.outputs.items() for k, x in enumerate(ports(n, self.shape(v)))}   # noqa: B023
        self.view = lambda v, k: pair(lambda t: t.start.resolve(self.definition(self.tree.halves[v], 0, self.shape(v).width)) if v in self.tree.halves and not self.shape(v).dims else t.start.value(v, k) if v in self.owners else self.latch_word(t.start, v, k))   # of a variable in two halves: all of it
        self.next_edge = lambda s: (domain, pair(lambda t: t.now[s]))
        self.next_latch = lambda v, k: (domain, pair(lambda t: self.latch_word(t.edge, v, k)))
        self.next_past = lambda node: (domain, pair(lambda t: t.last.sampled(node)))
        self.star = domain

    def latch_word(self, m, v, k): w = self.shape(v).width; return m.latch(v, k * w, w)

    def no_clock(self):
        """no process starts on a clock: only latches, or lists of signals that miss one. A tick is a change of the inputs"""
        start, now = self.begin(self.free.clock); last = start.change(inputs="in"); m, now = self.settle(last, now); t = Tick(start, m, m, m, now, last)
        self.every(NO_CLOCK, start, lambda f: f(t)); self.period = {NO_CLOCK: (2, 0)}
        for v, k in self.all_registers(): self.nexts[v, k] = NO_CLOCK, m.value(v, k), None
        self.memory_writes = [(v, NO_CLOCK, x) for v, log in m.logs.items() for x in log]

    def two_edges(self, name):
        """the ticks are in turn a rising and a falling edge of the only clock"""
        g = self.g; self.period = {name: self.clocks[name]}
        up, down = (g.make("level", 1, (), (n,)) for n in ("up", "down")); level = g.op("xor", 1, [up, down])   # level of the clock at the end of the tick before
        rise, fall = self.tick(name, 0, 1, g.const(0, 1)), self.tick(name, 1, 0, g.const(1, 1))
        self.helpers.update(up=(name, g.invert(up), 0), down=(name + "~", g.invert(down), 0)); self.edge_helpers = [up, down]
        pair = lambda f: g.mux(level, f(fall), f(rise))   # noqa: E731
        same = lambda x, y: len(x) == len(y) and all((p.cond, p.address, p.low, p.data) == (q.cond, q.address, q.low, q.data) for p, q in zip(x, y))   # noqa: E731
        self.every(fnx2.OGNI_TICK, rise.start, pair)
        for v, k in self.all_registers():
            x, y, a, b = rise.end.value(v, k), fall.end.value(v, k), rise.before.value(v, k), fall.before.value(v, k)
            if a == b and (x == a or y == b) and self.fits(a, rise.before, v, k, x if y == b else y): self.nexts[v, k] = *((name, x) if y == b else (name + "~", y)), rise.before.forced.get((v, k))
            else: self.nexts[v, k] = fnx2.OGNI_TICK, g.mux(level, y, x), None
        for v in self.memories:
            x, y = rise.before.logs.get(v, ()), fall.before.logs.get(v, ())
            if not same(x, y) or not same(rise.start.logs.get(v, ()), fall.start.logs.get(v, ())): raise Stop(f"{self.names[v]}: memory written by a process that starts on a signal made with the clock")
            self.memory_writes += [(v, fnx2.OGNI_TICK, w) for w in x] + [(v, d, w) for t, d in ((rise, name), (fall, name + "~")) for w in t.end.logs.get(v, ())[len(x):]]

    def fits(self, x, m, v, k, y):
        """x, the value of a register just before the clock edge, is what it holds, or a constant that an asynchronous reset has given it (`areset` of FNX-IR 2: it
        wins over the clock edge, so y, the value after the edge, must be that constant too; it is not when the reset has already ended before the edge)"""
        forced = m.forced.get((v, k))
        return x == m.stored(v, k) or forced is not None and self.surely(forced[0], y, self.g.value(forced[1]))

    def surely(self, when, node, value):
        """True if it is proved that `node` is worth `value` every time the 1 bit node `when` is 1"""
        g, op = self.g, self.g.nodes[when]
        if op[0] == "or": return all(self.surely(x, node, value) for x in op[2])
        facts, stack = {}, [(when, 1)]
        while stack:
            i, bit = stack.pop(); facts[i] = g.const(bit, 1); op, _, args, _ = g.nodes[i]
            if op == ("and" if bit else "or"): stack += [(a, bit) for a in args]
            elif op == "xor" and g.value(args[1]) is not None: stack.append((args[0], bit ^ g.value(args[1])))
        left = g.replace(node, facts)
        return g.value(left) == value if g.value(left) is not None else g.never(g.both(when, g.op("ne", 1, [left, g.const(value, g.width(left))])))

    def any_clocks(self, clocks):
        """every edge of every clock is a tick, and any of them may be data, a gate or a reset for the others. The clocks have constant periods, so which ones move at
        a tick is known from its place in their common pattern: `~turn` counts it"""
        g = self.g; self.period = {n: self.clocks[n] for n in clocks}
        try: _, active = calendario.tick_attivi(self.period, {x for n in clocks for x in (n, n + "~")})
        except calendario.ErroreCalendario as e: raise Stop(f"clocks: {e}") from None
        size = len(active); w = max(1, (size - 1).bit_length()); turn = g.make("level", w, (), ("turn",))
        if size > MAX_TURNS: raise Stop(f"clocks with {size} edges before their pattern starts again")
        self.helpers["turn"] = fnx2.OGNI_TICK, g.mux(g.op("eq", 1, [turn, g.const(size - 1, w)]), g.const(0, w), g.op("add", w, [turn, g.const(1, w)])) if size > 1 else g.const(0, w), 0
        before, after = {}, {}
        for n in clocks:
            up, down = (g.make("level", 1, (), (x + n,)) for x in ("up:", "down:")); self.edge_helpers += [up, down]
            self.helpers.update({"up:" + n: (n, g.invert(up), 0), "down:" + n: (n + "~", g.invert(down), 0)}); before[n] = g.op("xor", 1, [up, down])
            table = sum(calendario.livello(*self.period[n], t) << k for k, (t, _) in enumerate(active)); after[n] = g.extract(g.op("shru", size, [g.const(table, size), turn]), 0, 1)
        start, now = self.begin(before); m, was = self.settle(start.change(inputs="in"), now)
        edge = m.change(after); now = {s: self.signal(edge, s) for s in was}; end, now = self.turn(edge, now, self.fired(edge, was, now)); t = Tick(start, m, end.earlier, end, now, edge)
        self.every(fnx2.OGNI_TICK, start, lambda f: f(t))
        for v, k in self.all_registers(): self.nexts[v, k] = fnx2.OGNI_TICK, t.end.value(v, k), None
        self.memory_writes = [(v, fnx2.OGNI_TICK, x) for v, log in t.end.logs.items() for x in log]

    def many_clocks(self, clocks):
        """each clock on its own: at a tick any of them may move, so nothing may depend on the level of a clock except what that clock itself starts"""
        g = self.g; self.period = {n: self.clocks[n] for n in clocks}; writers = {}
        if self.early: raise Stop("a signal written with = that starts processes, in a circuit with more than one clock")
        for s in self.senses.values():
            if len(s.clocks) > 1: raise Stop("a process that starts on a signal made with more than one clock")
        inner = {s for s in self.senses.values() if s.clocks}
        for s in inner:   # `f | (clk & f)`: no edge of the clock can move it, and what does would not be seen
            n = next(iter(s.clocks)); low, high = (self.signal(Moment(self, {**self.free.clock, n: g.const(x, 1)}, "in"), s) for x in (0, 1))
            if g.value(low) is None and g.never(self.event(s, low, high)) and g.never(self.event(s, high, low)): raise Stop("a signal that starts processes and reads a clock without following it, in a circuit with more than one clock")
        start, now = self.begin(self.free.clock); m, now = self.settle(start.change(inputs="in"), now, inner); t = Tick(start, m, m, m, now, m.change())
        self.every(fnx2.OGNI_TICK, start, lambda f: f(t)); together = []
        for v, log in m.logs.items(): self.memory_writes += [(v, fnx2.OGNI_TICK, x) for x in log]
        for n in clocks:
            for a, b in self.directions(n):
                low = m.change({n: g.const(a, 1)}); edge = low.change({n: g.const(b, 1)}); later = Moment(self, edge.clock, "any", earlier=edge); was, now = {}, {}
                for s in self.senses.values():
                    if n not in s.clocks: continue
                    was[s], now[s] = self.signal(low, s), self.signal(edge, s)
                    if g.value(was[s]) is None or self.signal(later, s) != now[s]: raise Stop("a clock made inside the circuit, with a glitch when its enable changes, in a circuit with more than one clock")
                fired = self.fired(edge, was, now); end, _ = self.turn(edge, now, fired); domain = n if b else n + "~"; together += [(p, n, domain) for p, _, _ in fired]
                for v in self.memories: self.memory_writes += [(v, domain, x) for x in end.logs.get(v, ())[len(m.logs.get(v, ())):]]
                for p, _, _ in fired:
                    for v in p.runner.writes:
                        for k in () if v in self.memories else self.elements(p, v): writers.setdefault((v, k), {})[domain] = end.value(v, k)
        slow = {v for v in self.read_latches if self.closing(v)}   # each edge has been worked out with the other clocks still: `if (en ^ clk) l = f` is then open before or after it, but not when they move together
        if slow: raise Stop(f"{min(self.names[v] for v in slow)}: a latch that two clocks close, and that may move together")
        for p, n, domain in together:   # each clock starts from the values of before: also a process of another clock has to see them
            for v, sources in self.direct(p).items():
                others = {id(q): d for x in sources & self.assigned for q, c, d in together if q in self.owners[x] and c != n and self.apart(p, q, v)}
                if any(self.meet({domain, d}) for d in others.values()): self.raced.add(v)
                if ({id(p)} | others.keys() if others else set()) & self.unsure: raise Stop(f"{self.names[v]}: made with = on the edges of a clock and read on those of another one, by processes whose order is not known")
                if others and (v in p.runner.writes or (found := self.read_of(p).get(v)) is None or found & others.keys()): raise Stop(f"{self.names[v]}: made with = on the edges of a clock and read on those of another one")
        ways = {}
        for v, d, _ in self.memory_writes: ways.setdefault(v, set()).add(d)
        for v, domains in ways.items():   # each clock starts from the memory of before: two of them that move together would lose a write
            if len(domains) > 1 and (fnx2.OGNI_TICK in domains or self.meet(domains)): raise Stop(f"{self.names[v]}: written on the edges of more than one clock, at the same time")
        for v, k in self.all_registers():
            x, found = m.value(v, k), writers.get((v, k), {})
            if not found: self.nexts[v, k] = fnx2.OGNI_TICK, x, None; continue
            if len(found) > 1: raise Stop(f"{self.names[v]}: written on the edges of more than one clock")
            (domain, y), = found.items()
            if not self.fits(x, m, v, k, y): raise Stop(f"{self.names[v]}: an asynchronous reset that may end before the clock edge, or whose value changes, in a circuit with more than one clock")
            self.nexts[v, k] = domain, y, m.forced.get((v, k))

    def meet(self, domains):
        """True if two of these clock edges come at the same time, sooner or later"""
        try: return any(len(x) > 1 for _, x in calendario.tick_attivi(self.period, domains)[1])
        except calendario.ErroreCalendario: return True

    # ---------- the circuit
    def visible(self, v): return bool(self.tree.variables[v][1].get("isSigPublic")) and v not in self.undecided and v in self.owners and v not in self.mixed

    def helper(self, leaf):
        """(name, width, domain, next value, first value) of a register that the translation adds, for a leaf of the nodes"""
        g = self.g; op, w, _, numbers = g.nodes[leaf]
        if op == "level": return (f"~{numbers[0]}", w, *self.helpers[numbers[0]])
        if op == "was": return (f"{numbers[0]}~was", w, self.star, g.make("in", w, (), numbers), 0)
        if op == "past": return (f"~past{numbers[0]}", w, *self.next_past(numbers[0]), 0)
        if self.by_index is None: self.by_index = {s.index: s for s in self.senses.values()}
        s = self.by_index[numbers[0]]; return (f"~sense{s.index}", w, *self.next_edge(s), s.first)

    def put(self, node, f, ids):
        """the node of the circuit f that is worth `node`; ids: {node: the one of f}, with all the leaves. None if one of its leaves is not in the circuit"""
        g, stack = self.g, [node]
        while stack:
            i = stack[-1]
            if i in ids: stack.pop(); continue
            op, w, args, numbers = g.nodes[i]; missing = [a for a in args if a not in ids]
            if op == "memr" and numbers[0] not in self.memory_ids: ids[i] = self.put(g.const(0, w), f, ids); continue   # nobody writes it
            if not args and op != "const": return None
            if missing: stack += missing; continue
            ids[i] = f.op("memr", w, [self.memory_ids[numbers[0]], ids[args[0]]]) if op == "memr" else f.op(op, w, [ids[a] for a in args], numbers); stack.pop()
        return ids[node]

    def emit(self):
        g, f = self.g, fnx2.Fnx2(); f.nome = re.sub(r"\s|//", "_", self.tree.root.get("resolvedTopModuleName", "top").strip())
        chosen, extra, views, seen, junk, passed = [x for x in self.nexts if self.visible(x[0])], {}, {}, set(), set(), {}   # passed: the nodes gone through already, {a register without a first value, the only one that may read itself: nodes}
        todo = [*self.outs.values(), *(y for _, _, w in self.memory_writes for y in (w.cond, w.address, w.data))]; queue = list(chosen); known = set(queue)
        reader = {x: None for x in todo}; late = {v: [(w.cond, w.address, w.data) for w in log] for v, log in self.late.items() if log and self.watch}
        todo += [x for log in late.values() for w in log for x in w]
        while todo or queue:   # what is really needed, starting from the outputs and from the registers that can be seen
            while queue:
                v, k = queue.pop()
                if v not in self.owners: self.nexts[v, k] = (*self.next_latch(v, k), None)
                x = self.view(v, k) if self.watch else None
                if self.watch and x != g.make("state", self.shape(v).width, (), (v, k)): views[v, k] = x; todo.append(x); reader.setdefault(x, v)   # its own old value
                _, y, forced = self.nexts[v, k]; todo += [y, *(forced or ())]; reader[y] = v
            while todo:
                x = todo.pop()
                for i in g.support(x, passed.setdefault(reader.get(x) if reader.get(x) in self.unset else None, set())) if x not in seen else ():
                    op, _, _, numbers = g.nodes[i]
                    if op == "clock": raise Stop(f"clock {numbers[0]} read as data, in a circuit with more than one clock" if len(self.period) > 1 else f"clock {numbers[0]} read as data, and nothing starts on its edges")
                    if op in ("in", "was") and numbers[0] in self.dropped:   # as an ordinary input it would be looked at only before the edges: low, and a latch that follows it would never open
                        self.clocks, self.kept_clocks, self.dropped = {n: x for n, x in ((self.port(n), x) for n, x in self.given.items()) if n in self.clocks or n in self.dropped}, self.dropped, set(); return self.translate()
                    if op == "junk": junk.add(i)
                    if op in ("keep", "fresh", "ref", "aref"): raise Stop(f"internal: leaf {op} {numbers} without a place")
                    if op == "mixed": raise Stop("$sampled, $past or $rose of an input that also starts a process, or of a wire that changes together with an input or a clock: its value depends on the options of Verilator")
                    if op in ("was", "level", "edge", "past") and i not in extra: extra[i] = self.helper(i); todo.append(extra[i][3])
                    if op == "state":
                        if numbers[0] in self.unset and reader.get(x) != numbers[0]: raise Stop(f"{self.names[numbers[0]]}: read before anything has written it")
                        if numbers[0] in self.undecided: raise Stop(f"{self.names[numbers[0]]}: written with = by more than one clocked process and read outside of them (the order is not defined)")
                        if numbers not in known: known.add(numbers); queue.append(numbers); chosen.append(numbers)
                seen.add(x)
        if any(x[0] == fnx2.OGNI_TICK for x in [*(self.nexts[c] for c in chosen), *(e[2:] for e in extra.values()), *(w[1:] for w in self.memory_writes)]):
            for i in self.edge_helpers: extra.setdefault(i, self.helper(i))   # `*` means every tick only if every edge is one
        self.leftover = sorted({self.names[v] for v, _ in known if self.tree.variables[v][1].get("varType") == "BLOCKTEMP" and not self.tree.variables[v][1].get("isSigPublic")})
        used = {x[0].rstrip("~") for x in [*(self.nexts[c] for c in chosen), *(e[2:] for e in extra.values()), *(w[1:] for w in self.memory_writes)]}
        idle = set(self.clocks) & set(self.period) - used - self.kept_clocks
        if idle & self.read_inputs() and not self.general: raise Stop(f"clock {min(idle)}: no register changes on its edges, but something reads its level")
        if idle: self.dropped |= idle; self.clocks = {n: x for n, x in self.clocks.items() if n not in idle}; return self.translate()   # their registers never change, or they only start messages: inputs like the others
        for n, (period, phase) in self.period.items():
            if n in used: f.aggiungi_clock(n, period, phase)
        f.clock = None
        ids, taken = {}, {x for v, n in self.inputs.items() for x in ports(n, self.shape(v))}

        def name(n):
            n = re.sub(r"\s|//|^[%#]", "_", n.strip())   # the text of FNX-IR would cut the name there
            while n in taken: n += "~2"   # `\\a.b ` and b inside a: the same name for Verilator too
            taken.add(n); return n
        for v, n in self.inputs.items():
            for x in ports(n, self.shape(v)) if n not in self.clocks or n in self.kept_clocks else (): ids[g.make("in", self.shape(v).width, (), (x,))] = f.ingresso(x, self.shape(v).width)
        for i in sorted(junk): n = f"junk~{g.nodes[i][3][0]}"; ids[i] = f.ingresso(n, g.width(i)); taken.add(n)
        self.state_ids, self.memory_ids, self.views, self.ids, self.wide = {}, {}, {}, ids, None
        for v, k in sorted(chosen, key=lambda x: (self.order[x[0]], x[1])):
            s = self.shape(v); first = self.first_value(v, k) if v in self.owners else g.value(self.latch_word(self.first_moment, v, k)); unknown = self.junk and first is None   # a latch that is open at the beginning, with a bit that nobody defines
            self.state_ids[v, k] = ids[g.make("state", s.width, (), (v, k))] = f.registro(name(self.names[v] + (f"[{k}]" if s.dims else "")), s.width, 0 if unknown else first, interno=not self.visible(v) and v in self.owners)
            if self.junk and self.names[v] in self.leftover or unknown: ids[g.make("state", s.width, (), (v, k))] = f.ingresso(name(f"junk~{self.names[v]}{k}"), s.width)   # each version of Verilator leaves something else there
        self.added_ids = {}
        for i, (n, w, _, _, first) in extra.items(): self.added_ids[i] = ids[i] = f.registro(name(n), w, first, interno=True)
        for v in sorted({v for v, _, _ in self.memory_writes}, key=self.order.get): s = self.shape(v); n = name(self.names[v]); self.memory_ids[v] = f.memoria(n, s.width, s.words(), n)

        def put(node): return self.put(node, f, ids)
        for x, i in self.state_ids.items():
            domain, node, forced = self.nexts[x]; f.prossimo(i, put(node)); f.metti_dominio(i, domain)
            if forced: f.metti_areset(i, put(forced[0]), put(forced[1]), put(forced[0]))
        for i, (_, _, domain, node, _) in extra.items(): f.prossimo(ids[i], put(node)); f.metti_dominio(ids[i], domain)
        for v, domain, w in self.memory_writes: f.scrivi_dominio(self.memory_ids[v], put(w.cond), put(w.address), put(w.data), domain)
        for n, x in self.outs.items(): f.uscita(n, put(x))
        for (v, k), x in views.items(): self.views[v, k] = f"view~{self.state_ids[v, k]}"; f.uscita(self.views[v, k], put(x))   # what the register is worth at the end of a tick
        self.late_writes = {v: [[f"late~{self.memory_ids[v]}~{j}~{part}" for part in ("on", "at", "data")] for j in range(len(log))] for v, log in late.items()}
        for v, log in late.items():
            for names, w in zip(self.late_writes[v], log):
                for n, x in zip(names, w): f.uscita(n, put(x))
        if len(f.clocks) > 1:
            try: calendario.tick_attivi(f.clocks, f.domini_usati())
            except calendario.ErroreCalendario as e: raise Stop(f"clocks: {e} (what comes after this translator has to know every edge until they come together again: give the periods in a larger unit)") from None
        return f

    # ---------- for the bench
    def asked(self, fnx, limit=2000):
        """the circuit, and next to it the comparisons and the conditions that the translation has made on its way and that are not in it any more: one that it has lost by mistake would be tried by nobody. `limit`: how many of them. They
        are looked for once, before anybody changes the circuit. levels: [(node, value)], the signals that keep registers at a constant value as long as they have this value; rests: {register that the translation
        has added: node}, what it is worth when nothing is left to finish"""
        if self.wide is None:
            g, ids = self.g, dict(self.ids); self.wide = f = copy(fnx); f.nodi, f.larghezze, f.uscite = dict(fnx.nodi), dict(fnx.larghezze), list(fnx.uscite); f._nomi_uscite = set(fnx._nomi_uscite)
            lost = [*((op, args, ()) for op, args in g.folded), *((op, args, numbers) for op, _, args, numbers in (g.nodes[i] for i, never in g.nevers.items() if never and g.width(i) == 1) if args), *((n[0], n[2], ()) for i, n in enumerate(g.nodes) if n[0] in DECIDED - {"and", "or"} and i not in ids)]
            for op, args, numbers in lost[::len(lost) // limit + 1]:
                try: parts = [self.free.resolve(a) for a in args]
                except (Stop, Loop, RecursionError): continue
                if all(g.value(a) is not None for a in parts): continue
                x = g.make(op, 1, parts, numbers)
                if x not in ids and self.put(x, f, ids) is not None: f.uscita(f"asked~{x}", ids[x])
            self.levels = [(x, int(s.kind == "POS")) for s in self.senses.values() if s.level and (x := self.put(s.free, f, ids)) is not None]; self.rests = {}
            for i, r in self.added_ids.items():
                op, w, _, numbers = g.nodes[i]
                try: x = self.put(g.make("in", w, (), numbers) if op == "was" else self.free.resolve(numbers[0]) if op == "past" else next(s.free for s in self.senses.values() if s.index == numbers[0]) if op != "level" else i, f, ids)
                except (Stop, Loop, RecursionError): continue
                if x is not None and op != "level": self.rests[r] = x
        return self.wide

    def rest(self, helper, now, tick):
        """value of one of the registers of `helpers` just before a tick, whatever has happened before"""
        if helper == "turn":
            h, active = calendario.tick_attivi(self.period, {x for n in self.period for x in (n, n + "~")}); return next(k for k, (t, _) in enumerate(active) if t == tick % h)
        kind, _, n = helper.partition(":"); return {"started": 1, "down": 0, "up": now.get(n or next(iter(self.period)))}[kind]

    def reader(self, state, now, tick):
        """function that gives the value of a leaf in a circuit at rest, from the state (function of variable and element), the level of all the inputs and the
        time of the next tick"""
        g, memo = self.g, {}; senses = {s.index: s for s in self.senses.values()}

        def leaf(i):
            op, w, args, numbers = g.nodes[i]
            if op in ("in", "was", "clock"): return now[numbers[0]]
            if op == "state": return state(*numbers)
            if op == "junk": return 0
            if op == "past": return g.compute(self.free.resolve(numbers[0]), {}, leaf)   # nothing is left to finish, but a signal that is always the same there may have lost the condition that says so
            if op == "level": return self.rest(numbers[0], now, tick)
            if op == "memr": a = g.compute(args[0], memo, leaf); return state(numbers[0], a) if a < self.shape(numbers[0]).words() else 0
            return g.compute(senses[numbers[0]].free, memo, leaf)
        return leaf

    def held(self, state, now, tick):
        """registers that an active reset keeps at their constant value"""
        g, leaf, out = self.g, self.reader(state, now, tick), set()
        for s in self.senses.values():
            if s.level and g.compute(s.free, {}, leaf) == (s.kind == "POS"): out |= {(v, k) for p in self.edge if s in p.senses for v in p.runner.writes if v not in self.memories for k in self.elements(p, v)}
        return out

    def attempt(self, work):
        """a loop of logic is first looked at bit by bit, then as a latch"""
        while True:
            try: return work()
            except Loop as e:
                if not self.fine: self.fine = True; continue
                cut = [v for v in e.cycle if self.names[v] in self.schedule().cuts and v not in self.latches]
                if len(cut) != 1 or e.cycle & self.latches: raise Stop(f"{self.names[e.var]}: a loop of logic without a register") from None
                self.latches.add(cut[0]); self.looped.add(cut[0])

    def build(self): return self.attempt(self.translate)

    def find_clocks(self):
        """(clocks, resets) among the inputs of one bit, looking at what starts the processes: a wider input whose bits start processes stays an input like the others. When a process starts on more than one input, those that it also reads are its resets"""
        g, clocks, resets, mixed, silent = self.g, set(), set(), [], []
        self.find_registers(); self.free = Moment(self, {}, "in")
        for p in self.edge:
            roots, others, several = [], False, []   # others: it also starts on something made inside
            for s in p.senses:
                if s.kind == "CHANGED": continue
                found = sorted({g.nodes[i][3][0] for i in g.support(self.signal(self.free, s)) if g.nodes[i][0] == "in" and g.width(i) == 1}, key=str)
                if len(found) == 1 and found[0] not in roots: roots.append(found[0])
                elif len(found) > 1: several.append(found); others = True
                elif not found: others = True
            if len(roots) < 2 and not others: clocks |= set(roots); continue
            tested = self.tested(p)
            if tested:   # the usual way to write it: what the first `if` looks at is a reset, the one that nobody looks at is the clock, also when it is in the data
                for found, reset in tested:
                    if reset: resets |= set(found) if len(found) == 1 else set()
                    elif len(found) == 1: clocks |= set(found)
                    elif found: mixed.append(found)
                continue
            bits = self.bits_read(p.node); read = {g.nodes[i][3][0] for x in bits for i in g.support(x) if g.nodes[i][0] == "in" and g.width(i) == 1}   # also through logic: a reset that a register may turn on, `rst_n & ~soft`
            if all(n in read for n in roots):   # data made with the clock (`clk ? p : d`): what is read as it is comes first
                straight = {g.nodes[x][3][0] for x in bits if g.nodes[x][0] == "in"}
                if straight & set(roots): read = straight
            data = [n for n in roots if n in read]; data = data if len(data) < len(roots) or others else data[1:]
            if not data and len(roots) > 1 and not others: silent.append(roots); continue
            resets |= set(data); clocks |= {n for n in roots if n not in data}
            if len(data) == len(roots): mixed += several   # otherwise it has a clock already, and those are of a reset (`scan ? scan_rst_n : rst_n`)
        for roots in silent: clocks |= {n for n in roots if n not in resets} or set(roots)   # it looks at none of them, as the one that Verilator makes for `$past(v)` in a process with a reset
        for found in mixed:   # a clock with an enable: one of its inputs is the clock
            if not clocks & set(found): clocks.add(next((n for n in found if re.search("cl?o?c?k", n, re.I)), found[0]))
        return clocks, resets - clocks

    def bits_read(self, n):
        """what the variables of one bit, and the bits taken one at a time from the others (`c.rst_n`), that n reads are made of"""
        found, stack = {(v, 0) for v in self.written(n, "RD") if self.tree.shape(self.tree.variables[v][1]["dtypep"]) and self.shape(v).width == 1 and not self.shape(v).dims}, [n]
        while stack:
            x = stack.pop(); stack += children(x)
            if x["type"] == "SEL" and x.get("widthConst") == 1 and (y := x["fromp"][0])["type"] == "VARREF" and y.get("varScopep") in self.tree.variables and (k := number(x["lsbp"][0])) is not None and (s := self.tree.shape(self.tree.variables[y["varScopep"]][1]["dtypep"])) and not s.dims and k < s.width: found.add((y["varScopep"], k))
        return [self.free.resolve(self.g.make("ref", 1, (), x)) for x in sorted(found, key=str)]

    def tested(self, p):
        """[(inputs of one bit that make what the process p starts on, whether it is a reset)], one for each: `if (!rst_n) ... else if (set) ... else ...` looks at all of them but the clock. [] if it is written in another way"""
        g = self.g; leaves = lambda node: frozenset(i for i in g.support(node) if g.nodes[i][0] in ("in", "ref", "var"))   # noqa: E731
        senses = {}
        for s in p.senses:
            if s.kind == "CHANGED": return []
            senses.setdefault(leaves(self.signal(self.free, s)), False)
        todo = p.node.get("stmtsp", [])[:1]
        while todo and sum(not x for x in senses.values()) > 1:
            n = todo.pop(); op = n["type"]
            if op == "BEGIN": todo = n.get("stmtsp", [])[:1]; continue
            if op.startswith("ASSIGN") and n.get("rhsp"): todo = n["rhsp"][:]; continue
            if op not in ("IF", "COND", "AND"): break   # Verilator writes `if (!r) q <= 0; else q <= d` as `q <= r ? d : 0`, or `r & d`
            conds = [n[k][0] for k in ("lhsp", "rhsp") if n[k][0]["type"] in ("VARREF", "NOT")] if op == "AND" else n["condp"]
            looked = {leaves(x) for c in conds for x in self.bits_read(c)}
            for x in senses: senses[x] = senses[x] or x in looked
            todo = next((b[:] for k in ("elsesp", "thensp", "elsep", "thenp", "rhsp", "lhsp") if len(b := n.get(k, [])) == 1 and b[0]["type"] in ("IF", "COND", "AND")), [])
        if sum(not x for x in senses.values()) != 1 or not any(senses.values()): return []
        return [(sorted({g.nodes[i][3][0] for i in x if g.nodes[i][0] == "in" and g.width(i) == 1}, key=str), reset) for x, reset in senses.items()]

    def root(self, node):
        """[input] if a 1 bit node is an input or its inverse, otherwise []"""
        g = self.g
        while g.nodes[node][0] == "xor" and g.value(g.nodes[node][2][1]) == 1: node = g.nodes[node][2][0]
        return [g.nodes[node][3][0]] if g.nodes[node][0] == "in" else []


def ports(name, shape):
    """names of the ports of the circuit for one of Verilog: one for every element of an array, in the order of its C++"""
    return [f"{name}[{k}]" for k in range(shape.words())] if shape.dims else [name]


def clocks_of(tree):
    """(clocks, resets), with the names of the source"""
    n = made(tree, {}); source = {x: n.names[v].strip() for v, x in n.inputs.items()}; return tuple({source[x] for x in found if x in source} for found in n.attempt(n.find_clocks))   # an element of an array (`input clk [2]`) stays an input like the others, as a bit of a vector does


def made(tree, *given):
    """a Netlist, not yet built; where a variable is written both by a clocked process and by logic, that of the tree with two variables in its place"""
    n = Netlist(tree, *given); return Netlist(tree, *given) if n.mixed and mixed.split(tree, n) else n


def translate(tree, clocks, fate=None, junk=False, watch=False):
    """(FNX-IR 2 of a tree, its Netlist); clocks: {input: (period, phase)}"""
    for general in (False, True):   # the second time from the beginning: what is left of a translation that has stopped is not to be trusted
        try: n = made(tree, clocks, fate, junk, watch, general); return n.build(), n
        except Stop:
            if general: raise
