"""The circuit as Verilator has read it: its own tree after the pass "active", where modules, functions, parameters, widths, `case`, tri-states and
unknown values are already decided and every process stands under what starts it. Verilator is not changed: the tree comes from its option --dumpi-tree-json."""
import glob
import json
import os
import re
import shutil
import subprocess
import tempfile

OPTIONS = ["--public-flat-rw", "--x-initial", "0", "--x-assign", "0", "--no-timing", "-Wno-fatal", "-Wno-lint", "-Wno-style", "-fno-life-post"]   # what the reference of the project uses; the pass LifePost is off because with public variables Verilator 5.054 gives wrong values there (casi/giro9/F_lifepost.sv)
KEYWORDS = {"integer": 32, "int": 32, "time": 64, "longint": 64, "shortint": 16, "byte": 8, "logic": 1, "bit": 1, "LOGIC_IMPLICIT": 1, "genvar": 32, "integer2state": 32, "chandle": None, "CData": 8, "SData": 16, "IData": 32, "QData": 64}
DIES = "Verilator dies on this file"
SKIPPED = {"REFDTYPE", "ENUMDTYPE", "CONSTDTYPE", "DEFIMPLICITDTYPE", "PARAMTYPEDTYPE"}


class Stop(Exception):
    """the circuit is not translated, and this is the reason"""


class NoReference(Exception):
    """Verilator itself does not accept the circuit"""


def verilator(files, top, folder, defines=(), options=(), passes=("V3Active", "V3Sched"), public=True):
    """runs Verilator once: C++ of the reference model and tree of the pass "active" of the same run. public: every variable can be read and written from outside, which also
    turns off some of the ways in which Verilator puts the wires in order. passes: the source files of Verilator whose tree is written (all of them if there are none: many GB for a large circuit).
    public None: the options that somebody who only wants a fast model would give"""
    dumps = [x for p in (*passes, "V3Global") for x in (f"--dumpi-{p}", "3")] if passes else ["--dumpi-tree-json", "9"]
    cmd = [os.path.join(os.environ["FNX_STRUMENTI"], "inst", "bin", "verilator"), "--cc", *(OPTIONS if public else OPTIONS[1:] if public is False else OPTIONS[1:-1]), *options, *dumps, "--top-module", top, "--prefix", "Vt",
           "-Mdir", folder, *(f"-I{d}" for d in sorted({os.path.dirname(os.path.abspath(f)) for f in files})), *(f"-D{d}" for d in defines), *files]
    r = subprocess.run(cmd, capture_output=True, text=True, errors="replace")
    if r.returncode:
        m = re.search(r"%Error[^\n]*?: ([^\n]*)", r.stderr)
        raise NoReference(m.group(1)[:200] if m and not re.search(r"Verilator threw signal|Command Failed", m.group(0)) else DIES)
    return folder


def load(folder):
    found = glob.glob(os.path.join(folder, "Vt_*_active.tree.json"))
    if len(found) != 1: raise Stop("the tree of Verilator after the pass `active` is not there")
    with open(found[0]) as h: t = Tree(json.load(h))
    t.folder = folder; t.sources = []
    with open(os.path.join(folder, "Vt__verFiles.dat")) as h: read = [m.group(1) for l in h if (m := re.match(r'S\s.*"(.+)"\s*$', l))]
    for f in read:
        if os.path.isfile(f) and os.path.basename(f) not in ("verilator_bin", "verilator_bin_dbg", "verilated_std.sv", "verilated_std_waiver.vlt"):
            with open(f, errors="replace") as h: t.sources.append(h.read().split("\n"))
    return t


def listed(t, n):
    """the names in the list of signals that process n has in the source, `always @(a or b)`; none if it has no list. The tree does not have it any more when Verilator has made plain logic of the process"""
    m = re.match(r"\w+,(\d+):(\d+)", n.get("loc", "")); line, column = (int(x) for x in m.groups()) if m else (0, 0)
    for lines in t.sources:
        if not 0 < line <= len(lines) or not lines[line - 1][column - 1:].startswith("always"): continue
        text = re.sub(r"//[^\n]*|/\*.*?\*/", " ", "\n".join([lines[line - 1][column - 1:], *lines[line:line + 100]]), flags=re.S); m = re.match(r"always\s*@\s*(?:\(([^()*]*)\)|(\w+))", text)
        if m: return set(re.findall(r"[A-Za-z_][\w$]*", m.group(1) or m.group(2))) - {"or"}
    return set()


def children(n):
    for v in n.values():
        if isinstance(v, list):
            for x in v:
                if isinstance(x, dict): yield x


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
    def __init__(self, root):
        self.root, self.at, self.folder, self.schedule, self.controlled = root, {}, None, None, False   # controlled: the circuit turns its assertions on and off ($asserton, $assertoff...). schedule: see Netlist.schedule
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
                        if b["type"] not in ("ACTIVE", "CFUNC"): raise Stop(f"{b['type']} at {place(b)}: not supported")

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
