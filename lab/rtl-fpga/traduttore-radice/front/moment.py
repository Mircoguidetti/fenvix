"""The circuit at one moment: the level of the clocks, the inputs, what the registers are worth. Every wire follows from these, and it is worked out only when
somebody reads it: a circuit is stopped only for what it really uses, and a loop is a loop only if a bit really depends on itself.
Leaves of the nodes that come out: ("in", name) an input now, ("was", name) the same input at the tick before, ("clock", name) level of a clock, ("state", variable,
element) what a register holds, ("memr") an element of a memory, ("keep") bits that a `<=` leaves alone when more than one process writes the variable, ("past", node) what
$sampled gave in the evaluation that the tick before has left to finish, ("mixed", node) a $sampled that may have two values."""
import bisect

from execute import Write, after
from tree import Stop

MAX_ARRAY_BITS = 1 << 16   # above this an array is a memory whenever it can be one
MAX_REGISTERS = 1 << 14    # words of an array that is turned into single registers: a grid of adders, a line of registers
MAX_CHOICES = 1 << 18      # words times the places that write them, for one written where an index says and too often to be a memory: 64 lanes with their own 64 words


class Loop(Exception):
    """a wire that depends on itself, through the other variables in `cycle`"""

    def __init__(self, var, cycle=()): super().__init__(var); self.var, self.cycle = var, {var, *cycle}


class Moment:
    def __init__(self, net, clock, inputs, values=None, logs=None, earlier=None, first=False, inside=None, outer=None, forced=None, sample=None):
        """clock: {name: node}. inputs: "in", "was", "zero" or "any" (nothing is known of inputs and registers any more). values: {(variable, element): node} of the registers
        that are not worth what they hold any more. logs: {memory: [Write]} already done. earlier: the moment before, where latches have their old value.
        first: the very first evaluation, when the registers are worth their initial value. inside, outer: for the value of one latch, see latch().
        forced: {(variable, element): (when, constant)} for the registers that have only been set to one constant, None for the others that have changed.
        sample: the moment just before Verilator began the evaluation that this one belongs to; "before" if that was in the tick before, None if there is not one"""
        self.net, self.g, self.clock, self.inputs, self.values, self.logs, self.earlier, self.first = net, net.g, clock, inputs, values or {}, logs or {}, earlier, first
        self.inside, self.outer, self.forced, self.sample = inside, outer, forced or {}, sample
        self.done, self.open, self.found, self.inner, self.opening, self.latched, self.copies, self.olds = {}, set(), {}, {}, set(), {}, {}, {}
        self.frozen = False   # the latches still have the value of the moment before, whatever happens to the inputs

    def change(self, clock=None, inputs=None):
        """clocks or inputs change: a new evaluation of Verilator"""
        return Moment(self.net, {**self.clock, **(clock or {})}, inputs or self.inputs, self.values, self.logs, self, self.first, forced=self.forced, sample=self)

    def sampled(self, node):
        """$sampled of an expression: Verilator copies the variables in it at the beginning of the evaluation, when the inputs are already the new ones and nothing else has
        moved. A wire that it has not kept as a variable is worked out from those copies: if that is not the same as its old value, the result depends on its options"""
        g, w = self.g, self.g.width(node)
        if self.sample == "before": return g.make("past", w, (), (node,))
        if self.sample is None: raise Stop("$sampled, $past or $rose in the very first evaluation of the circuit")
        if self.sample is self: return self.resolve(node)
        if node not in self.copies:
            new = self.sample.change(self.clock, self.inputs); new.frozen = True; x = new.resolve(node)
            self.copies[node] = x if x == Views(self.sample, dict.fromkeys(self.net.inputs, new)).resolve(node) else g.make("mixed", w, (), (node,))
        return self.copies[node]

    # ---------- leaves
    def input(self, name, w): return self.g.const(0, w) if self.inputs == "zero" else self.g.make({"in": "in", "was": "was", "any": "fresh"}[self.inputs], w, (), (name,))

    def stored(self, v, k):
        w = self.net.shape(v).width
        if v in self.net.unset and v in self.net.registers and (v, k) not in self.net.live: return self.net.garbage(v, k * w, w)
        if self.first or v in self.net.registers and (v, k) not in self.net.live: return self.g.const(self.net.initial_value(v, k), w)
        return self.g.make("fresh" if self.inputs == "any" else "state", w, (), (v, k))

    def value(self, v, k): x = self.values.get((v, k)); return self.stored(v, k) if x is None else x

    def element(self, v, address):
        """element of a memory, after the writes already done"""
        g, s = self.g, self.net.shape(v); a = g.value(address)
        r = g.const(0, s.width) if self.first or a is not None and a >= s.words() else g.make("memr", s.width, (address,), (v,))
        return after(g, r, address, self.logs.get(v, ()))

    # ---------- wires
    def resolve(self, node):
        """the same value written only with leaves"""
        g, done = self.g, self.done
        stack = [node]
        while stack:
            i = stack[-1]
            if i in done: stack.pop(); continue
            op, w, args, numbers = g.nodes[i]
            if op in ("ref", "keep"):
                nexts = self.sources(i)
                if isinstance(nexts, int): done[i] = nexts; self.open.discard(i); stack.pop(); continue
                missing = [x for x in nexts if x not in done]
                if missing: self.enter(i, stack); stack += missing; continue
                self.found.pop(i, None); done[i] = g.concat([done[x] for x in nexts]); self.open.discard(i); stack.pop(); continue
            if op == "sampled": done[i] = self.sampled(args[0]); stack.pop(); continue
            if op == "mux":   # only the side that is chosen, when that is known
                if args[0] not in done: stack.append(args[0]); continue
                c = g.value(done[args[0]])
                if c is not None:
                    x = args[1] if c else args[2]
                    if x in done: done[i] = done[x]; stack.pop()
                    else: stack.append(x)
                    continue
            elif op in ("and", "or"):
                x = next((done[a] for a in args if a in done and g.value(done[a]) == (0 if op == "and" else (1 << w) - 1)), None)
                if x is not None: done[i] = x; stack.pop(); continue
            missing = [a for a in args if a not in done]
            if missing: stack += missing[-1:] if op in ("and", "or") else missing; continue
            new = [done[a] for a in args]
            if op == "aref":
                r = self.read_array(numbers[0], new[0], w)
                if numbers[0] not in self.net.memories and r not in done:   # the elements are refs again
                    self.enter(i, stack); stack.append(r); continue
                self.open.discard(i); done[i] = done.get(r, r)
            elif op == "memr": done[i] = i   # an element of a memory only comes from nodes that have been resolved already
            elif op in ("divu", "divs"): done[i] = self.net.division(i, new)
            else: done[i] = g.op(op, w, new, numbers) if args else i
            stack.pop()
        return done[node]

    def enter(self, i, stack):
        if i in self.open: raise Loop(self.g.nodes[i][3][0], {self.g.nodes[x][3][0] for x in stack[stack.index(i):] if x in self.open})
        self.open.add(i)

    def sources(self, i):
        """for some bits of a variable: the node, if known at once, or the nodes to put one after the other (highest first)"""
        if i not in self.found: self.found[i] = self.look(i)
        return self.found[i]

    def look(self, i):
        g, net, (op, w, _, (v, low)) = self.g, self.net, self.g.nodes[i]
        if v in net.inputs:
            n = net.inputs[v]
            if net.shape(v).dims: return self.words(v, low, w, lambda k: self.input(f"{n}[{k}]", net.shape(v).width))
            return self.clock[n] if n in self.clock else g.extract(self.input(n, net.shape(v).width), low, w)
        if v in net.memories: return self.words(v, low, w, lambda k: self.element(v, g.const(k, max(k.bit_length(), 1))))
        if v in net.mixed: raise Stop(f"{net.names[v]}: written both on a clock edge and by a combinational process")
        if v in net.registers: return i if op == "keep" and v in net.shared else self.words(v, low, w, lambda k: self.value(v, k))
        cuts = net.cuts(v, low, w)
        if v in net.latches: return self.latch(v, low, w)
        if self.outer and net.rings().get(v) != net.rings().get(self.inside): return self.outer.resolve(i)   # it does not depend on the latch that is being worked out: it is the same for all of them
        return [net.constant_bits(v, a, b - a) if p is None else net.driven(p, v, a, b - a) for a, b, p in reversed(cuts)]

    def words(self, v, low, w, word):
        """bits of a variable, element by element"""
        s, g, out = self.net.shape(v), self.g, []
        for k in range(low // s.width, (low + w - 1) // s.width + 1):
            a, b = max(low, k * s.width), min(low + w, (k + 1) * s.width)
            out.append(g.extract(word(k), a - k * s.width, b - a))
        return g.concat(out[::-1])

    def read_array(self, v, address, w):
        g, s = self.g, self.net.shape(v); a = g.value(address)
        if v in self.net.memories: return self.element(v, address)
        if a is not None: return g.make("ref", w, (), (v, a * s.width)) if a < s.words() else g.const(0, w)
        if s.words() > MAX_REGISTERS and s.words() * s.width > MAX_ARRAY_BITS: raise Stop(f"{self.net.names[v]}: array of {s.words()} x {s.width} bits that cannot be a memory, read with an index that changes")

        def pick(low, bits):
            """the element, where the first bits of its number are known already; None if it cannot be any of these"""
            if every and (first - low) % every >= 1 << bits or some and bisect.bisect_left(some, low) == bisect.bisect_left(some, low + (1 << bits)): return None
            if low >= s.words(): return g.const(0, w)
            if bits == 0: return g.make("ref", w, (), (v, low * s.width))
            up, down = pick(low + (1 << bits - 1), bits - 1), pick(low, bits - 1); return down if up is None else up if down is None else g.mux(g.extract(address, bits - 1, 1), up, down)
        bits = min(g.width(address), (s.words() - 1).bit_length()); every, first = g.steady(address); some = sorted(g.values_of(address) or ())   # one column, or one row, of a table with two dimensions
        r = pick(0, bits); r = g.const(0, w) if r is None else r
        if g.width(address) > bits: r = g.mux(g.true(g.extract(address, bits, g.width(address) - bits)), g.const(0, w), r)
        return r

    # ---------- latches
    def latch(self, v, low, w):
        """bits of a wire that on some path keeps its old value: what its logic gives when its own bits, read inside it, are worth what they were at the moment before"""
        if self.frozen: return self.earlier.latch(v, low, w)
        top = self.outer or self
        if self.inside == v:
            others = {self.g.nodes[x][3][0] for x in self.open} - {v}
            if others: self.net.cycles.add((v, frozenset(others)))
            return self.g.make("held", w, (), (v, low))
        self.net.read_latches.add(v)
        if (v, low, w) not in top.latched:
            x, before = top.logic(v, low, w), top.earlier
            if before and before.logic(v, low, w) == x: top.latched[v, low, w] = before.latch(v, low, w)   # nothing has changed: working it out twice gives the same (Netlist.check_latch)
            else: top.latched[v, low, w] = self.g.filled(x, v, lambda at, n: top.held(v, at, n))
        return top.latched[v, low, w]

    def logic(self, v, low, w):
        """what the logic of a latch gives at this moment; the leaves ("held", v, position) stand for its old bits"""
        if v in self.opening: raise Loop(v)
        self.opening.add(v)
        if v not in self.inner: self.inner[v] = Moment(self.net, self.clock, self.inputs, self.values, self.logs, self.earlier, self.first, v, self, sample=self.sample)
        try: return self.inner[v].resolve(self.net.definition(v, low, w))
        finally: self.opening.discard(v)

    def held(self, v, low, w):
        """what these bits of a latch were worth at the moment before"""
        if (v, low, w) not in self.olds: self.olds[v, low, w] = self.earlier.latch(v, low, w) if self.earlier else self.words(v, low, w, lambda k: self.stored(v, k))
        return self.olds[v, low, w]

    # ---------- registers
    def step(self, fired, kind=None, order=None):
        """the moment after some processes have run together; fired: [(process, node that is 1 when it runs, what is known then, moment that it has seen)] in the order of
        the tree. kind: "=" or "<=" when only the variables written in that way change. order: {variable: {process: place}} for the variables whose writers have another order"""
        net, g, values, logs, forced = self.net, self.g, dict(self.values), dict(self.logs), dict(self.forced); order = order or {}
        shares = {}   # vector -> {(from, width): bits} of the processes that write bits of their own: put together at the end, because a vector rebuilt for each of its bits takes a time that grows with the square
        jobs = [(p, f, memo, seen, v) for p, f, facts, seen in fired for memo in (dict(facts),) for v in p.runner.writes if not kind or kind in p.runner.kinds[v]]
        fired_once = len({id(p) for p, *_ in fired}) == len(fired)
        for p, f, memo, seen, v in sorted(jobs, key=lambda j: order.get(j[4], {}).get(id(j[0]), -1)):
            if v in net.memories: logs[v] = self.joined(logs.get(v, ()), seen.memory_writes(p, v, f, logs.get(v, ())), len(self.logs.get(v, ()))); continue
            if net.divided_up(v) and fired_once:
                s = shares.setdefault(v, {}); x = net.next_value(p, v, 0)
                for low, end in net.joined(p.runner.writes[v]):
                    y = self.keep(seen.resolve(g.extract(x, low, end - low)), values, (None, {})); s[low, end - low] = g.mux(f, g.replace(y, memo) if memo else y, g.extract(self.value(v, 0), low, end - low))
                continue
            kept = set(), {}
            for k in net.elements(p, v):
                x, old = seen.resolve(net.next_value(p, v, k)), values.get((v, k)); old = self.stored(v, k) if old is None else old
                if v in net.shared: x = self.keep(x, values, kept)
                if memo: x = g.replace(x, memo)
                when = forced.get((v, k)) if (v, k) in values else (g.const(0, 1), x)
                forced[v, k] = (g.either(when[0], f), x) if when and when[1] == x and g.value(x) is not None else None
                values[v, k] = g.mux(f, x, old)
        for v, s in shares.items():
            old, at, out = self.value(v, 0), 0, []
            for low, w in sorted(s): out += [g.extract(old, at, low - at)] * (low > at); out.append(s[low, w]); at = low + w
            if at < g.width(old): out.append(g.extract(old, at, g.width(old) - at))
            values[v, 0], forced[v, 0] = g.concat(out[::-1]), None
        return Moment(net, self.clock, self.inputs, values, logs, self, self.first, forced=forced, sample=self.sample)

    def joined(self, log, new, start):
        """the writes of a memory with some more; one at the same address as the one before, in the same step (byte lanes, one process for each), becomes one with it"""
        g, log = self.g, list(log)
        for x in new:
            y = log[-1] if len(log) > start else None
            if y and y.address == x.address: log[-1] = Write(g.either(y.cond, x.cond), x.address, 0, g.mux(x.cond, x.data, y.data))
            else: log.append(x)
        return tuple(log)

    def keep(self, node, values, known):
        """bits that this process leaves alone are worth what the processes before it have left. known: what has been found already for the same `values`; the elements of a table share most of it"""
        g = self.g; seen, memo = known
        for i in g.support(node, seen):
            op, w, _, numbers = g.nodes[i]
            if op == "keep": memo[i] = self.words(numbers[0], numbers[1], w, lambda k: self.stored(numbers[0], k) if (numbers[0], k) not in values else values[numbers[0], k])   # noqa: B023
        return g.replace(node, memo) if memo else node

    def memory_writes(self, p, v, f, before):
        """the writes of a process on a memory, each one on a whole element"""
        g, s, groups, out = self.g, self.net.shape(v), [], []
        for x in p.end.array_later.get(v, ()) or p.end.array_now.get(v, ()):
            if not groups or groups[-1][0] != x.address: groups.append((x.address, []))
            groups[-1][1].append(x)
        for address, writes in groups:
            address, data, on = self.resolve(address), None, g.const(0, 1)
            if any(g.width(x.data) < s.width for x in writes): data = after(g, self.read_memory(v, address), address, (*before, *out))
            for x in writes:
                c, d = self.resolve(x.cond), self.resolve(x.data)
                if g.width(d) < s.width: d = g.insert(data, d, x.low)
                data = d if data is None else g.mux(c, d, data); on = g.either(on, c)
            on = g.both(f, on)
            if g.value(on) != 0: out.append(Write(on, address, 0, data))
        return out

    def read_memory(self, v, address): return self.g.const(0, self.net.shape(v).width) if self.first else self.g.make("memr", self.net.shape(v).width, (address,), (v,))


class Views(Moment):
    """a moment as one process sees it: some of the variables that it reads itself are those of another moment, where the = of the processes that run before it have arrived"""

    def __init__(self, base, views): super().__init__(base.net, base.clock, base.inputs, base.values, base.logs, base.earlier, base.first, forced=base.forced, sample=base.sample); self.base, self.views = base, views

    def of(self, v): return self.views.get(v, self.base)

    def look(self, i): return self.of(self.g.nodes[i][3][0]).resolve(i)

    def element(self, v, address): return self.of(v).element(v, address)
