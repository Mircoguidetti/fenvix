"""Where Verilator, and we with it, do not do what the standard says (IEEE 1800). Our values are those of Verilator, that is what the customer compares with, so no comparison sees anything: only another
simulator, or the real chip, gives another value. Whoever uses the circuit has to know. These are the forms that can be read in the source; those that need the values are in execute.py (`against`) and in
netlist.py. They excuse nothing (Netlist.remarks gives them no variables): no difference with Verilator is ever explained by them."""
import re

from tree import place, walk

SELECTS = {"SELBIT", "SELEXTRACT", "SELPLUS", "SELMINUS"}
UNTYPED = "a parameter without a type that is given a value of another width or sign: for the standard it takes them from the value, Verilator (and this circuit) may keep 32 bits"
CASES = {"CASE", "CASEZ", "CASEX"}


def against(t):
    """[remark] for the tree t (tree.Tree)"""
    root = t.written(); every = [*walk(root)]; at = {x["addr"]: x for x in every if "addr" in x}; out = {}
    started = {p["loc"] for a in t.active if any(x["edgeType"] in ("CHANGED", "POS", "NEG", "BOTH") for x in t.senses(a)) for p in a.get("stmtsp", [])}   # what is still a process with a list, and starts only for that
    note = lambda what, n: out.setdefault(what, set()).add(place(n))   # noqa: E731
    for p in every:
        if p["type"] != "ALWAYS": continue
        items = [s for x in p.get("sentreep", []) for s in x.get("sensesp", [])]; kinds = {s["edgeType"] for s in items}
        if "COMBO_STAR" in kinds and p.get("keyword") == "always" and hidden(p, at): note("an `always @*` that calls a function that reads other variables by itself: for the standard it does not start when only those change, for Verilator and here it does", p)
        if "CHANGED" in kinds and p["loc"] not in started and any(s["edgeType"] == "CHANGED" and s["sensp"][0]["type"] not in ("VARREF", "VARXREF") and partial(s["sensp"][0], items) for s in items): note("a process that starts on a part of a signal, or on something worked out from it: Verilator, and this circuit, take it for plain logic, that changes when any bit of the signal does", p)
        for k, s in enumerate(items):
            if any(clash(s, q) for q in items[:k]): note("a process that starts twice on the same signal, with different `iff` conditions: Verilator keeps only one of them, and so does this circuit", p)
    for n in every:
        if n["type"] in ("BUFIF0", "BUFIF1", "NOTIF0", "NOTIF1"): note("a wire that may be left without a value (z): Verilator and this circuit give 0 there", n)
        if n["type"] == "PIN" and not n.get("exprp") and at.get(n.get("modVarp"), {}).get("direction") == "INPUT": note("an input of a module that nothing is connected to: it is z for the standard, 0 for Verilator and here", n)
    inside = {id(x) for c in every if c["type"] in CASES for i in c.get("itemsp", []) for k in i.get("condsp", []) for x in walk(k)} | {id(x) for n in every if n["type"] in ("EQWILD", "NEQWILD", "EQCASE", "NEQCASE", "INSIDE", "INSIDERANGE") for x in walk(n)}
    driven = {id(x) for n in every if n["type"] == "ASSIGNW" for x in walk(n["rhsp"][0])}
    for n in every:
        if n["type"] == "CONST" and "z" in n.get("name", "").rpartition("'")[2].lower() and id(n) not in inside:
            note("a wire that may be left without a value (z): Verilator and this circuit give 0 there" if id(n) in driven else "a value with digits z: they are 0 for Verilator and here", n)
    first = [*walk(t.dumped("cells"))]; modules = {x["addr"]: x for x in first if x["type"] == "MODULE"}
    for c in first:
        if c["type"] == "DEFPARAM" and c.get("rhsp") and wider(c["rhsp"][0]) and any(x["name"] == c["name"] and untyped(x) for m in modules.values() for x in walk(m) if x["type"] == "VAR" and x.get("isGParam")): note(UNTYPED, c)
        if c["type"] != "CELL" or not c.get("paramsp") or c.get("modp") not in modules: continue
        given = [x for x in walk(modules[c["modp"]]) if x["type"] == "VAR" and x.get("isGParam")]; free = {x["name"] for x in given if untyped(x)}
        for p in c["paramsp"]:
            m = re.fullmatch(r"__paramNumber(\d+)", p["name"]); name = given[int(m.group(1)) - 1]["name"] if m and int(m.group(1)) <= len(given) else p["name"]
            if name in free and p.get("exprp") and wider(p["exprp"][0]): note(UNTYPED, p)
    return [f"{what}: {', '.join(sorted(x, key=lambda y: int(y.split()[-1]) if y.split()[-1].isdigit() else 0)[:3])}" for what, x in out.items()]


def untyped(x):
    """a parameter without a type of its own"""
    return all(d["type"] == "BASICDTYPE" and d.get("keyword") == "LOGIC_IMPLICIT" and not d.get("rangep") for d in x.get("childDTypep", []))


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


def cuts(t):
    """{place of an index: [(its expression, the bits that the array needs)]} for the indexes that have more bits than that, from the tree of the pass `width`: later Verilator moves the cut inside of the
    expression, and nobody can see any more that `m[i + 1]` had 32 bits"""
    if t.selects is None:
        t.selects = {}; source = {x["loc"]: x["bitp"][0]["type"] for x in walk(t.written()) if x["type"] in SELECTS and x.get("bitp")}; t.wide = type(t)(t.dumped("width"), last=True)
        for x in walk(t.wide.root):
            k = x["bitp"][0] if x["type"] == "ARRAYSEL" else x["lsbp"][0] if x["type"] == "SEL" else None
            if not k or k["type"] != "SEL" or number(k["lsbp"][0]) != 0 or k["loc"] != k["fromp"][0]["loc"]: continue   # a field of a struct, or bits that somebody has chosen
            if source.get(x["loc"], "").startswith("CAST") and k["fromp"][0]["type"] != "SEL": continue
            t.selects.setdefault(x["loc"], []).append((k["fromp"][0], t.wide.shape(k["dtypep"]).width))
    return t.selects


def span(t, n, leaf):
    """the smallest and the largest value that an expression of the tree t may have; leaf: the same for a variable, or None"""
    shape = t.shape(n.get("dtypep")); w = shape.width if shape else 64; signed = t.struct(t.at.get(n.get("dtypep"), {})).get("signed", False) or "'s" in n.get("name", "") or "?s" in n.get("name", "")
    whole = (-(1 << w - 1), (1 << w - 1) - 1) if signed else (0, (1 << w) - 1); op = n["type"]
    if op == "CONST":
        x = number(n)
        if x is None: return whole
        x -= x >> w - 1 << w if signed else 0; return x, x
    if shape is None or shape.dims or op == "ARRAYSEL": return whole   # an element of an array, not a number made of numbers
    if op == "VARREF": return leaf(n, w, signed) or whole
    inside = [span(t, n[k][0], leaf) for k in ("lhsp", "rhsp", "fromp", "thenp", "elsep") if n.get(k)]
    if not inside: return whole
    a, b = inside[0][0], inside[0][1]; c, d = inside[1] if len(inside) > 1 else (0, 0); low, high = whole
    if op == "ADD": low, high = a + c, b + d
    elif op == "SUB": low, high = a - d, b - c
    elif op in ("MUL", "MULS"): low, high = min(a * c, a * d, b * c, b * d), max(a * c, a * d, b * c, b * d)
    elif op in ("EXTEND", "EXTENDS", "SIGNED", "UNSIGNED"): low, high = a, b
    elif op == "COND": low, high = min(a, c), max(b, d)
    elif op == "SEL" and number(n["lsbp"][0]) == 0: low, high = a, b
    elif min(a, c) >= 0:
        if op == "SHIFTL" and c == d < 64: low, high = a << c, b << c
        elif op in ("SHIFTR", "SHIFTRS"): low, high = a >> min(d, 64), b >> min(c, 64)
        elif op == "AND": low, high = 0, min(b, d)
        elif op in ("OR", "XOR"): low, high = 0, (1 << max(b, d).bit_length()) - 1
        elif op in ("MODDIV", "MODDIVS") and c > 0: low, high = 0, min(b, d - 1)
        elif op in ("DIV", "DIVS") and c > 0: low, high = a // d, b // c
        elif op == "CONCAT": m = t.shape(n["rhsp"][0]["dtypep"]).width; low, high = a << m | c, b << m | d
    return (low, high) if whole[0] <= low and high <= whole[1] else whole


def number(n):
    """the value of a CONST, also as the tree of the source writes one that has no width (?32?sh7)"""
    m = re.fullmatch(r"\??\d+['?]s?h([0-9a-f]+)", n.get("name", "")) if n["type"] == "CONST" else None
    return int(m.group(1), 16) if m else None
