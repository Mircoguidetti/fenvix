"""From the processes of Verilator's tree to one FNX-IR circuit (version 2: one domain for every clock and edge).

Every variable is one of these: an input, a register (written by a process that starts on a clock edge), a wire (written by combinational processes),
or a constant (written only by `initial`). What a process writes on a wire is looked for only when somebody reads those bits, so a circuit is stopped only for
what it really uses, and a loop is a loop only if a bit really depends on itself."""
import os
import random
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "..", "n5-clock", "fnxir2"))
import fnx2  # noqa: E402
from execute import Runner, State, after  # noqa: E402
from graph import Graph  # noqa: E402
from ops import OPS  # noqa: E402
from tree import Stop, number, place  # noqa: E402

MAX_ARRAY_BITS = 1 << 16   # above this an array is never turned into single registers
SAMPLES = 16                # values tried to tell two nodes apart
MAX_PORTS = 4              # above this an array of registers is not a memory


class Process:
    def __init__(self, node, senses): self.node, self.senses, self.end, self.runner = node, senses, None, None


class Netlist:
    def __init__(self, tree, clocks, fate=None, other=False):
        """fate: function that says what Verilator has made of the divisions, {place: word} (tree.divisions); it is called only if needed.
        other: see Runner.other"""
        self.other = other
        self.tree, self.g, self.clocks, self.fate, self.divisions = tree, Graph(), clocks, fate, {}
        self.edge, self.comb, self.initial = [], [], []
        for a in tree.active: self.sort(a)
        self.names = {v: n for v, (n, _) in tree.variables.items()}
        self.inputs = {v: n for v, (n, d) in tree.variables.items() if d.get("isPrimaryIO") and d.get("direction") == "INPUT"}
        self.outputs = {v: n for v, (n, d) in tree.variables.items() if d.get("isPrimaryIO") and d.get("direction") == "OUTPUT"}
        for v, (n, d) in tree.variables.items():
            if d.get("isPrimaryIO") and v not in self.inputs and v not in self.outputs: raise Stop(f"port {n}: direction {d.get('direction')} is not supported")
        for v, n in self.inputs.items():
            if tree.shape(tree.variables[v][1]["dtypep"]) is None or tree.shape(tree.variables[v][1]["dtypep"]).dims: raise Stop(f"port {n}: its type is not a vector")
        self.done, self.open, self.fine = {}, set(), False
        self.push_memo, self.wires, self.found, self.fates = {}, {}, {}, None
        self.unset = {v for v, (_, d) in tree.variables.items() if d.get("noCReset") or d.get("noReset")}   # Verilator gives them no value before the first write

    # ---------- processes
    def sort(self, active):
        items = next((s for s in active.get("senTreeStorep", []) or active.get("sentreep", []) if isinstance(s, dict)), None)
        if items is None: items = self.tree.at[active["sentreep"]]
        senses = items.get("sensesp", []); kinds = {s["edgeType"] for s in senses}
        for n in active.get("stmtsp", []):
            if n["type"] in ("CFUNC",): continue
            if n["type"] not in ("ALWAYS", "INITIAL", "INITIALSTATIC", "FINAL", "ALWAYSPUBLIC", "INITIALAUTOMATIC"): raise Stop(f"{place(n)}: process {n['type']} is not supported")
            p = Process(n, senses)
            if kinds <= {"FINAL"}: continue
            if kinds <= {"STATIC", "INITIAL"}: self.initial.append(p)
            elif kinds == {"COMBO"}: self.comb.append(p)
            elif kinds <= {"POS", "NEG", "BOTH"}: self.edge.append(p)
            else: raise Stop(f"{place(n)}: a process that starts on {'/'.join(sorted(kinds))} is not supported (sensitivity list without edges that misses a signal)")

    def run(self, p):
        r = p.runner = Runner(self.tree, self.g, self.divisions, self.other)
        end = r.block(p.node.get("stmtsp", []), State(self.g.const(1, 1)))
        if end is None: raise Stop(f"{place(p.node)}: a process that never ends")
        p.end = end
        for v in set(end.now) & set(end.later) | set(end.array_now) & set(end.array_later):
            if r.kinds.get(v) == {"=", "<="}: raise Stop(f"{place(p.node)}: {self.names[v]} is written with both = and <=")
        return p

    # ---------- initial values
    def start(self):
        """value of every variable after the `initial` blocks, which Verilator runs in the order of its tree; the `<=` come after all of them"""
        g, st, late = self.g, State(self.g.const(1, 1)), []
        values, arrays = {}, {}
        for p in self.initial:
            r = p.runner = Runner(self.tree, self.g, self.divisions, self.other); s = State(g.const(1, 1)); s.now, s.array_now = dict(values), dict(arrays)
            s = r.block(p.node.get("stmtsp", []), s)
            if s is None: raise Stop(f"{place(p.node)}: an `initial` that never ends")
            values, arrays = s.now, s.array_now
            late.append((r, s))
        driven = {v for p in self.comb + self.edge for v in self.written(p.node)}
        wires = {v for p in self.comb for v in self.written(p.node)}

        def settle(node, what):
            """a constant: at time 0 a register that no `initial` has written yet is 0 (--x-initial 0)"""
            memo = {}

            def go(i):
                if i in memo: return memo[i]
                op, w, args, numbers = g.nodes[i]
                if op in ("ref", "aref"):
                    v = numbers[0]
                    if v in self.inputs or v in wires: raise Stop(f"{what}: an `initial` that reads {self.names[v]}, which is not a register")
                    r = g.const(0, w) if op == "ref" else self.constant_element(v, go(args[0]), w)
                else: r = self.division(i, [go(a) for a in args]) if op in ("divu", "divs") else g.op(op, w, [go(a) for a in args], numbers) if args else i
                memo[i] = r; return r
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
        for v, x in values.items(): self.init[v] = settle(x, self.names[v])

        def fill(log, v):
            shape = self.shape(v); words = self.init_array.setdefault(v, {})
            for x in log:
                if not settle(x.cond, self.names[v]): continue
                a, d = settle(x.address, self.names[v]), settle(x.data, self.names[v])
                if a < shape.words(): m = (1 << g.width(x.data)) - 1; words[a] = words.get(a, 0) & ~(m << x.low) | d << x.low
        for v, log in arrays.items(): fill(log, v)
        for r, s in late:
            for v, x in s.later.items():
                if v in r.reads: raise Stop(f"{self.names[v]}: read and written with <= in the same `initial`")
                self.init[v] = settle(self.replace_ref(x, v, self.init.get(v, 0)), self.names[v])
            for v, log in s.array_later.items(): fill(log, v)

    def replace_ref(self, node, var, value):
        """bits of `var` inside its own pending value are its value before"""
        g, memo = self.g, {}

        def go(i):
            if i not in memo:
                op, w, args, numbers = g.nodes[i]
                memo[i] = g.const(value >> numbers[1], w) if op == "ref" and numbers[0] == var else g.op(op, w, [go(a) for a in args], numbers) if args and op != "aref" else i
                if i in self.divisions: self.divisions.setdefault(memo[i], set()).update(self.divisions[i])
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
        return self.g.const(self.init_array.get(v, {}).get(a, 0), w)

    def written(self, n, access="WR"):
        """variables that a process may write (or read, with "RD"), without running it"""
        out, stack = set(), [n]
        while stack:
            x = stack.pop()
            if x["type"] == "VARREF" and x.get("access") in (access, "RW") and x.get("varScopep"): out.add(x["varScopep"])
            stack.extend(y for v in x.values() if isinstance(v, list) for y in v if isinstance(y, dict))
        return out

    def shape(self, v):
        s = self.tree.shape(self.tree.variables[v][1]["dtypep"])
        if s is None: raise Stop(f"variable {self.names[v]}: its type is not made of bits (real, string, class, queue, unpacked struct)")
        return s

    # ---------- clocks and resets
    def root(self, node):
        """(input, inverted) of a 1 bit node, or None"""
        inverted = False
        while self.g.nodes[node][0] == "xor" and self.g.value(self.g.nodes[node][2][1]) == 1: inverted, node = not inverted, self.g.nodes[node][2][0]
        return (self.g.nodes[node][3][0], inverted) if self.g.nodes[node][0] == "in" else None

    def triggers(self, p):
        """(domain, reset): the clock edge that starts the process, and None or (input, active level) of its asynchronous reset"""
        key = tuple((s["edgeType"], str(s.get("sensp"))) for s in p.senses)
        if key in self.sensed: return self.sensed[key]
        clocks, resets, first, runner = set(), set(), False, Runner(self.tree, self.g, self.divisions, self.other)
        for s in p.senses:
            if s.get("condp"): raise Stop(f"{place(p.node)}: edge with `iff`")
            raw = runner.expr(s["sensp"][0], State(self.g.const(1, 1))); node = self.resolve(raw)
            before, now = self.compute(raw, {}, lambda i: 0) & 1, self.compute(node, {}, lambda i: 0) & 1   # at the first evaluation the wires go from 0 to their value
            if s["edgeType"] == "POS" and now > before or s["edgeType"] == "NEG" and now < before: first = True
            if self.g.value(node) is not None: continue   # it never changes
            r = self.root(node) if self.g.width(node) == 1 else None
            if r is None: raise Stop(f"{place(p.node)}: the edge is on a signal made inside the circuit (derived clock or internal reset), not on an input")
            if s["edgeType"] == "BOTH": raise Stop(f"{place(p.node)}: process that starts on both edges")
            up = (s["edgeType"] == "POS") != r[1]
            (clocks if r[0] in self.clocks else resets).add((r[0], up))
        if len(clocks) != 1:
            if not clocks and not resets and not first: self.sensed[key] = None; return None   # never runs
            raise Stop(f"{place(p.node)}: process that starts on {len(clocks)} clock edges" + ("" if clocks else f" (is {', '.join(sorted(n for n, _ in resets))} a clock?)"))
        if len(resets) > 1: raise Stop(f"{place(p.node)}: process with more than one asynchronous signal")
        (clock, up), = clocks
        self.sensed[key] = clock + ("" if up else "~"), next(iter(resets), None), first
        return self.sensed[key]

    def find_clocks(self):
        """(clocks, resets): inputs whose edge starts a process. When a process starts on more than one, those that it also reads are its resets"""
        clocks, resets = set(), set()
        self.prepare(); self.sensing = True
        for p in self.edge:
            runner, roots = Runner(self.tree, self.g, self.divisions, self.other), []
            for s in p.senses:
                try: node = self.resolve(runner.expr(s["sensp"][0], State(self.g.const(1, 1))))
                except (Stop, Loop): continue
                r = self.root(node) if self.g.width(node) == 1 else None
                if r and r[0] not in roots: roots.append(r[0])
            if len(roots) < 2: clocks |= set(roots); continue
            read = set()
            for v in self.written(p.node, "RD"):
                try: r = self.root(self.resolve(self.g.make("ref", 1, (), (v, 0)))) if self.tree.shape(self.tree.variables[v][1]["dtypep"]).width == 1 else None
                except (Stop, Loop, AttributeError): continue
                if r: read.add(r[0])
            data = [n for n in roots if n in read]; data = data if len(data) < len(roots) else data[1:]
            resets |= set(data); clocks |= {n for n in roots if n not in data}
        self.done, self.open, self.found = {}, set(), {}
        return clocks, resets - clocks

    # ---------- wires
    def resolve(self, node):
        """the same value written only with inputs, registers and constants"""
        g, done = self.g, self.done
        stack = [node]
        while stack:
            i = stack[-1]
            if i in done: stack.pop(); continue
            op, w, args, numbers = g.nodes[i]
            if op == "ref":
                nexts = self.sources(i)
                if isinstance(nexts, int): done[i] = nexts; self.open.discard(i); stack.pop(); continue
                missing = [x for x in nexts if x not in done]
                if missing:
                    if i in self.open: raise Loop(self.names[numbers[0]])
                    self.open.add(i); stack += missing; continue
                self.found.pop(i, None); done[i] = g.concat([done[x] for x in nexts]); self.open.discard(i); stack.pop(); continue
            missing = [a for a in args if a not in done]
            if missing: stack += missing; continue
            args = [done[a] for a in args]
            if op == "memr": done[i] = g.make(op, w, args, numbers)
            elif op == "aref":
                r = self.read_array(numbers[0], args[0], w)
                if r not in done and g.nodes[r][0] != "memr":
                    # the elements of a wire array are refs again
                    if i in self.open: raise Loop(self.names[numbers[0]])
                    self.open.add(i); stack.append(r); continue
                self.open.discard(i); done[i] = done.get(r, r)
            elif op in ("divu", "divs"): done[i] = self.division(i, args)
            else: done[i] = g.op(op, w, args, numbers) if args else i
            stack.pop()
        return done[node]

    # ---------- divisions
    def division(self, i, args):
        """division i with the operands already resolved. Verilator writes 1 for x / x, also when x may be 0, as soon as its own simplifications make the two
        operands equal: when they always have the same value, only its trees can say whether that has happened"""
        g = self.g; op, w, _, _ = g.nodes[i]
        a, b = args; x, y = g.value(a), g.value(b)
        if x != y and None not in (x, y) or x == y and x or a != b and not self.look_alike(a, b): return g.op(op, w, args)
        if self.fates is None: self.fates = self.fate() if self.fate else {}
        found = {self.fates.get(p, "mixed") for p in self.divisions.get(i, [None])}
        if found == {"one"}: return g.const(1, w)
        if found <= {"kept", "zero"}: return g.op(op, w, args)
        raise Stop("division of a value by itself, which Verilator writes as 1 in some places and not in others")

    def look_alike(self, a, b):
        """False if a and b are different for some values of their leaves"""
        r = random.Random(1)
        for _ in range(SAMPLES):
            memo = {}
            if self.compute(a, memo, lambda i: r.getrandbits(self.g.width(i))) != self.compute(b, memo, lambda i: r.getrandbits(self.g.width(i))): return False
        return True

    def compute(self, node, memo, leaf):
        """value of a node; leaf(node) gives the leaves and the elements of memories"""
        g, stack = self.g, [node]
        while stack:
            i = stack[-1]
            if i in memo: stack.pop(); continue
            op, w, args, numbers = g.nodes[i]
            if op == "const": memo[i] = numbers[0]
            elif not args or op in ("aref", "memr"): memo[i] = leaf(i) & (1 << w) - 1
            else:
                missing = [a for a in args if a not in memo]
                if missing: stack += missing; continue
                memo[i] = OPS[op][2](w, [g.width(a) for a in args], [memo[a] for a in args], list(numbers))
            stack.pop()
        return memo[node]

    def sources(self, i):
        """for some bits of a variable: the node, if known at once, or the nodes to put one after the other (highest first)"""
        if i not in self.found: self.found[i] = self.look(i)
        return self.found[i]

    def look(self, i):
        g, (_, w, _, (v, low)) = self.g, self.g.nodes[i]
        if v in self.inputs:
            n = self.inputs[v]
            if not self.sensing and n in self.clocks: raise Stop(f"clock {n} read as data")
            return g.extract(g.make("in", self.shape(v).width, (), (n,)), low, w)
        if v in self.registers: return self.registers[v](low, w)
        if self.sensing and v in self.clocked: return g.make("clocked", w, (), (v, low))   # a register, whatever will come out of it
        cuts = self.cuts(v, low, w)
        out = []
        for a, b, p in reversed(cuts):
            if p is None: out.append(self.constant_bits(v, a, b - a)); continue
            out.append(self.driven(p, v, a, b - a))
        return out

    def drivers(self, v):
        if v not in self.wires:
            self.wires[v] = []
            for p in self.by_variable.get(v, []):
                if p.end is None: self.run(p)
                for low, w in p.runner.writes.get(v, ()): self.wires[v].append((low, low + w, p))
        return self.wires[v]

    def cuts(self, v, low, w):
        """[(from, to, process or None)] that covers the bits asked"""
        found = [(max(a, low), min(b, low + w), p) for a, b, p in self.drivers(v) if a < low + w and b > low]
        points = sorted({low, low + w, *(x for a, b, _ in found for x in (a, b))}); out = []
        for a, b in zip(points, points[1:]):
            who = {id(p): p for x, y, p in found if x <= a and b <= y}
            if len(who) > 1: raise Stop(f"{self.names[v]}: bits {a} to {b - 1} are driven by {len(who)} processes")
            p = next(iter(who.values()), None)
            if out and out[-1][2] is p: out[-1] = (out[-1][0], b, p)
            else: out.append((a, b, p))
        return out

    def constant_bits(self, v, low, w):
        s = self.shape(v)
        if not s.dims: return self.g.const(self.init.get(v, 0) >> low, w)
        return self.words(v, low, w, lambda k: self.g.const(self.init_array.get(v, {}).get(k, 0), s.width))

    def words(self, v, low, w, word):
        """bits of an array seen as one vector"""
        s, g, out = self.shape(v), self.g, []
        for k in range(low // s.width, (low + w - 1) // s.width + 1):
            a, b = max(low, k * s.width), min(low + w, (k + 1) * s.width)
            out.append(g.extract(word(k), a - k * s.width, b - a))
        return g.concat(out[::-1])

    def driven(self, p, v, low, w):
        """what process p leaves on bits of a wire"""
        g, s = self.g, self.shape(v)
        if p.end.later or p.end.array_later: raise Stop(f"{place(p.node)}: <= in a combinational process")
        if not s.dims:
            x = p.end.now[v]
            return g.push(x, low, w, self.push_memo) if self.fine else g.extract(x, low, w)

        def word(k):
            address = g.const(k, max(k.bit_length(), 1))
            return after(g, g.make("ref", s.width, (), (v, k * s.width)), address, p.end.array_now.get(v, ()))
        return self.words(v, low, w, word)

    def read_array(self, v, address, w):
        g, s = self.g, self.shape(v)
        a = g.value(address)
        if v in self.memories: return g.make("memr", w, (address,), (v,))
        if a is not None: return g.make("ref", w, (), (v, a * s.width)) if a < s.words() else g.const(0, w)
        if s.words() * s.width > MAX_ARRAY_BITS: raise Stop(f"{self.names[v]}: array of {s.words()} x {s.width} bits that cannot be a memory, read with an index that changes")

        def pick(low, bits):
            if low >= s.words(): return g.const(0, w)
            if bits == 0: return g.make("ref", w, (), (v, low * s.width))
            return g.mux(g.extract(address, bits - 1, 1), pick(low + (1 << bits - 1), bits - 1), pick(low, bits - 1))
        bits = min(g.width(address), (s.words() - 1).bit_length())
        r = pick(0, bits)
        if g.width(address) > bits: r = g.mux(g.true(g.extract(address, bits, g.width(address) - bits)), g.const(0, w), r)
        return r

    # ---------- the circuit
    def prepare(self):
        self.sensed, self.registers, self.memories, self.sensing = {}, {}, {}, False
        self.by_variable = {}
        for p in self.comb:
            for v in self.written(p.node): self.by_variable.setdefault(v, []).append(p)
        self.clocked = {v for p in self.edge for v in self.written(p.node)}
        self.start()

    def build(self):
        g = self.g
        self.prepare()
        self.sensing = True
        kept = []
        for p in self.edge:
            t = self.triggers(p)
            if t is not None: p.domain, p.reset, p.first = t; kept.append(p)
        self.sensing = False; self.done, self.open = {}, set()
        self.edge = kept
        for p in self.edge: self.run(p)
        owners = {}
        for p in self.edge:
            for v in p.runner.writes: owners.setdefault(v, []).append(p)
        self.temporary = set()
        self.reset_state, self.low_resets, self.asynchronous = {}, set(), {}
        for v, ps in owners.items():
            if v in self.by_variable: raise Stop(f"{self.names[v]}: written both on a clock edge and by a combinational process")
            blocking = "=" in {k for p in ps for k in p.runner.kinds[v]}
            if len(ps) > 1:
                if blocking: self.temporary.add(v); continue   # like a loop variable shared by many blocks: fine as long as nobody reads it from outside
                seen = {}
                for p in ps:
                    for low, w in p.runner.writes[v]:
                        for (a, b), q in seen.items():
                            if q is not p and a < low + w and b > low: raise Stop(f"{self.names[v]}: the same bits are written by more than one process")
                        seen[low, low + w] = p
        self.owners = owners
        for v in owners:
            if v not in self.temporary: self.registers[v] = self.state_reader(v)
            else: self.registers[v] = self.nobody(v)
        self.find_memories()
        self.check_order()
        return self.write()

    def nobody(self, v):
        def read(low, w): raise Stop(f"{self.names[v]}: written with = by more than one clocked process and read outside of them (the order is not defined)")
        return read

    def state_reader(self, v):
        g, s = self.g, self.shape(v)

        def word(k):
            if v in self.memories: return g.make("memr", s.width, (g.const(k, max(k.bit_length(), 1)),), (v,))
            return self.with_reset(v, k, g.make("state", s.width, (), (v, k)))
        return lambda low, w: self.words(v, low, w, word) if s.dims else g.extract(self.with_reset(v, 0, g.make("state", s.width, (), (v, 0))), low, w)

    def with_reset(self, v, k, node):
        """a register with an asynchronous reset is read as its reset value while the reset arrives (contract of FNX-IR 2)"""
        r = self.reset_state.get((v, k))
        return node if r is None else self.g.mux(r[0], r[1], node)

    def find_memories(self):
        for v, ps in self.owners.items():
            s = self.shape(v)
            if not s.dims or v in self.temporary: continue
            logs = [x for p in ps for x in p.end.array_later.get(v, ()) + p.end.array_now.get(v, ())]
            moving = any(self.g.value(x.address) is None for x in logs)
            big = s.words() * s.width > MAX_ARRAY_BITS
            if (moving or big) and len(ps) == 1 and not any(self.init_array.get(v, {}).values()):
                ports = 0; last = None
                for x in logs: ports += x.address != last; last = x.address
                if ports <= MAX_PORTS: self.memories[v] = ps[0]

    def check_order(self):
        """a variable written with = on a clock edge must not be read by another clocked process: the order of the two is not defined"""
        self.blocking = {v: ps[0] for v, ps in self.owners.items() if v not in self.temporary and "=" in ps[0].runner.kinds[v]}

    def next_value(self, p, v, k):
        """value of register v (element k) after process p, before looking at resets"""
        g, s = self.g, self.shape(v)
        if s.dims:
            address = g.const(k, max(k.bit_length(), 1)); log = p.end.array_later.get(v, ()) or p.end.array_now.get(v, ())
            log = [x for x in log if g.value(x.address) in (None, k)]
            return after(g, g.make("ref", s.width, (), (v, k * s.width)), address, log)
        x = p.end.later.get(v, p.end.now.get(v))
        return x

    def support(self, node, kinds):
        """leaves of some kinds that a resolved node depends on"""
        g, seen, out, stack = self.g, set(), set(), [node]
        while stack:
            i = stack.pop()
            if i in seen: continue
            seen.add(i); op, _, args, numbers = g.nodes[i]
            if op in kinds: out.add((op, *numbers))
            stack += args
        return out

    def given(self, node, name, value, memo):
        """a resolved node when 1-bit input `name` has a value"""
        g, stack = self.g, [node]
        while stack:
            i = stack[-1]
            if i in memo: stack.pop(); continue
            op, w, args, numbers = g.nodes[i]
            if op == "in" and numbers[0] == name: memo[i] = g.const(value, 1); stack.pop(); continue
            missing = [a for a in args if a not in memo]
            if missing: stack += missing; continue
            memo[i] = (g.make(op, w, [memo[a] for a in args], numbers) if op == "memr" else g.op(op, w, [memo[a] for a in args], numbers)) if args else i
            stack.pop()
        return memo[node]

    def write(self):
        g = self.g
        flops, hidden = [], []   # (variable, element, processes); hidden: made by Verilator, kept only if somebody reads them on the next edge
        for v, ps in self.owners.items():
            if v in self.temporary or v in self.memories: continue
            s = self.shape(v)
            if s.dims and s.words() * s.width > MAX_ARRAY_BITS: raise Stop(f"{self.names[v]}: array of {s.words()} x {s.width} bits with too many ways to write it")
            for k in range(s.words()):
                here = [p for p in ps if any(a < (k + 1) * s.width and a + w > k * s.width for a, w in p.runner.writes[v])]
                if s.dims and len(here) > 1: raise Stop(f"{self.names[v]}[{k}]: written by more than one process")
                (flops if self.visible(v) else hidden).append((v, k, here))
        self.sensing = False
        # resets first: every other value reads the registers through them
        raw = {}
        for v, k, ps in flops + hidden:
            for p in ps:
                if p.reset: raw.setdefault((v, k), []).append(p)
        for (v, k), ps in raw.items():
            if len({(p.domain, p.reset, p.first) for p in self.owners[v]}) > 1: raise Stop(f"{self.names[v]}: its bits are written by processes with different clocks or resets")
            name, active = ps[0].reset; node = self.joined(v, k, ps)
            constant = self.under_reset(node, name, int(active), v, k)
            if constant is not None: self.asynchronous[v, k] = name, int(active); self.reset_state[v, k] = (self.reset_event(name, active), g.const(constant, self.shape(v).width))
        self.done, self.found = {}, {}
        nexts = {}

        def next_of(v, k, ps):
            if len({(p.domain, p.reset, p.first) for p in ps}) > 1: raise Stop(f"{self.names[v]}: its bits are written by processes with different clocks or resets")
            nexts[v, k] = self.value_of(self.joined(v, k, ps), ps[0]) if ps else g.make("state", self.shape(v).width, (), (v, k))
        for x in flops: next_of(*x)
        ports = {v: self.ports(v, p) for v, p in self.memories.items()}
        outs = {n: self.value_of(g.make("ref", self.shape(v).width, (), (v, 0)), None) for v, n in self.outputs.items()}
        reached, looked = set(), set()
        while hidden:
            for x in [*nexts.values(), *outs.values(), *(y for ps in ports.values() for port in ps for y in port)]:
                if x not in looked: looked.add(x); reached |= self.support(x, {"state"})
            more = [x for x in hidden if ("state", x[0], x[1]) in reached]
            if not more: break
            hidden = [x for x in hidden if x not in more]; flops += more
            for x in more: next_of(*x)
        self.first_evaluation(nexts, ports, flops)
        return self.emit(nexts, ports, outs, flops)

    def first_value(self, v, k): return self.init_array.get(v, {}).get(k, 0) if self.shape(v).dims else self.init.get(v, 0)

    def first_evaluation(self, nexts, ports, flops):
        """an edge made by a wire that goes from 0 to 1 when the circuit is evaluated for the first time (all the inputs are 0): `wire r = ~rst_n; always
        @(posedge clk or posedge r)` starts already in reset"""
        g, memo = self.g, {}

        def leaf(i):
            op, _, _, numbers = g.nodes[i]
            return self.first_value(*numbers) if op == "state" else 1 if op == "before" else 0
        new = {(v, k): self.compute(nexts[v, k], memo, leaf) for v, k, ps in flops if ps and ps[0].first}
        for v, p in self.memories.items():
            if p.first and any(self.compute(on, memo, leaf) for on, _, _ in ports[v]): raise Stop(f"{self.names[v]}: memory written before the first clock edge")
        for (v, k), x in new.items():
            if self.shape(v).dims: self.init_array.setdefault(v, {})[k] = x
            else: self.init[v] = x

    def visible(self, v): return bool(self.tree.variables[v][1].get("isSigPublic"))

    def joined(self, v, k, ps):
        """next value of a register whose bits may be written by several processes, each one its own bits"""
        g, s = self.g, self.shape(v)
        if len(ps) == 1: return self.next_value(ps[0], v, k)
        out, low = [], 0
        cover = sorted((a, a + w, i) for i, p in enumerate(ps) for a, w in p.runner.writes[v])
        for a, b, i in cover:
            if a > low: out.append(g.make("ref", a - low, (), (v, low)))
            if b > low: out.append(g.extract(self.next_value(ps[i], v, k), max(a, low), b - max(a, low))); low = b
        if low < s.width: out.append(g.make("ref", s.width - low, (), (v, low)))
        return g.concat(out[::-1])

    def value_of(self, node, process):
        """resolves a node read by a clocked process (or by an output), and checks that it does not race with another process"""
        try: r = self.resolve(node)
        except Loop:
            self.done, self.open, self.found, self.fine = {}, set(), {}, True
            try: r = self.resolve(node)
            except Loop as e: raise Stop(f"{e.args[0]}: a loop of logic without a register, or a latch (it keeps its old value on some path)") from None
        if process is not None and self.blocking:
            for x in self.support(r, {"state", "memr"}):
                if x[1] in self.unset: raise Stop(f"{self.names[x[1]]}: read before anything has written it")
                q = self.blocking.get(x[1])
                if q is not None and q is not process: raise Stop(f"{self.names[x[1]]}: written with = by a clocked process and read by another one (the order is not defined)")
        return r

    def under_reset(self, node, name, active, v, k):
        """the constant a register takes while its reset is active; None if the reset leaves it alone"""
        g = self.g; r = self.given(self.value_of(node, None), name, active, {})
        if g.value(r) is not None: return g.value(r)
        if r == g.make("state", g.width(r), (), (v, k)): return None
        raise Stop(f"{self.names[v]}: while the asynchronous reset {name} is active it takes a value that is not constant")

    def reset_event(self, name, active):
        """the reset has arrived with an edge in this tick (contract of FNX-IR 2): for an active-low one it must have been high before"""
        g = self.g; level = g.make("in", 1, (), (name,))
        if active: return level
        self.low_resets.add(name)
        return g.both(g.invert(level), g.invert(g.make("before", 1, (), (name,))))

    def ports(self, v, p):
        """the writes of a memory: [(enable, address, data)], in order"""
        g, s = self.g, self.shape(v)
        log = p.end.array_later.get(v, ()) or p.end.array_now.get(v, ()); groups = []
        for x in log:
            if not groups or groups[-1][0] != x.address: groups.append((x.address, []))
            groups[-1][1].append(x)
        out, before = [], []
        for address, writes in groups:
            data = None
            for x in writes:
                if g.width(x.data) == s.width: data = x.data if data is None else g.mux(x.cond, x.data, data); continue
                if data is None: data = after(g, g.make("aref", s.width, (address,), (v,)), address, before)
                data = g.mux(x.cond, g.insert(data, x.data, x.low), data)
            on = writes[0].cond
            for x in writes[1:]: on = g.either(on, x.cond)
            on, address2, data = (self.value_of(x, p) for x in (on, address, data))
            if p.reset and g.value(self.given(on, p.reset[0], int(p.reset[1]), {})) != 0: raise Stop(f"{self.names[v]}: memory written while an asynchronous reset is active")
            out.append((on, address2, data)); before += writes
        return out

    def emit(self, nexts, ports, outs, flops):
        g, f = self.g, fnx2.Fnx2(); f.nome = self.tree.root.get("resolvedTopModuleName", "top")
        used = {p.domain.rstrip("~") for _, _, ps in flops for p in ps} | {p.domain.rstrip("~") for p in self.memories.values()}
        for n, (period, phase) in self.clocks.items():
            if n in used: f.aggiungi_clock(n, period, phase)
        f.clock = None
        ids, where, taken = {}, {}, set(self.inputs.values())
        for v, n in self.inputs.items():
            if n not in self.clocks: ids[g.make("in", self.shape(v).width, (), (n,))] = f.ingresso(n, self.shape(v).width)
        self.state_ids, self.memory_ids = {}, {}
        for v, k, ps in flops:
            s = self.shape(v); name = self.names[v] + (f"[{k}]" if s.dims else "")
            while name in taken: name += "~2"   # `\\a.b ` and b inside a: the same name for Verilator too
            taken.add(name)
            i = f.registro(name, s.width, self.first_value(v, k), interno=not self.visible(v))
            self.state_ids[v, k] = i; ids[g.make("state", s.width, (), (v, k))] = i
        for v in self.memories: s = self.shape(v); self.memory_ids[v] = f.memoria(self.names[v], s.width, s.words(), self.names[v])
        for n in sorted(self.low_resets): where[n] = ids[g.make("before", 1, (), (n,))] = f.registro(f"{n}~before", 1, 1, interno=True)

        def put(node):
            stack = [node]
            while stack:
                i = stack[-1]
                if i in ids: stack.pop(); continue
                op, w, args, numbers = g.nodes[i]
                missing = [a for a in args if a not in ids]
                if missing: stack += missing; continue
                if op == "memr": ids[i] = f.op("memr", w, [self.memory_ids[numbers[0]], ids[args[0]]])
                elif op in ("in", "state", "ref", "aref", "before"): raise Stop(f"internal: leaf {op} {numbers} without a place")
                else: ids[i] = f.op(op, w, [ids[a] for a in args], numbers)
                stack.pop()
            return ids[node]
        for v, k, ps in flops:
            i = self.state_ids[v, k]
            f.prossimo(i, put(nexts[v, k]))
            f.metti_dominio(i, ps[0].domain if ps else "*")
            if (v, k) in self.reset_state:
                event, value = self.reset_state[v, k]; name, active = ps[0].reset; level = g.make("in", 1, (), (name,))
                f.metti_areset(i, put(level if active else g.invert(level)), put(value), put(event))
        for n, i in where.items(): f.prossimo(i, put(g.invert(g.make("in", 1, (), (n,))))); f.metti_dominio(i, "*")
        for v, p in self.memories.items():
            for on, address, data in ports[v]: f.scrivi_dominio(self.memory_ids[v], put(on), put(address), put(data), p.domain)
        for n, x in outs.items(): f.uscita(n, put(x))
        return f


class Loop(Exception): pass


def clocks_of(tree): return Netlist(tree, {}).find_clocks()


def translate(tree, clocks, fate=None, other=False):
    """FNX-IR 2 of a tree; clocks: {input: (period, phase)}"""
    n = Netlist(tree, clocks, fate, other)
    return n.build(), n
