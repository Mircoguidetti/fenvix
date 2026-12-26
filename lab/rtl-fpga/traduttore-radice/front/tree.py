"""The circuit as Verilator has read it: its own tree after the pass "active", where modules, functions, parameters, widths, `case`, tri-states and
unknown values are already decided and every process stands under what starts it. Verilator is not changed: the tree comes from its option --dumpi-tree-json."""
import glob
import json
import os
import re
import resource
import shutil
import subprocess
import tempfile
from concurrent.futures import ThreadPoolExecutor

import cxx

OPTIONS = ["--public-flat-rw", "--x-initial", "0", "--x-assign", "0", "--no-timing", "-Wno-fatal", "-Wno-lint", "-Wno-style", "-fno-life-post"]   # what the reference of the project uses; the pass LifePost is off because with public variables Verilator 5.054 gives wrong values there (casi/giro9/F_lifepost.sv)
KEYWORDS = {"integer": 32, "int": 32, "time": 64, "longint": 64, "shortint": 16, "byte": 8, "logic": 1, "bit": 1, "LOGIC_IMPLICIT": 1, "genvar": 32, "integer2state": 32, "chandle": None, "CData": 8, "SData": 16, "IData": 32, "QData": 64}
DEFAULT = "the default of a port that is connected (`input logic e = 1'b1`): Verilator gives it, as initial value, to the variable that is connected there; for the standard it counts only when nothing is connected, and here also for what reads the port where it is declared (`logic r = e;`)"


DRIVEN = "a variable with a value where it is declared, or in an `initial`, that is connected to an output of an instance (`logic w = 1'b1; sub u(.q(w));`): the usual Verilator, and with -O0, starts what drives it from there; with public variables, and here, it starts from its own value"
DIES = "Verilator dies on this file"
SKIPPED = {"REFDTYPE", "ENUMDTYPE", "CONSTDTYPE", "DEFIMPLICITDTYPE", "PARAMTYPEDTYPE"}


class Stop(Exception):
    """the circuit is not translated, and this is the reason"""


class NoReference(Exception):
    """Verilator itself does not accept the circuit"""


def verilator(files, top, folder, defines=(), options=(), passes=("V3LinkWith", "V3Width", "V3Active", "V3Sched", "V3Cast"), public=True):
    """runs Verilator once: C++ of the reference model and tree of the pass "active" of the same run. public: every variable can be read and written from outside, which also
    turns off some of the ways in which Verilator puts the wires in order. passes: the source files of Verilator whose tree is written (all of them if it is empty: many GB for a large circuit; no tree if it is None).
    public None: the options that somebody who only wants a fast model would give"""
    dumps = [x for p in (*passes, "V3Global") for x in (f"--dumpi-{p}", "6" if p == "V3LinkWith" else "9" if p == "V3Global" and "V3LinkWith" in passes else "3")] if passes else [] if passes is None else ["--dumpi-tree-json", "9"]
    cmd = [os.path.join(os.environ["FNX_STRUMENTI"], "inst", "bin", "verilator"), "--cc", *(OPTIONS if public else OPTIONS[1:] if public is False else OPTIONS[1:-1]), *options, *dumps, "--top-module", top, "--prefix", "Vt",
           "-Mdir", folder, *(f"-I{d}" for d in sorted({os.path.dirname(os.path.abspath(f)) for f in files})), *(f"-D{d}" for d in defines), *files]
    r = subprocess.run(cmd, capture_output=True, text=True, errors="replace")
    if r.returncode:
        if any(os.path.getsize(f) >= resource.getrlimit(resource.RLIMIT_FSIZE)[0] > 0 for f in glob.glob(os.path.join(folder, "*.tree*"))): raise MemoryError("the tree that Verilator writes is too large")
        m = re.search(r"%Error[^\n]*?: ([^\n]*)", r.stderr)
        raise NoReference(m.group(1)[:200] if m and not re.search(r"Verilator threw signal|Command Failed", m.group(0)) else DIES)
    return folder


def preprocessed(files, defines=()):
    """the text of the source after `ifdef and `include, as [(line of the file, text)], without comments"""
    cmd = [os.path.join(os.environ["FNX_STRUMENTI"], "inst", "bin", "verilator"), "-E", *(f"-I{d}" for d in sorted({os.path.dirname(os.path.abspath(f)) for f in files})), *(f"-D{d}" for d in defines), *files]
    out, line = [], 1
    for x in subprocess.run(cmd, capture_output=True, text=True, errors="replace").stdout.split("\n"):
        m = re.match(r'`line (\d+) "', x)
        if m: line = int(m.group(1))
        else: out.append((line, x)); line += 1
    return out


def customer(files, top, defines=(), options=(), unrolled=True):
    """(places of the loops, tree) of a model without public variables. unrolled: the loops too, whose tree is large; without them, in their place, the tree after the pass `active`. They are those that are still loops after the pass `unroll`: V3Unroll.cpp has rules of its own (rounds, nodes, what comes before the loop,
    comments in the source). With --public-flat-rw no loop is unrolled, not even a plain `for (int i...)`, and `life-post` is wrong on all of them: section 3 of the plan says it once for all.
    The tree is the one after the last pass, from which the C++ comes: see cxx.py"""
    folder = tempfile.mkdtemp(prefix="front_")
    try:
        verilator(files, top, folder, defines, options, ("V3Unroll", "V3Cast") if unrolled else ("V3Active", "V3Cast"), None)
        return {x["loc"] for x in walk(dumped(folder, "unroll")) if x["type"] == "LOOP"} if unrolled else Tree(dumped(folder, "active")), last(folder)
    finally: shutil.rmtree(folder, ignore_errors=True)


def reached(t, name):
    """the nodes of the C++ functions of this name in the last tree, and of those that they call"""
    todo, seen = [n for n in t.at.values() if n["type"] == "CFUNC" and n["name"].split("__")[0] == name], set()
    while todo:
        f = todo.pop()
        if f["addr"] in seen: continue
        seen.add(f["addr"])
        for x in walk(f):
            yield x
            if x["type"] == "CCALL" and x.get("funcp") in t.at: todo.append(t.at[x["funcp"]])


def dumped(folder, name):
    """the tree after this pass"""
    found = glob.glob(os.path.join(folder, f"Vt_*_{name}.tree.json"))
    if len(found) != 1: raise Stop(f"the tree of Verilator after the pass `{name}` is not there")
    with open(found[0]) as h: return json.load(h)


def last(folder):
    """the tree after the last pass. `narrow` = {variable: its bits, where the JSON has a type of whole words}: only the other file with the same tree, for people, says so; None if the two do not go together"""
    t = Tree(dumped(folder, "cast"), last=True); name, = glob.glob(os.path.join(folder, "Vt_*_cast.tree"))
    with open(name, errors="replace") as h: lines = [x for x in h if re.match(r"\s+[\d:]+ VAR 0x", x)]
    names = [x["addr"] for x in walk(t.root) if x["type"] == "VAR"]; found = [re.search(r"@dt=\S*w[us]?\d+/(\d+)\)", x) for x in lines]
    t.narrow = {v: int(m.group(1)) for v, m in zip(names, found) if m} if len(names) == len(lines) else None
    powers = [x["addr"] for x in walk(t.root) if x["type"] == "POWSS"]
    if powers:   # the bits that the C++ gives to VL_POWSS_* for the result and for the base, which is the line after
        with open(name, errors="replace") as h: rows = [x for x in h if re.match(r"\s+[\d:]+ \w+ 0x", x)]
        bits = [[m and int(m[1]) for m in (re.search(r"@dt=\S*w[us]?(?:\d+/)?(\d+)\)", y) for y in rows[k:k + 2])] for k, x in enumerate(rows) if re.match(r"\s+[\d:]+ POWSS 0x", x)]
        t.powers = {n: len(b) < 2 or None in b or b[0] != b[1] for n, b in zip(powers, bits)} if len(powers) == len(bits) else dict.fromkeys(powers, True)
    return t


def load(folder, source=None):
    """source: (files, top, defines), for `Tree.doubts`"""
    t = Tree(dumped(folder, "active")); t.folder = folder; t.source = source
    return t


def forgotten(t, n):
    """the variables that process n reads and that are not in its list of signals, `always @(a or b)`, as it is in the source: Verilator starts from the list, but it may already know that some of
    these variables never change, and then it makes plain logic of the process. None if it has no list"""
    if t.forgotten is None:
        t.forgotten = {}; early = t.written()
        fixed = {x["addr"] for x in walk(early) if x["type"] == "VAR" and (x.get("isParam") or x.get("varType") == "GENVAR")}
        called = {x["addr"]: x for x in walk(early) if x["type"] in ("FUNC", "TASK")}

        def text(n, inside):
            """the nodes of n and of the functions that it calls"""
            for x in walk(n):
                yield x
                f = called.get(x.get("taskp")) if x["type"] in ("FUNCREF", "TASKREF") else None
                if f and f["addr"] not in inside: inside.add(f["addr"]); fixed.update(y["addr"] for y in walk(f) if y["type"] == "VAR"); yield from text(f, inside)
        for p in walk(early):
            if p["type"] != "ALWAYS" or not p.get("sentreep") or any(x.get("edgeType") == "COMBO_STAR" for s in p["sentreep"] for x in s.get("sensesp", [])): continue   # always @*
            given = {x.get("varp") for s in p["sentreep"] for x in walk(s)}; first, inside = {}, set()
            for x in (x for s in p.get("stmtsp", []) for x in text(s, inside)):
                if x["type"] in ("VARREF", "VARXREF"): first.setdefault(x.get("varp"), (x.get("access"), x["name"]))
            t.forgotten.setdefault(p["loc"], set()).update(name for v, (access, name) in first.items() if access == "RD" and v not in given | fixed)   # the same place more than once: a module with many parameters
    return t.forgotten.get(n.get("loc"))


def children(n):
    for v in n.values():
        if isinstance(v, list):
            for x in v:
                if isinstance(x, dict): yield x


def walk(n):
    """a node and all those inside it, in the order of the text"""
    stack = [n]
    while stack:
        x = stack.pop(); yield x
        stack += [y for v in x.values() if v.__class__ is list for y in v if y.__class__ is dict][::-1]   # as `children`, written here because it is run millions of times


def place(n):
    m = re.match(r"\w+,(\d+):(\d+)", n.get("loc", ""))
    return f"line {m.group(1)}" if m else "unknown line"


class Shape:
    """an unpacked array (dims = sizes from the outside in) of values of `width` bits; dims is () for a plain vector"""

    def __init__(self, width, dims=()): self.width, self.dims = width, dims

    def words(self):
        n = 1
        for d in self.dims: n *= d
        return n


class Tree:
    forgotten = left = source = unsure = narrow = after = plain = text = selects = wide = casts = turns = loops = places = copies = outlines = inner = given = None   # what is worked out only when it is needed
    powers = {}   # see last

    def __init__(self, root, last=False):
        """last: the tree after the last pass, where other things are together with the processes, and nobody runs them"""
        self.root, self.at, self.folder, self.schedule, self.controlled, self.fits = root, {}, None, None, False, {}   # fits: standard.fitting. controlled: the circuit turns its assertions on and off ($asserton, $assertoff...). schedule: see Netlist.schedule
        stack = [root]
        while stack:
            n = stack.pop()
            if "addr" in n: self.at[n["addr"]] = n
            self.controlled |= n["type"] == "ASSERTCTL"
            stack.extend(children(n))
        self.variables = {}   # addr of the VARSCOPE -> (full name, VAR)
        self.active = []
        self.shapes = {}
        for m in root["modulesp"]:
            for s in children(m):
                for scope in (children(s) if s["type"] == "TOPSCOPE" else [s]):
                    if scope["type"] != "SCOPE": continue
                    for v in scope.get("varsp", []): self.variables[v["addr"]] = (v["name"], self.at[v["varp"]])
                    self.active += [b for b in scope.get("blocksp", []) if b["type"] == "ACTIVE"]
                    for b in scope.get("blocksp", []):
                        if not last and b["type"] not in ("ACTIVE", "CFUNC"): raise Stop(f"{b['type']} at {place(b)}: not supported")

    def written(self):
        """the tree of the source, before Verilator has changed anything (pass `linkwith`)"""
        if self.text is None: self.text = dumped(self.folder, "linkwith")
        return self.text

    def dumped(self, name): return dumped(self.folder, name)

    def senses(self, a):
        """the SENITEM of an ACTIVE"""
        return (next((s for s in a.get("senTreeStorep", []) or a.get("sentreep", []) if isinstance(s, dict)), None) or self.at[a["sentreep"]]).get("sensesp", [])

    def touches(self, n, access):
        """the variables that a process may write ("WR") or read ("RD"), also in the functions that it calls"""
        out, stack, called = set(), [n], set()
        while stack:
            x = stack.pop(); stack += children(x)
            if x["type"] == "CCALL" and x["funcp"] not in called: called.add(x["funcp"]); stack.append(self.at[x["funcp"]])
            if x["type"] == "VARREF" and x.get("access") in (access, "RW") and x.get("varScopep"): out.add(x["varScopep"])
        return frozenset(out)

    def loops(self):
        """the places of the loops that the Verilator of a customer leaves as loops; None if the source is not known"""
        self.doubts(); return self.left

    def doubts(self):
        """{(line, what): (models, variables, others that Verilator makes from these)}, each variable as in cxx.Reader: where the C++ of Verilator is not worth what its tree says (cxx.py), in the model of a customer, in the same one without optimizations and in the one with public variables"""
        if self.unsure is None:
            self.unsure, self.after, self.at_once = {}, {}, set()   # at_once: the places of what the model of a customer does once, at the beginning
            if not self.source: return self.unsure
            with ThreadPoolExecutor(2) as pool: other = pool.submit(customer, *self.source, ["-O0"], False); self.left, t = customer(*self.source); self.plain, plainest = other.result(); self.plain.text = self.written()
            for model, t in (("", t), ("only with public variables", last(self.folder)), ("only with -O0", plainest)):
                self.after[model] = {x["loc"] for x in t.at.values() if x["type"] in ("DIV", "DIVS")}, any(x["type"] == "VARREF" and x["name"].startswith("CONSARRAY_") for x in t.at.values())
                reader = cxx.Reader(t)
                for x, names in reader.bad.items(): models, found, copies = self.unsure.setdefault(x, ([], set(), set())); models.append(model); found |= names; copies |= reader.copies[x]
                if model == "": self.at_once = {x["loc"] for x in reached(t, "_eval_initial") if x["type"].startswith("ASSIGN")}
            for x, names in self.started().items(): self.unsure[x] = ["", "only with -O0"], names, set()
        return self.unsure

    def started(self):
        """{(line, what): variables} where a port with a default (`input logic e = 1'b1`) is connected to a variable, or a variable with a value to an output: Verilator puts one in the place of the other, and leaves the default as the initial value of the variable. An
        input of the circuit is written over too, at the first call of eval(): a latch, or an `initial`, may keep it"""
        def starts(t):
            """[((variable, the copy of the module that it is in), statement, all of it)] of the initial values"""
            for n in t.at.values():
                if n["type"] != "INITIALSTATIC" and n["type"] != "INITIAL": continue
                for x in walk(n):
                    if x["type"] == "ASSIGN" and (to := next(((y["varp"], y.get("varScopep")) for y in walk(x["lhsp"][0]) if y["type"] == "VARREF" and y.get("access") == "WR"), None)): yield to, x, x["lhsp"][0]["type"] == "VARREF" and n["type"] == "INITIAL"

        inputs = {x["loc"] for x in walk(self.written()) if x["type"] == "VAR" and x.get("direction") == "INPUT"}; ports = {x["loc"]: self.at[v[0]].get("loc") for v, x, _ in starts(self)}   # with public variables a port stays a variable of its own
        begun, out = {}, {}; driven = set()   # driven: what gets another value anyway before anything reads it
        for v, x, whole in starts(self.plain) if ports else ():
            begun.setdefault(v, []).append(x)
            if whole: driven.add(v)
        begun = {v: xs for v, xs in begun.items() if any(ports.get(x["loc"], self.plain.at[v[0]].get("loc")) != self.plain.at[v[0]].get("loc") for x in xs)}
        if not begun: return out
        driven |= {(x["lhsp"][0]["varp"], x["lhsp"][0].get("varScopep")) for n in self.plain.at.values() if n["type"] == "ALWAYS" and n.get("keyword") in ("cont_assign", "always_comb") for x in n.get("stmtsp", []) if x["type"].startswith("ASSIGN") and x["lhsp"][0]["type"] == "VARREF"}
        for v in sorted(begun.keys() - driven, key=str):
            var, xs = self.plain.at[v[0]], begun[v]; mine = [x for x in xs if x["loc"] in ports]; worth = {number(x["rhsp"][0]) for x in xs}
            if worth == {0} or len(xs) > len(mine) and None not in worth and len(worth) == 1: continue   # it starts there anyway
            for x in mine:
                if ports[x["loc"]] in inputs or ports[x["loc"]] != var.get("loc"): out.setdefault((place(x), DEFAULT if ports[x["loc"]] in inputs else DRIVEN), set()).add((var["name"], var.get("loc")))
        return out

    def gone(self, place, table=False):
        """the models of Verilator (as in `doubts`) that may not have in their C++ a division that is at this place in the source and in this tree. When the place is more than one division (an instance for each
        value of the parameters) and some are left, nobody can say which: it may be any of them. table: only where a table may have taken its place"""
        self.doubts(); many = sum(x["type"] in ("DIV", "DIVS") and x["loc"] == place for x in self.at.values()) > 1
        return {model for model, (left, tables) in self.after.items() if place not in left or many and (tables or not table)}

    def struct(self, d):
        while d.get("type") in SKIPPED: d = self.at.get(self.below(d), {})
        return d

    @staticmethod
    def below(d):
        """the type behind a name; Verilator has already resolved a type parameter in dtypep"""
        return d.get("refDTypep") if d["type"] != "PARAMTYPEDTYPE" else d.get("dtypep") if d.get("dtypep") != d["addr"] else None

    def shape(self, addr):
        """Shape of a type, None if it is not made of bits (real, string, class, queue)"""
        if addr not in self.shapes: self.shapes[addr] = self._shape(self.at.get(addr, {}))
        return self.shapes[addr]

    def _shape(self, d):
        t = d.get("type")
        if t in SKIPPED: return self.shape(self.below(d))
        if t == "BASICDTYPE":
            k = d.get("keyword")
            if k not in KEYWORDS or KEYWORDS[k] is None: return None
            if d.get("range"): a, b = d["range"].split(":"); return Shape(abs(int(a) - int(b)) + 1)
            return Shape(KEYWORDS[k])
        if t in ("PACKARRAYDTYPE", "UNPACKARRAYDTYPE"):
            a, b = d["declRange"][1:-1].split(":"); n, s = abs(int(a) - int(b)) + 1, self.shape(d["refDTypep"])
            if s is None: return None
            return Shape(s.width, (n, *s.dims)) if t[0] == "U" else Shape(n * s.width) if not s.dims else None
        if t in ("STRUCTDTYPE", "UNIONDTYPE"):
            if not d.get("packed"): return None
            parts = [self.shape(x.get("dtypep") or x.get("refDTypep")) for x in d.get("membersp", [])]
            if not parts or any(p is None or p.dims for p in parts): return None
            return Shape(sum(p.width for p in parts) if t[0] == "S" else max(p.width for p in parts))
        return None


def divisions(files, top, defines=(), options=()):
    """{place: what Verilator has made of the divisions written there, from the pass `active` to the end}: "kept"; "one" (x / x became 1, V3Const.cpp, so
    it is 1 also for x = 0); "zero" (a table took their place: V3Table computes every value, and 0 / 0 is 0 there); "mixed" (not the same for all of them)"""
    folder, seen = tempfile.mkdtemp(prefix="div_"), {}
    try:
        verilator(files, top, folder, defines, options, passes=())
        found = sorted(glob.glob(os.path.join(folder, "Vt_*.tree.json"))); first = next(k for k, f in enumerate(found) if f.endswith("_active.tree.json"))
        for k, f in enumerate(found[first:]):
            with open(f) as h: text = h.read()
            lines = re.findall(r'"type":"DIVS?",(?:"name":"[^"]*",)?"addr":"[^"]*","loc":"([^"]*)"', text); now = {x: lines.count(x) for x in set(lines)}
            if len(lines) != len(re.findall(r'"type":"DIVS?"', text)): raise Stop("division: a line of Verilator's tree that is not understood")
            for x in now.keys() | seen.keys(): seen.setdefault(x, [0] * k).append((now.get(x, 0), "table" if f.endswith("_table.tree.json") else "merged" if "_dfg" in f and lines else "one"))
    finally: shutil.rmtree(folder, ignore_errors=True)
    out = {}
    for x, steps in seen.items():
        if steps[0] == 0: out[x] = "mixed"; continue   # it was not there at the pass `active`
        gone = {how for (n, _), (m, how) in zip(steps, steps[1:]) if m < n}   # "merged": the pass `dfg` also puts equal operations together, and there are others left
        out[x] = "kept" if not gone else "mixed" if steps[-1][0] or len(gone) > 1 or gone == {"merged"} else "zero" if gone == {"table"} else "one"
    return out


def number(n):
    """value of a CONST; None if it has x or z digits or is not a number"""
    m = re.fullmatch(r"(\d+)'(s?)([hbdo])([0-9a-fA-F_]+)", n.get("name", ""))
    return int(m.group(4).replace("_", ""), {"h": 16, "b": 2, "d": 10, "o": 8}[m.group(3)]) if m else None
