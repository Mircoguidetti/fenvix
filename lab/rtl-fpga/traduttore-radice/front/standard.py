"""Where Verilator, and we with it, do not do what the standard says (IEEE 1800). Our values are those of Verilator, that is what the customer compares with, so no comparison sees anything: only another
simulator, or the real chip, gives another value. Whoever uses the circuit has to know. These are the forms that can be read in the source; those that need the values are in execute.py (`against`) and in
netlist.py. They excuse nothing (Netlist.remarks gives them no variables): no difference with Verilator is ever explained by them."""
import itertools
import re

from graph import ones
from tree import place, preprocessed, walk

SELECTS = {"SELBIT", "SELEXTRACT", "SELPLUS", "SELMINUS"}
UNTYPED = "a parameter without a type that is given a value of another width or sign: for the standard it takes them from the value, Verilator (and this circuit) may keep 32 bits"
PLAIN = {"CONST", "EXTEND", "EXTENDS", "SEL", "VARREF", "MUL", "MULS", "SHIFTL", "SIGNED", "UNSIGNED"}   # what Verilator changes one into the other without losing anything
CASES = {"CASE", "CASEZ", "CASEX"}
STILL = {"SIGNED", "UNSIGNED"}   # casts that change no bit
SURE = {   # for operands from a to b and from c to d: (always true, never true)
    "LT": lambda a, b, c, d: (b < c, a >= d), "GT": lambda a, b, c, d: (a > d, b <= c), "LTE": lambda a, b, c, d: (b <= c, a > d), "GTE": lambda a, b, c, d: (a >= d, b < c),
    "EQ": lambda a, b, c, d: (a == b == c == d, b < c or d < a), "NEQ": lambda a, b, c, d: (b < c or d < a, a == b == c == d), "LOGNOT": lambda a, b, c, d: (a == b == 0, a > 0 or b < 0),
    "LOGAND": lambda a, b, c, d: ((a > 0 or b < 0) and (c > 0 or d < 0), a == b == 0 or c == d == 0), "LOGOR": lambda a, b, c, d: (a > 0 or b < 0 or c > 0 or d < 0, a == b == c == d == 0)}
COMPARED = {"EQ", "NEQ", "LT", "GT", "LTE", "GTE", "LTS", "GTS", "LTES", "GTES"}
UNSIGNED_TOO = COMPARED | {"ADD", "SUB", "MUL", "DIV", "MODDIV", "AND", "OR", "XOR", "COND"}
SURE |= {k + "S": SURE[k] for k in ("LT", "GT", "LTE", "GTE")}


def against(t, alone=False):
    """[remark] for the tree t (tree.Tree). alone: everything starts on the same clock, as it comes in, so that a delay before a register changes (`q <= #1 d`) is seen by nobody"""
    root = t.written(); every = used(t, root); at = {x["addr"]: x for x in every if "addr" in x}; out = {}
    started = {p["loc"] for a in t.active if any(x["edgeType"] in ("CHANGED", "POS", "NEG", "BOTH") for x in t.senses(a)) for p in a.get("stmtsp", [])}   # what is still a process with a list, and starts only for that
    declared = {x.get("varp") for n in every if n["type"] == "INITIALSTATIC" for y in walk(n) if y["type"] == "ASSIGN" for x in walk(y["lhsp"][0]) if x["type"] == "VARREF"}   # they have a value in their declaration
    set_first = {x.get("varp") for n in every if n["type"] == "INITIAL" for x in walk(n) if x["type"] in ("VARREF", "VARXREF") and x.get("access") in ("WR", "RW")}   # and these from an `initial`
    note = lambda what, n: out.setdefault(what, set()).add(place(n))   # noqa: E731
    for p in every:
        if p["type"] != "ALWAYS": continue
        items = [s for x in p.get("sentreep", []) for s in x.get("sensesp", [])]; kinds = {s["edgeType"] for s in items}
        if p.get("keyword") == "always" and ("COMBO_STAR" in kinds or kinds == {"CHANGED"}) and p["loc"] not in started:
            read, wrote = reached(p, at); heard = read if "COMBO_STAR" in kinds else {x.get("varp") for s in items for x in walk(s) if x["type"] in ("VARREF", "VARXREF")}; heard = {v for v in heard if not fixed(at.get(v, {}))}
            if heard <= declared - set_first and wrote & (declared | set_first): note("a process of logic (`always @*`, or with a list of signals) that reads nothing, or only variables with a value in their declaration, and writes one that has a value at the beginning: for the standard it does not start before one of them changes, and until then that value stays, for Verilator and here it runs at once", p)
        if "COMBO_STAR" in kinds and p.get("keyword") == "always" and hidden(p, at): note("an `always @*` that calls a function that reads other variables by itself: for the standard it does not start when only those change, for Verilator and here it does", p)
        if "CHANGED" in kinds and p["loc"] not in started and any(s["edgeType"] == "CHANGED" and s["sensp"][0]["type"] not in ("VARREF", "VARXREF") and partial(s["sensp"][0], items) for s in items): note("a process that starts on a part of a signal, or on something worked out from it: Verilator, and this circuit, take it for plain logic, that changes when any bit of the signal does", p)
        for k, s in enumerate(items):
            if any(clash(s, q) for q in items[:k]): note("a process that starts twice on the same signal, with different `iff` conditions: Verilator keeps only one of them, and so does this circuit", p)
    pulled = {x["name"] for n in every if n["type"] == "PULL" for x in walk(n) if x["type"] == "VARREF"}; silent = {id(d) for p in every if alone and p["type"] == "ALWAYS" and any(s["edgeType"] in ("POS", "NEG", "BOTH") for x in p.get("sentreep", []) for s in x.get("sensesp", [])) for n in walk(p) if n["type"] == "ASSIGNDLY" for d in n.get("timingControlp", [])}
    for p in every if silent else ():   # `y <= #1 a; y <= b`: the first one comes last
        if p["type"] != "ALWAYS": continue
        by_name = {}
        for n in walk(p):
            if n["type"] == "ASSIGNDLY":
                for y in walk(n["lhsp"][0]):
                    if y["type"] in ("VARREF", "VARXREF") and y.get("access") != "RD": by_name.setdefault(y["name"], []).append(n)
        for found in by_name.values():
            if any(not same_delay(found[0], n) for n in found): silent -= {id(d) for n in found for d in n.get("timingControlp", [])}
    silent |= {id(d) for n in every if n["type"] == "SEXPR" for d in n.get("delayp", [])}   # `##1` in an assertion: ticks, not a delay of the circuit
    supply = {x["name"] for x in every if x["type"] == "VAR" and x.get("varType") in ("SUPPLY0", "SUPPLY1")}; target = lambda n: {y["name"] for y in walk(n["lhsp"][0]) if y["type"] == "VARREF"}   # noqa: E731
    silent |= {id(x) for n in every if n["type"] == "ASSIGNW" for x in [*(n.get("strengthSpecp", []) if target(n) & supply else ()), *(walk(n["rhsp"][0]) if target(n) & pulled else ())]}
    for n in every:
        if n["type"] in ("ASSIGNW", "PIN") and hidden(n, at): note("an `assign`, or a port, with a function that reads other variables by itself: for the standard it is worked out again only when something that is written in it changes, for Verilator and here also when only those do", n)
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
        if n["type"] in COMPARED and any("x" in digits(y) for k in ("lhsp", "rhsp") for y in valued(n[k][0], at)): note("a comparison (==, !=, <, >...) with a number that has digits x: for the standard it is never true, for Verilator and here those digits are 0", n)
        if n["type"] == "INSIDE" and any(i["type"] in ("VARREF", "VARXREF") and any("x" in digits(y) for v in at.get(i.get("varp"), {}).get("valuep") or () for y in valued(v, at)) for i in n.get("itemsp", [])): note("`inside` with an array that has digits x: for the standard they are equal to anything, for Verilator and here they are 0", n)
        if "z" in digits(n) and id(n) not in inside | silent:   # silent: with a pullup or a pulldown it is right, the other driver wins
            note("a wire that may be left without a value (z): Verilator and this circuit give 0 there" if id(n) in driven else "a value with digits z: they are 0 for Verilator and here", n)
    inner = {i["loc"] for n in every if n["type"] == "INSIDE" for i in n.get("itemsp", [])}; arrays = {n["loc"] for n in every if n["type"] == "INSIDE" and not n["exprp"][0]["type"].startswith("CAST")}
    turned = {x["loc"] for n in every if n["type"].startswith("ASSIGN") for r in n.get("rhsp", []) if r["type"] in STILL or r["type"].startswith("CAST") for x in inner_of(r) if x["type"] in ("STREAML", "STREAMR")}; choices = {n["loc"] for n in every if n["type"] == "CASE" and n.get("caseType") == "CASEINSIDE"}; powers = any(n["type"] == "POW" for n in every); counts = {n["loc"]: n["rhsp"][0] for n in every if n["type"] == "ASSIGN" and n["lhsp"][0].get("name", "").startswith("__Vrepeat") and n["rhsp"][0]["loc"] != n["loc"] and n["rhsp"][0]["type"] not in ("CONST", "VARREF")}
    given = any(n["type"] in ("TASKREF", "FUNCREF") for n in every) and any(n["type"] == "VAR" and n.get("isFuncLocal", True) and n.get("direction") in ("OUTPUT", "INOUT") and not n.get("isPrimaryIO") for n in every)
    if inner or turned or choices or powers or counts or given: cuts(t)
    for n in walk(t.wide.root) if inner or turned or choices or powers or counts or given else ():
        if n["type"] == "ASSIGN" and n["loc"] in counts and n["lhsp"][0].get("name", "").startswith("__Vrepeat") and n["rhsp"][0]["loc"] != n["loc"]:
            w = own_width(t.wide, n["rhsp"][0] if n["rhsp"][0]["type"] != "CONST" else counts[n["loc"]], {x["loc"]: int(m[1]) for x in walk(counts[n["loc"]]) if x["type"] == "CONST" and (m := re.match(r"(\d+)'", x.get("name", "")))}); low, high = span(t.wide, n["rhsp"][0], lambda *_: None)
            if w < 32 and (low < 0 or high >= 1 << w): note("a `repeat` whose number of rounds is worked out on the spot: for the standard it keeps only the bits of the numbers that it is made of (3 + 2 on 2 bits is 1), for Verilator and here it has 32", n)
        if n["type"] in ("TASKREF", "FUNCREF") and given:
            ports = [x for x in t.wide.at.get(n.get("taskp"), {}).get("stmtsp", []) if x["type"] == "VAR" and x.get("direction") in ("INPUT", "OUTPUT", "INOUT", "REF", "CONSTREF")]
            for k, a in enumerate(n.get("argsp", [])):
                x = (a.get("exprp") or [{}])[0]; v = next((p for p in ports if p["name"] == a.get("name")), ports[k] if k < len(ports) else None)
                if x.get("type") != "RESIZELVALUE" or v is None or x["lhsp"][0]["type"] != "SEL": continue
                if t.wide.struct(t.wide.at.get(v["dtypep"], {})).get("signed"): note("an output of a task or of a function with a sign, given to something wider: for the standard the sign goes on in the bits that are left, for Verilator and here they are 0", n)
                if x["lhsp"][0]["fromp"][0]["type"] not in ("VARREF", "ARRAYSEL"): note("an output of a task or of a function given to some bits of a variable, or to more than one of them, that are more than those of the output: Verilator 5.054, and this circuit, may write the wrong ones", n)
        if n["type"].startswith("ASSIGN") and n["rhsp"][0]["type"] in ("SHIFTL", "SHIFTR") and n["rhsp"][0]["loc"] in turned: note("bits turned round (`{<<{x}}`, `{>>{x}}`) inside a cast, and written on something of another width: Verilator, and this circuit, forget the cast and put them on the left; for the standard they are a number, on the right", n)
        if n["type"] == "CASE" and n["loc"] in choices and signed(t.wide, n["exprp"][0]):
            signs = {signed(t.wide, y) for i in n.get("itemsp", []) for c in i.get("condsp", []) for y in ((c["lhsp"][0], c["rhsp"][0]) if c["type"] == "INSIDERANGE" else (c,))}
            if len(signs) == 2: note("a `case ... inside` on a number with a sign, with some values that have a sign and some that do not: for the standard each one is compared by itself, for Verilator and here one without a sign takes it away from all of them", n)
        for x in (n[k][0] for k in ("lhsp", "rhsp", "thenp", "elsep") if n.get(k)) if n["type"] in UNSIGNED_TOO else ():
            while x["type"] in ("EXTEND", "EXTENDS"): x = x["lhsp"][0]
            if x["type"] in ("POWSS", "POWSU") and x["lhsp"][0]["type"] == "EXTENDS" and not (positive(t.wide, n) or n["type"] in COMPARED and (n["type"].endswith("S") or all(signed(t.wide, n[k][0]) for k in ("lhsp", "rhsp")))): note("a power (**) of a number with a sign, in an expression that has none: for the standard the number loses its sign before it is multiplied, for Verilator and here it keeps it", x)   # `s inside {8'h0f}`: Verilator looks only at the sign of s
        if n["type"] in ("EQWILD", "GTE", "LTE", "GTES", "LTES") and n["loc"] in inner and not signed(t.wide, n["rhsp"][0]) and (n["lhsp"][0]["type"] == "EXTENDS" or n["type"].endswith("S")): note("a number with a sign and `inside`, with a value that has no sign: for the standard they are compared without the sign, for Verilator and here with it", n)
        if n["type"] == "CMETHODHARD" and n.get("name") == "inside" and n["loc"] in arrays and (x := n["pinsp"][0])["type"] in ("SEL", "EXTEND", "EXTENDS") and x["loc"] == x["fromp" if x["type"] == "SEL" else "lhsp"][0]["loc"]: note("`inside` with an array whose elements have another width: Verilator, and this circuit, cut or extend the number to the width of an element before they compare it", n)
    raw = []
    for f in t.source[0] if t.source else ():
        with open(f, errors="replace") as h: raw.append(h.read())
    if any("specify" in x or "`include" in x for x in raw):   # the parser of Verilator leaves nothing of them in the tree
        used_here = {m.get("origName") or m["name"] for m in every if m["type"] == "MODULE"}; found = preprocessed(t.source[0], t.source[2])
        text = "\n".join(re.sub(r"//.*|\"(?:\\.|[^\"\\])*\"", " ", x) for _, x in found)
        text = re.sub(r"\\\S+", " ", text)   # a name like `\specify `
        for m in re.finditer(r"\b(?:module|macromodule)\s+(?:automatic\s+|static\s+)?(\w+)(.*?)\bendmodule\b", text, re.S):
            if m[1] in used_here and (x := re.search(r"\bspecify\b", m[2])): note("a `specify` block: Verilator, and this circuit, leave out its delays and its timing checks", {"loc": f"a,{found[text.count(chr(10), 0, m.start(2) + x.start())][0]}:1"})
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
    order = lambda x: sorted(x, key=lambda y: int(y.split()[-1]) if y.split()[-1].isdigit() else 0)   # noqa: E731
    return [f"{what}: {', '.join(order(x)[:3])}{f', and {len(x) - 3} more' * (len(x) > 3)}" for what, x in out.items()]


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


def reached(p, at):
    """(the variables that process p reads, those that it writes), by itself or in a function"""
    seen, todo, read, wrote, local = set(), [p], set(), set(), set()
    while todo:
        for x in walk(todo.pop()):
            if x["type"] == "VAR": local.add(x["addr"])
            if x["type"] in ("VARREF", "VARXREF"): (wrote if x.get("access") == "WR" else read).add(x.get("varp"))
            if x["type"] in ("VARREF", "VARXREF") and x.get("access") == "RW": wrote.add(x.get("varp"))
            if x["type"] in ("FUNCREF", "TASKREF") and x.get("taskp") in at and x["taskp"] not in seen: seen.add(x["taskp"]); todo.append(at[x["taskp"]])
    return read - local - wrote, wrote - local


def valued(n, at, deep=8):
    """the nodes that the value of this expression is made of, also those of the parameters that it reads. Not what is compared inside of it: that is 0 or 1"""
    if n["type"] in COMPARED | {"EQWILD", "NEQWILD", "EQCASE", "NEQCASE", "INSIDE"}: return
    yield n
    if n["type"] in ("VARREF", "VARXREF") and deep and (v := at.get(n.get("varp"), {})).get("isParam"):
        for x in v.get("valuep") or (): yield from valued(x, at, deep - 1)
    if n["type"] == "FUNCREF" and deep:   # the numbers that the function gives back
        f = at.get(n.get("taskp"), {"type": "FUNC"})
        for x in walk(f):
            if x["type"] == "RETURN" or x["type"] == "ASSIGN" and x["lhsp"][0].get("name") == f.get("name"): yield from valued(x["lhsp" if x["type"] == "RETURN" else "rhsp"][0], at, 0) if x.get("lhsp") else ()
    for k, v in n.items():
        for x in v if isinstance(v, list) and k != "dtp" and n["type"] != "FUNCREF" else ():
            if isinstance(x, dict) and "type" in x: yield from valued(x, at, deep)


def fixed(v): return v.get("isParam") or v.get("varType") == "GENVAR" or v.get("isConst")


def partial(n, items):
    """this selection is not all that the process starts on of its variable"""
    v = next((x.get("varp") for x in walk(n) if x["type"] in ("VARREF", "VARXREF")), None)
    return not any(s["sensp"][0]["type"] in ("VARREF", "VARXREF") and s["sensp"][0].get("varp") == v for s in items if s.get("sensp"))


def same(a, b):
    """two expressions with the same text"""
    if a["type"] != b["type"] or a.get("varp") != b.get("varp") or a["type"] in ("CONST",) and a.get("name") != b.get("name"): return False
    x, y = ([z for v in n.values() if isinstance(v, list) for z in v if isinstance(z, dict)] for n in (a, b)); return len(x) == len(y) and all(map(same, x, y))


def same_delay(a, b):
    x, y = a.get("timingControlp", []), b.get("timingControlp", []); return len(x) == len(y) and all(map(same, x, y))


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
        t.selects, t.turns = {}, {}; source = {x["loc"]: x["bitp"][0] for x in walk(t.written()) if x["type"] in SELECTS and x.get("bitp")}; t.wide = type(t)(t.dumped("width"), last=True); rounds(t.wide)
        for x in alive(t.wide, t.wide.root):
            found = cut(t.wide, x, source); inside = x
            while not found and inside["type"] == "SEL" and inside["fromp"][0]["type"] == "SEL": inside = inside["fromp"][0]; found = cut(t.wide, inside, source)   # a field of an element of a vector: only one selection is left of the two
            if found: t.selects.setdefault(x["loc"], []).append((*found, outline(t.wide, x)))
    return t.selects


def rounds(t):
    """t.turns = {id of a VARREF: (smallest, largest value)} for the variables that count the rounds of a loop (`for (int i = 0; i < N; i++)`), where they are read inside of it. In a function Verilator has already opened
    the loop when the tree is run, and nobody can see any more what the variable was worth"""
    t.turns = {}

    def one(n): low, high = span(t, n, lambda *_: None); return low if low == high else None
    named = lambda n: n["varp"] if n["type"] == "VARREF" else None   # noqa: E731
    for n in walk(t.root):
        for list_ in [x for x in n.values() if isinstance(x, list)]:
            for before, loop in itertools.pairwise(list_):
                if not (isinstance(loop, dict) and loop.get("type") == "LOOP" and isinstance(before, dict) and before.get("type") == "ASSIGN"): continue
                v = named(before["lhsp"][0]); body = loop.get("stmtsp") or [{}]; test = (body[0].get("condp") or [{}])[0] if body[0].get("type") == "LOOPTEST" else {}; last = body[-1]
                if v is None or test.get("type") not in COMPARED - {"EQ"} or last.get("type") != "ASSIGN" or named(last["lhsp"][0]) != v or last["rhsp"][0]["type"] not in ("ADD", "SUB"): continue
                start, end, step = one(before["rhsp"][0]), one(test["rhsp"][0]), one(last["rhsp"][0]["rhsp"][0])
                if None in (start, end, step) or named(test["lhsp"][0]) != v or named(last["rhsp"][0]["lhsp"][0]) != v: continue
                step = -step if last["rhsp"][0]["type"] == "SUB" else step; kind = test["type"].removesuffix("S"); inside = [x for b in body for x in walk(b) if x["type"] == "VARREF" and x["varp"] == v]
                if sum(x.get("access") != "RD" for x in inside) != 1 or not step: continue   # somebody else changes it
                if kind == "NEQ" and (end - start) % step == 0 and (end - start) * step >= 0: found = (start, max(start, end - 1)) if step > 0 else (min(start, end + 1), start)
                elif kind in ("LT", "LTE") and step > 0: found = start, max(start, end - (kind == "LT"))
                elif kind in ("GT", "GTE") and step < 0: found = min(start, end + (kind == "GT")), start
                else: continue
                for x in inside:
                    if x.get("access") == "RD": t.turns[id(x)] = found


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
        if kind != "CONST" and (x := literal(written)) is not None: written = {"type": "CONST", "name": f"64'h{x & ones(64):x}"}   # m[4'(7)]
        return (written, w) if number(written) is not None else None   # already cut: only the source has all of it
    if k["type"] in ("VARREF", "EXTENDS"): return (k, w) if span(wide, k, lambda *_: None)[0] < 0 else None   # with a sign: Verilator takes the negative ones for large ones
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


def literal(n):
    """the value of a constant with casts around it, as the source writes it, or None"""
    inside = [literal(x) for v in n.values() if isinstance(v, list) for x in v if isinstance(x, dict) and "type" in x]
    if n.get("type") == "CONST": return number(n)
    if None in inside: return None
    return inside[0] & ones(inside[1]) if n.get("type") == "CASTPARSE" and len(inside) == 2 and inside[1] < 10000 else inside[0] if n.get("type") in ("SIGNED", "UNSIGNED") and len(inside) == 1 else None


def intact(t, place, here):
    """the index that is run still has all the operations of the one of the source: Verilator has taken away none of the bits that are cut"""
    left = {x["type"] for x in walk(here)}; return all({x["type"] for x in walk(y[0])} - PLAIN <= left for y in cuts(t).get(place, ()))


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
        return span(t, given, leaf) if given.get("type") == "CONST" else leaf(n, w, signed) or (t.turns or {}).get(id(n), whole)
    inside = [span(t, n[k][0], leaf) for k in ("condp", "lhsp", "rhsp", "fromp", "thenp", "elsep") if n.get(k)]; chosen = inside.pop(0) if n.get("condp") else (0, 1)
    if not inside: return whole
    a, b = inside[0][0], inside[0][1]; c, d = inside[1] if len(inside) > 1 else (0, 0); low, high = whole
    if op == "ADD": low, high = a + c, b + d
    elif op == "SUB": low, high = a - d, b - c
    elif op in ("MUL", "MULS"): low, high = min(a * c, a * d, b * c, b * d), max(a * c, a * d, b * c, b * d)
    elif op == "EXTEND" and a < 0: return whole   # zeros in front of a negative number
    elif op in ("EXTEND", "EXTENDS", "SIGNED", "UNSIGNED"): low, high = a, b
    elif op == "NEGATE": low, high = -b, -a
    elif op == "COND": low, high = (a, b) if chosen[0] > 0 or chosen[1] < 0 else (c, d) if chosen == (0, 0) else (min(a, c), max(b, d))
    elif op in COMPARED and min(a, c) < 0 and not all(positive(t, n[k][0]) for k in ("lhsp", "rhsp")): low, high = 0, 1   # one of the two has no sign: then -1 is the largest number
    elif op in SURE:
        (yes, no) = SURE[op](a, b, c, d); low, high = int(yes), int(not no)
    elif op == "SEL" and number(n["lsbp"][0]) == 0: low, high = a, b
    elif min(a, c) >= 0:
        if op == "SHIFTL" and c == d < 64: low, high = a << c, b << c
        elif op in ("SHIFTR", "SHIFTRS"): low, high = a >> min(d, 64), b >> min(c, 64)
        elif op == "XOR" and a == b and c == d: low = high = a ^ c
        elif op == "AND" and a == b and c == d: low = high = a & c
        elif op in ("OR", "XOR"): low, high = max(a, c) if op == "OR" else 0, (1 << max(b, d).bit_length()) - 1
        elif op == "AND": low, high = 0, min(b, d)
        elif op in ("MODDIV", "MODDIVS") and c > 0: low, high = (a % c,) * 2 if a == b and c == d else (0, min(b, d - 1))
        elif op in ("DIV", "DIVS") and c > 0: low, high = a // d, b // c
        elif op == "CONCAT": m = t.shape(n["rhsp"][0]["dtypep"]).width; low, high = a << m | c, b << m | d
    return (low, high) if whole[0] <= low and high <= whole[1] else whole


def positive(t, n):
    """this operand has a sign"""
    return bool(t.struct(t.at.get(n.get("dtypep"), {})).get("signed")) or bool(re.search(r"['?]s", n.get("name", "") if n["type"] == "CONST" else ""))


def own_width(t, n, consts):
    """the bits that an expression has by itself for the standard, before Verilator makes it wider for what is around it. consts: those of the numbers, as they are written"""
    if n["type"] in ("EXTEND", "EXTENDS"): return own_width(t, n["lhsp"][0], consts)
    if n["type"] == "CONST": return consts.get(n["loc"], 32)
    if n["type"] in ("ADD", "SUB", "MUL", "MULS", "DIV", "DIVS", "MODDIV", "MODDIVS", "AND", "OR", "XOR"): return max(own_width(t, n[k][0], consts) for k in ("lhsp", "rhsp"))
    if n["type"] == "COND": return max(own_width(t, n[k][0], consts) for k in ("thenp", "elsep"))
    if n["type"] in ("NEGATE", "NOT", "SHIFTL", "SHIFTR", "SHIFTRS"): return own_width(t, n["lhsp"][0], consts)
    s = t.shape(n.get("dtypep")); return s.width if s else 32


def signed(t, n):
    """this operand has a sign in the source: what Verilator has put around it to make it wider does not count"""
    while n["type"] in ("EXTEND", "EXTENDS"): n = n["lhsp"][0]
    return signed(t, n["lhsp"][0]) if n["type"] == "NEGATE" else positive(t, n)


def inner_of(n):
    """what is inside these casts"""
    while n["type"] in STILL or n["type"].startswith("CAST"):
        inside = n.get("lhsp") or n.get("fromp")
        if not inside: break
        n = inside[0]
    return (n,)


def number(n):
    """the value of a CONST, also as the tree of the source writes one that has no width (?32?sh7)"""
    m = re.fullmatch(r"\??\d+['?]s?h([0-9a-f]+)", n.get("name", "")) if n.get("type") == "CONST" else None
    return int(m.group(1), 16) if m else None
