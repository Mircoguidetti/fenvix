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


class Write:
    """one assignment to an element of an array: if `cond`, bits low.. of the element at `address` become `data`"""
    __slots__ = ("cond", "address", "low", "data")

    def __init__(self, cond, address, low, data): self.cond, self.address, self.low, self.data = cond, address, low, data


class State:
    """what the process has written so far on one path"""

    def __init__(self, path):
        self.path = path              # node: 1 when the process is on this path
        self.now, self.later = {}, {}   # variable -> value after `=` and after `<=`
        self.array_now, self.array_later = {}, {}   # array -> tuple of Write

    def copy(self, path):
        s = State(path); s.now, s.later, s.array_now, s.array_later = dict(self.now), dict(self.later), dict(self.array_now), dict(self.array_later); return s


class Runner:
    def __init__(self, tree, graph, divisions, other=False):
        """other: the operations that have no value of their own in the C++ of Verilator give a different one, so that the bench can tell which results depend on them.
        They are: bits past the end of a vector of more than 64 bits (whatever is there in memory; 0 here), and a value of 32 bits shifted left by 32 or more
        for a wider result (undefined in C++; 0 comes in here)"""
        self.other = other
        self.tree, self.g, self.exits, self.steps, self.divisions = tree, graph, {}, 0, divisions   # divisions: node -> places in the source
        self.writes = {}      # variable -> set of (low, width) that some path may write, in bits from the start of the variable
        self.kinds = {}       # variable -> set of "=" and "<="
        self.reads = set()    # variables that were read before being written here
        self.conditional = 0

    # ---------- variables
    def shape(self, var):
        s = self.tree.shape(self.tree.variables[var][1]["dtypep"])
        if s is None: raise Stop(f"variable {self.tree.variables[var][0]}: its type is not made of bits (real, string, class, queue, unpacked struct)")
        return s

    def ref(self, var, low, w): return self.g.make("ref", w, (), (var, low))

    def value(self, state, var):
        """a plain vector as this process sees it now"""
        v = state.now.get(var)
        return v if v is not None else self.ref(var, 0, self.shape(var).width)

    def element(self, state, var, address):
        """an element of an array as this process sees it now"""
        s, g = self.shape(var), self.g
        v = g.value(address)
        out = self.ref(var, v * s.width, s.width) if v is not None and v < s.words() else g.make("aref", s.width, (address,), (var,))
        return after(g, out, address, state.array_now.get(var, ()))

    # ---------- expressions
    def width(self, n):
        s = self.tree.shape(n.get("dtypep"))
        if s is None or s.dims: raise Stop(f"{place(n)}: {n['type']} with a type that is not a vector")
        return s.width

    def expr(self, n, st):
        t, g = n["type"], self.g
        if t == "CONST":
            v = number(n)
            if v is None: raise Stop(f"{place(n)}: constant {n.get('name')} is not a number of two values")
            return g.const(v, self.width(n))
        if t == "VARREF": return self.read(n, st)
        if t in SAME_WIDTH:
            a, b, w = self.expr(n["lhsp"][0], st), self.expr(n["rhsp"][0], st), self.width(n)
            self.check(n, w, a, b)
            if t not in ("DIV", "DIVS"): return g.op(SAME_WIDTH[t], w, [a, b])
            r = (g.make if g.value(a) == g.value(b) == 0 else g.op)(SAME_WIDTH[t], w, [a, b])   # Verilator may make 1 of 0 / 0: Netlist.division decides
            if g.nodes[r][0] in ("divu", "divs"): self.divisions.setdefault(r, set()).add(n["loc"])
            return r
        if t in COMPARE:
            a, b = self.expr(n["lhsp"][0], st), self.expr(n["rhsp"][0], st)
            if g.width(a) != g.width(b): raise Stop(f"{place(n)}: {t} between {g.width(a)} and {g.width(b)} bits")
            return self.out(n, g.op(COMPARE[t], 1, [a, b]))
        if t in SHIFT:
            a, b, w = self.expr(n["lhsp"][0], st), self.expr(n["rhsp"][0], st), self.width(n)
            if t == "SHIFTL":
                left = n["lhsp"][0]; bits = int(left["name"].split("'")[0]) if left["type"] == "CONST" else g.width(a)   # the constant 32'h1 may stand for one of 40 bits
                if self.other and bits <= 32 < w: b = g.op("and", g.width(b), [b, g.const(31, g.width(b))])
                if g.width(a) < w: a = g.extend(a, w)
            self.check(n, w, a)
            return g.op(SHIFT[t], w, [a, b])
        if t == "SEL": return self.select(n, st)
        if t == "ARRAYSEL":
            var, address = self.array(n, st)
            return self.element(st, var, address)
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
        if t == "SAMPLED": return self.expr(n["exprp"][0], State(g.const(1, 1)))   # the value before this clock edge
        if t == "MATCHMASKED": return self.first_match(n, st)
        if t == "CRESET": return g.const(0, self.width(n))   # --x-initial 0
        raise Stop(f"{place(n)}: {t} is not supported")

    def bool(self, n, st): return self.g.true(self.expr(n, st))

    def out(self, n, bit): return self.g.extend(bit, self.width(n))

    def check(self, n, w, *nodes):
        for x in nodes:
            if self.g.width(x) != w: raise Stop(f"{place(n)}: {n['type']} on {w} bits with an operand of {self.g.width(x)}")

    def same(self, n, x): self.check(n, self.width(n), x); return x

    def read(self, n, st):
        var = n.get("varScopep"); name, v = self.tree.variables.get(var, (n["name"], None))
        if v is None: raise Stop(f"{place(n)}: {name} is not a variable of the circuit")
        s = self.shape(var)
        if s.dims: raise Stop(f"{place(n)}: whole array {name} used as a value")
        if v.get("valuep") and v.get("isParam"): return self.expr(v["valuep"][0], st)
        if var not in st.now: self.reads.add(var)
        return self.value(st, var)

    def array(self, n, st):
        """(variable, address of the element) of an ARRAYSEL, whatever the number of dimensions"""
        g, index = self.g, []
        while n["type"] == "ARRAYSEL": index.append(self.expr(n["bitp"][0], st)); n = n["fromp"][0]
        if n["type"] != "VARREF" or n.get("varScopep") not in self.tree.variables: raise Stop(f"{place(n)}: element of a {n['type']}")
        s = self.shape(n["varScopep"]); index = index[::-1]
        if len(index) != len(s.dims): raise Stop(f"{place(n)}: {n['name']} used with {len(index)} indexes of {len(s.dims)}")
        self.reads.add(n["varScopep"])
        if len(index) == 1: return n["varScopep"], self.shorter(index[0], s.dims[0])
        w = s.words().bit_length() + 1; address = g.const(0, w)
        for i, d in zip(index, s.dims): address = g.op("add", w, [g.op("mul", w, [address, g.const(d, w)]), g.fit(self.shorter(i, d), w)])
        return n["varScopep"], address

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
        wa = g.width(a); wide = g.concat([g.const(ones(w), w), a]) if self.other and wa > 64 else g.fit(a, max(w, wa))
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
            self.assign(n["lhsp"][0], self.expr(n["rhsp"][0], st), st, t == "ASSIGNDLY")
            return st
        if t == "IF":
            c = self.bool(n["condp"][0], st)
            if g.value(c) is not None: return self.block(n.get("thensp" if g.value(c) else "elsesp", []), st)
            path = st.path
            a = self.block(n.get("thensp", []), st.copy(g.both(path, c)))
            b = self.block(n.get("elsesp", []), st.copy(g.both(path, g.invert(c))))
            if a is None or b is None: return a or b
            whole = a.path == g.both(path, c) and b.path == g.both(path, g.invert(c))   # nobody has jumped away
            return self.merge(c, a, b, path if whole else g.either(a.path, b.path))
        if t in SILENT: return st
        if t in ("BEGIN", "GENBLOCK"): return self.block(n.get("stmtsp", []), st)
        if t == "JUMPBLOCK": return self.leave(n["addr"], st.path, lambda: self.block(n["stmtsp"], st))
        if t == "JUMPGO": self.exits[n["blockp"]].append(st); return None
        if t == "LOOP":
            def rounds():
                s = st
                while s is not None: s = self.block(n["stmtsp"], s)
            self.loops = getattr(self, "loops", []) + [n["addr"]]
            r = self.leave(n["addr"], st.path, rounds); self.loops = self.loops[:-1]
            return r
        if t == "LOOPTEST":
            c = self.bool(n["condp"][0], st); v = g.value(c)
            if v: return st
            if v == 0: self.exits[self.loops[-1]].append(st); return None
            self.exits[self.loops[-1]].append(st.copy(g.both(st.path, g.invert(c))))
            st.path = g.both(st.path, c); return st
        if t == "STMTEXPR": self.expr(n["exprp"][0], st); return st
        raise Stop(f"{place(n)}: {t} is not supported")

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
                old = None if v in x and v in y else self.ref(v, 0, self.shape(v).width)
                z[v] = g.mux(c, x.get(v, old), y.get(v, old))
        for name in ("array_now", "array_later"):
            x, y, z = getattr(a, name), getattr(b, name), getattr(s, name)
            for v in {**x, **y}:
                p, q = x.get(v, ()), y.get(v, ()); k = 0
                while k < min(len(p), len(q)) and p[k] is q[k]: k += 1
                z[v] = p + q[k:]   # the paths exclude each other, so the order between the two tails does not matter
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
            var = n.get("varScopep")
            if var not in self.tree.variables: raise Stop(f"{place(n)}: {n['name']} is not a variable of the circuit")
            s = self.shape(var)
            if s.dims: raise Stop(f"{place(n)}: whole array {n['name']} written at once")
            old = (st.later if later else st.now).get(var)
            if old is None: old = self.ref(var, 0, s.width)
            new, low, known = self.place_bits(old, value, chain)
            if not chain and w > s.width: raise Stop(f"{place(n)}: {w} bits written on {s.width}")
            if not chain and w < s.width: new, w = g.extend(new, s.width), s.width   # Verilator leaves it so for {<<{x}} = narrower
            self.note(var, *((low, w) if known else (0, s.width)), later)
            (st.later if later else st.now)[var] = new
        elif t == "ARRAYSEL":
            var, address = self.array(n, st); s = self.shape(var); v = g.value(address)
            if v is not None and v >= s.words(): return
            self.note(var, *((v * s.width, s.width) if v is not None else (0, s.width * s.words())), later)
            log = st.array_later if later else st.array_now
            if chain and any(g.value(p) is None for p, _ in chain):   # a position that is not constant: the whole element is written
                old = after(g, self.element(st, var, address), address, st.array_later.get(var, ())) if later else self.element(st, var, address)
                value, position = self.place_bits(old, value, chain)[0], 0
            else: position = sum(g.value(p) for p, _ in chain)
            if position < s.width: log[var] = log.get(var, ()) + (Write(st.path, address, position, g.extract(value, 0, min(w if position else g.width(value), s.width - position))),)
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
