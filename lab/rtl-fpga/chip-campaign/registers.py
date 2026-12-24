"""The register bits of a design, from the tree that Verilator writes (--json-only): which bits of which variable hold a value from one clock edge to the next.

A bit counts only if it is written on a clock edge. Two things look like registers and are not: the stages of a pipeline array that are plain wires
(`assign pipe[0] = in` beside `pipe[1] <= pipe[0]`), and the variables that a clocked block writes and then reads in the same pass (loop counters, temporaries).
Unpacked arrays are listed whole: the harness reports them as memories, apart from the registers."""
import json
import re

EDGES = ("POS", "NEG", "BOTH")


def lists(n): return [v for v in n.values() if isinstance(v, list)]


def number(n):
    """value of a constant, or None"""
    if n.get("type") != "CONST": return None
    m = re.match(r"(?:\d+)?'?s?([hdbo])?([0-9a-fA-F_]+)$", n["name"].replace("'s", "'"))
    return int(m[2].replace("_", ""), {"h": 16, "b": 2, "o": 8}.get(m[1], 10)) if m else None


class Design:
    def __init__(self, data):
        self.types, self.var = {}, {}
        self.index(data["miscsp"], None); self.index(data["modulesp"], None)
        self.clocked, self.wires, self.blocking, self.state = {}, {}, {}, set()      # address of the variable -> list of (first bit, width) or None for "all or not known"

    def index(self, nodes, module):
        for n in nodes:
            if not isinstance(n, dict): continue
            kind = n.get("type", "")
            if kind.endswith("DTYPE"): self.types[n["addr"]] = n
            if kind in ("MODULE", "IFACE", "PACKAGE", "CLASS"): module = n.get("origName", n["name"])
            if kind == "VAR": self.var[n["addr"]] = (module, n["name"].split("__DOT__")[-1], n.get("dtypep"), str(n.get("lifetime", "")).startswith("VAUTO"))
            for v in lists(n): self.index(v, module)

    def width(self, address, depth=0):
        """bits of a packed type; None for an unpacked one"""
        n = self.types.get(address)
        if not n or depth > 40: return None
        kind = n["type"]
        if kind == "BASICDTYPE":
            m = re.match(r"\[?(-?\d+):(-?\d+)\]?$", n.get("range", ""))
            return abs(int(m[1]) - int(m[2])) + 1 if m else {"int": 32, "integer": 32, "longint": 64, "time": 64, "byte": 8, "shortint": 16, "real": 64}.get(n["keyword"], 1)
        if kind == "PACKARRAYDTYPE":
            m = re.match(r"\[(-?\d+):(-?\d+)\]", n["declRange"]); inner = self.width(n["refDTypep"], depth + 1)
            return inner and inner * (abs(int(m[1]) - int(m[2])) + 1)
        if kind in ("STRUCTDTYPE", "UNIONDTYPE"):
            if not n.get("packed"): return None
            parts = [self.width(m.get("refDTypep") or m.get("dtypep"), depth + 1) for m in n["membersp"]]
            return None if None in parts else sum(parts) if kind == "STRUCTDTYPE" else max(parts)
        if kind in ("REFDTYPE", "ENUMDTYPE", "CONSTDTYPE", "MEMBERDTYPE"): return self.width(n.get("refDTypep"), depth + 1)
        if kind == "PARAMTYPEDTYPE": return self.width(n.get("dtypep"), depth + 1)      # "parameter type": the type given by the module above
        return None

    def struct(self, address):
        """bits of an unpacked struct with known fields; None for anything else. VPI cannot read it: its bits are counted as never moved"""
        n = self.types.get(address)
        while n and n["type"] in ("REFDTYPE", "MEMBERDTYPE", "PARAMTYPEDTYPE"): n = self.types.get(n["dtypep"] if n["type"] == "PARAMTYPEDTYPE" else n.get("refDTypep"))
        if not n: return None
        if n["type"] == "UNPACKARRAYDTYPE":
            m = re.match(r"\[(-?\d+):(-?\d+)\]", n["declRange"]); inner = self.width(n["refDTypep"]) or self.struct(n["refDTypep"])
            return inner and inner * (abs(int(m[1]) - int(m[2])) + 1)
        if n["type"] != "STRUCTDTYPE": return None
        parts = [self.width(a) or self.struct(a) for a in (m.get("refDTypep") or m.get("dtypep") for m in n["membersp"])]
        return None if None in parts else sum(parts)

    def unpacked(self, address):
        """is it a struct (not an array) without a packed layout?"""
        n = self.types.get(address)
        while n and n["type"] in ("REFDTYPE", "MEMBERDTYPE", "PARAMTYPEDTYPE"): n = self.types.get(n["dtypep"] if n["type"] == "PARAMTYPEDTYPE" else n.get("refDTypep"))
        return bool(n) and n["type"] == "STRUCTDTYPE"

    def targets(self, n):
        """(variable, bits) written by the left side of an assignment; an index only reads"""
        if isinstance(n, list):
            for x in n: yield from self.targets(x)
        elif n.get("type") == "VARREF": yield n["varp"], None
        elif n.get("type") == "SEL":
            low = number(n["lsbp"][0])
            for v, part in self.targets(n["fromp"]): yield v, (part[0] + low if part else low, n["widthConst"]) if low is not None and (part or self.plain(n["fromp"][0])) else part
        elif n.get("type") == "ARRAYSEL":
            for v, _ in self.targets(n["fromp"]): yield v, None
        else:
            for k, v in n.items():
                if isinstance(v, list) and k not in ("bitp", "lsbp"): yield from self.targets(v)

    @staticmethod
    def plain(n): return n.get("type") == "VARREF"

    def reads(self, n, done):
        """every variable read before the same block has written it whole keeps its value between two passes"""
        if isinstance(n, list):
            for x in n: self.reads(x, done)
            return
        if n.get("type") == "VARREF":
            if n.get("access") != "WR" and n["varp"] not in done: self.state.add(n["varp"])
            return
        for v in lists(n): self.reads(v, done)

    def indexes(self, n, done):
        """the reads inside the left side: only its indexes"""
        for k, v in n.items():
            if not isinstance(v, list): continue
            if k in ("bitp", "lsbp"): self.reads(v, done)
            else:
                for x in v: self.indexes(x, done)

    def block(self, n, done, edge):
        """follows the statements in order; done: the variables surely written so far. Returns the new done"""
        if isinstance(n, list):
            for x in n: done = self.block(x, done, edge)
            return done
        kind = n.get("type")
        if kind in ("ASSIGN", "ASSIGNDLY", "ASSIGNW", "ASSIGNFORCE", "ASSIGNCONT"):
            self.reads(n["rhsp"], done); done = set(done)
            for left in n["lhsp"]:
                self.indexes(left, done)
                for v, bits in self.targets(left):
                    (self.clocked if kind == "ASSIGNDLY" and edge else self.blocking if edge else self.wires).setdefault(v, []).append(bits)
                    if kind == "ASSIGN" and self.whole(left, v): done.add(v)
            return done
        if kind == "IF":
            self.reads(n["condp"], done); a, b = self.block(n.get("thensp", []), done, edge), self.block(n.get("elsesp", []), done, edge); return a & b
        if kind == "CASE":
            self.reads(n["exprp"], done); ways, default = [], False
            for item in n["itemsp"]:
                self.reads(item.get("condsp", []), done); default |= not item.get("condsp"); ways.append(self.block(item.get("stmtsp", []), done, edge))
            return set.intersection(*ways) if ways and default else done
        if kind == "LOOP":      # the tests and the statements in order; what the loop writes is not sure afterwards, except before its first test
            before = set(done)
            for x in n.get("stmtsp", []):
                before = self.block(x, before, edge)
            return done
        if kind in ("BEGIN", "GENBLOCK", "JUMPBLOCK", "NAMEDBLOCK", "FORK"):
            for v in lists(n): done = self.block(v, done, edge)
            return done
        if kind == "VAR": return done
        self.reads(n, done); return done

    def whole(self, left, v): return self.plain(left)

    def delayed(self, n):
        """a task that writes with <= is called from a clocked block: what it writes is a register"""
        if n.get("type") == "ASSIGNDLY":
            for left in n["lhsp"]:
                for v, bits in self.targets(left): self.clocked.setdefault(v, []).append(bits)
        for v in lists(n):
            for x in v: self.delayed(x)

    def walk(self, n):
        if isinstance(n, list):
            for x in n: self.walk(x)
            return
        kind = n.get("type")
        if kind == "ALWAYS":
            edge = any(s.get("edgeType") in EDGES for s in senses(n.get("sentreep", n.get("sensesp", []))))
            self.reads(n.get("sentreep", []), set()); self.block(n.get("stmtsp", []), set(), edge); return
        if kind in ("INITIAL", "INITIALSTATIC", "FINAL"): self.block(n.get("stmtsp", []), set(), None); return      # only the reads matter here
        if kind in ("FUNC", "TASK"): self.reads(n, set()); self.delayed(n); return
        if kind in ("ASSIGNW", "PIN"): self.reads(n, set()); return
        if kind == "VAR": return
        for v in lists(n): self.walk(v)


def senses(n):
    if isinstance(n, list):
        for x in n: yield from senses(x)
        return
    if n.get("type") == "SENITEM": yield n
    for v in lists(n): yield from senses(v)


def mask(pieces, width):
    """bits of the pieces; None when one of them is not known"""
    if None in pieces: return None
    bits = 0
    for low, size in pieces: bits |= (1 << size) - 1 << low
    return bits & (1 << width) - 1


def registers(tree, out):
    """writes one line for each module, variable and width: MODULE NAME WIDTH MASK (in hexadecimal). WIDTH is 0 for an unpacked array and minus its bits for an unpacked struct. Returns how many"""
    with open(tree) as f: data = json.load(f)
    d = Design(data); d.walk(data["modulesp"]); found = {}
    for v in {**d.clocked, **{x: 0 for x in d.blocking if x in d.state}}:
        if v not in d.var: continue
        module, name, kind, automatic = d.var[v]; width = d.width(kind)
        if automatic: continue
        if not width: found[module, name, -(d.struct(kind) or 0) if d.unpacked(kind) else 0] = 0; continue
        whole = (1 << width) - 1; pieces = d.clocked.get(v, []) + (d.blocking.get(v, []) if v in d.state else []); bits = mask(pieces, width)
        if bits is None: bits = whole & ~(mask([x for x in d.wires.get(v, []) if x], width) or 0)
        found[module, name, width] = found.get((module, name, width), 0) | bits
    # the same variable can be a register with some parameters and a plain wire with others: those widths are listed with no bit, so that the harness can tell them from a width it was never told about
    names = {x[:2] for x in found}
    for module, name, kind, _ in d.var.values():
        width = (module, name) in names and d.width(kind)
        if width: found.setdefault((module, name, width), 0)
    with open(out, "w") as f: f.write("".join(f"{m} {v} {w} {b:x}\n" for (m, v, w), b in sorted(found.items())))
    return len(found)
