"""Where Verilator, and we with it, do not do what the standard says (IEEE 1800). Our values are those of Verilator, that is what the customer compares with, so no comparison sees anything: only another
simulator, or the real chip, gives another value. Whoever uses the circuit has to know. These are the forms that can be read in the source; those that need the values are in execute.py (`against`) and in
netlist.py. They excuse nothing (Netlist.remarks gives them no variables): no difference with Verilator is ever explained by them."""
import re

from tree import place, walk

SELECTS = {"SELBIT", "SELEXTRACT", "SELPLUS", "SELMINUS"}
CASES = {"CASE", "CASEZ", "CASEX"}


def against(t):
    """[remark] for the tree t (tree.Tree)"""
    root = t.written(); every = [*walk(root)]; at = {x["addr"]: x for x in every if "addr" in x}; out = {}
    note = lambda what, n: out.setdefault(what, set()).add(place(n))   # noqa: E731
    for p in every:
        if p["type"] != "ALWAYS": continue
        items = [s for x in p.get("sentreep", []) for s in x.get("sensesp", [])]; kinds = {s["edgeType"] for s in items}
        if "COMBO_STAR" in kinds and p.get("keyword") == "always" and hidden(p, at): note("an `always @*` that calls a function that reads other variables by itself: for the standard it does not start when only those change, for Verilator and here it does", p)
        if "CHANGED" in kinds and any(s["edgeType"] == "CHANGED" and s["sensp"][0]["type"] in SELECTS and partial(s["sensp"][0], items) for s in items): note("a process that starts on a part of a signal: for Verilator and here it starts when any bit of the signal changes", p)
        for k, s in enumerate(items):
            if any(clash(s, q) for q in items[:k]): note("a process that starts twice on the same signal, with different `iff` conditions: Verilator keeps only one of them, and so does this circuit", p)
    for n in every:
        if n["type"] == "PIN" and not n.get("exprp") and at.get(n.get("modVarp"), {}).get("direction") == "INPUT": note("an input of a module that nothing is connected to: it is z for the standard, 0 for Verilator and here", n)
    inside = {id(x) for c in every if c["type"] in CASES for i in c.get("itemsp", []) for k in i.get("condsp", []) for x in walk(k)} | {id(x) for n in every if n["type"] in ("EQWILD", "NEQWILD", "EQCASE", "NEQCASE", "INSIDE", "INSIDERANGE") for x in walk(n)}
    driven = {id(x) for n in every if n["type"] == "ASSIGNW" for x in walk(n["rhsp"][0])}
    for n in every:
        if n["type"] == "CONST" and "z" in n.get("name", "").rpartition("'")[2].lower() and id(n) not in inside:
            note("a wire that may be left without a value (z): Verilator and this circuit give 0 there" if id(n) in driven else "a value with digits z: they are 0 for Verilator and here", n)
    first = [*walk(t.dumped("cells"))]; modules = {x["addr"]: x for x in first if x["type"] == "MODULE"}
    for c in first:
        if c["type"] != "CELL" or not c.get("paramsp") or c.get("modp") not in modules: continue
        given = [x for x in walk(modules[c["modp"]]) if x["type"] == "VAR" and x.get("isGParam")]; free = {x["name"] for x in given if all(d["type"] == "BASICDTYPE" and d.get("keyword") == "LOGIC_IMPLICIT" and not d.get("rangep") for d in x.get("childDTypep", []))}   # those without a type of their own
        for p in c["paramsp"]:
            m = re.fullmatch(r"__paramNumber(\d+)", p["name"]); name = given[int(m.group(1)) - 1]["name"] if m and int(m.group(1)) <= len(given) else p["name"]
            if name in free and p.get("exprp") and wider(p["exprp"][0]): note("a parameter without a type that is given a value of another width or sign: for the standard it takes them from the value, Verilator (and this circuit) may keep 32 bits", p)
    return [f"{what}: {', '.join(sorted(x, key=lambda y: int(y.split()[-1]) if y.split()[-1].isdigit() else 0)[:3])}" for what, x in out.items()]


def hidden(p, at):
    """process p calls a function that reads a variable of the module that p itself does not read"""
    own = {x.get("varp") for x in walk(p) if x["type"] in ("VARREF", "VARXREF") and x.get("access") != "WR"}; seen, todo = set(), [x.get("taskp") for x in walk(p) if x["type"] in ("FUNCREF", "TASKREF")]; local, read = set(), set()
    while todo:
        f = at.get(todo.pop())
        if f is None or f["addr"] in seen: continue
        seen.add(f["addr"])
        for x in walk(f):
            if x["type"] == "VAR": local.add(x["addr"])
            elif x["type"] in ("VARREF", "VARXREF") and x.get("access") != "WR": read.add(x.get("varp"))
            elif x["type"] in ("FUNCREF", "TASKREF"): todo.append(x.get("taskp"))
    written = {x.get("varp") for x in walk(p) if x["type"] in ("VARREF", "VARXREF") and x.get("access") in ("WR", "RW")}
    return any(v not in own | local | written and not fixed(at.get(v, {})) for v in read)


def fixed(v): return v.get("isParam") or v.get("varType") == "GENVAR" or v.get("isConst")


def partial(n, items):
    """this selection is not all that the process starts on of its variable"""
    v = next((x.get("varp") for x in walk(n) if x["type"] in ("VARREF", "VARXREF")), None)
    return not any(s["sensp"][0]["type"] in ("VARREF", "VARXREF") and s["sensp"][0].get("varp") == v for s in items if s.get("sensp"))


def same(a, b):
    """two expressions with the same text"""
    if a["type"] != b["type"] or a.get("varp") != b.get("varp") or a["type"] in ("CONST",) and a.get("name") != b.get("name"): return False
    x, y = ([z for v in n.values() if isinstance(v, list) for z in v if isinstance(z, dict)] for n in (a, b)); return len(x) == len(y) and all(map(same, x, y))


def clash(s, q):
    if not s.get("sensp") or not q.get("sensp") or not same(s["sensp"][0], q["sensp"][0]) or not (s.get("condp") or q.get("condp")): return False
    return not (s.get("condp") and q.get("condp") and s["edgeType"] == q["edgeType"] and same(s["condp"][0], q["condp"][0]))


def wider(n):
    """a constant expression whose width or sign Verilator may not give to a parameter without a type: '0, '1, or an operation on numbers that are not of 32 bits with a sign"""
    names = [x.get("name", "") for x in walk(n) if x["type"] == "CONST"]
    if n["type"] == "CONST" and re.match(r"1'", n.get("name", "")): return True   # any other plain number is right
    return any(x.startswith("'") for x in names) or n["type"] != "CONST" and any(not x.lstrip("?").startswith("32") or "'s" not in x and "?s" not in x for x in names)


def wraps(t, n):
    """n: the index of an element or of a bit in the tree after `active`. Its value before Verilator took only the bits that the array needs, as (node, lowest bit that was dropped, the one after the last, None if it is the end of the node); None if nothing was"""
    low = number(n["lsbp"][0]) if n["type"] == "SEL" else None
    if low is None: return None
    if t.selects is None:
        t.selects = {}
        for x in walk(t.written()):
            if x["type"] in SELECTS: t.selects[x["loc"]] = x
    own = t.selects.get(n["loc"]); w = n.get("widthConst")
    if not w: return None
    if own is None: return (n["fromp"][0], w, None) if low == 0 else None
    if own["type"] == "SELBIT": return None
    ends = [number(x) for k in ("leftp", "rightp", "widthp") for x in own.get(k, [])]
    if own["type"] != "SELEXTRACT" or len(ends) < 2 or None in ends[:2]: return None
    return (n["fromp"][0], low + w, low + abs(ends[0] - ends[1]) + 1) if abs(ends[0] - ends[1]) + 1 > w else None


def number(n):
    """the value of a CONST, also as the tree of the source writes one that has no width (?32?sh7)"""
    m = re.fullmatch(r"\??\d+['?]s?h([0-9a-f]+)", n.get("name", "")) if n["type"] == "CONST" else None
    return int(m.group(1), 16) if m else None
