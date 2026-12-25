"""Where Verilator, and we with it, do not do what the standard says (IEEE 1800). Our values are those of Verilator, that is what the customer compares with, so no comparison sees anything: only another
simulator, or the real chip, gives another value. Whoever uses the circuit has to know. These are the forms that can be read in the source; those that need the values are in execute.py (`against`) and in
netlist.py. They excuse nothing (Netlist.remarks gives them no variables): no difference with Verilator is ever explained by them."""
import re

from tree import place, walk

SELECTS = {"SELBIT", "SELEXTRACT", "SELPLUS", "SELMINUS"}
UNTYPED = "a parameter without a type that is given a value of another width or sign: for the standard it takes them from the value, Verilator (and this circuit) may keep 32 bits"
CASES = {"CASE", "CASEZ", "CASEX"}
SURE = {   # for operands from a to b and from c to d: (always true, never true)
    "LT": lambda a, b, c, d: (b < c, a >= d), "GT": lambda a, b, c, d: (a > d, b <= c), "LTE": lambda a, b, c, d: (b <= c, a > d), "GTE": lambda a, b, c, d: (a >= d, b < c),
    "EQ": lambda a, b, c, d: (a == b == c == d, b < c or d < a), "NEQ": lambda a, b, c, d: (b < c or d < a, a == b == c == d), "LOGNOT": lambda a, b, c, d: (a == b == 0, a > 0 or b < 0),
    "LOGAND": lambda a, b, c, d: ((a > 0 or b < 0) and (c > 0 or d < 0), a == b == 0 or c == d == 0), "LOGOR": lambda a, b, c, d: (a > 0 or b < 0 or c > 0 or d < 0, a == b == c == d == 0)}
SURE |= {k + "S": SURE[k] for k in ("LT", "GT", "LTE", "GTE")}


def against(t, alone=False):
    """[remark] for the tree t (tree.Tree). alone: everything starts on the same clock, as it comes in, so that a delay before a register changes (`q <= #1 d`) is seen by nobody"""
    root = t.written(); every = used(t, root); at = {x["addr"]: x for x in every if "addr" in x}; out = {}
    started = {p["loc"] for a in t.active if any(x["edgeType"] in ("CHANGED", "POS", "NEG", "BOTH") for x in t.senses(a)) for p in a.get("stmtsp", [])}   # what is still a process with a list, and starts only for that
    note = lambda what, n: out.setdefault(what, set()).add(place(n))   # noqa: E731
    for p in every:
        if p["type"] != "ALWAYS": continue
        items = [s for x in p.get("sentreep", []) for s in x.get("sensesp", [])]; kinds = {s["edgeType"] for s in items}
        if "COMBO_STAR" in kinds and p.get("keyword") == "always" and hidden(p, at): note("an `always @*` that calls a function that reads other variables by itself: for the standard it does not start when only those change, for Verilator and here it does", p)
        if "CHANGED" in kinds and p["loc"] not in started and any(s["edgeType"] == "CHANGED" and s["sensp"][0]["type"] not in ("VARREF", "VARXREF") and partial(s["sensp"][0], items) for s in items): note("a process that starts on a part of a signal, or on something worked out from it: Verilator, and this circuit, take it for plain logic, that changes when any bit of the signal does", p)
        for k, s in enumerate(items):
            if any(clash(s, q) for q in items[:k]): note("a process that starts twice on the same signal, with different `iff` conditions: Verilator keeps only one of them, and so does this circuit", p)
    pulled = {x["name"] for n in every if n["type"] == "PULL" for x in walk(n) if x["type"] == "VARREF"}; silent = {id(d) for p in every if alone and p["type"] == "ALWAYS" and any(s["edgeType"] in ("POS", "NEG", "BOTH") for x in p.get("sentreep", []) for s in x.get("sensesp", [])) for n in walk(p) if n["type"] == "ASSIGNDLY" for d in n.get("timingControlp", [])}
    silent |= {id(d) for n in every if n["type"] == "SEXPR" for d in n.get("delayp", [])}   # `##1` in an assertion: ticks, not a delay of the circuit
    supply = {x["name"] for x in every if x["type"] == "VAR" and x.get("varType") in ("SUPPLY0", "SUPPLY1")}; target = lambda n: {y["name"] for y in walk(n["lhsp"][0]) if y["type"] == "VARREF"}   # noqa: E731
    silent |= {id(x) for n in every if n["type"] == "ASSIGNW" for x in [*(n.get("strengthSpecp", []) if target(n) & supply else ()), *(walk(n["rhsp"][0]) if target(n) & pulled else ())]}
    for n in every:
        if n["type"] == "DELAY" and id(n) not in silent: note("a delay (#): for this circuit, as for Verilator with --no-timing, no time goes by there; for the standard, and for Verilator with --timing, who looks in the meantime sees the old value", n)
        if n["type"].startswith("ASSIGN") and any(d["type"] != "DELAY" for d in n.get("timingControlp", [])): note("an assignment that waits for an edge or an event before it writes (`q <= @(posedge clk) d`): for this circuit, as for Verilator with --no-timing, it does not wait; for the standard, and for Verilator with --timing, it writes later", n)
        if n["type"] == "STRENGTHSPEC" and id(n) not in silent: note("a wire driven with a strength (weak, pull): Verilator and this circuit may keep the weak value also when a strong one is there", n)
        if n["type"] in ("BUFIF0", "BUFIF1", "NOTIF0", "NOTIF1") and id(n) not in silent: note("a wire that may be left without a value (z): Verilator and this circuit give 0 there", n)
        if n["type"] == "PIN" and not n.get("exprp") and at.get(n.get("modVarp"), {}).get("direction") == "INPUT" and not (v := at[n["modVarp"]]).get("hasUserInit") and v.get("varType") not in ("TRI0", "TRI1", "SUPPLY1"): note("an input of a module that nothing is connected to: it is z for the standard, 0 for Verilator and here", n)
    inside = {id(x) for c in every if c["type"] in CASES for i in c.get("itemsp", []) for k in i.get("condsp", []) for x in walk(k)} | {id(x) for n in every if n["type"] in ("EQWILD", "NEQWILD", "EQCASE", "NEQCASE", "INSIDE", "INSIDERANGE") for x in walk(n)}
    driven = {id(x) for n in every if n["type"] == "ASSIGNW" for x in walk(n["rhsp"][0])}; digits = lambda n: n.get("name", "").rpartition("'")[2].lower() if n["type"] == "CONST" else ""   # noqa: E731
    open_ = {x for n in every if n["type"] == "ASSIGNW" and any("z" in digits(y) or y["type"] in ("BUFIF0", "BUFIF1", "NOTIF0", "NOTIF1") for y in walk(n["rhsp"][0])) for x in target(n)}   # the wires that may really be z: there the comparison is right
    for n in every:
        if n["type"] in ("EQCASE", "NEQCASE") and any("z" in digits(x) for x in walk(n)) and not any(x["type"] in ("VARREF", "VARXREF") and x["name"] in open_ for x in walk(n)): note("a comparison with z (=== or !==) of something that is always 0 or 1: for Verilator and here a 0 is equal to z, for the standard it is not", n)
        if n["type"] in ("EQ", "NEQ") and any("x" in digits(n[k][0]) for k in ("lhsp", "rhsp")): note("a comparison (== or !=) with a number that has digits x: for the standard it is never true, for Verilator and here those digits are 0", n)
        if "z" in digits(n) and id(n) not in inside | silent:   # silent: with a pullup or a pulldown it is right, the other driver wins
            note("a wire that may be left without a value (z): Verilator and this circuit give 0 there" if id(n) in driven else "a value with digits z: they are 0 for Verilator and here", n)
    if t.source:   # the parser of Verilator leaves nothing of them in the tree
        used_here = {m.get("origName") or m["name"] for m in every if m["type"] == "MODULE"}
        for f in t.source[0]:
            with open(f, errors="replace") as h: text = re.sub(r"//[^\n]*|/\*.*?\*/|\"(?:\\.|[^\"\\\n])*\"", lambda m: re.sub(r"[^\n]", " ", m[0]), h.read(), flags=re.S)
            for m in re.finditer(r"\b(?:module|macromodule)\s+(?:automatic\s+|static\s+)?(\w+)(.*?)\bendmodule\b", text, re.S):
                if m[1] in used_here and (x := re.search(r"\bspecify\b", m[2])): note("a `specify` block: Verilator, and this circuit, leave out its delays and its timing checks", {"loc": f"a,{text.count(chr(10), 0, m.start(2) + x.start()) + 1}:1"})
    whole = {}   # (module, wire) -> its `assign`
    for m in every:
        joined = {n["name"] for n in m.get("stmtsp", []) if n["type"] == "VAR" and n.get("varType") in ("TRIAND", "TRIOR")} if m["type"] == "MODULE" else ()   # wand, wor: there the standard puts them together, and Verilator too
        for n in m.get("stmtsp", []) if m["type"] == "MODULE" else ():
            for x in walk(n) if n["type"] in ("ALWAYS", "ASSIGNW") else ():
                if x["type"] == "ASSIGNW" and x["lhsp"][0]["type"] == "VARREF" and x["lhsp"][0]["name"] not in joined and not target(x) & (pulled | open_): whole.setdefault((m["addr"], x["lhsp"][0]["name"]), []).append(x)
    for found in whole.values():
        if len(found) > 1 and not all(same(found[0]["rhsp"][0], x["rhsp"][0]) for x in found): note("a wire with more than one `assign`: Verilator and this circuit keep only one of them, for the standard it is x where they are not the same", found[1])
    first = [*walk(t.dumped("cells"))]; modules = {x["addr"]: x for x in first if x["type"] == "MODULE"}
    for c in first:
        if c["type"] == "DEFPARAM" and c.get("rhsp") and wider(c["rhsp"][0]) and any(x["name"] == c["name"] and untyped(x) for m in modules.values() for x in walk(m) if x["type"] == "VAR" and x.get("isGParam")): note(UNTYPED, c)
        if c["type"] != "CELL" or not c.get("paramsp") or c.get("modp") not in modules: continue
        given = [x for x in walk(modules[c["modp"]]) if x["type"] == "VAR" and x.get("isGParam")]; free = {x["name"] for x in given if untyped(x)}
        for p in c["paramsp"]:
            m = re.fullmatch(r"__paramNumber(\d+)", p["name"]); name = given[int(m.group(1)) - 1]["name"] if m and int(m.group(1)) <= len(given) else p["name"]
            if name in free and p.get("exprp") and wider(p["exprp"][0]): note(UNTYPED, p)
    return [f"{what}: {', '.join(sorted(x, key=lambda y: int(y.split()[-1]) if y.split()[-1].isdigit() else 0)[:3])}" for what, x in out.items()]


def used(t, root):
    """the nodes of the source, without the modules that the circuit does not use: a file may be a whole library"""
    modules = {x["addr"]: x for x in root.get("modulesp", [])}; todo = [x["addr"] for x in modules.values() if x["type"] != "MODULE" or not t.source or x["name"] == t.source[1]]
    if not any(modules[x]["type"] == "MODULE" for x in todo): return [*walk(root)]
    seen = set()
    while todo:
        k = todo.pop()
        if k not in seen and k in modules: seen.add(k); todo += [x["modp"] for x in walk(modules[k]) if x["type"] in ("CELL", "BIND") and x.get("modp")]
    return [x for k, v in root.items() if isinstance(v, list) for n in v if isinstance(n, dict) and (k != "modulesp" or n["addr"] in seen) for x in walk(n)]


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
    expression, and nobody can see any more that `m[i + 1]` had 32 bits. All the copies that a `generate` makes have the same place"""
    if t.selects is None:
        t.selects = {}; source = {x["loc"]: x["bitp"][0] for x in walk(t.written()) if x["type"] in SELECTS and x.get("bitp")}; t.wide = type(t)(t.dumped("width"), last=True)
        for x in alive(t.wide, t.wide.root):
            found = cut(t.wide, x, source); inside = x
            while not found and inside["type"] == "SEL" and inside["fromp"][0]["type"] == "SEL": inside = inside["fromp"][0]; found = cut(t.wide, inside, source)   # a field of an element of a vector: only one selection is left of the two
            if found: t.selects.setdefault(x["loc"], []).append((*found, outline(t.wide, x)))
    return t.selects


def outline(t, n):
    """the shape of what an element, or some bits, are taken from"""
    s = t.shape(n["fromp"][0].get("dtypep")); return s and (s.width, *s.dims)


def alive(t, root):
    """all the nodes, without what comes after a condition that is known never to be true (`if (P > 0) m[P - 1] <= d`)"""
    todo = [x for v in root.values() if isinstance(v, list) for x in v if isinstance(x, dict) and "type" in x]
    while todo:
        n = todo.pop(); dead = (); yield n
        if n["type"] in ("IF", "COND") and n.get("condp"):
            low, high = span(t, n["condp"][0], lambda *_: None); dead = ("thensp", "thenp") if low == high == 0 else ("elsesp", "elsep") if low > 0 or high < 0 else ()
        todo += [x for k, v in n.items() if isinstance(v, list) and k not in dead for x in v if isinstance(x, dict) and "type" in x]


def cut(wide, x, source):
    """(the whole expression, the bits that the array needs) of the index of x, or None if nothing of it is lost"""
    k = x["bitp"][0] if x["type"] == "ARRAYSEL" else x["lsbp"][0] if x["type"] == "SEL" else None; written = source.get(x["loc"], {}); kind = written.get("type")
    if not k: return None
    w = wide.shape(k["dtypep"]).width
    if k["type"] == "CONST":
        if kind == "CASTPARSE" and None not in (x := [number(y) for v in written.values() if isinstance(v, list) for y in v]) and len(x) == 2: written = {"type": "CONST", "name": f"64'h{x[0] & (1 << x[1]) - 1:x}"}   # m[4'(7)]
        return (written, w) if number(written) is not None else None   # already cut: only the source has all of it
    if k["type"] == "VARREF": return (k, w) if span(wide, k, lambda *_: None)[0] < 0 else None   # with a sign: Verilator takes the negative ones for large ones
    if k["type"] != "SEL" or number(k["lsbp"][0]) != 0: return None
    if k["loc"] != k["fromp"][0]["loc"] and not (kind in ("SIGNED", "UNSIGNED") and k["loc"] == written["loc"]): return None   # a field of a struct, or bits that somebody has chosen
    size = written["dtp"][0] if kind == "CASTPARSE" else None
    return None if size and (size["type"] != "CONST" or (number(size) or 0) <= w) and k["loc"] != x["loc"] else (k["fromp"][0], w)   # m[4'(n)]: the cut is that of the source


def fitting(t, place, index, leaf, key, array):
    """[(width, always)] of the array, among those of the indexes written at this place, that the index may be too large for, or always is. index: its value, if it is only one. leaf: as in `span`; key: what it knows; array: its shape,
    because another copy of the module may have another one. They are kept, because each round of a loop in each copy of a `generate` asks for the same ones"""
    asked = place, index is None, key, array
    if asked not in t.fits:
        found = t.fits[asked] = set() if index is None else {}; there = cuts(t).get(place, ())
        for x, w, _ in [y for y in there if y[2] == array] or there:
            low, high = span(t.wide, x, leaf); good = low >= 0 and high < 1 << w
            if index is None: found |= set() if good else {(w, low >= 1 << w or high < 0)}
            elif low == high: at = low & (1 << w) - 1; found[at] = found.get(at) or (None if good else w)   # by its value: other copies may have other parameters. One that is wrong is enough
            elif not good: found[None] = w   # the bits that are left are always the same, those that are cut are not
    found = t.fits[asked]
    return found if index is None else {(w, True) for w in (found.get(index), found.get(None)) if w}


def span(t, n, leaf):
    """the smallest and the largest value that an expression of the tree t may have; leaf: the same for a variable, or None"""
    shape = t.shape(n.get("dtypep")); w = shape.width if shape else 64; signed = t.struct(t.at.get(n.get("dtypep"), {})).get("signed", False) or "'s" in n.get("name", "") or "?s" in n.get("name", "")
    whole = (-(1 << w - 1), (1 << w - 1) - 1) if signed else (0, (1 << w) - 1); op = n["type"]
    if op == "CONST":
        x = number(n)
        if x is None: return whole
        x -= x >> w - 1 << w if signed else 0; return x, x
    if shape is None or shape.dims or op == "ARRAYSEL": return whole   # an element of an array, not a number made of numbers
    if op == "VARREF":
        d = t.at.get(n.get("varp"), {}); given = (d.get("valuep") or [{}])[0] if d.get("isParam") else {}
        return span(t, given, leaf) if given.get("type") == "CONST" else leaf(n, w, signed) or whole
    inside = [span(t, n[k][0], leaf) for k in ("condp", "lhsp", "rhsp", "fromp", "thenp", "elsep") if n.get(k)]; chosen = inside.pop(0) if n.get("condp") else (0, 1)
    if not inside: return whole
    a, b = inside[0][0], inside[0][1]; c, d = inside[1] if len(inside) > 1 else (0, 0); low, high = whole
    if op == "ADD": low, high = a + c, b + d
    elif op == "SUB": low, high = a - d, b - c
    elif op in ("MUL", "MULS"): low, high = min(a * c, a * d, b * c, b * d), max(a * c, a * d, b * c, b * d)
    elif op in ("EXTEND", "EXTENDS", "SIGNED", "UNSIGNED"): low, high = a, b
    elif op == "NEGATE": low, high = -b, -a
    elif op == "COND": low, high = (a, b) if chosen[0] > 0 or chosen[1] < 0 else (c, d) if chosen == (0, 0) else (min(a, c), max(b, d))
    elif op in SURE:
        (yes, no) = SURE[op](a, b, c, d); low, high = int(yes), int(not no)
    elif op == "SEL" and number(n["lsbp"][0]) == 0: low, high = a, b
    elif min(a, c) >= 0:
        if op == "SHIFTL" and c == d < 64: low, high = a << c, b << c
        elif op in ("SHIFTR", "SHIFTRS"): low, high = a >> min(d, 64), b >> min(c, 64)
        elif op == "AND": low, high = 0, min(b, d)
        elif op in ("OR", "XOR"): low, high = max(a, c) if op == "OR" else 0, (1 << max(b, d).bit_length()) - 1
        elif op in ("MODDIV", "MODDIVS") and c > 0: low, high = 0, min(b, d - 1)
        elif op in ("DIV", "DIVS") and c > 0: low, high = a // d, b // c
        elif op == "CONCAT": m = t.shape(n["rhsp"][0]["dtypep"]).width; low, high = a << m | c, b << m | d
    return (low, high) if whole[0] <= low and high <= whole[1] else whole


def number(n):
    """the value of a CONST, also as the tree of the source writes one that has no width (?32?sh7)"""
    m = re.fullmatch(r"\??\d+['?]s?h([0-9a-f]+)", n.get("name", "")) if n.get("type") == "CONST" else None
    return int(m.group(1), 16) if m else None
