"""The divisions that Verilator has already taken away when its tree is read (after the pass `active`). It writes 1 for x / x as soon as its own simplifications make the two sides equal, also for x = 0; with
-O0 it does not, and there 0 / 0 is 0. The translator never sees such a division, so it is looked for in the tree of the source, process by process: the same line of the source may be many circuits, one for
each instance of its module, and in some of them the division may still be there."""
from tree import children, dumped, walk

DIVISIONS = ("DIV", "DIVS")



def early(t):
    """an Early, None if the source has no divisions"""
    return Early(t) if any(x["type"] in DIVISIONS for x in walk(dumped(t.folder, "linkwith"))) else None


class Part:
    """a process, an assignment, or what is connected to a port of an instance. locs: where its process is in the later trees; plain: it is only `target = value`"""
    def __init__(self, locs, reads, writes, divisions, plain): self.locs, self.reads, self.writes, self.divisions, self.plain = locs, reads, writes, divisions, plain   # divisions: [(place, variables above, variables below)]


class Early:
    def __init__(self, t):
        root = dumped(t.folder, "linkwith"); self.parts = []; self.names = {}; self.called = {}; self.own, steady = set(), set()   # own: arguments and variables of functions
        for x in walk(root):
            if x["type"] == "VAR":
                self.names[x["addr"]] = x["name"]
                if x.get("isParam") or x.get("varType") == "GENVAR": steady.add(x["addr"])
            if x["type"] in ("FUNC", "TASK"): self.called[x["addr"]] = x; self.own.update(y["addr"] for y in walk(x) if y["type"] == "VAR")
        directions = {x["addr"]: x.get("direction") for x in walk(root) if x["type"] == "VAR"}; stack = [root]
        while stack:
            n = stack.pop()
            if n["type"] == "PIN": self.pin(n, directions)
            elif n["type"] in ("ALWAYS", "INITIAL", "INITIALSTATIC", "ASSIGNW"): self.part(n)
            elif n["type"] not in ("FUNC", "TASK"): stack += children(n)
        inside = {v for p in self.parts for v in p.writes}; begin = {v for v, d in directions.items() if d in ("INPUT", "INOUT") and v not in inside}
        self.varying = self.spread(begin | self.own | {v for p in self.parts if not p.plain for v in p.writes}) - steady; self.roots = {}
        self.makers = {}
        for p in self.parts:
            if p.plain:
                for v in p.writes: self.makers.setdefault(v, []).append(p)
        whole = {v for p in self.parts if not p.plain for v in p.writes}; self.makers = {v: ps for v, ps in self.makers.items() if v not in whole}
        self.at = {}
        for p in self.parts:
            for x in p.locs: self.at.setdefault(x, []).append(p)

    def text(self, n):
        """the nodes of n and of the functions that it calls"""
        inside, stack = set(), [n]
        while stack:
            for x in walk(stack.pop()):
                yield x
                f = x.get("taskp") if x["type"] in ("FUNCREF", "TASKREF") else None
                if f in self.called and f not in inside: inside.add(f); stack.append(self.called[f])

    def read(self, n): return {x.get("varp") for x in self.text(n) if x["type"] in ("VARREF", "VARXREF") and x.get("access") != "WR"}

    def divisions(self, n): return [(x["loc"], self.read(x["lhsp"][0]), self.read(x["rhsp"][0])) for x in self.text(n) if x["type"] in DIVISIONS]

    def part(self, n):
        writes = {x.get("varp") for x in self.text(n) if x["type"] in ("VARREF", "VARXREF") and x.get("access") in ("WR", "RW")}; inner = [x for x in n.get("stmtsp", []) if x["type"] != "COMMENT"]
        self.parts.append(Part({n["loc"]}, self.read(n), writes, self.divisions(n), n["type"] == "ASSIGNW" or len(inner) == 1 and inner[0]["type"] == "ASSIGNW"))

    def pin(self, n, directions):
        if not n.get("exprp"): return
        x = n["exprp"][0]; port = n.get("modVarp"); refs = {y.get("varp") for y in walk(x) if y["type"] in ("VARREF", "VARXREF")}; locs = {n["loc"], *(y.get("loc") for y in walk(x))}   # its process has the place of what is left of the expression
        self.parts.append(Part(locs, {port}, refs, [], True) if directions.get(port) == "OUTPUT" else Part(locs, self.read(x), {port}, self.divisions(x), True))

    def spread(self, seen):
        """these variables and all those made from them"""
        reads, todo = {}, [*seen]; seen = set(seen)
        for p in self.parts:
            for v in p.reads: reads.setdefault(v, []).append(p)
        while todo:
            for p in reads.get(todo.pop(), ()): new = p.writes - seen; seen |= new; todo += new
        return seen

    def made_from(self, variables):
        """the inputs, registers and variables of functions that these are made from through plain wires; not what never changes"""
        out, seen, todo = set(), set(), [*variables]
        while todo:
            v = todo.pop()
            if v in seen or v not in self.varying: continue
            seen.add(v)
            if v in self.makers: todo += [x for p in self.makers[v] for x in p.reads]
            else: out.add(v)
        return out

    def lost(self, place, nodes):
        """[(Part, place of a division)] that Verilator may have made 1 of in the process at this place, that has these nodes now"""
        kept, seen = set(), set()
        for x in nodes: (kept if x["type"] in (*DIVISIONS, "SHIFTR") else seen).add(x.get("loc"))   # a shift: it was by a power of 2
        out = []
        for p in self.at.get(place, ()):
            for x, above, below in p.divisions:
                if x in kept: continue
                a, b = self.made_from(above), self.made_from(below)
                if a and b and (x in seen or a & b): out.append((p, x))
        return out

    def followers(self, parts):
        """(the names of all that is made by these parts, or from it; {place of a process: names of those that it reads}): when a value never changes, Verilator writes the number there, and the variable is not read any more"""
        made = self.spread({v for p in parts for v in p.writes}); out = {}
        for p in self.parts:
            for v in p.reads & made:
                for x in p.locs: out.setdefault(x, set()).add(self.names.get(v))
        return {self.names.get(v) for v in made}, out
