"""Runs the statements of one process with nodes of the graph in place of numbers. What the process does is exactly what is written in the tree of
Verilator: every operation has its own node there, with the widths and the signs already decided."""
from graph import ones
from tree import Stop, number, place

# operation of Verilator -> operation of FNX-IR, for operands and result that already have the right widths
SAME_WIDTH = {"ADD": "add", "SUB": "sub", "MUL": "mul", "MULS": "mul", "DIV": "divu", "DIVS": "divs", "MODDIV": "modu", "MODDIVS": "mods", "AND": "and", "OR": "or", "XOR": "xor"}
COMPARE = {"EQ": "eq", "NEQ": "ne", "EQCASE": "eq", "NEQCASE": "ne", "GT": "ugt", "GTS": "sgt", "LT": "ult", "LTS": "slt", "GTE": "uge", "GTES": "sge", "LTE": "ule", "LTES": "sle"}
SHIFT = {"SHIFTL": "shl", "SHIFTR": "shru", "SHIFTRS": "shrs", "SHIFTLOVR": "shl", "SHIFTROVR": "shru", "SHIFTRSOVR": "shrs"}
SILENT = {"COMMENT", "DISPLAY", "FINISH", "STOP", "FFLUSH", "DUMPCTL", "FCLOSE", "COVERINC", "COVERTOGGLE", "SYSIGNORE", "STMTPRAGMA", "PRAGMA", "TYPEDEF", "VAR", "PRINTTIMESCALE", "TIMEFORMAT", "MONITOROFF", "STACKTRACET"}   # they never write a variable
MAX_STEPS = 400_000
MAX_DEPTH = 100     # functions inside functions
MAX_WHOLE = 1 << 12   # elements of an array that is written or read all at once


class Write:
    """one assignment to an element of an array: if `cond`, bits low.. of the element at `address` become `data`"""
    __slots__ = ("cond", "address", "low", "data")

    def __init__(self, cond, address, low, data): self.cond, self.address, self.low, self.data = cond, address, low, data


class Log:
    """writes one after the other. Adding one gives a new Log, but the list behind is the same one: a loop over a whole memory costs a step for each element"""
    __slots__ = ("items", "size")

    def __init__(self, items=(), size=None): self.items = items if isinstance(items, list) else list(items); self.size = len(self.items) if size is None else size

    def add(self, x):
        if len(self.items) != self.size: return Log([*self.items[:self.size], x])   # somebody else has already gone on from here
        self.items.append(x); return Log(self.items, self.size + 1)

    def __add__(self, other): return Log([*self, *other])

    def __len__(self): return self.size

    def __iter__(self): return iter(self.items[:self.size])

    def __getitem__(self, k): return self.items[:self.size][k] if isinstance(k, slice) else self.items[k]


NOTHING = Log([], 0)


class State:
    """what the process has written so far on one path"""

    def __init__(self, path):
        self.path = path              # node: 1 when the process is on this path
        self.now, self.later = {}, {}   # variable -> value after `=` and after `<=`
        self.array_now, self.array_later = {}, {}   # array -> Log of Write

    def copy(self, path):
        s = State(path); s.now, s.later, s.array_now, s.array_later = dict(self.now), dict(self.later), dict(self.array_now), dict(self.array_later); return s


class Runner:
    def __init__(self, tree, graph, junk=False):
        """junk: the bits that have no value of their own in the C++ of Verilator become leaves, so that the bench can tell which results depend on them. They are:
        - bits read past the end of a vector at a position that changes (x for the standard, 0 here; Verilator reads what lies beyond, or shifts by more than the C++ allows);
        - a value of 32 bits shifted left by 32 or more for a wider result (undefined in C++, 0 here);
        - `~(a != b) >> n` and `-(a != b) < c` on 32 bits, where Verilator 5.054 is wrong: in its C++ such a value is an `int`, and when it is negative ones come in from
          the left and it is less than zero (the standard wants a number without sign, as here)"""
        self.junk = junk
        self.tree, self.g, self.exits, self.steps = tree, graph, {}, 0
        self.writes = {}      # variable -> set of (low, width) that some path may write, in bits from the start of the variable
        self.kinds = {}       # variable -> set of "=" and "<="
        self.reads = set()    # variables that were read before being written here
        self.partial = set()  # arrays with an element read and written again to change only some bits
        self.unordered = set()   # arrays written with <= all at once, or in a loop: Verilator commits these writes in the order its processes run
        self.conditional, self.covered, self.samples = 0, {}, False   # samples: it has a $sampled (also $past, $rose, $fell, $stable, $changed)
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
        if v is None and len(log) >= s.words():
            values, log = self.all_written(log, state.path, s)
            if values: return after(g, self.choose(values, address), address, log)
        out = g.const(0, s.width) if isinstance(var, Local) else self.ref(var, v * s.width, s.width) if v is not None and v < s.words() else g.make("aref", s.width, (address,), (var,))
        return after(g, out, address, log)

    def all_written(self, log, path, shape):
        """(value of every element, writes that come after) if on this path every element of the array has been written: what it was worth before does not count any more"""
        key = id(log.items), len(log), path
        if key not in self.covered:
            g, last, k = self.g, {}, len(log)
            while k and len(last) < shape.words():
                k -= 1; x = log[k]; a = g.value(x.address)
                if a is not None and a not in last and x.low == 0 and g.width(x.data) == shape.width and self.surely(x.cond, path): last[a] = k
            whole = len(last) == shape.words(); end = max(last.values(), default=0) + 1; together = whole and end - k == shape.words()
            self.covered[key] = log, ([log[last[a]].data for a in range(shape.words())], log[end if together else k:]) if whole else (None, log)   # the log is kept, so that its id stays its own
        return self.covered[key][1]

    def surely(self, cond, path):
        """cond is one of the conditions that make up the path"""
        g, stack = self.g, [path]
        while stack:
            i = stack.pop()
            if i == cond: return True
            if g.nodes[i][0] == "and": stack += g.nodes[i][2]
        return g.value(cond) == 1

    def choose(self, values, address):
        """the value at an address that changes; 0 past the end"""
        g = self.g; bits = min(g.width(address), (len(values) - 1).bit_length()); zero = g.const(0, g.width(values[0]))

        def pick(low, bits):
            if low >= len(values): return zero
            return g.mux(g.extract(address, bits - 1, 1), pick(low + (1 << bits - 1), bits - 1), pick(low, bits - 1)) if bits else values[low]
        r = pick(0, bits)
        return g.mux(g.true(g.extract(address, bits, g.width(address) - bits)), zero, r) if g.width(address) > bits else r

    # ---------- expressions
    def width(self, n):
        s = self.tree.shape(n.get("dtypep"))
        if s is None or s.dims: raise Stop(f"{place(n)}: {n['type']} with a type that is not a vector")
        return s.width

    def expr(self, n, st):
        t, g = n["type"], self.g
        if t == "CONST":
            v = {"'0": 0, "'1": -1}.get(n["name"], number(n))
            if v is None: raise Stop(f"{place(n)}: constant {n.get('name')} is not a number of two values")
            return g.const(v, self.width(n))
        if t == "VARREF": return self.read(n, st)
        if t in SAME_WIDTH:
            a, b, w = self.expr(n["lhsp"][0], st), self.expr(n["rhsp"][0], st), self.width(n)
            self.check(n, w, a, b)
            if t not in ("DIV", "DIVS"): return g.op(SAME_WIDTH[t], w, [a, b])
            return (g.make if g.value(a) == g.value(b) == 0 else g.op)(SAME_WIDTH[t], w, [a, b], (n["loc"],))   # with its place: Verilator may make 1 of 0 / 0, Netlist.division decides
        if t in COMPARE:
            a, b = self.expr(n["lhsp"][0], st), self.expr(n["rhsp"][0], st)
            if g.width(a) != g.width(b): raise Stop(f"{place(n)}: {t} between {g.width(a)} and {g.width(b)} bits")
            r = g.op(COMPARE[t], 1, [a, b])
            if self.junk and t in ("GT", "LT", "GTE", "LTE") and g.width(a) == 32 and is_int(n["lhsp"][0], self) and is_int(n["rhsp"][0], self): r = g.mux(g.op("xor", 1, [g.extract(a, 31, 1), g.extract(b, 31, 1)]), self.unknown(1), r)
            return self.out(n, r)
        if t in SHIFT:
            a, b, w = self.expr(n["lhsp"][0], st), self.expr(n["rhsp"][0], st), self.width(n)
            left = n["lhsp"][0]; bits = int(left["name"].split("'")[0]) if left["type"] == "CONST" else g.width(a)   # the constant 32'h1 may stand for one of 40 bits
            if t == "SHIFTL" and g.width(a) < w: a = g.extend(a, w)
            self.check(n, w, a)
            r = g.op(SHIFT[t], w, [a, b])
            if self.junk and t == "SHIFTL" and bits <= 32 < w and g.width(b) > 5: r = g.mux(g.op("uge", 1, [b, g.const(32, g.width(b))]), self.unknown(w), r)
            if self.junk and t == "SHIFTR" and w == 32 and is_int(left, self):
                high = g.op("and", w, [g.op("repl", w, [g.extract(a, w - 1, 1)]), g.invert(g.op("shru", w, [g.const(ones(w), w), b]))]); r = g.op("or", w, [r, g.op("and", w, [high, self.unknown(w)])])
            return r
        if t == "SEL": return self.select(n, st)
        if t == "ARRAYSEL":
            inside = n
            while inside["type"] == "ARRAYSEL": inside = inside["fromp"][0]
            var, address = self.array(n, st)
            if inside["type"] != "SAMPLED": return self.element(st, var, address)
            if g.support(address, sampled=False): raise Stop(f"{place(n)}: element of a $sampled array at a position that is not sampled")
            self.samples = True; x = self.element(State(g.const(1, 1)), var, g.plain(address)); return x if g.value(x) is not None else g.make("sampled", g.width(x), (x,))
        if t in ("EXTEND", "EXTENDS"):
            a, w = self.expr(n["lhsp"][0], st), self.width(n)
            if g.width(a) > w: raise Stop(f"{place(n)}: extension from {g.width(a)} to {w} bits")
            return g.extend(a, w, t == "EXTENDS")
        if t == "NOT": return self.same(n, g.invert(self.expr(n["lhsp"][0], st)))
        if t == "NEGATE": a = self.expr(n["lhsp"][0], st); return self.same(n, g.op("sub", g.width(a), [g.const(0, g.width(a)), a]))
        if t == "LOGNOT": return self.out(n, g.invert(self.bool(n["lhsp"][0], st)))
        if t in ("LOGAND", "LOGOR", "LOGIF", "LOGEQ"):
            a = self.bool(n["lhsp"][0], st)
            with Conditional(self): b = self.bool(n["rhsp"][0], st)
            return self.out(n, g.both(a, b) if t == "LOGAND" else g.either(a, b) if t == "LOGOR" else g.either(g.invert(a), b) if t == "LOGIF" else g.op("eq", 1, [a, b]))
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
            with Conditional(self): a, b = self.expr(n["thenp"][0], st), self.expr(n["elsep"][0], st)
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
        if t in ("POW", "POWSU", "POWUS", "POWSS"): return self.power(n, st)
        if t in ("STREAML", "STREAMR"):
            a, k, w = self.expr(n["lhsp"][0], st), g.value(self.expr(n["rhsp"][0], st)), self.width(n)
            self.check(n, w, a)
            if t == "STREAMR": return a
            if not k: raise Stop(f"{place(n)}: {{<<}} with a size that is not a positive constant")
            return g.concat([g.extract(a, low, min(k, w - low)) for low in range(0, w, k)])
        if t == "EXPRSTMT":
            before = set(st.now)
            if self.block(n["stmtsp"], st) is not st: raise Stop(f"{place(n)}: jump inside an expression")
            if self.conditional and any(not self.tree.variables[v][0].split(".")[-1].startswith("__V") for v in set(st.now) - before): raise Stop(f"{place(n)}: assignment in a part of an expression that may not be computed")
            return self.expr(n["resultp"][0], st)
        if t == "SAMPLED":   # the value when Verilator began this evaluation: Moment.sampled
            self.samples = True; x = self.expr(n["exprp"][0], State(g.const(1, 1))); return x if g.value(x) is not None else g.make("sampled", g.width(x), (x,))
        if t == "MATCHMASKED": return self.first_match(n, st)
        if t == "CRESET": return g.const(0, self.width(n))   # --x-initial 0
        raise Stop(f"{place(n)}: {t} is not supported")

    def unknown(self, w): self.g.unknown += 1; return self.g.make("junk", w, (), (self.g.unknown,))

    def bool(self, n, st): return self.g.true(self.expr(n, st))

    def out(self, n, bit): return self.g.extend(bit, self.width(n))

    def check(self, n, w, *nodes):
        for x in nodes:
            if self.g.width(x) != w: raise Stop(f"{place(n)}: {n['type']} on {w} bits with an operand of {self.g.width(x)}")

    def same(self, n, x): self.check(n, self.width(n), x); return x

    def read(self, n, st):
        var = self.variable(n); name, v = self.tree.variables.get(var, (n["name"], {})); s = self.shape(var)
        if s.dims: raise Stop(f"{place(n)}: whole array {name} used as a value")
        if v.get("valuep") and v.get("isParam"): return self.expr(v["valuep"][0], st)
        if var not in st.now: self.reads.add(var)
        return self.value(st, var)

    def array(self, n, st):
        """(variable, address of the element) of an ARRAYSEL, whatever the number of dimensions"""
        g, index = self.g, []
        while n["type"] == "ARRAYSEL": index.append(self.expr(n["bitp"][0], st)); n = n["fromp"][0]
        if n["type"] == "SAMPLED": n = n["exprp"][0]
        if n["type"] != "VARREF": raise Stop(f"{place(n)}: element of a {n['type']}")
        var = self.variable(n); s = self.shape(var); index = index[::-1]
        if len(index) != len(s.dims): raise Stop(f"{place(n)}: {n['name']} used with {len(index)} indexes of {len(s.dims)}")
        self.reads.add(var)
        if len(index) == 1: return var, self.shorter(index[0], s.dims[0])
        w = s.words().bit_length() + 1; address = g.const(0, w)
        for i, d in zip(index, s.dims): address = g.op("add", w, [g.op("mul", w, [address, g.const(d, w)]), g.fit(self.shorter(i, d), w)])
        return var, address

    def shorter(self, i, size):
        """an index without the zeros that a wider type puts in front"""
        op, w, args, numbers = self.g.nodes[i]
        if op == "const": return self.g.const(numbers[0], max(numbers[0], size).bit_length())
        if op == "concat" and self.g.value(args[0]) == 0: return self.g.extract(i, 0, w - self.g.width(args[0]))
        return i

    def select(self, n, st):
        g, a, w = self.g, self.expr(n["fromp"][0], st), n.get("widthConst") or self.width(n)
        low = self.expr(n["lsbp"][0], st)
        if g.value(low) is not None: return g.extract(a, g.value(low), w)
        wa = g.width(a); wide = g.concat([self.unknown(w), a]) if self.junk else g.fit(a, max(w, wa))
        return g.extract(g.op("shru", g.width(wide), [wide, low]), 0, w)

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
        if self.steps > MAX_STEPS: raise Stop(f"{place(n)}: too many steps, or a loop whose number of rounds is not constant")
        if t in ("ASSIGN", "ASSIGNW", "ASSIGNDLY"):
            s = self.tree.shape(n["lhsp"][0].get("dtypep"))
            if s and s.dims: self.assign_whole(n["lhsp"][0], self.whole(n["rhsp"][0], st), st, t == "ASSIGNDLY"); return st
            self.assign(n["lhsp"][0], self.expr(n["rhsp"][0], st), st, t == "ASSIGNDLY")
            return st
        if t == "IF":
            c = self.bool(n["condp"][0], st)
            if self.frames and g.value(c) is None and g.never(g.both(st.path, c)): c = g.const(0, 1)   # where a function that calls itself ends
            if g.value(c) is not None: return self.block(n.get("thensp" if g.value(c) else "elsesp", []), st)
            path = st.path
            a = self.block(n.get("thensp", []), st.copy(g.both(path, c)))
            b = self.block(n.get("elsesp", []), st.copy(g.both(path, g.invert(c))))
            if a is None or b is None: return a or b
            whole = a.path == g.both(path, c) and b.path == g.both(path, g.invert(c))   # nobody has jumped away
            return self.merge(c, a, b, path if whole else g.either(a.path, b.path))
        if t in SILENT: return st
        if t in ("BEGIN", "GENBLOCK"): return self.block(n.get("stmtsp", []), st)
        if t == "JUMPBLOCK": return self.leave(self.label(n["addr"]), st.path, lambda: self.block(n["stmtsp"], st))
        if t == "JUMPGO": self.exits[self.label(n["blockp"])].append(st); return None
        if t == "LOOP":
            def rounds():
                s = st
                while s is not None: s = self.block(n["stmtsp"], s)
            self.loops = getattr(self, "loops", []) + [self.label(n["addr"])]
            r = self.leave(self.loops[-1], st.path, rounds); self.loops = self.loops[:-1]
            return r
        if t == "LOOPTEST":
            c = self.bool(n["condp"][0], st); v = g.value(c)
            if v: return st
            if v == 0: self.exits[self.loops[-1]].append(st); return None
            self.exits[self.loops[-1]].append(st.copy(g.both(st.path, g.invert(c))))
            st.path = g.both(st.path, c); return st
        if t == "STMTEXPR" and n["exprp"][0]["type"] == "CCALL": return self.call(n["exprp"][0], st)
        if t == "STMTEXPR": self.expr(n["exprp"][0], st); return st
        raise Stop(f"{place(n)}: {t} is not supported")

    def call(self, n, st):
        """a function that stays a function in the C++ (it calls itself, or the source asks for it): its arguments and variables get a new name at every call"""
        f = self.tree.at[n["funcp"]]; given, taken = n.get("argsp", []), f.get("argsp", [])
        if f["type"] != "CFUNC" or len(given) != len(taken): raise Stop(f"{place(n)}: call of a function that is not in the circuit")
        if len(self.frames) >= MAX_DEPTH: raise Stop(f"{place(n)}: functions inside functions without a constant end")
        self.calls += 1; frame = {}
        for x in (*taken, *f.get("varsp", []), *local_variables(f.get("stmtsp", []))): frame[x["addr"]] = Local(f"{x['name']}@{self.calls}", x["dtypep"])
        for x, a in zip(taken, given):
            v = frame[x["addr"]]
            if self.shape(v).dims: raise Stop(f"{place(n)}: array given to a function")
            if x.get("direction") in ("INPUT", "INOUT", "REF", "CONSTREF"): st.now[v] = g_fit(self.g, self.expr(a, st), self.shape(v).width, n)
        self.frames.append(frame); st = self.block(f.get("stmtsp", []), st); inside = self.frames.pop()
        if st is None: raise Stop(f"{place(n)}: jump out of a function")
        for x, a in zip(taken, given):
            if x.get("direction") in ("OUTPUT", "INOUT", "REF"): self.assign(a, self.value(st, inside[x["addr"]]), st, False)
        for v in inside.values(): st.now.pop(v, None); st.array_now.pop(v, None); self.writes.pop(v, None); self.kinds.pop(v, None)
        return st

    # ---------- whole arrays
    def whole(self, n, st):
        """value of an expression that is an array: the list of its elements"""
        t, g, s = n["type"], self.g, self.tree.shape(n.get("dtypep"))
        if s is None or not s.dims or s.words() > MAX_WHOLE: raise Stop(f"{place(n)}: whole array {n.get('name', t)} used as a value")
        if t == "CRESET": return [g.const(0, s.width)] * s.words()   # --x-initial 0
        if t == "SAMPLED": self.samples = True; return [x if g.value(x) is not None else g.make("sampled", s.width, (x,)) for x in self.whole(n["exprp"][0], State(g.const(1, 1)))]
        if t in ("VARREF", "ARRAYSEL"): var, places = self.places(n, st); return [self.element(st, var, a) for a in places]
        if t == "COND":
            c = self.bool(n["condp"][0], st)
            if g.value(c) is not None: return self.whole(n["thenp" if g.value(c) else "elsep"][0], st)
            with Conditional(self): return [g.mux(c, a, b) for a, b in zip(self.whole(n["thenp"][0], st), self.whole(n["elsep"][0], st))]
        if t in ("CONSARRAY", "INITARRAY"):
            size = s.words() // s.dims[0]; out, rest = [], (n.get("defaultp") or [None])[0]; given = {x.get("index", 0): x["valuep"][0] for x in n.get("itemsp", n.get("initsp", []))}
            for k in range(s.dims[0]):
                x = given.get(k, rest)
                if x is None: raise Stop(f"{place(n)}: array with an element that has no value")
                out += [self.expr(x, st)] if size == 1 and not self.tree.shape(x["dtypep"]).dims else self.whole(x, st)
            return out
        raise Stop(f"{place(n)}: array made by a {t}")

    def places(self, n, st):
        """(variable, address of every element) of a whole array, or of a part of an array with more dimensions"""
        g, index, words = self.g, [], self.tree.shape(n["dtypep"]).words()
        while n["type"] == "ARRAYSEL": index.append(self.expr(n["bitp"][0], st)); n = n["fromp"][0]
        if n["type"] != "VARREF": raise Stop(f"{place(n)}: part of a {n['type']}")
        var = self.variable(n); s = self.shape(var); w = s.words().bit_length() + 1; address = g.const(0, w); self.reads.add(var)
        for i, d in zip(index[::-1], s.dims): address = g.op("add", w, [g.op("mul", w, [address, g.const(d, w)]), g.fit(self.shorter(i, d), w)])
        first = g.op("mul", w, [address, g.const(words, w)])
        if index and g.value(first) is None and any(1 << g.width(self.shorter(i, d)) > d for i, d in zip(index[::-1], s.dims)): raise Stop(f"{place(n)}: part of an array at a position that may be past the end")
        return var, [g.op("add", w, [first, g.const(k, w)]) for k in range(words)]

    def assign_whole(self, n, values, st, later):
        if n["type"] not in ("VARREF", "ARRAYSEL"): raise Stop(f"{place(n)}: whole array written through a {n['type']}")
        g, (var, places) = self.g, self.places(n, st); s = self.shape(var)
        if len(values) != len(places) or any(g.width(x) != s.width for x in values): raise Stop(f"{place(n)}: arrays of different shapes")
        log = st.array_later if later else st.array_now
        if later: self.unordered.add(var)
        for a, x in zip(places, values):
            self.note(var, *((g.value(a) * s.width, s.width) if g.value(a) is not None else (0, s.width * s.words())), later)
            log[var] = log.get(var, NOTHING).add(Write(st.path, a, 0, x))

    def label(self, addr): return len(self.frames), addr   # a function may be running more than once

    def leave(self, label, path, run):
        """runs a block that some paths leave before the end, then joins them all"""
        outer = sum(map(len, self.exits.values())); self.exits[label] = []
        last = run(); ends = self.exits.pop(label) + ([last] if last else [])
        if not ends: return None
        if sum(map(len, self.exits.values())) != outer:
            path = ends[0].path
            for e in ends[1:]: path = self.g.either(path, e.path)
        out = ends[-1]
        for e in reversed(ends[:-1]): out = self.merge(e.path, e, out, path)
        out.path = path
        return out

    def merge(self, c, a, b, path):
        """one state for two paths: a if c, otherwise b"""
        s, g = State(path), self.g
        for name in ("now", "later"):
            x, y, z = getattr(a, name), getattr(b, name), getattr(s, name)
            for v in {**x, **y}:
                if isinstance(v, Local) and not (v in x and v in y): continue   # it has no value here: reading it stops the translation
                old = None if v in x and v in y else self.before(v, name == "later")
                z[v] = g.mux(c, x.get(v, old), y.get(v, old))
        for name in ("array_now", "array_later"):
            x, y, z = getattr(a, name), getattr(b, name), getattr(s, name)
            for v in {**x, **y}:
                p, q = x.get(v, NOTHING), y.get(v, NOTHING); k = 0
                while k < min(len(p), len(q)) and p[k] is q[k]: k += 1
                z[v] = p + q[k:] if k < len(q) else p   # the paths exclude each other, so the order between the two tails does not matter
        return s

    def note(self, var, low, w, later): self.writes.setdefault(var, set()).add((low, w)); self.kinds.setdefault(var, set()).add("<=" if later else "=")

    def assign(self, n, value, st, later):
        t, g = n["type"], self.g
        if t == "CONCAT":
            w = self.width(n["rhsp"][0])
            self.assign(n["lhsp"][0], g.extract(value, w, g.width(value) - w), st, later); self.assign(n["rhsp"][0], g.extract(value, 0, w), st, later); return
        low, w, chain = g.const(0, 1), g.width(value), []
        while t == "SEL": chain.append((self.expr(n["lsbp"][0], st), self.width(n["fromp"][0]))); n = n["fromp"][0]; t = n["type"]
        if t == "VARREF":
            var = self.variable(n); s = self.shape(var)
            if s.dims: raise Stop(f"{place(n)}: whole array {n['name']} written at once")
            old = (st.later if later else st.now).get(var)
            if old is None: old = self.before(var, later) if chain or not isinstance(var, Local) else value
            new, low, known = self.place_bits(old, value, chain)
            if not chain and w > s.width: raise Stop(f"{place(n)}: {w} bits written on {s.width}")
            if not chain and w < s.width: new, w = g.extend(new, s.width), s.width   # Verilator leaves it so for {<<{x}} = narrower
            if low < s.width: self.note(var, *((low, min(w, s.width - low)) if known else (0, s.width)), later)
            (st.later if later else st.now)[var] = new
        elif t == "ARRAYSEL":
            var, address = self.array(n, st); s = self.shape(var); v = g.value(address)
            if v is not None and v >= s.words(): return
            self.note(var, *((v * s.width, s.width) if v is not None else (0, s.width * s.words())), later)
            log = st.array_later if later else st.array_now
            if later and getattr(self, "loops", None): self.unordered.add(var)
            if chain and any(g.value(p) is None for p, _ in chain):   # a position that is not constant: the whole element is written
                self.partial.add(var)
                old = after(g, self.element(st, var, address), address, st.array_later.get(var, ())) if later else self.element(st, var, address)
                value, position = self.place_bits(old, value, chain)[0], 0
            else: position = sum(g.value(p) for p, _ in chain)
            if position < s.width: log[var] = log.get(var, NOTHING).add(Write(st.path, address, position, g.extract(value, 0, min(w if position else g.width(value), s.width - position))))
        else: raise Stop(f"{place(n)}: assignment to a {t}")

    def place_bits(self, old, value, chain):
        """old with value written where the chain of SEL (from the inside out) says; (node, low, True if low is known)"""
        g = self.g
        if not chain: return value, 0, True
        position, known = g.value(chain[-1][0]), len(chain) == 1
        if len(chain) == 1:
            low = chain[0][0]
            return g.insert_at(old, value, low), g.value(low) or 0, g.value(low) is not None
        low, size = chain[-1][0], None
        inner = g.extract(g.op("shru", g.width(old), [old, low]), 0, chain[-2][1]) if position is None else g.extract(old, position, chain[-2][1])
        new, at, fixed = self.place_bits(inner, value, chain[:-1])
        return g.insert_at(old, new, low), (position or 0) + at, position is not None and fixed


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
    a plain variable has a cast, these do not)"""
    t, side = n["type"], lambda k: is_int(n[k][0], runner)
    if t in COMPARE or t in ("REDOR", "REDAND", "LOGNOT", "LOGAND", "LOGOR", "LOGIF", "LOGEQ"): return True
    if t == "ARRAYSEL": return runner.width(n) <= 16
    if t in ("EXTEND", "NOT", "NEGATE", "SHIFTR"): return side("lhsp")
    if t in ("AND", "OR", "XOR", "ADD", "SUB", "MUL"): return side("lhsp") and side("rhsp")
    return t == "COND" and side("thenp") and side("elsep")


def g_fit(g, a, w, n):
    if g.width(a) != w: raise Stop(f"{place(n)}: argument of {g.width(a)} bits for one of {w}")
    return a


class Conditional:
    """inside: an expression that is computed only on some paths"""

    def __init__(self, runner): self.r = runner

    def __enter__(self): self.r.conditional += 1

    def __exit__(self, *_): self.r.conditional -= 1


def after(g, value, address, log):
    """the element at `address`, worth `value` before, after the writes in log"""
    for x in log:
        w = max(g.width(address), g.width(x.address))
        hit = g.both(x.cond, g.op("eq", 1, [g.extend(address, w), g.extend(x.address, w)]))
        value = g.mux(hit, g.insert(value, x.data, x.low), value)
    return value
