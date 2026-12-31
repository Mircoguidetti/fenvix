"""Where Verilator, and we with it, do not do what the standard says (IEEE 1800). Our values are those of Verilator, that is what the customer compares with, so no comparison sees anything: only another
simulator, or the real chip, gives another value. Whoever uses the circuit has to know. These are the forms that can be read in the source; those that need the values are in execute.py (`against`) and in
netlist.py. They excuse nothing (Netlist.remarks gives them no variables): no difference with Verilator is ever explained by them."""
import collections
import copy
import functools
import itertools
import operator
import re

from graph import ones
from position import ENOUGH, OF_BITS, falls, number, path_of, written_as
from tree import Shape, place, preprocessed, walk

SELECTS = {"SELBIT", "SELEXTRACT", "SELPLUS", "SELMINUS"}
DELAY = "a delay (#): for this circuit, as for Verilator with --no-timing, no time goes by there; for the standard, and for Verilator with --timing, who looks in the meantime sees the old value"
SAME = "a parameter without a type (`parameter EN = 1`) that is given a value equal to its default, but with another width or another sign (`.EN(1'b1)`): for the standard it takes them, Verilator and this circuit keep those of the default"
UNTYPED = "a parameter without a type that is given a value of another width or sign: for the standard it takes them from the value, Verilator (and this circuit) may keep 32 bits"
PLAIN = {"CONST", "EXTEND", "EXTENDS", "SEL", "VARREF", "MUL", "MULS", "SHIFTL", "SIGNED", "UNSIGNED"}   # what Verilator changes one into the other without losing anything
ROUNDS = "a `repeat` whose number of rounds is worked out on the spot: for the standard it keeps only the bits of the numbers that it is made of (3 + 2 on 2 bits is 1), for Verilator and here it has 32"
BELOW = "`inside` with a range that goes from less than 0 to more, on a number with a sign (`if (x inside {[-4:4]})`): inside of something else, as the condition of an `if`, Verilator and this circuit compare them without the sign, and the range takes nothing"
MIXED = "a number with a sign and `inside`, with a value that has no sign: for the standard they are compared without the sign, for Verilator and here with it"
POWER = "a power (**) of a number with a sign, in an expression that has none: for the standard the number loses its sign before it is multiplied, for Verilator and here it keeps it"
ITSELF = "an array that is written with = from its own elements (`v = '{a, v[0], v[1]}`, `v[1:2] = v[0:1]`): for the standard they are all read before, Verilator and this circuit read again some that have already changed"
STREAMS = {"STREAML", "STREAMR"}
CASES = {"CASE", "CASEZ", "CASEX"}
STILL = {"SIGNED", "UNSIGNED"}   # casts that change no bit
SURE = {   # for operands from a to b and from c to d: (always true, never true)
    "LT": lambda a, b, c, d: (b < c, a >= d), "GT": lambda a, b, c, d: (a > d, b <= c), "LTE": lambda a, b, c, d: (b <= c, a > d), "GTE": lambda a, b, c, d: (a >= d, b < c),
    "EQ": lambda a, b, c, d: (a == b == c == d, b < c or d < a), "NEQ": lambda a, b, c, d: (b < c or d < a, a == b == c == d), "LOGNOT": lambda a, b, c, d: (a == b == 0, a > 0 or b < 0),
    "LOGAND": lambda a, b, c, d: ((a > 0 or b < 0) and (c > 0 or d < 0), a == b == 0 or c == d == 0), "LOGOR": lambda a, b, c, d: (a > 0 or b < 0 or c > 0 or d < 0, a == b == c == d == 0)}
COMPARED = {"EQ", "NEQ", "LT", "GT", "LTE", "GTE", "LTS", "GTS", "LTES", "GTES"}
SHIFTS = {"SHIFTL", "SHIFTR", "SHIFTRS"}
UNSIGNED_TOO = COMPARED | SHIFTS | {"ADD", "SUB", "MUL", "DIV", "MODDIV", "AND", "OR", "XOR", "COND", "NOT", "NEGATE"}
PAST = {"PAST", "ROSE", "FELL", "STABLE", "CHANGED"}
ASSERTS = re.compile(r"\b(?:assert|assume|cover)\b(?:\s*(?:property|final|#\s*0))?\s*\(")
SURE |= {k + "S": SURE[k] for k in ("LT", "GT", "LTE", "GTE")}


def against(t, alone=False, shown=3):
    """[remark] for the tree t (tree.Tree). alone: everything starts on the same clock, as it comes in, so that a delay before a register changes (`q <= #1 d`) is seen by nobody. shown: places that each remark names"""
    root = t.written(); every = used(t, root); at = {x["addr"]: x for x in every if "addr" in x}; at["root"] = root; out = {}
    started = {p["loc"] for a in t.active if any(x["edgeType"] in ("CHANGED", "POS", "NEG", "BOTH") for x in t.senses(a)) for p in a.get("stmtsp", [])}   # what is still a process with a list, and starts only for that
    declared = {x.get("varp") for n in every if n["type"] == "INITIALSTATIC" for y in walk(n) if y["type"] == "ASSIGN" for x in walk(y["lhsp"][0]) if x["type"] == "VARREF"}   # they have a value in their declaration
    set_first = {x.get("varp") for n in every if n["type"] == "INITIAL" for x in walk(n) if x["type"] in ("VARREF", "VARXREF") and x.get("access") in ("WR", "RW")}   # and these from an `initial`
    note = lambda what, n: out.setdefault(what, set()).add(place(n))   # noqa: E731
    renamed(root, note)
    for p in every:
        if p["type"] != "ALWAYS": continue
        items = [s for x in p.get("sentreep", []) for s in x.get("sensesp", [])]; kinds = {s["edgeType"] for s in items}
        if p.get("keyword") == "always" and ("COMBO_STAR" in kinds or kinds == {"CHANGED"}) and p["loc"] not in started:
            read, wrote = reached(p, at); heard = read if "COMBO_STAR" in kinds else {x.get("varp") for s in items for x in walk(s) if x["type"] in ("VARREF", "VARXREF")}; heard = {v for v in heard if not fixed(at.get(v, {}))}
            if heard <= declared - set_first and wrote & (declared | set_first): note("a process of logic (`always @*`, or with a list of signals) that reads nothing, or only variables with a value in their declaration, and writes one that has a value at the beginning: for the standard it does not start before one of them changes, and until then that value stays, for Verilator and here it runs at once", p)
        if "COMBO_STAR" in kinds and p.get("keyword") == "always" and hidden(p, at): note("an `always @*` that calls a function that reads other variables by itself: for the standard it does not start when only those change, for Verilator and here it does (if it reads something also by itself)", p)
        if p.get("keyword") in ("always_comb", "always_latch") and hidden(p, at, ("TASKREF",)): note("an `always_comb`, or an `always_latch`, that calls a task that reads other variables by itself: for the standard, that speaks only of functions, it does not start when only those change, for Verilator and here it does", p)
        if "CHANGED" in kinds and p["loc"] not in started and any(s["edgeType"] == "CHANGED" and s["sensp"][0]["type"] not in ("VARREF", "VARXREF") and partial(s["sensp"][0], items) and not enough(p, s["sensp"][0], items) for s in items): note("a process that starts on a part of a signal, or on something worked out from it: Verilator, and this circuit, take it for plain logic, that changes when any bit of the signal does", p)
        for k, s in enumerate(items):
            if any(clash(s, q) for q in items[:k]): note("a process that starts twice on the same signal, with different `iff` conditions: Verilator keeps only one of them, and so does this circuit", p)
    pulled = {x.get("varp") for n in every if n["type"] == "PULL" for x in walk(n) if x["type"] == "VARREF"} | {x["addr"] for x in every if x["type"] == "VAR" and x.get("varType") in ("TRI0", "TRI1")}; silent = {id(d) for p in every if alone and p["type"] == "ALWAYS" and any(s["edgeType"] in ("POS", "NEG", "BOTH") for x in p.get("sentreep", []) for s in x.get("sensesp", [])) for n in walk(p) if n["type"] == "ASSIGNDLY" for d in n.get("timingControlp", [])}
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
    supply = {x["addr"] for x in every if x["type"] == "VAR" and x.get("varType") in ("SUPPLY0", "SUPPLY1")}; target = lambda n: {y.get("varp") for y in walk(n["lhsp"][0]) if y["type"] == "VARREF"}   # noqa: E731
    silent |= {id(x) for n in every if n["type"] == "ASSIGNW" for x in [*(n.get("strengthSpecp", []) if target(n) & supply else ()), *(walk(n["rhsp"][0]) if target(n) & pulled else ())]}
    for n in every:
        if n["type"] in ("ASSIGNW", "PIN") and hidden(n, at): note("an `assign`, or a port, with a function that reads other variables by itself: for the standard it is worked out again only when something that is written in it changes, for Verilator and here also when only those do", n)
        if any(unordered(e, at) for e in expressions(n)): note("an expression that reads a variable and calls a function that changes it, or changes it with `++`: the standard does not say what comes first, for Verilator and here it is mostly the function (the same for two functions that change the same one, for the values given to a task, and for a `case` whose items change what it looks at)", n)
        if n["type"] == "SENITEM" and n.get("edgeType") in ("POS", "NEG", "BOTH") and n["sensp"][0]["type"] in ("CONCAT", "REPLICATE"): note("a process that starts on the edge of more than one bit put together (`@(posedge {a, b})`): for the standard the last one counts, for Verilator and here it may never start", n)
        if n["type"] == "DELAY" and id(n) not in silent: note(DELAY, n)
        if n["type"].startswith("ASSIGN") and any(d["type"] != "DELAY" for d in n.get("timingControlp", [])): note("an assignment that waits for an edge or an event before it writes (`q <= @(posedge clk) d`): for this circuit, as for Verilator with --no-timing, it does not wait; for the standard, and for Verilator with --timing, it writes later", n)
        if n["type"] == "STRENGTHSPEC" and id(n) not in silent: note("a wire driven with a strength (weak, pull): Verilator and this circuit may keep the weak value also when a strong one is there", n)
        if n["type"] in ("BUFIF0", "BUFIF1", "NOTIF0", "NOTIF1") and id(n) not in silent: note("a wire that may be left without a value (z): Verilator and this circuit give 0 there, or what something else pulls it to (`tri1`, `pullup`)", n)
        if n["type"] == "PIN" and not n.get("exprp") and at.get(n.get("modVarp"), {}).get("direction") == "INPUT" and not (v := at[n["modVarp"]]).get("hasUserInit") and v.get("varType") not in ("TRI0", "TRI1", "SUPPLY1"): note("an input of a module that nothing is connected to: it is z for the standard, 0 for Verilator and here (1 after `unconnected_drive pull1`, and there it is right)", n)
    first = used(t, opened(t.dumped("cells")))
    inside = {id(x) for c in itertools.chain(every, first) if c["type"] in CASES for i in c.get("itemsp", []) for k in i.get("condsp", []) for x in walk(k)} | {id(x) for n in itertools.chain(every, first) if n["type"] in ("EQWILD", "NEQWILD", "EQCASE", "NEQCASE", "INSIDE", "INSIDERANGE") for x in walk(n)}
    asked_of = {}   # {parameter: the places where it is read}: one with digits z that only a `casez` reads is right
    for n in every:
        if n["type"] in ("VARREF", "VARXREF"): asked_of.setdefault(n.get("varp"), []).append(id(n))
    driven = {id(x) for n in every if n["type"] == "ASSIGNW" for x in walk(n["rhsp"][0])}; digits = lambda n: n.get("name", "").rpartition("'")[2].lower() if n["type"] == "CONST" and '"' not in n.get("name", "") else ""   # noqa: E731
    open_ = {x for n in every if n["type"] == "ASSIGNW" and any("z" in digits(y) or y["type"] in ("BUFIF0", "BUFIF1", "NOTIF0", "NOTIF1") for y in walk(n["rhsp"][0])) for x in target(n)}   # the wires that may really be z: there the comparison is right
    alone_, there = constant(first, live(t, first), imports(t, first))   # `if (K == 4'b1x00)` of a `generate`, `localparam P = U + S ** 2`
    gone = {there[n["varp"]]["loc"] for x in alone_ for n in walk(x) if n["type"] == "VARREF" and n.get("varp") in there}   # also read where nothing is left in the written tree
    inside |= {id(x) for n in every if n["type"] == "VAR" and n.get("isParam") and n["loc"] not in gone and asked_of.get(n["addr"]) and inside.issuperset(asked_of[n["addr"]]) for v in n.get("valuep", []) for x in walk(v)}
    for n in every:
        if n["type"] == "ENUMITEMREF": asked_of.setdefault(n.get("itemp"), []).append(id(n))
    inside |= {id(x) for n in every if n["type"] == "ENUMITEM" and asked_of.get(n["addr"]) and inside.issuperset(asked_of[n["addr"]]) for v in n.get("valuep", []) for x in walk(v)}
    inside |= {id(x) for x in alone_ if x["type"] == "CONST"}   # a number by itself: it counts where the parameter is read, as above
    for x, v in at_parameters(first, False): there.setdefault(("given", v["addr"]), []).append(x)
    for n, at_ in [*((n, at) for n in every), *((n, there) for x in alone_ for n in walk(x))]:
        if n["type"] in ("EQCASE", "NEQCASE") and any("z" in digits(x) for k in ("lhsp", "rhsp") for x in (*walk(n[k][0]), *valued(n[k][0], at_))) and not any(x["type"] in ("VARREF", "VARXREF") and x.get("varp") in open_ for x in walk(n)): note("a comparison with z (=== or !==) of something that is always 0 or 1: for Verilator and here a 0 is equal to z, for the standard it is not", n)
        if n["type"] in COMPARED and any("x" in digits(y) for k in ("lhsp", "rhsp") for y in valued(n[k][0], at_)): note("a comparison (==, !=, <, >...) with a number that has digits x: for the standard it is never true, for Verilator and here those digits are 0, or whatever makes it simpler", n)
        if n["type"] == "INSIDE" and any(i["type"] in ("VARREF", "VARXREF") and any(d["type"] != "BASICDTYPE" for d in at_.get(i.get("varp"), {}).get("childDTypep", ())) and any("x" in digits(y) for v in at_.get(i.get("varp"), {}).get("valuep") or () for y in valued(v, at_)) for i in n.get("itemsp", [])): note("`inside` with an array that has digits x: for the standard they are equal to anything, for Verilator and here they are 0", n)
        if n["type"] == "CASE" and n.get("caseType") in ("CASE", "CASEZ", "CASEINSIDE") and any(set(digits(x)) & set("x" if n["caseType"] == "CASEZ" else "xz") for x in valued(n["exprp"][0], at_)): note("a `case` that looks at something with digits x or z: for the standard they are equal only to the same digits, for Verilator and here they are 0", n)
        if "z" in digits(n) and id(n) not in inside | silent:   # silent: with a pullup or a pulldown it is right, the other driver wins
            note("a wire that may be left without a value (z): Verilator and this circuit give 0 there, or what something else pulls it to (`tri1`, `pullup`)" if id(n) in driven else "a value with digits z: they are 0 for Verilator and here", n)
    inner = {i["loc"] for n in every if n["type"] == "INSIDE" for i in n.get("itemsp", [])}; arrays = {n["loc"] for n in every if n["type"] == "INSIDE" and not n["exprp"][0]["type"].startswith("CAST")}
    turned = {x["loc"] for n in every if n["type"].startswith("ASSIGN") for r in n.get("rhsp", []) if r["type"] in STILL or r["type"].startswith("CAST") for x in inner_of(r) if x["type"] in STREAMS}; chosen = [n for n in every if n["type"] == "INSIDE" or n["type"] == "CASE" and n.get("caseType") == "CASEINSIDE"]; powers = {n["loc"] for n in every if n["type"] == "POW"}; alone = {x["loc"] for n in every if n["type"].startswith("CAST") or n["type"] in ("SIGNED", "UNSIGNED") for v in n.values() if isinstance(v, list) for x in v if isinstance(x, dict) and x.get("type") == "POW"}; counts = {n["loc"]: n["rhsp"][0] for n in every if n["type"] == "ASSIGN" and n["lhsp"][0].get("name", "").startswith("__Vrepeat") and n["rhsp"][0]["loc"] != n["loc"] and n["rhsp"][0]["type"] not in ("CONST", "VARREF")}
    given = any(n["type"] in ("TASKREF", "FUNCREF") for n in every) and any(n["type"] == "VAR" and n.get("isFuncLocal", True) and n.get("direction") in ("OUTPUT", "INOUT") and not n.get("isPrimaryIO") for n in every)
    past = any(n["type"] in PAST for n in every); lists = [n for n in first if n["type"] == "PATTERN"]; itself = {n["loc"] for n in every if n["type"] == "ASSIGN" and named(n["lhsp"][0]) & named(n["rhsp"][0])}
    through = {n["loc"]: n for n in every if n["type"] == "ASSIGN" and n["rhsp"][0]["type"] != "FUNCREF" for x in walk(n["rhsp"][0]) if x["type"] == "FUNCREF" and x.get("taskp") in at and {y.get("varp") for y in walk(n["lhsp"][0]) if y["type"] == "VARREF" and y.get("access") != "RD"} & reached(at[x["taskp"]], at)[0]}   # `v = '{a, f(0)}`, with an f that reads v
    history = any(n["type"] in PAST | {"SAMPLED"} for n in every); streams = any(n["type"] in STREAMS for n in [*every, *(x for n in alone_ for x in walk(n))]); sums = {n["loc"] for n in every if n["type"] == "METHODCALL" and n.get("name") in ("sum", "product") and not n.get("withp")}; summed = [n for n in first if n["type"] == "DOT" and len(p := parts(n)) == 2 and p[1]["type"] == "FUNCREF" and p[1]["name"] in ("sum", "product") and not p[1].get("withp")]; sums |= {x["loc"] for n in summed for x in (n, parts(n)[1])}
    asked = [*(x for n in alone_ for x in walk(n) if x["type"] == "INSIDE"), *(n for n in there["bodies"] if n.get("caseType") == "CASEINSIDE")]; raised = [n for n in alone_ if any(x["type"] == "POW" for x in walk(n))]
    low = any(n["type"] in SELECTS for n in every) or any(x["type"] in SELECTS for n in alone_ for x in walk(n))
    if low or inner or turned or chosen or powers or counts or given or past or lists or itself or through or history or streams or sums or summed or asked or raised: cuts(t)
    if low: turned_wide(t, every, note)
    if itself_inside(t): note("a module that has itself inside and that is the top of the circuit: Verilator leaves out the instances that it has inside, and here they are not there either; for the standard they are", next((n for n in every if n["type"] == "MODULE" and t.source[1] in (n["name"], n.get("origName"))), {}))
    if asked: apart(t, asked, there, note)
    repeated(t, there, note)
    if any(n["type"] in ("EQWILD", "NEQWILD", "INSIDE") for n in every): cuts(t); wild(t, note)
    beside(t, first, there, note); scopes(first, there, note)
    if summed: added(t, first, alone_, there, note)
    if raised: raises(t, raised, there, note)
    if streams: streamed(t, first, there, note)
    unsigned_(t, every, at, note); unsigned_numbers(alone_, there, note)
    for n in walk(t.wide.root) if history or sums or through else ():
        if n["type"] in PAST | {"SAMPLED"} and any(x["type"] == "VARREF" and str(t.wide.at.get(x.get("varp"), {}).get("lifetime")).startswith("VAUTOM") for x in walk(n)): note("$past, $rose, $fell, $stable, $changed or $sampled of something that has a variable of a loop, or of a block, in it (`$rose(a[i])`): for the standard that variable has the value that it has there, Verilator and this circuit take also for it the one of the clock before, mostly the same for all the rounds", n)
        if n["type"] in ("ADD", "MUL", "MULS") and n["loc"] in sums and any(x["type"] in ("EXTEND", "EXTENDS") and (n["type"] == "ADD" or width(t.wide, x["lhsp"][0]) != 1) for x in (n["lhsp"][0], n["rhsp"][0])): note(SUMS, n)
        if n["type"] == "ASSIGN" and n["loc"] in through and (s := t.wide.shape(n.get("dtypep"))) and s.dims: note(ITSELF, n)
    if low or any(x["type"] == "CONST" and DIGIT.search(x["name"]) for n in alone_ for x in walk(n)) or any(v.get("isParam") and any(DIGIT.search(x.get("name", "")) for x in v.get("valuep", []) if x["type"] == "CONST") for v in (*there.values(), *(t.wide.at.values() if t.selects is not None else ())) if isinstance(v, dict) and v.get("type") == "VAR"): partly(t, every, at, alone_, there, note)
    keyed = set()
    for n in lists:   # the places are those of the vector for Verilator, also after a range
        if any(k["type"] == "CONST" for m in n.get("itemsp", []) for k in m.get("keyp", [])): keyed.add(id(n))
    for n in first if keyed else ():
        if n["type"].startswith("ASSIGN") and id(n["rhsp"][0]) in keyed and (x := n["lhsp"][0])["type"] in SELECTS - {"SELBIT"} and not (x["type"] == "SELEXTRACT" and number(x["leftp"][0]) and number(x["rightp"][0]) == 0): note(PLACED, n)   # [2:0]: every way of counting is the same
    if there["early"]: worked_out(t, first, there, note)
    narrow(t, first, there, note); defaults(t, first, there, note); merged(t, first, there, note); early_cut(t, first, alone_, there, note); again(t, alone_, there, note); divided(t, alone_, there, note); recast(t, every, at, note); one_bit(t, every, alone_, at, there, note); enums(t, first, there, note); twins(first, note); stuck(first, note); taken_whole(t, every, first, there, note); counted(t, there, note)
    if any(n["type"] == "IF" and (n.get("unique") or n.get("unique0")) for n in every): cuts(t); alone_true(t, note)
    if given and any(n["type"] in ("TASK", "FUNC") and str(n.get("lifetime")).startswith("VSTATIC") for n in every): cuts(t); unset(t, note)
    for n in every:
        if n["type"] in ("CONCURRENT", "SIMPLE_IMMEDIATE", "DEFERRED_IMMEDIATE"):
            acts = [x for k in ("passsp", "failsp") for x in n.get(k, [])]; read, wrote = (set().union(*x) for x in zip(*(reached(x, at) for x in acts))) if acts else (set(), set())
            if wrote and n.get("directive") == "COVER": note("a `cover` with an action that writes a variable: for the standard it is done each time that the `cover` is true, Verilator does it only with --coverage-user, and this circuit never", n)
            elif wrote and n["type"] == "CONCURRENT" and any(not fixed(v) and not (v.get("isPrimaryIO") and v.get("direction") == "INPUT") for v in (at.get(x, {}) for x in read - wrote)): note("an `assert property` with an action that reads a variable and writes another one: for the standard the action comes after the registers have changed, and reads the new value, for Verilator and here it reads the old one", n)
    if chosen: apart(t, chosen, at, note)
    if past: shared(t, note)
    for n in first:   # `defparam m.z.V = V`
        if n["type"] == "DEFPARAM" and n["pathp"][0]["type"] == "DOT" and (used_ := {y["name"] for y in walk(n["rhsp"][0]) if y["type"] in ("PARSEREF", "VARREF")}) and sum(x["type"] == "VAR" and x["name"] in used_ for x in first) > 1:
            note("a `defparam` on an instance inside of another one, with a value that has a name in it: for the standard it is a parameter of the module where the `defparam` is, Verilator and this circuit may take the one with the same name of the module in between", n)
    if lists: listed(t, [*at_parameters(first), *at_calls(every, at)], first, lists, note)
    if any(n["type"] in ("FUNCREF", "PREADD", "PRESUB", "POSTADD", "POSTSUB", "EXPRSTMT") for n in every): dropped(t, note)
    if itself: rewritten(t, itself, note)
    for n in walk(t.wide.root) if inner or turned or powers or counts or given else ():
        if n["type"] == "ASSIGN" and n["loc"] in counts and n["lhsp"][0].get("name", "").startswith("__Vrepeat") and n["rhsp"][0]["loc"] != n["loc"]:
            w = own_width(t.wide, n["rhsp"][0] if n["rhsp"][0]["type"] != "CONST" else counts[n["loc"]], {x["loc"]: int(m[1]) for x in walk(counts[n["loc"]]) if x["type"] == "CONST" and (m := re.match(r"(\d+)'", x.get("name", "")))}); 
            if w < 32 and spills(t.wide, n["rhsp"][0], w): note(ROUNDS, n)
        if n["type"] in ("TASKREF", "FUNCREF") and given:
            ports = [x for x in t.wide.at.get(n.get("taskp"), {}).get("stmtsp", []) if x["type"] == "VAR" and x.get("direction") in ("INPUT", "OUTPUT", "INOUT", "REF", "CONSTREF")]
            for k, a in enumerate(n.get("argsp", [])):
                x = (a.get("exprp") or [{}])[0]; v = next((p for p in ports if p["name"] == a.get("name")), ports[k] if k < len(ports) else None)
                if x.get("type") != "RESIZELVALUE" or v is None or x["lhsp"][0]["type"] != "SEL": continue
                into = x["lhsp"][0]["fromp"][0]
                if t.wide.struct(t.wide.at.get(v["dtypep"], {})).get("signed") and not (into["type"] == "VARREF" and signed(t.wide, into)): note("an output of a task or of a function with a sign, given to something wider: for the standard the sign goes on in the bits that are left, for Verilator and here they are 0", n)
                if x["lhsp"][0]["fromp"][0]["type"] not in ("VARREF", "ARRAYSEL"): note("an output of a task or of a function given to some bits of a variable, or to more than one of them, that are more than those of the output: Verilator 5.054, and this circuit, may write the wrong ones", n)
        if n["type"].startswith("ASSIGN") and n["rhsp"][0]["type"] in ("SHIFTL", "SHIFTR") and n["rhsp"][0]["loc"] in turned: note("bits turned round (`{<<{x}}`, `{>>{x}}`) inside a cast, and written on something of another width: Verilator, and this circuit, forget the cast and put them on the left; for the standard they are a number, on the right", n)
        for x in (n[k][0] for k in (("lhsp",) if n["type"] in SHIFTS else ("lhsp", "rhsp", "thenp", "elsep")) if n.get(k)) if n["type"] in UNSIGNED_TOO else ():
            while x["type"] in ("EXTEND", "EXTENDS"): x = x["lhsp"][0]
            if x["type"] in ("POWSS", "POWSU") and x["loc"] not in alone and loses(t.wide, x) and not (positive(t.wide, n) and all(signed(t.wide, n[k][0]) for k in (("lhsp",) if n["type"] in SHIFTS else ("lhsp", "rhsp", "thenp", "elsep")) if n.get(k)) or n["type"] in COMPARED and (n["type"].endswith("S") or all(signed(t.wide, n[k][0]) for k in ("lhsp", "rhsp")))): note(POWER, x)   # `s inside {8'h0f}`: Verilator looks only at the sign of s. alone: `y + 16'(x ** 2)`, where nothing outside of the cast takes the sign away
        asked = [n["exprp"][0], *(c for i in n.get("itemsp", []) for c in i.get("condsp", []))] if n["type"] == "CASE" else []
        if not all(signed(t.wide, x) for x in asked):   # a `case`: one of them without a sign, and none has it
            for x in asked:
                while x["type"] in ("EXTEND", "EXTENDS"): x = x["lhsp"][0]
                if x["type"] in ("POWSS", "POWSU") and loses(t.wide, x): note(POWER, x)
        if n["type"] == "CMETHODHARD" and n.get("name") == "inside" and n["loc"] in arrays and (x := n["pinsp"][0])["type"] in ("SEL", "EXTEND", "EXTENDS") and x["loc"] == x["fromp" if x["type"] == "SEL" else "lhsp"][0]["loc"]: note("`inside` with an array whose elements have another width: Verilator, and this circuit, cut or extend the number to the width of an element before they compare it", n)
    raw = []
    for f in t.source[0] if t.source else ():
        with open(f, errors="replace") as h: raw.append(h.read())
    if any("specify" in x or "`include" in x or ("else" in x or "`define" in x) and ASSERTS.search(x) for x in raw):   # the parser of Verilator leaves nothing of them in the tree
        used_here = {m.get("origName") or m["name"] for m in every if m["type"] == "MODULE"}; found = preprocessed(t.source[0], t.source[2])
        text = "\n".join(re.sub(r"//.*|\"(?:\\.|[^\"\\])*\"", " ", x) for _, x in found)
        text = re.sub(r"\\\S+", " ", text)   # a name like `\specify `
        for m, x in [(m, x) for m in re.finditer(r"\b(?:module|macromodule|interface|package)\s+(?:automatic\s+|static\s+)?(\w+)(.*?)\bend(?:module|interface|package)\b", text, re.S) if m[1] in used_here or m[0][0] in "ip" for x in elses(m[2])]: note("an assertion without an action, `assert (c);`, and then an `else`: for the standard the `else` belongs to the `if` around it, Verilator and this circuit give it to the assertion", {"loc": f"a,{found[text.count(chr(10), 0, m.start(2) + x)][0]}:1"})
        for m in re.finditer(r"\b(?:module|macromodule)\s+(?:automatic\s+|static\s+)?(\w+)(.*?)\bendmodule\b", text, re.S):
            if m[1] in used_here and (x := re.search(r"\bspecify\b", m[2])): note("a `specify` block: Verilator, and this circuit, leave out its delays and its timing checks", {"loc": f"a,{found[text.count(chr(10), 0, m.start(2) + x.start())][0]}:1"})
    whole = {}   # wire -> its `assign`
    joined = {n["addr"] for n in every if n["type"] == "VAR" and n.get("varType") in ("TRIAND", "TRIOR")}   # wand, wor: there the standard puts them together, and Verilator too
    for m in every:
        for x in walk(m) if m["type"] in ("MODULE", "IFACE") else ():
            if x["type"] == "ASSIGNW" and x["lhsp"][0]["type"] == "VARREF" and x["lhsp"][0].get("varp") not in joined and not target(x) & (pulled | open_): whole.setdefault(x["lhsp"][0].get("varp"), []).append(x)
    for found in whole.values():
        if len(found) > 1 and not all(same(found[0]["rhsp"][0], x["rhsp"][0]) for x in found): note("a wire with more than one `assign`: Verilator and this circuit keep only one of them, for the standard it is x where they are not the same", found[1])
    modules = {x["addr"]: x for x in first if x["type"] in ("MODULE", "IFACE")}
    gates = {x["addr"] for x in first if x["type"] == "PRIMITIVE"}
    for c in first:
        if c["type"] == "CELL" and c.get("paramsp") and c.get("modp") in gates: note(DELAY, c)   # `mx #3 m1(...)`, with a `primitive` of the user
        if c["type"] == "DEFPARAM" and c.get("rhsp") and wider(c["rhsp"][0]) and any(x["name"] == c["name"] and untyped(x) for m in modules.values() for x in walk(m) if x["type"] == "VAR" and x.get("isGParam")): note(UNTYPED, c)
        if c["type"] != "CELL" or not c.get("paramsp") or c.get("modp") not in modules: continue
        given = [x for x in walk(modules[c["modp"]]) if x["type"] == "VAR" and x.get("isGParam")]; free = {x["name"] for x in given if untyped(x)}
        for p in c["paramsp"]:
            if (v := meant(p, given)) and v["name"] in free and p.get("exprp") and wider(p["exprp"][0]): note(UNTYPED, p)
    order = lambda x: sorted(x, key=lambda y: int(y.split()[-1]) if y.split()[-1].isdigit() else 0)   # noqa: E731
    return [f"{what}: {', '.join(order(x)[:shown])}{f', and {len(x) - shown} more' * (len(x) > shown)}" for what, x in out.items()]


JOINED = "numbers without a size put side by side (`localparam T = {A, B}` with a `parameter A = 4`) for a parameter without a type: for the standard each one has 32 bits, Verilator and this circuit keep only the last 32 of all of them"


def beside(t, first, at, note):
    """V3Width.cpp: a parameter without a type whose value has no size takes 32 bits, also when it is a concatenation"""
    def loose(n, seen=None):
        """a number that has no size of its own is among those put side by side"""
        seen = set() if seen is None else seen   # the parameters already followed
        if n["type"] == "CONST": return n.get("name", "").startswith("?")
        v = at.get(n.get("varp"), {}) if n["type"] == "VARREF" else {}
        if v.get("varType") == "GENVAR" or n["type"] in WHOLE or n["type"] == "DOT" and parts(n)[-1].get("name") in ("num", "size"): return True   # an `integer`, that for Verilator has no size
        if v:
            if v["addr"] in seen: return False
            seen.add(v["addr"]); return untyped(v) and any(loose(x, seen) for x in (*v.get("valuep", ()), *at.get(("given", v["addr"]), ())))
        return n["type"] not in COMPARED and not n["type"].startswith(("SEL", "LOG", "RED", "CAST")) and any(loose(x, seen) for k, l in n.items() if isinstance(l, list) and not (n["type"] == "REPLICATE" and k == "countp") for x in l if isinstance(x, dict) and "type" in x)
    found = [(x, c) for x, v in at_parameters(first) if untyped(v) for c in walk(x) if c["type"] == "CONCAT" or c["type"] == "REPLICATE" and c["srcp"][0]["type"] != "CONCAT"]
    if not found: return
    cuts(t); _, kind, _ = kinds(t, at)
    for x, c in found:
        if any(map(loose, (c["lhsp"][0], c["rhsp"][0]) if c["type"] == "CONCAT" else c["srcp"])) and ((w := kind(x)[0]) is None or w > 32 or (kind(c)[0] or 33) > 32): note(JOINED, c)


def seen_outside(m):
    """what is inside a package, without what is inside its functions and classes: nobody can use those names from outside"""
    todo = [m]
    while todo:
        n = todo.pop(); yield n
        if n["type"] not in ("FUNC", "TASK", "CLASS", "LET"): todo += [*parts(n)][::-1]


def scopes(first, at, note):
    """names that Verilator looks for in another place than the standard: V3SymTable.cpp keeps the first of two imports, and a name used before it is declared takes that declaration, not the one outside"""
    named_ = {"VAR", "TYPEDEF", "FUNC", "TASK", "CLASS"}; packages = {m["addr"]: {n["name"]: n for n in seen_outside(m) if n["type"] in named_ | {"ENUMITEM"}} for m in first if m["type"] == "PACKAGE"}; unit = next((packages[m["addr"]] for m in first if m["type"] == "PACKAGE" and m["name"] == "$unit"), {})
    spot = lambda n: (n["loc"].split(",")[0], *map(int, n["loc"].split(",")[1].split(":")))   # noqa: E731
    for m in [m for m in first if m["type"] == "PACKAGE"] * 2:   # `export p::X`: a name that comes from another package; two times, for those that come from there too
        for x in parts(m):
            if x["type"] == "PACKAGEEXPORT" or x["type"] == "PACKAGEIMPORT" and any(y["type"] == "PACKAGEEXPORTSTARSTAR" for y in parts(m)):
                for name, y in packages.get(x.get("packagep"), {}).items():
                    if x["name"] in ("*", name): packages[m["addr"]].setdefault(name, y)
    for m in first:
        if m["type"] not in ("MODULE", "PACKAGE", "IFACE") or m["name"] == "std": continue
        todo = [(m, (unit,) if m["name"] != "$unit" else ())]   # (node, {name: what it is} of each place around it, the nearest one last)
        while todo:
            n, around = todo.pop(); inside = parts(n)
            if n["type"] in ("MODULE", "PACKAGE", "IFACE", "GENBLOCK", "GENFOR", "BEGIN", "FUNC", "TASK", "LET"):
                brought, placed = {}, {}   # placed: the import that brings each name
                for x in inside:
                    if x["type"] != "PACKAGEIMPORT": continue
                    mine = packages.get(x.get("packagep"), {}); placed.update((k, x) for k in (mine if x["name"] == "*" else (x["name"],)) if k not in placed)
                    if x["name"] != "*":
                        if x["name"] in brought and mine.get(x["name"]) is not brought[x["name"]]: note("a name of a package that is imported after all of another one that has it too (`import p::*; import q::X;`): for the standard it is that of `q`, for Verilator and here that of `p`", x)
                        brought.setdefault(x["name"], mine.get(x["name"]))
                    else: brought = {**mine, **brought}
                around = (*around, placed, {y["name"]: y for x in inside if x["type"] in ("VAR", "TYPEDEF") for y in (*(z for z in walk(x) if z["type"] == "ENUMITEM"), x)})
            if n["type"] in ("PARSEREF", "REFDTYPE") or n["type"] == "VARREF" and n.get("varp") in at:
                found = [d[n["name"]] for d in around[::-1] if n.get("name") in d]
                if len(found) > 1 and (a := spot(found[0]))[0] == (b := spot(n))[0] and a > b: note("a name used before the declaration of the same block, when there is one outside with the same name: for the standard it is still the one outside, for Verilator and here it is that of the block", n)
            todo += [(x, around) for x in (inside[:1] if n["type"] == "DOT" else inside)]


def tuned(n):
    """this variable is a parameter"""
    return n.get("isParam") or n.get("varType") in ("GPARAM", "LPARAM")


def imports(t, first):
    """{address of an `import`: the package that it names}, read in the source at its place: the tree has lost it. Without those that are not there (a file that another one includes)"""
    out, raw = {}, []
    todo, seen = [], set()
    for m in first:   # each node once: `first` has those that are inside of others too, but not the ones that nobody uses, as an `import`
        stack = [m]
        while stack:
            x = stack.pop()
            if id(x) in seen: continue
            seen.add(id(x)); stack += parts(x)
            if x["type"] == "PACKAGEIMPORT": todo.append(x)
    for f in t.source[0] if t.source and todo else ():
        with open(f, errors="replace") as h: raw.append(h.read().split("\n"))
    for x in todo:
        line, column = map(int, re.match(r"\w+,(\d+):(\d+)", x["loc"]).groups()); found = {m[1] for f in raw if line <= len(f) and (m := re.compile(r"(\w+)\s*::\s*(\*|\w+)").match(f[line - 1], column - 1)) and m[2] == x["name"]}
        if len(found) == 1: out[x["addr"]] = found.pop()
    return out


def constant(first, live, imported):
    """(what is worked out before the circuit is there: the values of the parameters and the conditions of `if` and `case` outside of a process, {address: node}), from the tree of the pass `cells`, the only one that still has
    them. The names of the parameters of the same module are tied to them there, as later Verilator does. Also the expressions of the functions that are worked out then, because Verilator has already changed them before
    it writes the tree `linkwith`; live: the places of the calls that are still there; imported: as `imports` says"""
    found, there = [], {"bodies": [], "early": before(first, live), "ways": set(), "asked": set(), "else": set(), "into": {}, "counts": [], "values": set()}; early = {id(f) for f in there["early"]}; packages = {m["name"]: {n["name"]: n for n in walk(m) if n["type"] == "VAR" and n.get("isParam")} for m in first if m["type"] == "PACKAGE"}; common = {}
    for name, n in ((k, n) for p in packages.values() for k, n in p.items()): common[name] = None if name in common else n   # with `import`: a name that only one package has
    for m in first:   # `export p::*`: what a package has from another one is its own too
        for x in parts(m) if m["type"] == "PACKAGE" else ():
            if x["type"] == "PACKAGEEXPORTSTARSTAR": more = {k: v for y in parts(m) if y["type"] == "PACKAGEIMPORT" for k, v in packages.get(imported.get(y["addr"]), {}).items() if y["name"] in ("*", k)}; packages[m["name"]] = {**more, **packages[m["name"]]}   # `export *::*`: all that it imports
            if x["type"] == "PACKAGEEXPORT": more = packages.get(x.get("pkgName"), {}); packages[m["name"]] = {**{k: v for k, v in more.items() if x["name"] in ("*", k)}, **packages[m["name"]]}
    kept = {m["name"]: {n["name"]: n for n in walk(m) if n["type"] == "TYPEDEF"} for m in first if m["type"] == "PACKAGE"}
    for n in first:
        if n["type"] == "TYPEDEF": there[n["addr"]] = n; there[name] = None if (name := f"typedef {n['name']}") in there else n   # None: more than one with this name

    def base(n):
        """the name that the selections in n are made from"""
        while n["type"].startswith("SEL") or n["type"] == "DOT": n = parts(n)[0]
        return n
    unit = collections.ChainMap(dict(packages.get("$unit", {})), *(packages.get(imported[x["addr"]], {}) if x["name"] == "*" else {k: v for k, v in packages.get(imported[x["addr"]], {}).items() if k == x["name"]} for m in first if m.get("name") == "$unit" for x in parts(m) if x["type"] == "PACKAGEIMPORT" and x["addr"] in imported))   # written outside of every module
    for m in first:
        if m["type"] not in ("MODULE", "PACKAGE", "IFACE"): continue
        found_, todo = [], [(m, unit.new_child(), False)]   # (expression, {name: its variable, as seen from there}); body: inside of a function that is worked out before
        while todo:
            n, names, body = todo.pop(); inside = parts(n); body = body or id(n) in early
            if n["type"] in ("MODULE", "PACKAGE", "IFACE", "GENBLOCK", "GENFOR", "BEGIN", "FUNC", "TASK", "LET"):
                for x in sorted(inside, key=lambda x: x["name"] != "*" if x["type"] == "PACKAGEIMPORT" else 0):   # what is declared here comes before what `import pkg::D` brings, and that before `import pkg::*`
                    if x["type"] == "PACKAGEIMPORT" and x["addr"] in imported: mine = packages.get(imported[x["addr"]], {}); names = names.new_child(mine if x["name"] == "*" else {x["name"]: mine[x["name"]]} if x["name"] in mine else {})
                names = names.new_child({x["name"]: x for x in inside if x["type"] == "VAR"})
            if n["type"] == "GENFOR": there[n["addr"]] = n; names.update({("loop", x["name"]): n["addr"] for y in n.get("initsp", []) for x in y.get("lhsp", []) if x.get("name")})
            if n["type"] == "VAR" and tuned(n): there[n["addr"]] = n; here = n.get("valuep", [])
            elif n["type"] in ("GENIF", "GENCASE"): here = [*n.get("condp", []), *n.get("exprp", []), *(c for i in n.get("itemsp", []) for c in i.get("condsp", []))]; there["ways"].update(map(id, here)); there["into"].update((id(x), here) for x in here if n["type"] == "GENCASE")   # the expressions of a `case` have one sign and one width together
            elif n["type"] == "DEFPARAM": here = n.get("rhsp", [])
            elif n["type"] == "CELL": here = [x for p in n.get("paramsp", []) for x in p.get("exprp", [])]
            elif n["type"] == "PIN" and n.get("param"): here = n.get("exprp", [])   # of a `class`
            elif n["type"] in SIZES: here = [x["fromp"][0] if x["type"] == "ATTROF" else x for k in SIZES[n["type"]] for x in n.get(k, []) if isinstance(x, dict)]; here = [x for x in here if not x["type"].endswith("DTYPE")]; there["ways"].update(map(id, here)); there["values"].update(map(id, n.get("valuep", []) if n["type"] == "ENUMITEM" else ()))   # values: `XXX = 'x` is a value as another one, nothing depends on it here
            elif n["type"] == "BRACKETARRAYDTYPE": here = [x for x in inside if not x["type"].endswith("DTYPE") and x["type"] != "RANGE"]; there["ways"].update(map(id, here)); there["counts"] += here
            elif n["type"] == "GENFOR": here = [*n.get("condp", []), *(x["rhsp"][0] for k in ("initsp", "incsp") for x in n.get(k, []) if x.get("rhsp"))]; there["ways"].update(map(id, here))
            elif n["type"] == "VAR" and n.get("direction") == "INPUT": here = n.get("valuep", [])   # the default of an argument
            elif body and n["type"] in ASKS: here = inside if ASKS[n["type"]] is None else n.get(ASKS[n["type"]], [])
            else: here = []
            if body and n["type"] in ("IF", "WHILE", "LOOPTEST"): there["asked"].update(map(id, here)); there["else"].update(map(id, here if n["type"] == "IF" else ()))   # else: with a digit x Verilator does the `else` too
            if body and n["type"] == "ASSIGNCOMPOUND": there["into"][id(n["rhsp"][0])] = [n["lhsp"][0]]   # `r += E`: E is in an expression with r
            if body and n["type"] == "CASE":
                there["bodies"].append(n); there["into"].update((id(x), h) for h in [[*n.get("exprp", []), *(c for i in n.get("itemsp", []) for c in i.get("condsp", []))]] for x in h if n.get("caseType") != "CASEINSIDE")
            found_ += [(x, names) for x in here]; todo += [(x, names, body) for x in reversed(inside)]
            if body: there.update((x["addr"], x) for x in inside if x["type"] == "VAR")
        roots = [x for x, _ in found_]
        for y in [y for x in roots for y in walk(x)]:
            if y["type"] != "DOT" or len(parts(y)) != 2: continue
            a, b = parts(y)
            if a["type"] == "CLASSORPACKAGEREF":   # `pkg::N`, `pkg::V[1]`: as if the name was here
                if (z := base(b))["type"] == "PARSEREF" and (v := packages.get(a["name"], {}).get(z["name"])): z.update(type="VARREF", varp=v["addr"])
                if b["type"] == "PARSEREF" and b["name"] in kept.get(a["name"], {}): b["typedefp"] = kept[a["name"]][b["name"]]["addr"]
                y.clear(); y.update(b)
            elif base(b)["type"] == "PARSEREF": base(b)["type"] = "FIELD"   # `CFG.w`: a field, not a parameter with the same name
        for y, names in ((y, names) for x, names in found_ for y in walk(x)):
            if y["type"] == "PARSEREF" and (v := names.get(y["name"]) or common.get(y["name"])) and (tuned(v) or v["addr"] in there or v.get("varType") == "GENVAR"): y.update(type="VARREF", varp=v["addr"], loop=names.get(("loop", y["name"])) if v.get("varType") == "GENVAR" else None); there[v["addr"]] = v
        found += [x for x in roots if x["type"] != "CONST" or DIGIT.search(x["name"])]
    return found, there


SIZES = {"RANGE": ("leftp", "rightp"), "ENUMITEM": ("valuep", "rangep"), "REPLICATE": ("countp",), "SELPLUS": ("bitp", "widthp"), "SELMINUS": ("bitp", "widthp"), "SELBIT": ("bitp",), "SELEXTRACT": ("leftp", "rightp"), "CASTPARSE": ("dtp",), "CASTSIZE": ("rhsp",), "STREAML": ("rhsp",), "STREAMR": ("rhsp",)}   # and the places outside of a process where a number is asked for
ASKS = {"ASSIGN": None, "ASSIGNCOMPOUND": None, "RETURN": None, "LOOPTEST": None, "STMTEXPR": None, "VAR": "valuep", "IF": "condp", "WHILE": "condp", "REPEAT": "countp", "CASE": "exprp", "CASEITEM": "condsp"}   # the expressions of each statement


def live(t, first):
    """the places of the calls of a function that are still there after the pass `width`: all the others have already become a number"""
    if not any(n["type"] == "FUNCREF" for n in first): return set()
    cuts(t); return {n["loc"] for n in walk(t.wide.root) if n["type"] == "FUNCREF"}


def before(first, live):
    """the functions that Verilator works out before the circuit is there: those with a call that is not among the `live` ones any more, and those that they call. By name: two with the same one are both taken"""
    calls = lambda n: {x["name"] for x in walk(n) if x["type"] == "FUNCREF"}; made = {}; todo = {n["name"] for m in first if m["type"] in ("MODULE", "PACKAGE", "IFACE") and m["name"] != "std" for n in walk(m) if n["type"] == "FUNCREF" and n["loc"] not in live}; seen = set()   # noqa: E731
    for m in first:
        for f in walk(m) if m["type"] in ("MODULE", "PACKAGE", "IFACE") and m["name"] != "std" else ():
            if f["type"] == "FUNC": made.setdefault(f["name"], []).append(f)
    while todo - seen: x = (todo - seen).pop(); seen.add(x); todo |= {y for f in made.get(x, ()) for y in calls(f)}
    return [f for x in sorted(seen) for f in made.get(x, ())]


def worked_out(t, first, at, note):
    """what the functions that Verilator works out before the circuit is there do in another way than the standard: V3Simulate.cpp looks at the items of a `casez` with a plain ==, and writes past the end at another place"""
    for c in at["bodies"]:
        if c["caseType"] in ("CASEZ", "CASEX", "CASEINSIDE") and any(re.search("[xz?]", x.get("name", "").rpartition("'")[2].lower()) for i in c.get("itemsp", []) for k in i.get("condsp", []) for x in valued(k, at) if x["type"] == "CONST" and '"' not in x.get("name", "")):
            note("a `casez`, a `casex` or a `case ... inside` with digits ?, z or x in a function that is worked out before the circuit is there (for a parameter, a width, a `generate`): for the standard those digits are equal to anything, for Verilator and here those items are never taken", c)
    names = {f["name"] for f in at["early"]}; source = {x["loc"]: x["bitp"][0] for f in at["early"] for x in walk(f) if x["type"] in SELECTS and x.get("bitp")}
    if not source: return
    cuts(t); w = t.wide; _, _, value = kinds(t, at); given = {}   # given: {function: the values of its arguments, for each call}
    for x in first:
        if x["type"] == "FUNCREF" and x["name"] in names: args = [(a.get("name", ""), y) for a in x.get("argsp", []) for y in (a.get("exprp") or [{"type": "NONE"}])]; given.setdefault(x["name"], set()).update(at["copies"]([y for _, y in args], lambda args=args: tuple((name, value(y)) for name, y in args)))
    for f in walk(w.root):
        if f["type"] == "FUNC" and f["name"] in names:
            risky = {id(x): (c[0], 1 << c[1], 1 << c[1]) for x in walk(f) if x["type"] in ("SEL", "ARRAYSEL") and (c := cut(w, x, source)) and not (0 <= (r := span(w, c[0], lambda *_: None))[0] and r[1] < 1 << c[1])}
            for x in walk(f):   # a read of a position that is not there, also when the index has room for it, and a field
                if x["type"] in ("SEL", "ARRAYSEL") and (x["type"] == "ARRAYSEL" or width(w, x) == 1) and x["fromp"][0]["type"] == "VARREF":
                    k, most = risky.get(id(x), ((x.get("bitp") or x["lsbp"])[0], None, 1 << 64))[::2]
                    if not (0 <= (r := at_least(w, k))[0] and r[1] < elements_of(w, x)): risky[id(x)] = k, elements_of(w, x), most
                if x["type"] == "SEL" and x["fromp"][0]["type"] == "SEL" and (c := cut(w, x, source) or (x["lsbp"][0], 64)): risky[id(x)] = c[0], *(min(1 << c[1], width(w, x["fromp"][0]) - width(w, x) + 1),) * 2
            for args in sorted(given.get(f["name"], {()}), key=repr) if risky else (): Run(w, risky, note).call(f, args)


PASSED = {"write": "a function that is worked out before the circuit is there (for a parameter, a width, a `generate`) and may write past the end of something: for the standard nothing is written, for Verilator and here it may be another place of it",
    "read": "a function that is worked out before the circuit is there (for a parameter, a width, a `generate`) and may read past the end of something: for the standard it is x, for Verilator and here it may be another place of it"}


class Run:
    """a function run with the numbers that are known, only to see where it writes. An expression that is not known makes everything that comes from it not known, and there the remark comes out"""
    STEPS = 20000   # after so many statements nothing is known any more

    def __init__(self, t, risky, note): self.t, self.risky, self.note, self.steps, self.unsure = t, risky, note, 0, False

    def call(self, f, args):
        ports = [x for x in f.get("stmtsp", []) if x["type"] == "VAR" and x.get("direction") in ("INPUT", "OUTPUT", "INOUT", "REF", "CONSTREF")]; by_name = {x["name"]: x["addr"] for x in ports}
        self.now = {v: x & ones(s.width) for v, x in ((by_name.get(name) if name else ports[k]["addr"] if k < len(ports) else None, x) for k, (name, x) in enumerate(args)) if v in self.t.at and x is not None and (s := self.t.shape(self.t.at[v].get("dtypep"))) and not s.dims}
        self.list(f.get("stmtsp", []))

    def exact(self, n): low, high = span(self.t, n, self.leaf); return low if low == high else None

    def leaf(self, n, w, signed):
        x = self.now.get(n.get("varp")); return None if x is None else (x - (x >> w - 1 << w if signed else 0),) * 2

    def list(self, list_):
        """the block that a `return` or a `break` leaves, None if the end is reached"""
        for n in list_:
            self.steps += 1; gone = self.one(n)
            if gone: return gone

    def forget(self, list_):
        for x in (x for n in list_ for x in walk(n)):
            if x["type"] == "VARREF" and x.get("access") != "RD": self.now.pop(x.get("varp"), None)

    def look(self, n, what):
        """the selections of an expression that may be past the end, only those that are worked out: `i < 8 && v[i]`"""
        op = n["type"]
        if op in ("LOGAND", "LOGOR", "COND") and (x := self.exact(n["condp" if op == "COND" else "lhsp"][0])) is not None:
            self.look(n["condp" if op == "COND" else "lhsp"][0], what)
            if op == "COND" or bool(x) == (op == "LOGAND"): self.look(n["rhsp" if op != "COND" else "thenp" if x else "elsep"][0], what)
            return
        if id(n) in self.risky and not (0 <= (r := at_least(self.t, self.risky[id(n)][0], self.leaf))[0] and r[1] < self.risky[id(n)][2 if what == "write" else 1]): self.note(PASSED[what], n)
        for x in parts(n): self.look(x, what)

    def item(self, n):
        """what a `case` does, if that is known; its items are looked at one after the other, up to the one that is taken"""
        t = self.t; sign = all(positive(t, y) for y in (n["exprp"][0], *(c for i in n.get("itemsp", []) for c in i.get("condsp", []))))   # they are compared with a sign only if they all have one
        value = lambda y: v if (v := self.exact(y)) is None or sign else v & ones(width(t, y) or 64)   # noqa: E731
        x = value(n["exprp"][0]) if n.get("caseType") == "CASE" else None; default = []
        for i in n.get("itemsp", []):
            if not i.get("condsp"): default = i.get("stmtsp", [])
            for c in i.get("condsp", []):
                self.look(c, "read"); y = value(c); x = None if y is None else x
                if x is not None and x == y: return i.get("stmtsp", [])
        return None if x is None else default

    def one(self, n):
        op = n["type"]
        if op.startswith("ASSIGN"):
            self.look(n["lhsp"][0], "write"); self.look(n["rhsp"][0], "read")
            to = n["lhsp"][0]; x = self.exact(n["rhsp"][0]) if to["type"] == "VARREF" else None; self.forget([n])
            if x is not None and (s := self.t.shape(to.get("dtypep"))) and not s.dims: self.now[to["varp"]] = x & ones(s.width)
        elif op == "JUMPGO": return n.get("blockp")
        elif op == "JUMPBLOCK": gone = self.list(n.get("stmtsp", [])); return None if gone == n["addr"] else gone
        elif op in ("IF", "CASE"):
            self.look(n["condp" if op == "IF" else "exprp"][0], "read"); x = self.exact(n["condp"][0]) if op == "IF" else None; ways = [n.get("thensp", []), n.get("elsesp", [])] if op == "IF" else [*(i.get("stmtsp", []) for i in n.get("itemsp", [])), []]
            if op == "CASE" and (way := self.item(n)) is not None: return self.list(way)
            if x is not None: return self.list(ways[not x])
            start, ends, gone = dict(self.now), [], set()
            for way in ways: self.now = dict(start); gone.add(self.list(way)); ends.append(self.now)
            self.now = {k: x for k, x in ends[0].items() if all(e.get(k) == x for e in ends)}; return gone.pop() if len(gone) == 1 else None   # somebody goes on
        elif op == "LOOP":
            body = n.get("stmtsp", [])
            while self.steps < self.STEPS:
                self.unsure = False; gone = self.list(body)
                if gone == "end": return None
                if gone: return gone
                if self.unsure or not any(x["type"] == "LOOPTEST" for y in body for x in walk(y)): break
            self.forget(body); gone = self.list(body); self.forget(body); return None if gone == "end" else gone
        elif op == "LOOPTEST":
            self.look(n["condp"][0], "read"); x = self.exact(n["condp"][0]); self.unsure = self.unsure or x is None; return "end" if x == 0 else None
        elif op in ("BEGIN", "INITIALAUTOMATICSTMT", "INITIALSTATICSTMT"): return self.list(n.get("stmtsp", []))
        elif op != "VAR": self.forget([n])


SUMS = "`sum()` or `product()` of an array, without a `with`, given to something wider than its elements, or compared with it: for the standard the result has only the bits of an element, for Verilator and here it has all those that are needed"


def added(t, first, roots, at, note):
    """a `sum()` in what is worked out before the circuit is there: nothing is said only if it goes as it is to something that is not wider than an element"""
    owner = {id(x): n for n in first if n["type"] == "VAR" for x in n.get("valuep", [])}
    for root in roots:
        for n in walk(root):
            if n["type"] != "DOT" or len(p := parts(n)) != 2 or p[1]["type"] != "FUNCREF" or p[1]["name"] not in ("sum", "product") or p[1].get("withp"): continue
            sizes = [s.width if (s := t.wide.shape(d)) else 0 for d in declared(t, at.get(p[0].get("varp"), {"loc": None}))]; into = [s.width if (s := t.wide.shape(d)) else 1 << 30 for d in declared(t, owner[id(root)])] if n is root and id(root) in owner else []
            if not sizes or not into or max(into) > min(sizes): note(SUMS, n)


def raises(t, roots, at, note):
    """a power of a number with a sign in an expression that has none, made only of numbers"""
    _, kind, value = kinds(t, at); inside = lambda n: [x for v in n.values() if isinstance(v, list) for x in v if isinstance(x, dict) and "type" in x]; todo = [(x, False if any(kind(y)[1] is not True for y in at["into"].get(id(x), ())) else None) for x in roots]   # noqa: E731
    while todo:
        n, sign = todo.pop(); sign = kind(n)[1] if sign is None else sign; op = n["type"]
        if op in COMPARED: s = all(kind(n[k][0])[1] is not False for k in ("lhsp", "rhsp")); todo += [(n[k][0], s) for k in ("lhsp", "rhsp")]
        elif op in UNSIGNED_TOO or op == "POW":
            if op == "POW" and sign is False and kind(n["lhsp"][0])[1] is not False and ((v := value(n["lhsp"][0])) is None or v < 0): note(POWER, n)
            same_ = ("lhsp",) if op in SHIFTS or op == "POW" else ("lhsp", "rhsp", "thenp", "elsep"); todo += [(x, sign if k in same_ else None) for k, v in n.items() if isinstance(v, list) for x in v if isinstance(x, dict) and "type" in x]
        else: todo += [(x, None) for x in inside(n)]


WILD = "`!(x inside {q})` or `!(x ==? q)` with a variable q, also as `x !=? q`, or `if (x inside {q}) y = 0; else y = 1;`: Verilator 5.054, and this circuit, forget the `!` and give the opposite"


def wild(t, note):
    """V3Unknown.cpp, visitEqNeqWild: a !=? with something that is not a number becomes a ==. V3Const.cpp makes a !=? of each ! in front of a ==?, or of an `inside` with one value, also of those that it finds by itself"""
    moves = lambda n: any(x["type"] in ("VARREF", "VARXREF") and not fixed(t.wide.at.get(x.get("varp"), {})) or x["type"] in ("FUNCREF", "CMETHODHARD", "MEMBERSEL") for x in walk(n))   # noqa: E731
    known = lambda n, one: n["type"] == "CONST" and (number(n) is None or bool(number(n)) == one)   # noqa: E731

    def swapped(a, b): return True if width(t.wide, a) == 1 and (known(a, False) or known(b, True)) else None if number(a) == 0 and number(b) == 1 else False   # `c ? 0 : 1` is `!c`; with more bits it is so only in some places
    todo = [(t.wide.root, False)]   # (node, is there a ! in front of it, or does Verilator put one there? None: nobody knows)
    while todo:
        n, turned = todo.pop(); op = n["type"]
        if op in ("EQWILD", "NEQWILD") and moves(n["rhsp"][0]) and (turned is None or turned != (op == "NEQWILD")): note(WILD, n)
        for k, v in n.items():
            for x in v if isinstance(v, list) and k != "dtp" else ():
                if not isinstance(x, dict) or "type" not in x: continue
                if op in ("LOGNOT", "NOT"): then = (None if turned is None else not turned) if x["type"] in ("EQWILD", "NEQWILD") else None
                elif op in ("EXTEND", "EXTENDS", "CASTWRAP", "SEL", "CONCAT", "REPLICATE") or op.startswith("RED"): then = turned
                elif op in ("AND", "OR", "LOGAND", "LOGOR"): then = turned and (same(n["lhsp"][0], n["rhsp"][0]) or not all(moves(n[y][0]) for y in ("lhsp", "rhsp")))   # `E & E`, `E && 1`: only E is left
                elif op in COMPARED | {"XOR", "EQCASE", "NEQCASE", "EQWILD", "NEQWILD"}: then = None if any(n[y][0]["type"] == "CONST" or not moves(n[y][0]) for y in ("lhsp", "rhsp") if y != k) else False   # `E == 1` is E, `E == 0` is !E
                elif op == "COND" and k == "condp": then = swapped(n["thenp"][0], n["elsep"][0]) if turned is False or not all(n[y][0]["type"] == "CONST" for y in ("thenp", "elsep")) else None   # `!(E ? 1 : 0)`
                elif op == "IF" and k == "condp" and any(n.get(y) for y in ("unique", "unique0", "priority", "uniquePragma", "unique0Pragma", "priorityPragma")): then = None   # looked at a second time
                elif op == "IF" and k == "condp": a, b = n.get("thensp", []), n.get("elsesp", []); then = not a or len(a) == len(b) == 1 and all(y[0]["type"].startswith("ASSIGN") for y in (a, b)) and swapped(a[0]["rhsp"][0], b[0]["rhsp"][0])
                else: then = None if op in ("LOGIF", "LOGEQ") or op in ("COND", *SHIFTS) and turned is not False else False   # `E -> 0` is !E
                todo.append((x, then))


AGAIN = "a cast to some bits of something with a sign (`16'(v >>> 2)`, `8'(v / 3)`) in an expression that has none, in the condition of a `generate`, or in a function that is also worked out before the circuit is there: Verilator looks at it two times, and the second time the shift, or the division, has lost its sign; this circuit does the same"


def repeated(t, at, note):
    """a `repeat` in a function that is worked out before the circuit is there"""
    for n in (n for f in at["early"] for n in walk(f) if n["type"] == "REPEAT"):
        if any(x["type"] in GROWS for x in walk(n["countp"][0])):
            cuts(t); w = kinds(t, at)[1](n["countp"][0])[0]
            if w is None or w < 32: note(ROUNDS, n)


DIVIDED = "a `case` that chooses what the circuit is made of, on a division or a remainder of numbers with a sign, when another of its values has none: for the standard they are divided without the sign, Verilator, and this circuit, may keep it"


def divided(t, roots, at, note):
    """V3Param.cpp: the expression of a generate `case` is looked at by itself, before the values that it is compared with"""
    cases = [root for root in roots if id(root) in at["ways"] and id(root) in at["into"] and any(n["type"] in ("DIV", "MODDIV") for n in walk(root))]
    if not cases: return
    cuts(t); _, kind, _ = kinds(t, at); worth = at["worth"]; deep = lambda n: [n[k][0] for k in (("lhsp",) if n["type"] in SHIFTS else ("lhsp", "rhsp", "thenp", "elsep")) if n.get(k)] if n["type"] in UNSIGNED_TOO - COMPARED else []   # noqa: E731   what has the sign and the width of what is around it

    def differs(root, n):
        """what it is worth in this copy of the module: with a sign, and without"""
        all_ = [kind(y) for y in at["into"][id(root)]]; w, s = kind(n)
        if s is not True or kind(root)[1] is not True or all(z is True for _, z in all_) or w is not None and any(x is not None and x > w for x, _ in all_): return False   # something wider: it is worked out again
        a, b = worth(n, w or 32, True), worth(n, w or 32, False); return None in (a, b) or a != b
    for root in cases:
        todo = [root]
        while todo:
            n = todo.pop(); todo += deep(n)
            if n["type"] in ("DIV", "MODDIV") and any(at["copies"]([root], lambda root=root, n=n: differs(root, n))): note(DIVIDED, n)


def kept_sign(op, made):
    """[a shift to the right, or a division, that the source writes as `op` is still with a sign] for each one that Verilator has made of it. `>>` is written in the same way in both cases, and only what it adds in front of the
    value tells them apart"""
    return [n["type"].endswith("S") if op != "SHIFTR" else n["lhsp"][0]["type"] != "EXTEND" for n in made]


def copies(t, loc):
    """how many modules, each with its own parameters, are made from the one that this place is in"""
    if t.made is None:
        t.made = {}; names = collections.Counter(m.get("origName") for m in t.wide.root.get("modulesp", []))
        for m in (m for v in t.written().values() if isinstance(v, list) for m in v if isinstance(m, dict)):
            for x in walk(m) if names[m.get("origName") or m.get("name")] else (): t.made.setdefault(x.get("loc"), names[m.get("origName") or m.get("name")])   # a number that Verilator has already worked out is also in what is not a module
    return t.made.get(loc, 1)


def again(t, roots, at, note):
    """V3Width.cpp takes a cast away as soon as it has seen it: when V3Param.cpp asks it to look at the same expression again, what was inside takes the sign of what is outside"""
    if not any(n["type"].startswith("CAST") and any(x["type"] in DOWN for x in walk(n)) for root in roots for n in walk(root)): return
    cuts(t); _, kind, _ = kinds(t, at); made = {}
    unsigned = set()   # the places where a variable without a sign is read
    for n in walk(t.wide.root):
        if n["type"] in DOWN: made.setdefault(n["loc"], []).append(n)
        if n["type"] == "VARREF" and not t.wide.struct(t.wide.at.get(t.wide.at.get(n["varp"], {}).get("dtypep"), {})).get("signed"): unsigned.add(n["loc"])

    def lost(n, twice):
        """a copy of it has not its sign any more. One with other parameters may be a number already, and then nothing of it is left to look at"""
        if kind(n)[1] is None and any(n[k][0]["loc"] in unsigned for k in (("lhsp",) if n["type"] in SHIFTS else ("lhsp", "rhsp"))): return False   # it never had one
        found = made.get(n["loc"], ()); return twice if len(found) < copies(t, n["loc"]) and (twice or not found) else not all(kept_sign(n["type"], found))
    for root in roots:
        todo = [(root, False if any(kind(y)[1] is not True for y in at["into"].get(id(root), ())) else None, None, id(root) in at["ways"])]   # (expression, the sign of what it is in, that of the cast that it is in, if there is one, may Verilator look at it two times?)
        while todo:
            n, sign, cast, twice = todo.pop(); op = n["type"]; sign = kind(n)[1] if sign is None else sign
            if cast and op in DOWN and sign is not True and lost(n, twice): note(AGAIN, n)
            if op.startswith("CAST") and len(p := parts(n)) == 2: s = kind(p[0])[1]; todo += [(p[0], sign if s is not False else False, s is not False, twice or cast is not None), (p[1], None, None, twice)]; continue
            same_ = ("lhsp",) if op in SHIFTS else ("lhsp", "rhsp", "thenp", "elsep"); twice = twice or cast is not None or op in ("PATTERN", "INSIDERANGE")   # inside of another cast, or of a list
            if op in COMPARED: s = all(kind(n[k][0])[1] is not False for k in ("lhsp", "rhsp")); todo += [(n[k][0], s, None, twice) for k in ("lhsp", "rhsp")]
            elif op in UNSIGNED_TOO: todo += [(x, sign, cast, twice) if k in same_ else (x, None, None, twice) for k, v in n.items() if isinstance(v, list) for x in v if isinstance(x, dict) and "type" in x]
            else: todo += [(x, None, None, twice) for x in parts(n)]


def recast(t, every, at, note):
    """the same while the circuit runs: an element of a list (`'{a, b + 16'(v >>> 2)}`), an end of an `inside`, a cast inside of another one are looked at two times. Not the places are asked for, but whether a shift, or a
    division, that has a sign in the source has none in the tree of the pass `width`"""
    found = [n for n in every if n["type"].startswith("CAST") and any(x["type"] in DOWN for x in walk(n))]
    if not found: return
    cuts(t); _, kind, _ = kinds(t, at); made = {}
    for n in walk(t.wide.root):
        if n["type"] in DOWN: made.setdefault(n["loc"], []).append(n)
    for c in found:
        if len(p := parts(c)) != 2 or kind(p[0])[1] is False: continue
        todo = [p[0]]
        while todo:
            n = todo.pop(); op = n["type"]
            if op in DOWN and kind(n["lhsp"][0])[1] is not False and not all(kept_sign(op, made.get(n["loc"], ()))): note(AGAIN, n)
            if op in UNSIGNED_TOO and op not in COMPARED: todo += [n[k][0] for k in (("lhsp",) if op in SHIFTS else ("lhsp", "rhsp", "thenp", "elsep")) if n.get(k)]


ONE = "a cast to one bit of '1 (`W'('1)` where W is 1): for the standard it is 1, for Verilator and here it is still a '1, and fills with ones all the bits of what is around it"


def one_bit(t, every, roots, at, there, note):
    """V3Width.cpp takes away a cast to as many bits as there are already: '1 has one, but it goes on growing"""
    small = lambda n: n["type"] == "CONST" and n.get("name") in FILL or n["type"] in {"NOT", "AND", "OR", "XOR", "COND"} and all(small(n[k][0]) for k in ("lhsp", "rhsp", "thenp", "elsep") if n.get(k))   # noqa: E731
    fills = lambda c: [x for x in walk(parts(c)[0]) if x.get("name") in FILL] if c["type"].startswith("CAST") and len(parts(c)) == 2 and any(x.get("name") in FILL for x in walk(parts(c)[0])) else []   # noqa: E731

    def bits(n, at):
        """the values that the width of a cast may have"""
        v = at.get(n.get("varp"), {}) if n["type"] == "VARREF" else {}; given = [*v.get("valuep", ()), *there.get(("given", v.get("addr")), ())]
        if at is there and v.get("isParam") and len(x := at["numbers"].get(v["loc"], ())) and None not in x: return x
        if n["type"] == "CONST": return {number(n)}
        if v and len(given) == 1 and given[0]["type"] == "CONST": return {number(given[0])}
        return {kinds(t, at)[2](n)}
    if not any(fills(n) for n in every) and not any(fills(n) for x in roots for n in walk(x)): return
    cuts(t); kinds(t, at); kinds(t, there); wide = {m["name"]: m for m in t.wide.root.get("modulesp", [])}
    for m in every:
        if m["type"] not in ("MODULE", "PACKAGE", "IFACE", "CLASS") or not (found := [n for n in walk(m) if fills(n)]): continue
        grown = {n["loc"] for n in walk(wide.get(m["name"], {"type": ""})) if n["type"] == "CONST" and (width(t.wide, n) or 1) > 1}
        for c in found:
            x, to = parts(c)
            if to["type"].endswith("DTYPE"): continue
            if bits(to, at) & {1, None} and (small(x) or kinds(t, at)[1](x)[0] in (1, None)) and any(y["loc"] in grown for y in fills(c)): note(ONE, c)
    for root in roots:
        plain = {id(y) for x in walk(root) if x["type"] in ("CONCAT", "REPLICATE") for y in parts(x)}
        for c in walk(root):
            if fills(c) and id(c) not in plain and not parts(c)[1]["type"].endswith("DTYPE") and bits(parts(c)[1], there) & {1, None} and (small(parts(c)[0]) or kinds(t, there)[1](parts(c)[0])[0] in (1, None)): note(ONE, c)


LISTED = "a value of an `enum` worked out from numbers with more bits than the `enum` (`enum logic [3:0] {S = FREQ / 10000}`), or from less bits (`{A = ~4'd3}` on 8 bits), or from one with a sign: for the standard it is worked out with the bits of its numbers and then put into the `enum`, Verilator and this circuit give the bits of the `enum` to the numbers first"


def enums(t, first, at, note):
    """V3Width.cpp: the value of an ENUMITEM is worked out with the type of the `enum`, whatever is in it"""
    found = [n for n in first if n["type"] == "ENUMDTYPE" and any(x["type"] != "CONST" or "s" in x.get("name", "")[1:].partition("'")[2] for i in n.get("itemsp", []) for x in i.get("valuep", []))]
    if not found: return
    cuts(t); _, kind, value_of = kinds(t, at); worth = at["worth"]; made = {}
    for x in walk(t.wide.root):
        if x["type"] == "ENUMDTYPE" and (z := t.wide.shape(x["addr"])): made.setdefault(x["loc"], set()).add((z.width, bool(t.wide.struct(x).get("signed"))))
    for n in found:
        for i in n["itemsp"]:
            for x in i.get("valuep", []):
                if x["type"] == "CONST" and (v := value_of(x)) is not None and v < 0 and any(to and not sign and kind(x)[0] < to for to, sign in made.get(n["loc"], ())): note(LISTED, i)   # 4'sb1000 on 8 bits
                if x["type"] == "CONST" or x["type"] in WHOLE or real(x): continue   # $bits(x), $clog2(N): an `int`, whatever it is given to
                deep, grows = any(y["type"] in DOWN for y in walk(x)), any(y["type"] in GROWS for y in walk(x))

                def look(to, sign):
                    """another value, in this copy of the module"""
                    w, s = kind(x)
                    if None in (w, to): return deep
                    if w == to and (sign or s is False): return False
                    a, b = worth(x, w, s), worth(x, to, s if sign else False); a = a if a is None or not s else a - (a >> w - 1 << w); return deep or s is not False and not sign or w < to and grows if None in (a, b) else a & ones(to) != b
                for to, sign in made.get(n["loc"], {(None, None)}):
                    if any(at["copies"]([x], lambda: look(to, sign))) or any(y["type"] in ("SIGNED", "UNSIGNED") and y["lhsp"][0].get("name") == "'1" for y in walk(x)): note(LISTED, i)


COUNTED = "an array with a number of elements that is a cast (`m [8'(A + B)]`): Verilator, and this circuit, take the cast away, and with it the bits that it cuts; for the standard they are cut"


FEW_BITS = "an array with a number of elements worked out from numbers of few bits (`m [D + X]` with a `logic [3:0] D`): Verilator, and this circuit, use 32 bits for it; for the standard it has only the bits of those numbers"


def counted(t, at, note):
    if at["counts"]: cuts(t); kinds(t, at)
    for c in at["counts"]: at["copies"]([c], lambda c=c: count(t, at, c, note))


def count(t, at, c, note):
    """c: how many elements an array has, in one copy of its module"""
    _, kind, value = kinds(t, at)
    if c["type"].startswith("CAST") and len(p := parts(c)) == 2:
        to = value(p[1]); s = kind(p[0])[1]; a = at["worth"](p[0], 32, s) if s is not None else None
        if to is None or a is None or a != value(c): note(COUNTED, c)
    elif c["type"] in MADE:
        w, s = kind(c)
        if w and w < 32 and s is not None and None not in (pair := (at["worth"](c, 32, s), value(c))) and pair[0] != pair[1] & ones(32): note(FEW_BITS, c)


TWINS = "two classes with parameters that have the same name in two places (`pa::c#(5)` and `pb::c#(5)`): with the same values Verilator, and this circuit, take the first one for both of them"


def twins(first, note):
    by_name = {}
    for n in first:
        if n["type"] == "CLASS" and any(x["type"] == "VAR" and x.get("isGParam") for x in parts(n)): by_name.setdefault(n["name"], []).append(n)
    for n in first:
        if n["type"] in ("CLASSORPACKAGEREF", "REFDTYPE") and n.get("paramsp") and len(by_name.get(n["name"], ())) > 1: note(TWINS, n)


STUCK = "a `class` with a type that has another parameter in its default (`class c #(int W = 4, type T = logic [W-1:0])`), used with a value for that one only (`c#(8)::f(x)`): for the standard the type is made again with that value, for Verilator and here it stays the one of the default"


def stuck(first, note):
    """V3Param.cpp, resolveDefaultParams: the default of a parameter that is a type is copied from the class as it is written, with the first values of the others"""
    classes = {}
    for n in first:
        if n["type"] == "CLASS" and any(x["type"] == "VAR" and x.get("isGParam") for x in parts(n)): classes.setdefault(n["name"], []).append([x for x in parts(n) if x["type"] == "VAR" and x.get("isParam")])
    for n in first if classes else ():
        if n["type"] not in ("CLASSORPACKAGEREF", "REFDTYPE") or not n.get("paramsp"): continue
        for all_ in classes.get(n["name"], ()):
            given = [v for p in n["paramsp"] if (v := meant(p, [x for x in all_ if x.get("isGParam")]))]; changed = {v["name"] for v in given if not kind_of_type(v)}
            for v in all_:   # in the order of the source: one made from another that has changed has changed too
                if any(v is x for x in given) or not any(y.get("name") in changed for x in v.get("valuep", []) for y in walk(x) if y["type"] in ("PARSEREF", "VARREF")): continue
                if not kind_of_type(v): changed.add(v["name"])
                elif v.get("isGParam"): note(STUCK, n); break


def kind_of_type(v):
    """a parameter that is a type"""
    return any(d["type"] == "PARSETYPEDTYPE" for d in v.get("childDTypep", []))


PLACED = "a list with places (`'{0: a, default: b}`) given to some elements of a vector (`v[0:2] = ...`): the standard does not say from which end they are counted there, Verilator and here take the direction of the vector"
PIECE = "all the elements of a vector with a sign and more than one dimension, taken with a range (`v[1:0]` with a `logic signed [1:0][7:0] v`), where the sign counts: for the standard a piece has no sign, for Verilator and here this one keeps it"


def taken_whole(t, every, first, at, note):
    """V3WidthSel.cpp, sliceDType: a range that takes everything has the type of the vector itself"""
    places = {x["loc"] for x in itertools.chain(every, first) if x["type"] == "SELEXTRACT"}; seen = set()
    if not places: return
    cuts(t); w = t.wide; whole = lambda x: x["type"] == "SEL" and x["loc"] in places and signed(w, x) and width(w, x) == width(w, x["fromp"][0]) and w.struct(w.at.get(x["dtypep"], {})).get("type") == "PACKARRAYDTYPE"   # noqa: E731

    def beside_(n):
        """the operands whose sign becomes that of n"""
        yield n
        for k in ("lhsp", "rhsp", "thenp", "elsep") if n["type"] in UNSIGNED_TOO - COMPARED else (): yield from beside_(n[k][0]) if n.get(k) and (k == "lhsp" or n["type"] not in SHIFTS) else ()
    every_ = [*walk(w.root)]; seen |= {n["loc"] for n in every_ if n["type"] == "SEL"}
    for n in every_ if any(whole(x) for x in every_) else ():   # going through all the operands of each expression takes long where they are one inside the other
        if n["type"] in SIGNED:
            for x in (n[k][0] for k in ("lhsp", "rhsp") if n.get(k)):
                if whole(x): note(PIECE, x)
        elif n["type"] in ("EQ", "NEQ", "ADD", "SUB", "MUL", "AND", "OR", "XOR", "COND", "DIV", "MODDIV"):   # the sign of the piece decides how the other side is made wider
            sides = [[*beside_(n[k][0])] for k in ("lhsp", "rhsp", "thenp", "elsep") if n.get(k)]
            if any(x["type"] == "EXTENDS" for a in sides for x in a): [note(PIECE, x) for a in sides for x in a if whole(x)]
    _, _, value = kinds(t, at); outer = {id(b): a for a, b in (parts(n) for n in first if n["type"] == "DOT" and len(parts(n)) == 2)}   # in what is worked out before the circuit is there nothing of it is left. outer: what a field is taken from
    for x in first:
        if x["type"] != "SELEXTRACT" or x["loc"] in seen: continue
        d, _ = at["typed"](x["fromp"][0], at["typed"](outer[id(x)]) if id(x) in outer else None); a, b = value(x["leftp"][0]), value(x["rightp"][0])
        if isinstance(d, dict) and d.get("type") == "PACKARRAYDTYPE" and d.get("signed") is not None and (d.get("signed") or w.struct(w.at.get(d["refDTypep"], {})).get("signed")) and None not in (a, b) and sorted((a, b)) == sorted(map(int, d["declRange"][1:-1].split(":"))): note(PIECE, x)


SIGNED = {"EXTENDS", "GTS", "GTES", "LTS", "LTES", "SHIFTRS", "DIVS", "MODDIVS", "MULS", "POWSS", "POWSU", "POWUS"}   # what they give depends on the sign of what is in them


NARROW = "a parameter that an instance, or a `defparam`, gives a value to that has less bits than it (`#(.P(8'd200 + 8'd100))`, `#(.P(C ? '1 : 8'h0f))` with a `logic [15:0] P`): for the standard it is worked out with all the bits of the parameter, Verilator and this circuit lose those that come out on the left"
GROWS = {"ADD", "SUB", "MUL", "NEGATE", "NOT", "SHIFTL", "POW"}   # the bits that they make on the left are not lost if there is room
FILLED = {"SHIFTR", "DIV", "MODDIV"}   # and these take down those that the sign puts there


EARLY = "a cast to less bits of something worked out from a vector with more than one dimension (`8'(v >> 4)` with a `logic [3:0][7:0] v`): for the standard the bits are cut at the end, Verilator and this circuit cut those of `v` first, and those that should come down from the left are lost"
DOWN = {"SHIFTR", "SHIFTRS", "DIV", "DIVS", "MODDIV", "MODDIVS"}   # a bit of the result depends on bits more on the left


def early_cut(t, first, roots, at, note):
    """V3Width.cpp, castSized: the size of the sum inside of a cast is taken from the type of one element of the vector"""
    if not any(n["type"].startswith("CAST") for n in first) or not any(n["type"] in DOWN for n in first): return
    cuts(t); within = {x["loc"] for c in first if c["type"].startswith("CAST") for x in walk(c) if x["type"] in DOWN}; through = {"EXTEND", "EXTENDS", "ADD", "SUB", "MUL", "MULS", "AND", "OR", "XOR", "NOT", "NEGATE", "SHIFTL", "COND"} | DOWN
    seen = set()
    for n in walk(t.wide.root):   # from the top of each expression: all that takes its bits from the same place
        if n["type"] not in through or id(n) in seen: continue
        todo, deep, less, cut_ = [(n, ())], {}, [], False   # with the shifts to the right that are above it: a cut above the shift is the one of the standard. less: the shifts of something with a sign, that would have more of it on the left, if the cast has cut another part (`8'(c ? a >> 4 : v)`)
        while todo:
            x, above = todo.pop(); seen.add(id(x))
            if x["type"] == "SEL" and number(x["lsbp"][0]) == 0 and x["loc"] == x["fromp"][0].get("loc") and (w := t.wide.shape(x["fromp"][0].get("dtypep"))) and w.width > int(x.get("widthConst", 0)): deep.update((id(y), y) for y in above); cut_ = True
            if x["type"] in DOWN and x["loc"] in within: above = (*above, x); less += [x] if x["type"] == "SHIFTR" and positive(t.wide, x["lhsp"][0]) and span(t.wide, x["lhsp"][0], lambda *_: None)[0] < 0 else []
            if x["type"] in through: todo += [(y, above) for k in ("lhsp", "rhsp", "thenp", "elsep") for y in x.get(k, []) if k != "rhsp" or x["type"][:5] != "SHIFT"]
        if cut_: deep.update((id(x), x) for x in less)
        for x in deep.values() if deep and any(t.wide.struct(t.wide.at.get(y.get("dtypep"), {})).get("type") == "PACKARRAYDTYPE" for y in walk(n)) else (): note(EARLY, x)
    _, _, value = kinds(t, at)   # and in what is worked out before the circuit is there, where nothing of it is left
    for c in (c for x in roots for c in walk(x) if c["type"].startswith("CAST")):
        inside = [*walk(c)]
        if any(x["type"] in DOWN for x in inside) and any(isinstance(d := at["typed"](x)[0], dict) and d.get("type") == "PACKARRAYDTYPE" for x in inside if x["type"] in ("VARREF", "FUNCREF") or x["type"].startswith("SEL")): note(EARLY, c)


ONES = "a parameter with a type and '1 as its default that is given 1, or the other way round (`parameter logic [3:0] P = '1` and `.P(1)`): for the standard it is 1, Verilator and this circuit keep the default"
MERGED = "two instances that give the same number of 32 bits, one with a sign and one without, to a parameter without a type (`#(3)` and `#(32'd3)`): Verilator, and this circuit, make one module for both, with the sign of the first; for the standard each one has its own"
MINUS = "a parameter with a type that is given a number less than 0 on less bits, the same bits as its default (`#(.P(-8'sd1))` with a `parameter int P = 255`), or the other way round (`.P(4'd8)` with a `parameter logic [15:0] P = 4'sb1000`): for the standard only the one with the sign is less than 0 there too, Verilator and this circuit keep the default"


def real(n):
    """a number with a point, or a text"""
    return any(x["type"] == "CONST" and not re.match(r"\??\d+['?]|'", x.get("name", "")) or "REAL" in x["type"] for x in walk(n))


def narrow(t, first, at, note):
    """the value that an instance, or a `defparam`, gives to a parameter wider than it is: for the standard it is worked out as wide as the parameter, Verilator works it out by itself"""
    found = [(x, v) for x, v in at_parameters(first, False, standing(t, first)) if any(y["type"] in GROWS | FILLED or y.get("name") == "'1" for y in walk(x))]; seen = set()
    if not found: return
    cuts(t); _, kind, _ = kinds(t, at); worth = at["worth"]

    def own(n):
        """(width, sign) as Verilator works it out: there '0 and '1 have one bit"""
        if n["type"] == "CONST" and n.get("name") in FILL: return 1, False
        if n["type"] in ("NEGATE", "NOT", *SHIFTS): return own(n["lhsp"][0])
        if n["type"] in ("COND", "ADD", "SUB", "MUL", "DIV", "MODDIV", "AND", "OR", "XOR"):
            (a, s), (b, z) = (own(n[k][0]) for k in (("thenp", "elsep") if n["type"] == "COND" else ("lhsp", "rhsp"))); return None if None in (a, b) else max(a, b), False if False in (s, z) else None if None in (s, z) else True
        return kind(n)

    def filled(n):
        """'0 or '1 as they are: they fill whatever they go to"""
        return n["type"] == "CONST" and n.get("name") in FILL or n["type"] == "COND" and all(filled(n[k][0]) for k in ("thenp", "elsep"))

    def loses(n):
        """something in it has other bits on the left if there is more room"""
        return any(y["type"] in GROWS or y.get("name") == "'1" or y["type"] in FILLED and own(y["lhsp"][0])[1] is not False for y in walk(n))

    def look(x, w):
        if (id(x), w) in seen: return   # the copies of a module have the same types
        seen.add((id(x), w)); z, s = own(x)
        if filled(x) or not loses(x): return
        if z is None and not real(x): note(NARROW, x); return
        if z is None or z >= w or x["type"] not in GROWS | FILLED | {"SHIFTRS", "AND", "OR", "XOR", "COND"}: return
        a, b = (worth(x, y, s) for y in (z, w))
        if None in (a, b) or (a - (1 << z) if s and a >> z - 1 else a) & ones(w) != b: note(NARROW, x)
    for x, v in found:
        for d in declared(t, v): elements(t, x, t.wide.at[d], lambda y, d: look(y, s.width) if (s := t.wide.shape(d["addr"])) and not s.dims else None)


def elements(t, n, d, each):
    """each(value, type) for n, which goes to something of type d, or for what is inside of it, if it is a list"""
    d = t.wide.struct(d)
    if n["type"] != "PATTERN": return each(n, d)
    inside = members(t, d)
    for k, i in enumerate(n.get("itemsp", [])):
        key = (i.get("keyp") or [{}])[0].get("text"); mine = [e for e, x in zip(inside, d.get("membersp", [])) if x.get("name") == key] or (inside[k:k + 1] if len(inside) > 1 and not i.get("isDefault") and not i.get("keyp") else inside)
        for y in i.get("lhssp", []):
            for e in mine: elements(t, y, e, each)


def members(t, d):
    """the types of what something of type d is made of"""
    d = t.wide.struct(d); return [t.wide.struct(t.wide.at.get(x.get("refDTypep") or x.get("dtypep"), {})) for x in (d.get("membersp", []) if d.get("type") in ("STRUCTDTYPE", "UNIONDTYPE") else [d] if d.get("type") in ("PACKARRAYDTYPE", "UNPACKARRAYDTYPE") else [])]


def streamed(t, first, at, note):
    """bits turned round (`{<<{x}}`) given to something wider: Verilator puts them on the left, as the standard says, only in a plain assignment"""
    text = "bits turned round (`{<<{x}}`, `{>>{x}}`) given to a wider port, argument, parameter or element of a list: for the standard they go on the left, with zeros on the right, Verilator and this circuit put them on the right"
    cast = {x["loc"] for n in first if n["type"].startswith("CAST") for x in inner_of(n) if x["type"] in STREAMS}; todo = [(t.wide.root, None)]; _, kind, _ = kinds(t, at)
    while todo:
        n, above = todo.pop()
        if n["type"] in ("EXTEND", "EXTENDS") and n["lhsp"][0]["type"] in STREAMS and n["lhsp"][0]["loc"] not in cast and not (above["type"] == "SHIFTL" and above["loc"] == n["loc"]): note(text, n)
        if n["type"] == "PIN" and n.get("exprp") and n["exprp"][0]["type"] in STREAMS and (v := t.wide.shape(t.wide.at.get(n.get("modVarp"), {}).get("dtypep"))) and v.width > (width(t.wide, n["exprp"][0]) or v.width): note("an output of a module given to bits turned round (`.o({<<{y}})`) that are less than those of the port: for the standard they take the first bits of the port, those on the left, for Verilator and here the last ones", n)
        todo += [(x, n) for v in n.values() if isinstance(v, list) for x in v if isinstance(x, dict) and "type" in x]
    for x, v in at_parameters(first):
        for y in [x] if x["type"] in STREAMS else [x["thenp"][0], x["elsep"][0]] if x["type"] == "COND" else ():
            wide = {s.width for d in declared(t, v) if (s := t.wide.shape(d))}
            if y["type"] in STREAMS and (kind(y)[0] is None or any(w > kind(y)[0] for w in wide)): note(text, y)


def at_parameters(first, own=True, some=None):
    """[(expression, its parameter)]: the value that a parameter has where it is declared, those that an instance gives it, and those of a `defparam`. own: also the first ones. some: the places of the instances that count, None for all"""
    modules = {x["addr"]: x for x in first if x["type"] in ("MODULE", "IFACE")}; params = {k: [x for x in walk(m) if x["type"] == "VAR" and x.get("isGParam")] for k, m in modules.items()}
    cells, classes = {}, {}   # {name: the modules of the instances, or the parameters of the classes, that have it}
    for n in first:
        if n["type"] == "CELL": cells.setdefault(n.get("name"), set()).add(n.get("modp"))
        if n["type"] == "CLASS": classes.setdefault(n["name"], []).append([x for x in parts(n) if x["type"] == "VAR" and x.get("isGParam")])
    for n in first:
        if own and n["type"] == "VAR" and (n.get("isParam") or n.get("varType") in ("GPARAM", "LPARAM")): yield from ((x, n) for x in n.get("valuep", []))
        if n["type"] == "DEFPARAM":
            there = cells.get(n["pathp"][0].get("name"), set()) & params.keys() if n["pathp"][0]["type"] == "PARSEREF" else params   # the last ones: the instance is inside of another one
            yield from ((x, v) for x in n.get("rhsp", []) for m in there for v in params[m] if v["name"] == n["name"])
        if n["type"] in ("CLASSORPACKAGEREF", "REFDTYPE") and n.get("paramsp"):
            for given in classes.get(n["name"], ()): yield from ((x, v) for p in n["paramsp"] if (v := meant(p, given)) for x in p.get("exprp", []))
        if n["type"] == "CELL" and n.get("modp") in modules and (some is None or n["loc"] in some): yield from ((x, v) for p in n.get("paramsp", []) if (v := meant(p, params[n["modp"]])) for x in p.get("exprp", []))


RENAMED = "a name that a modport gives to an expression (`modport m (input .g(w))`), when the module that reads it, or the interface, has something of its own with that name: for the standard `p.g` is that expression, Verilator and this circuit take the other one"


def renamed(root, note):
    """V3LinkDot.cpp puts in the place of `p.g` the expression of the modport, and looks for its names, and for g itself, where it is read"""
    places = [m for m in root.get("modulesp", []) if m["type"] in ("MODULE", "IFACE")]; ports = {(i["name"], m["name"]): {x["name"]: x["exprp"][0] for x in walk(m) if x["type"] == "MODPORTVARREF" and x.get("exprp")} for i in places for m in walk(i) if m["type"] == "MODPORT"}
    ports = {k: x for k, v in ports.items() if (x := {n for n, e in v.items() if e["type"] != "VARREF" or e["name"] != n})}; new = set().union(*ports.values()) if ports else ()
    if not new: return
    own = {m["name"]: {x["name"] for x in parts(m) if x["type"] in ("VAR", "CELL")} for m in places}
    for m in places:
        for x in walk(m):
            if x["type"] == "VARXREF" and x["name"] in new and any(x["name"] in names and (x["name"] in own[m["name"]] or x["name"] in own[i]) for (i, _), names in ports.items()): note(RENAMED, x)


def standing(t, first):
    """the places of the instances that are in the circuit: not those of a branch of a `generate` that is never taken, as the last step of a module that has itself inside. Verilator may have put what is inside of an instance in the
    place of it, and then the wires on its ports are left"""
    cells = {n["loc"]: n for n in first if n["type"] == "CELL"}; doubtful = {x["loc"] for n in first if n["type"] in ("GENIF", "GENCASE") for x in walk(n) if x["type"] == "CELL" and x.get("pinsp")} if cells else ()
    if doubtful: cuts(t); left = {x.get("loc") for x in t.wide.at.values()}
    return {k for k, n in cells.items() if k not in doubtful or any(x.get("loc") in left for x in (n, *(y for p in n["pinsp"] for y in walk(p))))}


def at_calls(every, at):
    """[(expression, its variable)]: what is given to the ports of the instances and to the arguments of the functions and of the tasks, and what a function gives back"""
    for n in every:
        if n["type"] == "PIN" and n.get("modVarp") in at: yield from ((x, at[n["modVarp"]]) for x in n.get("exprp", []))
        if n["type"].startswith("ASSIGN") and n["lhsp"][0].get("varp") in at: yield n["rhsp"][0], at[n["lhsp"][0]["varp"]]   # also `return x`: by now it is an assignment to the variable of the function
        if n["type"] in ("FUNCREF", "TASKREF") and n.get("taskp") in at:
            ports = [x for x in at[n["taskp"]].get("stmtsp", []) if x["type"] == "VAR" and x.get("direction") not in (None, "NONE")]
            for k, a in enumerate(n.get("argsp", [])):
                v = next((p for p in ports if p["name"] == a.get("name")), ports[k] if k < len(ports) else None); yield from ((x, v) for x in a.get("exprp", []) if v)


def meant(p, given):
    """the parameter, one of these, that an instance gives a value to with p: by its name or by its position"""
    m = re.fullmatch(r"__paramNumber(\d+)", p["name"]); return (given[int(m[1]) - 1] if int(m[1]) <= len(given) else None) if m else next((x for x in given if x["name"] == p["name"]), None)


def declared(t, v):
    """the types, in the tree of the pass `width`, of the variables declared where v is"""
    def looks(d):
        """the same for two types that are written in the same way"""
        d = t.wide.struct(d); kind = d.get("type")
        return tuple(map(d.get, ("type", "keyword", "range", "signed"))) if kind == "BASICDTYPE" else (kind, d.get("declRange"), d.get("signed"), looks(t.wide.at.get(d.get("refDTypep"), {}))) if kind in ("PACKARRAYDTYPE", "UNPACKARRAYDTYPE") else (kind, d.get("loc"), w.width) if kind in ("STRUCTDTYPE", "UNIONDTYPE") and (w := t.wide.shape(d["addr"])) else d.get("addr")
    if t.places is None:
        t.places = {}
        for x in walk(t.wide.root):
            if x["type"] == "VAR" and x.get("dtypep"):   # one for all those that are alike: each copy of a module has its own
                t.places.setdefault(x["loc"], {}).setdefault(looks(t.wide.at.get(x["dtypep"], {})), x["dtypep"])
        t.places = {k: set(v.values()) for k, v in t.places.items()}
    return t.places.get(v["loc"], set())


def elses(text):
    """where, in this text, an assertion without an action (`assert (c);`) has an `else` after it"""
    for m in ASSERTS.finditer(text):
        k, deep = m.end(), 1
        while deep and k < len(text): deep += (text[k] == "(") - (text[k] == ")"); k += 1
        if x := re.compile(r"\s*;\s*else\b").match(text, k): yield x.end()


def named(n): return {x["name"].split(".")[-1] for x in walk(n) if x["type"] in ("VARREF", "VARXREF")}


COMPARES = {"EQ": operator.eq, "NEQ": operator.ne, "LT": operator.lt, "LTE": operator.le, "GT": operator.gt, "GTE": operator.ge, "EQCASE": operator.eq, "NEQCASE": operator.ne}
MADE = {"ADD", "SUB", "MUL", "DIV", "MODDIV", "AND", "OR", "XOR", "NOT", "NEGATE", "SHIFTL", "SHIFTR", "SHIFTRS", "POW", "COND"}
FILL = {"'0", "'1"}
WHOLE = {"CLOG2", "ATTROF", "COUNTONES", "COUNTBITS", "RTOIS", "RTOIROUNDS"}   # they give an `int`


def kinds(t, at):
    """(types, kind, value): the types that the variables have, {place of the declaration: {((width, dimensions), sign)}}, and two functions that say what an expression of the source is by itself, before Verilator changes it for what is
    around it. at: the nodes of its tree by address"""
    if "kinds" in at: return at["kinds"]
    types, others, numbers, functions, items, kept, tables = {}, {}, {}, {}, {}, {}, {}; literal_ = lambda x: number(x) if x["type"] == "CONST" else None   # noqa: E731
    for x in walk(t.wide.root):
        if x["type"] == "VAR" and x.get("isParam"): numbers.setdefault(x["loc"], set()).add(literal_(x["valuep"][0]) if x.get("valuep") else None); tables.setdefault(x["loc"], []).append(x)
        if x["type"] == "FUNC" and x.get("fvarp") and x["fvarp"][0].get("dtypep"): functions.setdefault(x["name"], set()).add(x["fvarp"][0]["dtypep"])
        if x["type"] == "ENUMDTYPE":
            for i in x.get("itemsp", []): mine = t.wide.struct(x), literal_(i["valuep"][0]) if i.get("valuep") else None; items[i["name"]] = mine if items.get(i["name"], mine) == mine else None
        if x.get("dtypep") and x["type"] == "VAR": types.setdefault(x["loc"], set()).add((s and (s.width, *s.dims), bool(t.wide.struct(t.wide.at.get(x["dtypep"], {})).get("signed")))) if (s := t.wide.shape(x["dtypep"])) else None
        elif x.get("dtypep") and x["type"] not in ("EXTEND", "EXTENDS", "CONST") and not x["type"].endswith("DTYPE"): others.setdefault(x["loc"], set()).add(((s.width, *s.dims), bool(t.wide.struct(t.wide.at.get(x["dtypep"], {})).get("signed")))) if (s := t.wide.shape(x["dtypep"])) else None

    turned, forced = {}, {}   # {address of a `for` outside of a process: what its variable is worth now}; {id of an expression: what it is taken for}, while `matters` looks at what comes out of it
    here = {}   # {place: the variable declared there in one copy of its module}, while `copies` looks at that one only
    twins_ = None   # {variable of this tree: the same one after the pass `width`}
    alone_there = collections.Counter(x["loc"] for x in walk(t.wide.root) if x["type"] == "VAR" and "loc" in x)   # how many copies of a variable there are

    def copies(ns, act):
        """as `each_copy`, and in each of them once for every round of the `for` outside of a process that these expressions are in, as long as they are not too many"""
        nonlocal kept
        found, seen, rounds_ = [], set(), 0

        def gather(n):
            for z in walk(n):
                v = at.get(z.get("varp"), {}) if z["type"] in ("VARREF", "VARXREF") else {}; loop = z.get("loop")
                if v.get("isParam") and v["addr"] not in seen: seen.add(v["addr"]); [gather(x) for x in v.get("valuep", [])]
                if loop and loop not in seen: seen.add(loop); [gather(x) for x in header(at[loop])]; found.append(loop)   # after those that it is made from

        def header(n): return [*(x["rhsp"][0] for x in n.get("initsp", []) if x.get("rhsp")), *n.get("condp", []), *(x["rhsp"][0] for x in n.get("incsp", []) if x.get("rhsp"))]

        def turn(k):
            nonlocal kept, rounds_
            if k == len(found): return [act()]
            loop, out = found[k], []; first, go, then = h if len(h := header(at[loop])) == 3 else (None,) * 3; x = value(first) if first else None
            while x is not None and rounds_ < ROUNDS_TRIED:
                rounds_ += 1; turned[loop] = x; kept = {}; on = value(go)
                if on == 0: break
                if on is None: x = None; break
                out += turn(k + 1); turned[loop] = x; kept = {}; x = value(then)
            turned.pop(loop, None); kept = {}; return out if x is not None else out + turn(k + 1)
        for n in ns: gather(n)
        if not found: return each_copy(ns, act)
        before = kept
        try: return [y for x in each_copy([*ns, *(x for loop in found for x in header(at[loop]))], lambda: turn(0)) for y in x]
        finally: kept = before

    def matters(root, n):
        """what comes out of the expression root cannot be known without n"""
        nonlocal kept
        before = kept; forced[id(n)] = None; kept = {}; x = value(root); del forced[id(n)]; kept = before; return x is None   # two values that give the same are not enough: `P[9:4] == 3` is an x for the standard

    def each_copy(ns, act):
        """[act()] for each copy of the module that these expressions are in, with the types and the values that their variables have there; once, with what is known of all of them together, where there is only one"""
        nonlocal kept, twins_
        if "root" in at:   # in this tree every copy of a module is already a module of its own, with the name that it has also after the pass `width`: only the variables of its own copy count
            if twins_ is None:
                made = lambda r: ((m["name"], x) for m in r.get("modulesp", []) for x in walk(m) if x["type"] == "VAR" and "loc" in x); after, twins_, mine = {}, {}, {}   # noqa: E731
                for m, x in made(t.wide.root): after.setdefault((m, x["loc"]), []).append(x)
                for m, x in made(at["root"]): mine.setdefault((m, x["loc"]), []).append(x)
                for k, xs in mine.items():
                    if len(xs) == len(after.get(k, ())): twins_.update((x["addr"], w) for x, w in zip(xs, after[k]))
            own, todo = {}, list(ns)
            while todo:
                for z in walk(todo.pop()):
                    if z["type"] in ("VARREF", "VARXREF") and (v := at.get(z.get("varp"), {})).get("loc") and v["addr"] not in own: own[v["addr"]] = v; todo += v.get("valuep", []) if v.get("isParam") else []
            if own.keys() <= twins_.keys() and len({v["loc"] for v in own.values()}) == len(own):
                if all(alone_there.get(v["loc"], 0) <= 1 for v in own.values()): return [act()]
                before = kept; here.clear(); here.update({v["loc"]: twins_[k] for k, v in own.items()}); kept = {}
                try: return [act()]
                finally: here.clear(); kept = before
        if t.copies is None:
            t.copies = []
            for m in t.wide.root.get("modulesp", []):
                t.copies.append({None: set()})   # None: every place that is still in it: what is in a branch of a `generate` that this copy does not have is not there
                for x in walk(m):
                    t.copies[-1][None].add(x.get("loc"))
                    if x["type"] == "VAR": t.copies[-1].setdefault(x["loc"], []).append(x)
        places, todo, seen = set(), list(ns), set()
        while todo:
            y = todo.pop()
            for z in walk(y):
                if z["type"] in ("VARREF", "VARXREF") and (v := at.get(z.get("varp"), {})).get("loc") and v["loc"] not in places: places.add(v["loc"]); todo += v.get("valuep", []) if v.get("isParam") else []
        own = {x["loc"] for n in ns for x in walk(n) if "loc" in x}; live = [m for m in t.copies if m[None] & own] or t.copies; found = [{k: m[k] for k in places if k in m} for m in live]; found = [m for m in found if m]
        if all(sum(k in m and len(m[k]) for m in found) <= 1 for k in places): return [act()]
        out, before = [], kept
        for m in found:
            many = max(map(len, m.values()))   # more than one: it is declared in a `generate`
            for i in range(many):
                here.clear(); here.update({k: x[i if len(x) == many else 0] for k, x in m.items() if len(x) in (1, many)}); kept = {}
                try: out.append(act())
                finally: here.clear(); kept = before
        return out

    def kind(n):
        """(width, sign) that n has by itself, None for what is not known"""
        op = n["type"]; two = lambda *ks: [kind(n[k][0]) for k in ks]   # noqa: E731
        if op == "CONST": m = re.match(r"\??(\d+)['?](s?)", n.get("name", "")); return (int(m[1]), bool(m[2])) if m else (None, False)
        if op == "VARREF" and at.get(n.get("varp"), {}).get("varType") == "GENVAR": return 32, True
        if op in ("ADD", "SUB", "MUL", "MULS", "DIV", "DIVS", "MODDIV", "MODDIVS", "AND", "OR", "XOR", "COND"):
            (a, s), (b, z) = two("thenp", "elsep") if op == "COND" else two("lhsp", "rhsp"); return None if None in (a, b) else max(a, b), False if False in (s, z) else None if None in (s, z) else True
        if op in ("NEGATE", "NOT", "POW", *SHIFTS): return kind(n["lhsp"][0])
        if op == "CONCAT" and None not in (w := [x for x, _ in two("lhsp", "rhsp")]): return sum(w), False
        if op in ("STREAML", "STREAMR"): return kind(n["lhsp"][0])[0], False
        if op in STILL and n.get("lhsp"): return kind(n["lhsp"][0])[0], op == "SIGNED"
        if op in COMPARED | {"EQCASE", "NEQCASE", "EQWILD", "NEQWILD", "INSIDE"} or op.startswith(("LOG", "RED")): return 1, False
        if op not in ("VARREF", "VARXREF") and (d := typed(n)[0]) is not None: return d if isinstance(d, tuple) else (s.width, bool(d.get("signed"))) if (s := t.wide.shape(d["addr"])) and not s.dims else (None, None)
        v = n.get("varp") if op != "FUNCREF" else (at.get(n.get("taskp"), {}).get("fvarp") or [{}])[0].get("addr")
        if op in ("VARREF", "VARXREF") and (x := here.get(at.get(v, {}).get("loc"))): return ((z.width, bool(t.wide.struct(t.wide.at.get(x["dtypep"], {})).get("signed"))) if (z := t.wide.shape(x["dtypep"])) and not z.dims else (None, None))
        found = types.get(at.get(v, {}).get("loc"), set()) if op in ("VARREF", "VARXREF") or v else others.get(n["loc"], set()) if op.startswith("SEL") or op in ("CONCAT", "REPLICATE", "FUNCREF", "MEMBERSEL", "STRUCTSEL", "DOT") else ()
        found = {(w[0], s and (op != "SELEXTRACT")) for w, s in found if len(w) == 1} if op != "SELBIT" else {(w[0], s) for w, s in found}
        return next(iter(found)) if len(found) == 1 else (None, None)

    def typed(n, inside=None):
        """(its type, as a node of the tree of the pass `width` or as (width, sign), its bits as a number), None for what is not known: also for what is read from a parameter that is a struct or an array, for the
        values of an `enum`, the functions and the casts. inside: what the field n is taken from"""
        op = n["type"]; parts = [x for v in n.values() if isinstance(v, list) for x in v if isinstance(x, dict) and "type" in x]; nobody = None, None
        if op in ("VARREF", "VARXREF"):
            v = at.get(n.get("varp"), {}); x = here.get(v.get("loc")); mine = [t.wide.at[x["dtypep"]]] if x else [t.wide.at[x] for x in declared(t, v)] if v.get("loc") else []; worth = {literal_(x["valuep"][0]) if x.get("isParam") and x.get("valuep") else None} if x else numbers.get(v.get("loc"), {None}); return (t.wide.struct(mine[0]), next(iter(worth)) if len(worth) == 1 else None) if len(mine) == 1 else nobody
        if op in ("PARSEREF", "ENUMITEMREF"): return items.get(n["name"]) or nobody
        if op == "FUNCREF": return (t.wide.struct(t.wide.at[next(iter(x))]), None) if len(x := functions.get(n["name"], ())) == 1 else nobody
        if op in ("DOT", "MEMBERSEL", "STRUCTSEL", "FIELD"):
            if op == "DOT": return typed(parts[1], typed(parts[0])) if len(parts) == 2 else nobody
            (d, x), low = inside or (typed(parts[0]) if parts else nobody), 0
            for m in d.get("membersp", [])[::-1] if isinstance(d, dict) and d.get("packed") else ():
                e = t.wide.struct(t.wide.at.get(m.get("dtypep") or m.get("refDTypep"), {})); w = t.wide.shape(e.get("addr"))
                if w is None: return nobody
                if m["name"] == n["name"]: return e, None if x is None else x >> low & ones(w.width)
                low += w.width if d["type"] == "STRUCTDTYPE" else 0
            return nobody
        if op.startswith("SEL") and len(parts) > 1:
            (d, x), k = typed(parts[0], inside), [value(y) for y in parts[1:]]
            if not isinstance(d, dict) or op != "SELBIT" and (None in k or len(k) < 2): return nobody
            array = d["type"] in ("PACKARRAYDTYPE", "UNPACKARRAYDTYPE"); e = t.wide.struct(t.wide.at.get(d["refDTypep"], {})) if array else None; one = t.wide.shape(e["addr"]) if array else None; size = one.width if one and not one.dims else 1
            if array and one is None or not array and d["type"] not in ("BASICDTYPE", "STRUCTDTYPE", "UNIONDTYPE"): return nobody
            ends = [int(y) for y in (d["declRange"][1:-1] if array else d.get("range") or f"{(t.wide.shape(d['addr']) or Shape(1)).width - 1}:0").split(":")]; count = 1 if op == "SELBIT" else k[1] if op in ("SELPLUS", "SELMINUS") else abs(k[0] - k[1]) + 1
            first = None if None in k else min(k) if op == "SELEXTRACT" else k[0] - (count - 1) * (op == "SELMINUS"); down = ends[0] >= ends[1]
            if x is not None: x = None if first is None or not min(ends) <= first <= first + count - 1 <= max(ends) or d["type"] == "UNPACKARRAYDTYPE" else x >> size * (first - ends[1] if down else ends[1] - first - count + 1) & ones(size * count)
            return (e if array and op == "SELBIT" else (size * count, False)), x
        if op in ("CASTPARSE", "CAST", "CASTSIZE") and len(parts) == 2:
            x, to = parts; w, s = kind(x); x = value(x)
            if (n_ := value(to)) is not None: d = (n_, s) if s is not None else None
            else: ends, sign = written(to); d = None if ends is None else (abs(ends[0] - ends[1]) + 1, sign)
            return d, None if None in (d, x) else x & ones(d[0])
        if op == "REPLICATE" and len(parts) == 2: (w, _), k = kind(parts[0]), value(parts[1]); x = value(parts[0]) if w and k and k <= 4096 else None; return ((w * k, False), None if x is None else sum((x & ones(w)) << w * y for y in range(k))) if w and k else nobody
        if op == "CONCAT" and len(parts) == 2 and None not in (w := [kind(y)[0] for y in parts]) and None not in (x := [value(y) for y in parts]): return (sum(w), False), (x[0] & ones(w[0])) << w[1] | x[1] & ones(w[1])
        if op in WHOLE: return (32, True), None
        return nobody

    def value(n):
        """what n is worth, if it is a number, with its sign"""
        if id(n) in forced: return forced[id(n)]
        if n.get("loop") in turned: return turned[n["loop"]]
        if id(n) not in kept: kept[id(n)] = None; kept[id(n)] = value_(n)   # None: a parameter that is worked out from itself
        return kept[id(n)]

    def value_(n):
        if n["type"] == "CONST": w, s = kind(n); x = literal(n); return None if x is None else x - (1 << w) if s and w and x >> w - 1 else x
        if n["type"] == "NEGATE" and (x := value(n["lhsp"][0])) is not None: return -x
        if n["type"] in STILL and n.get("lhsp") and (w := kind(n)[0]): x = value(n["lhsp"][0]); return None if x is None else (x & ones(w)) - ((x >> w - 1 & 1) << w if n["type"] == "SIGNED" else 0)
        if n["type"] in MADE and None not in (k := kind(n)): x = worth(n, *k); return None if x is None else x - (x >> k[0] - 1 << k[0]) if k[1] else x   # with the bits that it has by itself
        if n["type"] in ("VARREF", "VARXREF") and (v := at.get(n.get("varp"), {})).get("varType") == "LPARAM" and v.get("valuep") and v["valuep"][0]["type"] != "PATTERN":
            x = value(v["valuep"][0]); w, s = kind(n); return x if None in (x, w) else (x & ones(w)) - ((x >> w - 1 & 1) << w if s else 0)   # what is left of it in its type
        if n["type"] == "CLOG2": x = value(n["lhsp"][0]); z = kind(n["lhsp"][0])[0]; return None if x is None else max((x & ones(z) if z else x) - 1, 0).bit_length()   # it reads a number less than 0 as a large one
        if n["type"] == "ATTROF" and n.get("fromp") and not n.get("dimp"): return asked(n["attrType"], n["fromp"][0])
        if n["type"] in COMPARES:
            (a, p), (b, q) = kind(n["lhsp"][0]), kind(n["rhsp"][0])
            if None in (a, b, p, q): return None
            w, s = max(a, b), p and q; a, b = worth(n["lhsp"][0], w, s), worth(n["rhsp"][0], w, s); return None if None in (a, b) else int(COMPARES[n["type"]](*((x - (x >> w - 1 << w) if s else x) for x in (a, b))))
        if n["type"] == "LOGNOT": x = value(n["lhsp"][0]); return None if x is None else int(not x)
        if n["type"] in ("LOGAND", "LOGOR"): a, b = value(n["lhsp"][0]), value(n["rhsp"][0]); stop = n["type"] == "LOGOR"; return int(stop) if any(x is not None and bool(x) == stop for x in (a, b)) else None if None in (a, b) else int(not stop)
        if n["type"] in ("REDAND", "REDOR", "REDXOR", "REDXNOR"): w = kind(n["lhsp"][0])[0]; x = value(n["lhsp"][0]); return None if None in (w, x) else {"REDAND": int(x & ones(w) == ones(w)), "REDOR": int(x & ones(w) != 0), "REDXOR": (x & ones(w)).bit_count() & 1, "REDXNOR": ~(x & ones(w)).bit_count() & 1}[n["type"]]
        if n["type"] == "SELBIT" and n["fromp"][0]["type"] == "VARREF" and (v := at.get(n["fromp"][0].get("varp"), {})).get("isParam") and len(x := [here[v["loc"]]] if v["loc"] in here else tables.get(v["loc"], ())) == 1: return element(x[0], value(n["bitp"][0]))
        d, x = typed(n); w, s = kind(n) if x is not None else (None, None); return None if None in (x, w) else (x & ones(w)) - ((x >> w - 1 & 1) << w if s else 0)

    def written(to):
        """((first bit, last bit), sign) of a type that is written in the source, as in a cast; (None, None) if it is not one of the simple ones"""
        if to["type"] in ("PARSEREF", "REFDTYPE"): to = at.get(to.get("typedefp")) or at.get(f"typedef {to.get('name')}") or {"type": ""}; to = next((y for y in walk(to) if y["type"] == "BASICDTYPE"), {}) if not any(y["type"] in ("STRUCTDTYPE", "UNIONDTYPE", "PACKARRAYDTYPE", "UNPACKARRAYDTYPE") for y in walk(to)) else {}
        ends = [value(y) for y in (to.get("rangep") or [{}])[0].get("leftp", []) + (to.get("rangep") or [{}])[0].get("rightp", [])] or [int(y) for y in to.get("range", "").split(":") if y] or [0, 0]
        return (tuple(ends), bool(to.get("signed"))) if to.get("type") == "BASICDTYPE" and len(ends) == 2 and None not in ends else (None, None)

    def asked(what, n):
        """what `$bits(n)`, `$left(n)` and the like are worth, for the types whose ends are known"""
        d = typed(n)[0]; s = t.wide.shape(d.get("addr")) if isinstance(d, dict) else None
        if d is None and n["type"] in ("REFDTYPE", "BASICDTYPE", "PARSEREF") and (ends := written(n)[0]): a, b = ends; whole = abs(a - b) + 1
        elif isinstance(d, tuple): a, b, whole = d[0] - 1, 0, d[0]
        elif s: a, b = map(int, r.split(":")) if ":" in (r := (d.get("declRange") or d.get("range") or f"{s.width - 1}:0").strip("[]")) else (0, 0); whole = s.width * s.words()
        else: return None
        return {"DIM_BITS": whole, "DIM_LEFT": a, "DIM_RIGHT": b, "DIM_HIGH": max(a, b), "DIM_LOW": min(a, b), "DIM_SIZE": abs(a - b) + 1, "DIM_INCREMENT": 1 if a >= b else -1}.get(what)

    def element(v, k):
        """element k of a table that never changes"""
        d = t.wide.struct(t.wide.at.get(v["dtypep"], {})); x = (v.get("valuep") or [{}])[0]
        if k is None or d.get("type") != "UNPACKARRAYDTYPE" or x.get("type") not in ("CONSARRAY", "INITARRAY"): return None
        k -= min(map(int, d["declRange"][1:-1].split(":"))); x = {i.get("index", 0): i["valuep"][0] for i in x.get("itemsp", x.get("initsp", []))}.get(k, (x.get("defaultp") or [None])[0]) if 0 <= k < t.wide.shape(d["addr"]).dims[0] else None
        return value(x) if x and x["type"] == "CONST" else None

    def worth(n, w, s):
        if (id(n), w, s) not in kept: kept[id(n), w, s] = worth_(n, w, s)
        return kept[id(n), w, s]

    def worth_(n, w, s):
        """what n is worth if it is worked out with w bits, with a sign or without (None: nobody knows here): the leaves are as they are, but if there is no sign in all of it they have none"""
        op = n["type"]; sub = lambda k: worth(n[k][0], w, s); turn = lambda x: x - (x >> w - 1 << w) if s else x   # noqa: E731
        if s is None: return None
        if op == "CONST" and n.get("name") in FILL: return ones(w) * int(n["name"][1])
        if op == "COND": c = value(n["condp"][0]); a, b = (None if c is not None and bool(c) != k else sub(x) for k, x in ((True, "thenp"), (False, "elsep"))); return a if a == b or c else b if c is not None else None
        if op in ("NEGATE", "NOT"): x = sub("lhsp"); return None if x is None else (-x if op == "NEGATE" else ~x) & ones(w)
        if op in ("ADD", "SUB", "MUL", "AND", "OR", "XOR", "DIV", "MODDIV"):
            a, b = sub("lhsp"), sub("rhsp")
            if None in (a, b) or op in ("DIV", "MODDIV") and not b: return None
            if op in ("DIV", "MODDIV"): a, b = turn(a), turn(b); q = abs(a) // abs(b) * (-1 if (a < 0) != (b < 0) else 1); return (q if op == "DIV" else a - q * b) & ones(w)
            return {"ADD": a + b, "SUB": a - b, "MUL": a * b, "AND": a & b, "OR": a | b, "XOR": a ^ b}[op] & ones(w)
        if op in ("SHIFTL", "SHIFTR", "SHIFTRS", "POW"):
            a, b = sub("lhsp"), value(n["rhsp"][0]); b = b if b is None or op == "POW" or b >= 0 else None
            if None in (a, b) or not 0 <= b <= 4096: return None
            return (a << b if op == "SHIFTL" else a >> b if op == "SHIFTR" else turn(a) >> b if op == "SHIFTRS" else pow(a, b, 1 << w)) & ones(w)
        z, _ = kind(n); x = value(n) if z is not None or op == "CONST" else None; return None if x is None else x & ones(w) if s or z is None else x & ones(z) & ones(w)

    def held(n):
        """the expression that a parameter is given, in this copy of its module: the one of an instance is only in the tree of the pass `width`"""
        v = at.get(n.get("varp"), {})
        if v.get("varType") == "GPARAM": x = [here[v["loc"]]] if v["loc"] in here else tables.get(v["loc"], ()); return (x[0].get("valuep") or [None])[0] if len(x) == 1 else None
        return (v.get("valuep") or [None])[0] if v.get("isParam") else None

    def four(n, w, s):
        """as `worth`, with the digits x that the standard puts there: (the bits that are 1, those that are x), or None if nobody knows here. An x is a digit x or z of a number, or a bit that is not there"""
        if (key := ("four", id(n), w, s)) not in kept: mine = kept; found = work_out(n, w, s); mine[key] = found; return found
        return kept[key]

    def work_out(n, w, s):
        """what `four` is asked for"""
        op = n["type"]; sub = lambda k, w=w, s=s: four(n[k][0], w, s) if isinstance(n.get(k), list) and n[k] else None   # noqa: E731

        def fit(x, z, signed_):
            """from its own z bits to w"""
            if x is None or z is None or signed_ is None: return None
            a, b = (y & ones(z) for y in x); wide = ones(w) & ~ones(z) if s and signed_ else 0
            return a & ones(w) | (wide if a >> z - 1 & 1 else 0), b & ones(w) | (wide if b >> z - 1 & 1 else 0)
        z, own = kind(n)
        if op == "CONST":
            if n["name"] in ("'x", "'z"): return 0, ones(w)
            if digits := re.fullmatch(r"\??(\d+)'\??s?b([01xz]*[xz][01xz]*)", n["name"]): return fit((sum((c == "1") << k for k, c in enumerate(reversed(digits[2]))), sum((c in "xz") << k for k, c in enumerate(reversed(digits[2])))), int(digits[1]), own)
        if op in ("VARREF", "VARXREF") and (x := held(n)) and x["type"] not in ("PATTERN", "INITARRAY", "CONSARRAY") and id(n) not in forced and z:
            k, own_ = kind(x); k, own_ = (z, own) if x["type"] == "CONST" and x["name"] in ("'x", "'z", *FILL) else (k, own_)
            return fit(four(x, max(k, z), own_), z, own) if k and own_ is not None else None
        if op in SELECTS and n["fromp"][0]["type"] == "VARREF":
            ends = [value(n[k][0]) if n.get(k) else 1 for k in (("leftp", "rightp") if op == "SELEXTRACT" else ("bitp", "widthp") if op != "SELBIT" else ("bitp",))]; d = typed(n["fromp"][0])[0]
            if None in ends or not isinstance(d, dict) or d.get("type") != "BASICDTYPE": return None
            a, b = [*ends, 1][:2]; first, last = (min(a, b), max(a, b)) if op == "SELEXTRACT" else (a - b + 1, a) if op == "SELMINUS" else (a, a + b - 1); all_, _ = kind(n["fromp"][0])
            if all_ is None or not (r := [*map(int, d["range"].split(":"))] if d.get("range") else [all_ - 1, 0]) or last - first > 4096 or (x := four(n["fromp"][0], all_, False)) is None: return None
            at_ = [k - r[1] if r[0] >= r[1] else r[1] - k for k in (range(first, last + 1) if r[0] >= r[1] else range(last, first - 1, -1))]
            return fit((sum((x[0] >> k & 1) << j for j, k in enumerate(at_) if 0 <= k < all_), sum(((x[1] >> k & 1) if 0 <= k < all_ else 1) << j for j, k in enumerate(at_))), last - first + 1, False)
        if op == "CONCAT":
            each = [(kind(n[k][0])[0], k) for k in ("lhsp", "rhsp")]; a, b = (four(n[k][0], y, False) if y else None for y, k in each)
            return None if None in (a, b) else fit(tuple(x << each[1][0] | y for x, y in zip(a, b)), each[0][0] + each[1][0], False)
        if op == "REPLICATE":
            many, k = value(n["countp"][0]), kind(n["srcp"][0])[0]; a = four(n["srcp"][0], k, False) if k and many and 0 < many <= 4096 else None
            return None if a is None else fit(tuple(sum(x << j * k for j in range(many)) for x in a), many * k, False)
        if op in STILL: k = kind(n["lhsp"][0])[0]; return fit(four(n["lhsp"][0], k, kind(n["lhsp"][0])[1]), k, op == "SIGNED") if k else None
        if op == "COND":
            c, a, b = true4(n["condp"][0]), sub("thenp"), sub("elsep")
            return a if c is True else b if c is False else None if "?" in (c, *(("?",) if None in (a, b) else ())) else (a[0] & b[0], a[1] | b[1] | a[0] ^ b[0])
        if op in ("AND", "OR", "XOR", "NOT"):
            a, b = sub("lhsp"), sub("rhsp") if op != "NOT" else (ones(w), 0)
            if None in (a, b): return None
            x = a[1] | b[1]
            if op == "AND": return a[0] & b[0], x & (a[0] | a[1]) & (b[0] | b[1])
            if op == "OR": return a[0] | b[0], x & ~(a[0] | b[0])
            return (a[0] ^ b[0]) & ~x, x
        if op in ("ADD", "SUB", "MUL", "DIV", "MODDIV", "NEGATE", "POW") and any(x is not None and x[1] for x in (sub("lhsp"), sub("rhsp"))): return 0, ones(w)
        if op in ("SHIFTL", "SHIFTR") and (x := sub("lhsp")) and x[1]: k = value(n["rhsp"][0]); return None if k is None or not 0 <= k <= 4096 else tuple((y << k if op == "SHIFTL" else y >> k) & ones(w) for y in x)
        if op == "CLOG2" and (k := kind(n["lhsp"][0])[0]) and ((x := four(n["lhsp"][0], k, False)) is None or x[1]): return None if x is None else (0, ones(w))
        one = None   # the bit that comes out of it
        if op in COMPARES:
            (a, p), (b, q) = kind(n["lhsp"][0]), kind(n["rhsp"][0])
            if None in (p, q) or None in (a, b): return None
            x, y = (four(n[k][0], max(a, b), p and q) for k in ("lhsp", "rhsp"))
            if None in (x, y): return None
            if x[1] or y[1]: known_ = ~(x[1] | y[1]) & (x[0] ^ y[0]); one = (int(x == y) if op == "EQCASE" else int(x != y)) if op.endswith("CASE") else (int(op == "NEQ") if op in ("EQ", "NEQ") and known_ else "x")
        elif op in ("EQWILD", "NEQWILD", "INSIDE"):
            found = [alike(n["exprp" if op == "INSIDE" else "lhsp"][0], y) for y in n["itemsp" if op == "INSIDE" else "rhsp"]]; one = 1 if 1 in found else None if None in found else "x" if "x" in found else 0
            if one is None: return None
            if op == "NEQWILD" and one != "x": one = 1 - one
        elif op == "LOGNOT": c = true4(n["lhsp"][0]); one = c if c in ("x", "?") and c is not True else int(not c)
        elif op == "LOGIF": a, b = true4(n["lhsp"][0]), true4(n["rhsp"][0]); one = 1 if a is False or b is True else "?" if "?" in (a, b) else "x" if "x" in (a, b) else 0
        elif op == "LOGEQ": a, b = true4(n["lhsp"][0]), true4(n["rhsp"][0]); one = "?" if "?" in (a, b) else "x" if "x" in (a, b) else int(a is b)
        elif op in ("LOGAND", "LOGOR"): c = true4(n["lhsp"][0]), true4(n["rhsp"][0]); stop = op == "LOGOR"; one = int(stop) if any(x is stop for x in c) else "?" if "?" in c else "x" if "x" in c else int(not stop)
        elif op in ("REDAND", "REDOR", "REDXOR", "REDXNOR"):
            k, _ = kind(n["lhsp"][0]); x = four(n["lhsp"][0], k, False) if k else None
            if x is None: return None
            if x[1]: one = 0 if op == "REDAND" and x[0] | x[1] != ones(k) else 1 if op == "REDOR" and x[0] else "x"
        if one == "?": return None
        if one is not None: return (0, 1) if one == "x" else (one, 0)
        x = worth(n, w, s); return None if x is None else (x, 0)

    def alike(x, y):
        """`x ==? y`: the digits x and z of y are equal to anything. y may also be a range: 1, 0, "x", or None if nobody knows here"""
        if y["type"] == "INSIDERANGE":
            if any(z["type"] == "UNBOUNDED" for z in (y["lhsp"][0], y["rhsp"][0])): return None
            low, high, v = (value(z) for z in (y["lhsp"][0], y["rhsp"][0], x)); return None if None in (low, high, v) else int(low <= v <= high)
        (a, p), (b, q) = kind(x), kind(y)
        if None in (p, q) or not a or not b: return None
        c, d = (four(z, max(a, b), p and q) for z in (x, y))
        if None in (c, d): return None
        look_ = ones(max(a, b)) & ~d[1]; return 0 if (c[0] ^ d[0]) & look_ & ~c[1] else "x" if c[1] & look_ else 1

    def true4(n):
        """what an expression is as a condition, for the standard: True, False, "x" (that is taken as false) or "?" if nobody knows here"""
        w, s = kind(n)
        if n["type"] == "CONST" and w is None: w, s = 32, False
        x = four(n, w, s) if w and s is not None else None; return "?" if x is None else bool(x[0]) or ("x" if x[1] else False)
    at["worth"] = worth; at["true4"] = true4; at["held"] = held; at["typed"] = typed; at["numbers"] = numbers; at["copies"] = copies; at["matters"] = matters; known = at["kinds"] = types, kind, value; return known


ROUNDS_TRIED = 4096   # rounds of the `for` outside of a process that `copies` looks at one by one


WIDER = "`inside`, or `case ... inside`, with a sum and with values of different widths (`(p + 4'd1) inside {4'd0, 20}`): for the standard each value is compared by itself, and the sum with a small one loses the bits that do not fit, for Verilator and here it is always as wide as the largest one"


def apart(t, chosen, at, note):
    """`inside` and `case ... inside`: for the standard each value is compared by itself, with its own width and sign; Verilator works out one width and one sign for all of them. As they are in the source: later Verilator has
    already changed them"""
    types, kind, value = kinds(t, at); early_ = {id(x) for f in at.get("early", ()) for x in walk(f)}; seen_ = {}   # {place of an `inside`: do its >= and <= have a sign?}
    for n in walk(t.wide.root):
        if n["type"].removesuffix("S") in ("GTE", "LTE"): seen_.setdefault(n["loc"], set()).add(n["type"].endswith("S"))
    CUT = "`inside` with a range whose ends do not fit in the bits of the number that is compared (`x[2:0] inside {[4:8]}`): Verilator, and this circuit, cut them to those bits, for the standard they stay as they are"
    for n in chosen:
        x = n["exprp"][0]; w, s = kind(x); case = n["type"] == "CASE"; items = [c for i in n.get("itemsp", []) for c in (i.get("condsp", []) if case else [i])]; leaves = {kind(y) for y in walk(x) if y["type"] in ("VARREF", "VARXREF") and x["type"] in ("ADD", "SUB", "AND", "OR", "XOR", "COND", "MUL", "DIV", "MODDIV")}
        made = {"ADD", "SUB", "MUL", "DIV", "MODDIV", "NEGATE", "NOT", *SHIFTS}; plain = (len(leaves) < 2 and x["type"] not in made) or all(z is False for _, z in leaves) and bool(leaves) or s is False; top = w if s is False else (w or 0) - 1   # plain: a number that is made wider only as a whole; top: the bits that are not a sign
        ends = [[c["lhsp"][0], c["rhsp"][0]] if c["type"] == "INSIDERANGE" else [c] for c in items]; signs = {s, *(kind(y)[1] for e in ends for y in e)}; widths = {w, *(kind(y)[0] for e in ends for y in e)}

        arrays = lambda e: any(y["type"] in ("VARREF", "VARXREF") and any(len(d) > 1 for d, _ in types.get(at.get(y.get("varp"), {}).get("loc"), ())) for y in e)   # noqa: E731
        one = lambda y: next(iter(z)) if len(z := {d[0] for d, _ in types.get(at.get(y.get("varp"), {}).get("loc"), ()) if d}) == 1 else kind(y)[0]   # noqa: E731   an element, if it is an array
        sizes = [(e, [w, *(one(y) for y in e if y["type"] != "UNBOUNDED")]) for e in ends]; grown = lambda ys: any(z["type"] in GROWS for y in ys for z in walk(y))   # noqa: E731
        if any(grown([x, *e]) and (None in own or any(None in b or max(b) > max(own) for _, b in sizes)) for e, own in sizes) and len(sizes) > 1: note(WIDER, n)

        def easy(y): v = value(y); return y["type"] == "UNBOUNDED" and s is False or w is not None and v is not None and 0 <= v < 1 << top   # the same number with a sign and without
        for c, e in zip(items, ends):
            if arrays(e): continue   # the elements of an array
            if all(map(easy, e)) and (s is False or len({kind(y)[1] for y in e}) == 1 and len({kind(y)[0] for y in e}) == 1 and (value(e[0]) <= value(e[-1]) or {kind(e[0])[1]} == {s})) and (plain or {kind(y)[1] for y in e} == {s}): continue
            if len(e) == 2:
                if any(y["type"] != "UNBOUNDED" and (w is None or (v := value(y)) is not None and not -(1 << top if s is not False else 0) <= v < 1 << top or v is None and (kind(y)[0] or 99) > w) for y in e): note(CUT, n)
                same_sign = {kind(y)[1] for y in e if y["type"] != "UNBOUNDED" and not (s is False and easy(y))} | {s}
                if case and s is not False: note("a `case ... inside` on a number with a sign, with a range of values: for the standard they are compared with the sign if all of them have it, for Verilator and here always without, and a range that goes from less than 0 to more takes nothing", n)
                elif len(same_sign) > 1 or None in same_sign: note(MIXED, n)
                elif s is not False and (None in (v := [value(y) for y in e]) or (v[0] < 0) != (v[1] < 0)) and (seen_.get(c["loc"], {False}) != {True} or id(n) in early_): note(BELOW, n)
            elif case:
                k, z = kind(e[0]); low = (v := value(e[0])) is not None and v >= 0
                if len(signs) > 1 and (s is not False and (not plain or z is not False and (k != w or e[0]["type"] in made)) or s is False and z is not False and not low and (None in widths or k < max(widths))): note("a `case ... inside` where some of the numbers have a sign and some do not: for the standard each one is compared by itself, for Verilator and here all of them are made as wide as the largest one, and one without a sign takes it away from the others", n)
            else:
                k, z = kind(e[0]); most = None if None in widths else max(widths)
                if s is z is not None or plain and (s is not False and z is False and most == w or z is not False and s is False and most == k): continue
                if s is False and (v := value(e[0])) is not None and v >= 0: continue
                note(MIXED, n)


def shared(t, note):
    """$past, $rose, $fell, $stable, $changed: Verilator keeps only one history for the same expression, and it looks at the names, not at the variables: those of the rounds of a `generate` have the same"""
    def text(n): return n["type"], n.get("name"), *(text(x) for k, v in n.items() if isinstance(v, list) for x in v if isinstance(x, dict) and "type" in x)
    for m in t.wide.root.get("modulesp", []):
        seen = {}; clocks = {id(n): p["sentreep"][0] for p in walk(m) if p["type"] == "ALWAYS" and p.get("sentreep") for n in walk(p) if n["type"] in PAST}
        for n in walk(m):
            if n["type"] not in PAST: continue
            on = clocks.get(id(n), {"type": "SENTREE"}); which = tuple(x.get("varp") for y in (n, on) for x in walk(y) if x["type"] in ("VARREF", "VARXREF"))
            if seen.setdefault((text(n)[2:], text(on)), which) != which: note("$past, $rose, $fell, $stable or $changed of variables that have the same name in more than one block: Verilator, and this circuit, keep only the history of the first one, and use it for all of them", n)


PARTLY = "a write at a number on some bits of a vector that are not all inside of it (`v[1 +: 2] = d` with a `logic [6:2] v`): for the standard those that are inside are written and nothing else, for Verilator and here none of them, or others"


def base_of(n, made_wider=False):
    """the variable that these bits are taken from; made_wider: also if Verilator has put zeros before it"""
    while (extended := made_wider and n["type"] in ("EXTEND", "EXTENDS")) or n["type"] in ("SEL", "ARRAYSEL", "SELPLUS", "SELMINUS", "SELEXTRACT", "SELBIT", "MEMBERSEL", "STRUCTSEL"): n = n["lhsp" if extended else "fromp"][0]
    return n


DIGIT = re.compile(r"'\??s?(?:[bh][0-9a-f]*)?[xz]")   # a number with a digit x or z
UNKNOWN = "a digit x or z as the condition of a `generate if`, or of a `?:` that is worked out before the circuit is there: for the standard it is false, for Verilator and here it is true"
PART_READ = "a read at a number of some bits of a vector that are not all inside of it (`v[9:4]`, `v[1 -: 3]`, `v[8]` with a `logic [7:0] v`): for the standard those that are inside have their value and the others are x, for Verilator and here all of them are 0, or they are others, or they are true where a condition is worked out before the circuit is there"


def partly(t, every, at, alone_, there, note):
    """a write, or a read, at a position that is a number, on bits that are not all inside of the vector"""
    text = PARTLY
    _, _, value = kinds(t, at); landed, numbers = {}, set()   # landed: {place of a selection: Verilator writes something there}. numbers: the selections that the source has at a number
    taken = {x["loc"]: v for x in alive(t.wide, t.wide.root) if x["type"] == "SEL" and (v := base_of(x, True)).get("access") == "RD"}; whole = lambda v: v.get("isParam") and v.get("valuep", [{}])[0].get("type") == "CONST"   # noqa: E731
    for x in walk(t.wide.root):
        if x["type"] == "SEL" and base_of(x).get("access") not in (None, "RD"):
            k, w = x["lsbp"][0], t.wide.shape(x["dtypep"]).width; low = begins(t.wide, k["fromp"][0] if k["type"] == "SEL" else k)
            if k["type"] == "CONST" and "'s" not in k["name"] and "?s" not in k["name"] and number(k) is not None: low = number(k), number(k)   # 3'h4 in a place that has a sign is 4
            if low[0] == low[1] < 0 < low[0] + w: note(text, x)
            if x["fromp"][0]["type"] == "SEL" and low[0] == low[1] and not 0 <= low[0] <= t.wide.shape(x["fromp"][0]["dtypep"]).width - w: note(text, x)
            at_, s = low[0] & ones(t.wide.shape(k["dtypep"]).width) if low[0] == low[1] else None, t.wide.shape(x["fromp"][0]["dtypep"]); landed[x["loc"]] = at_ is not None and at_ + w <= s.width

    def asked_(root, x, at):
        """x is in a condition of root, or root is one itself"""
        return id(root) in at["ways"] and id(root) not in at["values"] or id(root) in at.get("asked", ()) or any(y["type"] == "COND" and any(z is x for z in walk(y["condp"][0])) for y in walk(root))

    def conditions(root, at):
        """[expression] of the conditions that Verilator has to decide to work out this one: those of the `?:` that are reached"""
        todo = [root]
        if id(root) in at["ways"] and id(root) not in at["values"] or id(root) in at.get("asked", ()): yield root   # asked: in a function that is worked out before the circuit is there
        while todo:
            x = todo.pop(); inside = parts(x)
            if x["type"] == "COND": yield (c := x["condp"][0]); k = at["true4"](c); inside = [c, *(x["thenp"] if k in (True, "?", "x") else ()), *(x["elsep"] if k in (False, "?", "x") else ())]
            todo += inside

    def asks(n):
        """the conditions of n in this copy that the standard has as an x: Verilator takes them as true. What is not there is a note about itself (PART_READ)"""
        for c in conditions(n, there):
            if (k := there["true4"](c)) == "x" or k == "?" and digits(c):
                outside = [] if digits(c) else [x for x in reached_from(c) if x["type"] in SELECTS]; outside = [x for x in outside if x["loc"] not in taken and x["loc"] not in landed] or outside
                if outside: note(PART_READ, outside[0])
                elif id(c) not in there["else"]: note(UNKNOWN, c)

    def reached_from(n):
        """the nodes of n, and those of the parameters that it is made of"""
        todo, seen = [n], set()
        while todo:
            for x in walk(todo.pop()):
                yield x
                if x["type"] in ("VARREF", "VARXREF") and (y := there["held"](x)) and id(y) not in seen: seen.add(id(y)); todo.append(y)

    unknown_items = {x["name"] for x in every if x["type"] == "ENUMITEM" for y in x.get("valuep", []) if y["type"] == "CONST" and DIGIT.search(y["name"])}

    def digits(n, seen=None):
        """there is a digit x or z in what n is made of. seen: the values of the parameters already looked at"""
        seen = set() if seen is None else seen
        if id(n) in seen: return False
        seen.add(id(n)); return any(x["type"] == "CONST" and DIGIT.search(x["name"]) or x["type"] in ("PARSEREF", "ENUMITEMREF") and x.get("name") in unknown_items or x["type"] in ("VARREF", "VARXREF") and (y := there["held"](x)) and digits(y, seen) for x in walk(n))

    outer = {id(b): a for a, b in (parts(n) for n in walk({"alone": alone_}) if n.get("type") == "DOT" and len(parts(n)) == 2)}   # what a field is taken from, in the tree where they are still so

    ways = {"COND": (("condp", "thenp", False), ("condp", "elsep", True)), "IF": (("condp", "thensp", False), ("condp", "elsesp", True)), "GENIF": (("condp", "thensp", False), ("condp", "elsesp", True)), "LOGAND": (("lhsp", "rhsp", False),), "LOGOR": (("lhsp", "rhsp", True),), "LOGIF": (("lhsp", "rhsp", False),)}   # {kind of node: (what decides, what is done, what it must not be)}
    above = {id(z): (n, k) for n in every for k, v in n.items() if isinstance(v, list) for z in v if isinstance(z, dict)}

    def dropped(x):
        """x is in a part that this copy of the module never takes (`i == 0 ? d : q[i - 1]`, `if (i > 0) q[i] <= q[i - 1]`, `i > 0 && q[i - 1]`, `case (i) 0: ...; default: q[i] <= q[i - 1];`)"""
        n = x
        while id(n) in above:
            inside, (n, k) = n, above[id(n)]
            if any(k == part and at["true4"](n[c][0]) is taken_ for c, part, taken_ in ways.get(n["type"], ())): return True
            if n["type"] == "CASE" and k == "itemsp" and n.get("caseType") == "CASE" and (v := value(n["exprp"][0])) is not None:
                for item in n["itemsp"]:   # the first one that has this value is taken, `default` when there is none
                    found = [value(c) for c in item.get("condsp", [])]
                    if item is inside and found: return None not in found and v not in found
                    if item is not inside and v in found: return True
                    if item is inside and any(v in map(value, y.get("condsp", [])) for y in n["itemsp"]): return True
        return False

    def look(x, at, before=False, root=None):
        """x: a selection, in one copy of its module. before: it is worked out before the circuit is there"""
        inner = x["fromp"][0]["type"] != "VARREF"; a, b = [*([value(x[k][0]) for k in (("leftp", "rightp") if x["type"] == "SELEXTRACT" else ("bitp", "widthp") if x["type"] != "SELBIT" else ("bitp",))]), 1][:2]   # inner: some bits of an element, or of what is in another module
        d = at["typed"](x["fromp"][0], at["typed"](outer[id(x)]) if id(x) in outer else None)[0] if None not in (a, b) else None
        if None not in (a, b): numbers.add(x["loc"])
        if not isinstance(d, dict): return
        first, last = (min(a, b), max(a, b)) if x["type"] == "SELEXTRACT" else (a - b + 1, a) if x["type"] == "SELMINUS" else (a, a + b - 1)
        d = t.wide.struct(d); s = t.wide.shape(d["addr"]); r = sorted(map(int, d["declRange"][1:-1].split(":"))) if d.get("type") == "PACKARRAYDTYPE" else sorted(map(int, d["range"].split(":"))) if d.get("range") else [0, s.width - 1 if s else 0]
        if d.get("type") not in ("BASICDTYPE", "PACKARRAYDTYPE", "STRUCTDTYPE", "UNIONDTYPE") or not s or s.dims or r[0] <= first <= last <= r[1]: return
        over = first <= r[1] and last >= r[0]; left, _, right = d.get("declRange", d.get("range", "")).strip("[]").partition(":"); up = right and int(left) < int(right)
        if before and root and not at["matters"](root, x): return   # `if (g < 8 && EN[g])`
        if before and root and not over and asked_(root, x, at): return note(PART_READ, x) if any(at["true4"](c) == "?" and any(z is x for z in walk(c)) for c in conditions(root, at)) else None   # those that are known are in `asks`
        if before or x["loc"] not in landed:
            each = s.width // (r[1] - r[0] + 1); low, high = ((r[1] - last) * each, (r[1] - first + 1) * each - 1) if up else ((first - r[0]) * each, (last - r[0] + 1) * each - 1)
            end = (r[1] + 1 if r[0] >= 0 else r[1] - r[0] + 1) * each - 1; elements = d["type"] == "PACKARRAYDTYPE"   # of elements: the position is still to be worked out, and only the bits that are asked for are counted
            if (at_ := read_at(s.width, end, low, high, elements, before or whole(t.wide.at.get(taken[x["loc"]].get("varp"), {})))) != low and (over or at_ is not None and at_ < s.width) or before and over:
                if before or not dropped(x): note(PART_READ, x)
        elif inner or landed[x["loc"]] or over: note(text, x)
    for x in every:
        if x["type"] in SELECTS and (x["loc"] in landed or x["loc"] in taken) and (x["fromp"][0]["type"] != "VARREF" or x["loc"] not in landed or x["type"] != "SELBIT"): at["copies"]([x], lambda x=x: look(x, at))
    selects = {x["loc"] for x in every if x["type"] in SELECTS} - numbers
    for x in alive(t.wide, t.wide.root) if selects else ():   # `v[i * STEP + 15 +: 2]` with STEP = 0 is at a number too, once Verilator has done what it can
        if x["type"] != "SEL" or x["loc"] not in selects or x["loc"] not in taken: continue
        k, y = x["lsbp"][0], x["fromp"][0]; y = y["lhsp"][0] if y["type"] == "EXTEND" else y
        if y.get("loc") == x["loc"]: continue   # `20'(h[i])`: this one is the cast
        low, high = begins(t.wide, k["fromp"][0] if k["type"] == "SEL" else k); low -= low >> 31 << 32 if low < 1 << 32 else 0; w = t.wide.shape(x["dtypep"]).width; s = t.wide.shape(y["dtypep"])
        if (low == high or low == high - (1 << 32)) and s and not s.dims and (low < 0 < low + w or low < s.width < low + w): note(PART_READ, x)
    _, _, value = kinds(t, there)
    for n in alone_:
        if id(n) in there["ways"] or id(n) in there["asked"] or any(x["type"] == "COND" for x in walk(n)): there["copies"]([n], lambda n=n: asks(n))
        for x in walk(n):
            if x["type"] in SELECTS and x["loc"] not in taken and x["loc"] not in landed: there["copies"]([n], lambda n=n, x=x: look(x, there, True, n))


def read_at(width, end, low, high, elements, constant):
    """where Verilator reads the bits low..high of a vector of these bits, None if it makes them 0. Its position has only the bits that the last place that may be written there needs (`end`, V3Width.cpp), and V3Unknown.cpp compares
    it with the last bit that there is, or that is asked for if it is more, cut in the same way; a constant has been worked out before it does"""
    mask = ones(max(end.bit_length(), 1)); last = high if high > end and not elements else max(width, high - low + 1) - 1; return low & mask if constant or last & mask >= low & mask else None


def parts(n):
    """the nodes right inside of n"""
    return [x for v in n.values() if isinstance(v, list) for x in v if isinstance(x, dict) and "type" in x]


def merged(t, first, at, note):
    """V3Param.cpp makes one module for all the instances whose parameters have the same 32 bits, whatever their sign is. With another width it does not: there it looks at the type too"""
    by = {}
    for x, v in at_parameters(first, False):
        if untyped(v) and x["type"] != "PATTERN" and not real(x): by.setdefault(v["addr"], []).append(x)
    if not any(len(xs) > 1 for xs in by.values()): return
    cuts(t); _, kind, value = kinds(t, at)
    for xs in by.values():
        seen = {}
        for x in xs if len(xs) > 1 else ():
            if (n := value(x)) is not None and kind(x)[0] in (32, None) and seen.setdefault(n & ones(32), kind(x)[1]) != kind(x)[1]: note(MERGED, x)


def defaults(t, first, at, note):
    """a parameter without a type that is given a value equal to its default, but with another width or sign: V3Param.cpp drops it, and with it its type"""
    plain = lambda x: x["type"] == "CONST" and re.match(r"\?32\?s", x.get("name", ""))   # noqa: E731
    there = standing(t, first) if any(n["type"] == "CELL" and n.get("paramsp") for n in first) else None; typed = [(x, v) for x, v in at_parameters(first, False, there) if not untyped(v) and v.get("valuep") and "PATTERN" not in (x["type"], v["valuep"][0]["type"]) and not (x["type"] == "CONST" and "s" not in x.get("name", "")) and not real(x) and not real(v["valuep"][0])]
    every = [(x, v) for x, v in at_parameters(first, False, there) if not untyped(v) and v.get("valuep")]
    if typed or every: cuts(t); _, kind, value = kinds(t, at)

    def full(n, seen=None):
        """{is it a '1, a number of one bit for V3Param.cpp? for each value that it may have}"""
        if n["type"] == "COND": return full(n["thenp"][0], seen) | full(n["elsep"][0], seen)
        v = at.get(n.get("varp"), {}) if n["type"] == "VARREF" else {}
        seen = set() if seen is None else seen
        if v.get("addr") in seen: return set()   # a module that has itself inside gives them to itself
        seen.add(v.get("addr", id(n)))
        return set().union(*(full(x, seen) for x in (*v["valuep"], *at.get(("given", v["addr"]), ())))) if v.get("valuep") and untyped(v) else {n.get("name") == "'1"}

    def one(n): return any(map(one, (n["thenp"][0], n["elsep"][0]))) if n["type"] == "COND" and value(n) is None else value(n) in (1, None)
    for x, v in every:
        a, b = full(x), full(d := v["valuep"][0])
        if any((s := t.wide.shape(k)) is None or s.width > 1 for k in declared(t, v)) and (True in a and False in b and one(d) or False in a and True in b and one(x)): note(ONES, x)
    for x, v in typed:   # `parameter int P = 200 + 55` and `.P(-8'sd1)`
        if v["valuep"][0]["type"] == "CONST": continue
        w, s = kind(x); a, b = value(x), value(v["valuep"][0])
        if s is not False and (a is None or a < 0) and any((z := t.wide.shape(d)) and not z.dims and (w or 0) < z.width and (None in (a, b) or a & ones(w or z.width) == b & ones(z.width)) for d in declared(t, v)): note(MINUS, x)
    number_, done = [(x, v, v["valuep"][0]) for x, v in at_parameters(first, False, there) if v.get("valuep") and v["valuep"][0]["type"] == "CONST" and x["type"] != "PATTERN" and "'1" not in (x.get("name"), v["valuep"][0].get("name")) and not real(x) and not real(v["valuep"][0])], set()
    if number_: cuts(t); _, kind, value = kinds(t, at)
    for x, v, d in number_:   # a plain number as the default: exactly what V3Param.cpp asks, if the two are equal once they are both as wide as the wider one, each with its own sign
        (w, s), (before, signed) = now = kind(x), kind(d); a, b = value(x), value(d); done.add(id(x))
        if None not in (w, before, a, b) and a & ones(m := max(w, before)) != b & ones(m) and (x["type"] == "CONST" or a & ones(w) != b & ones(before)): continue   # what is worked out (`-3'sd1`) has lost its sign by then
        if (v.get("childDTypep") or [{}])[0].get("keyword") == "string" or (v.get("childDTypep") or [{}])[0].get("name") == "string": continue   # two texts: `parameter string MODE = "RF"` that is given "RF"
        if untyped(v): (now[0] != now[1] or None in now[0]) and note(SAME, x)
        elif "'0" not in (x.get("name"), d.get("name")) and any((z := t.wide.shape(k)) is None or (a & ones(z.width) != b & ones(z.width) if None not in (a, b) else (s is not False and (w or 0) < z.width or (b is None or b < 0) and (before or 0) < z.width)) for k in declared(t, v)): note(MINUS, x)
    pairs = [(x, v["valuep"][0]) for x, v in at_parameters(first, False, there) if untyped(v) and v.get("valuep") and not (plain(x) and plain(v["valuep"][0])) and not real(x) and not real(v["valuep"][0])]
    if not pairs: return
    cuts(t); _, kind, value = kinds(t, at)
    for x, d in pairs:
        if id(x) in done: continue
        now, before = kind(x), kind(d)
        if (now != before or None in now) and (None in (a := value(x), b := value(d)) or a == b or a & ones(now[0] or 64) == b & ones(before[0] or 64)): note(SAME, x)


def alone_true(t, note):
    """`unique if` with two conditions that may be true together: V3Assert.cpp puts the whole `if` in the `else` of the question whether only one of them is"""
    flip = {"LT": "GT", "GT": "LT", "LTE": "GTE", "GTE": "LTE"}; known, names = {}, {}

    def fixed_(n):
        """the number that n is, also if it has a name (a parameter, a value of an `enum`)"""
        if n["type"] == "EXTEND": return fixed_(n["lhsp"][0])
        d = t.wide.at.get(n.get("varp") or n.get("itemp"), {}); given = d.get("valuep") if n["type"] == "ENUMITEMREF" or n["type"] == "VARREF" and d.get("isParam") else None
        return fixed_(given[0]) if given else number(n)

    def facts(n):
        """[(what is compared, the smallest, the largest value)] that are all true if n is"""
        op = n["type"].removesuffix("S") if n["type"] != "ONEHOTS" else n["type"]
        if op in ("LOGAND", "AND"): return [y for k in ("lhsp", "rhsp") for y in facts(n[k][0])]
        if op in ("EQ", "EQCASE", "LT", "GT", "LTE", "GTE"):
            a, b = n["lhsp"][0], n["rhsp"][0]; k = fixed_(b)
            if k is None: a, b, k, op = b, a, fixed_(a), flip.get(op, op)
            if k is None or op[:2] != "EQ" and n["type"].endswith("S"): return [(text(n), 1, 1)]
            return [(text(a), *{"EQ": (k, k), "EQCASE": (k, k), "LT": (0, k - 1), "LTE": (0, k), "GT": (k + 1, 1 << 9999), "GTE": (k, 1 << 9999)}[op])]
        if op in ("LOGNOT", "NOT"): return [(text(n["lhsp"][0]), 0, 0)]
        return [(text(n), 1, 1 << 9999)]

    def sure(n):
        """{what is compared, as a number of its own: (the smallest, the largest value)}"""
        if id(n) not in known:
            known[id(n)] = found = {}
            for x, low, high in facts(n): x = names.setdefault(x, len(names)); a, b = found.get(x, (low, high)); found[x] = max(a, low), min(b, high)
        return known[id(n)]

    def apart_(a, b):
        """they are never true together"""
        for x, y in ((a, b), (b, a)):
            if x["type"] in ("LOGOR", "OR"): return all(apart_(x[k][0], y) for k in ("lhsp", "rhsp"))
        x, y = sure(a), sure(b); return any(k in y and (x[k][1] < y[k][0] or y[k][1] < x[k][0]) for k in x)
    for n in walk(t.wide.root):
        if n["type"] != "IF" or not (n.get("unique") or n.get("unique0")): continue
        asked, x = [], n
        while x is not None and x["type"] == "IF": asked.append(x["condp"][0]); x = (x.get("elsesp") or [None])[0]
        if any(not apart_(a, b) for a, b in itertools.combinations(asked, 2)): note("a `unique if`, or a `unique0 if`, with two conditions that may be true together: for the standard the first one of them is done, for Verilator and here nothing is done, not even the `else`", n)


LOOPS = 4096   # rounds that `unset` follows one by one; if there are more, the remark comes out


def unset(t, note):
    """an output of a task or of a function without `automatic` that some path does not write, or that is read before: for the standard it still has the value of the call before"""
    w = t.wide; called = {x.get("taskp") for x in walk(w.root) if x["type"] in ("TASKREF", "FUNCREF")}
    for f in walk(w.root):
        if f["type"] not in ("TASK", "FUNC") or f["addr"] not in called or not str(f.get("lifetime")).startswith("VSTATIC"): continue
        for v in f.get("stmtsp", []):
            if v["type"] != "VAR" or v.get("direction") != "OUTPUT" or not (s := w.shape(v.get("dtypep"))): continue
            whole = ones(s.width * s.words()); early, left, now, done = [], {}, {}, itertools.count()   # now: {variable that counts the rounds of a loop: its value in this round}
            leaf = lambda n, *_: (now[n["varp"]],) * 2 if n.get("varp") in now else None   # noqa: E731

            def bits(n):
                """(the bits of v that this selection takes, 0 if nobody knows which ones; those that it is taken from), None if it is not made from v"""
                if n["type"] == "VARREF": return (whole, whole) if n.get("varp") == v["addr"] else None
                if n["type"] not in ("SEL", "ARRAYSEL") or (around := bits(n["fromp"][0])) is None: return None
                k = n["lsbp" if n["type"] == "SEL" else "bitp"][0]; size = w.shape(n.get("dtypep")); low, high = span(w, k["fromp"][0] if k["type"] == "SEL" and number(k["lsbp"][0]) == 0 else k, leaf)
                if not around[0] or size is None or low != high: return 0, around[0] or around[1]
                size = size.width * size.words(); first = (around[0] & -around[0]).bit_length() - 1; low &= ones(w.shape(k["dtypep"]).width); found = ones(size) << first + low * (size if n["type"] == "ARRAYSEL" else 1) & around[0]; return found, around[0] if not found else found

            def read(n, have):
                if n["type"] in ("SEL", "ARRAYSEL", "VARREF") and (b := bits(n)) is not None:
                    if n["type"] == "VARREF" and n.get("access") == "WR": return
                    if (b[0] or b[1]) & ~have: early.append(n)
                    for x in n.get("lsbp", []) + n.get("bitp", []): read(x, have)
                    return
                for x in parts(n): read(x, have)

            def write(n, have):
                """what has been written after this place, which something is written to"""
                b = bits(n)
                if b is not None:
                    while n["type"] != "VARREF": [read(x, have) for x in n.get("lsbp", []) + n.get("bitp", [])]; n = n["fromp"][0]
                    return have | b[0]
                for x in parts(n): have = write(x, have)
                return have

            def both(found):
                """what has been written if one of these paths has been taken, None if nobody arrives there"""
                found = [x for x in found if x is not None]; return None if not found else functools.reduce(int.__and__, found)

            def run(list_, have):
                """what has been written after these statements, None if nobody arrives there"""
                for n in list_:
                    op = n["type"]
                    if have is None: return None
                    if op in ("INITIALAUTOMATICSTMT", "INITIALSTATICSTMT", "VAR"): continue
                    if op.startswith("ASSIGN"): read(n["rhsp"][0], have); have = write(n["lhsp"][0], have)
                    elif op == "IF":
                        read(n["condp"][0], have); low, high = span(w, n["condp"][0], leaf); have = both([*([run(n.get("thensp", []), have)] if low or high else []), *([run(n.get("elsesp", []), have)] if low <= 0 <= high else [])])
                    elif op == "CASE":
                        read(n["exprp"][0], have); items = n.get("itemsp", []); numbers = {number(c) for i in items for c in i.get("condsp", [])}; size = w.shape(n["exprp"][0].get("dtypep"))
                        have = both([run(i.get("stmtsp", []), have) for i in items] + ([have] if all(i.get("condsp") for i in items) and not (size and size.width < 13 and len(numbers - {None}) == 1 << size.width) else []))
                    elif op == "JUMPBLOCK": after = run(n.get("stmtsp", []), have); have = both([after, *left.pop(n["addr"], [])])
                    elif op == "JUMPGO": left.setdefault(n.get("blockp"), []).append(have); return None
                    elif op == "LOOP":
                        x, values = w.loops.get(id(n), (None, None))
                        if values is None or next(done) + len(values) > LOOPS: run(n.get("stmtsp", []), have); continue   # nobody knows how many rounds, maybe none
                        for k in values:
                            now[x] = k; next(done); have = run(n["stmtsp"], have)
                            if have is None: break
                        now.pop(x, None)
                    elif op == "BEGIN": have = run(n.get("stmtsp", []), have)
                    elif op == "STMTEXPR":
                        read(n, have)
                        for x in walk(n):
                            if x["type"] == "ARG" and x.get("exprp") and any(y.get("varp") == v["addr"] and y.get("access") == "WR" for y in walk(x)): have = write(x["exprp"][0], have)
                    else: read(n, have)
                return have
            last = run([x for x in f.get("stmtsp", []) if x["type"] != "VAR"], 0)
            if early or last is not None and last != whole: note("an output of a task or of a function without `automatic` that some path does not write (`case` without `default`), or that is read before it is written: for the standard it still has the value of the call before, for Verilator and here it is 0", v)


def rewritten(t, places, note):
    """an array that is written with = from its own elements: Verilator copies one element at a time, and reads again those that it has already changed"""
    def text(n):
        """the element that this is, None for an index that changes"""
        return (*text(n["fromp"][0]), number(n["bitp"][0])) if n["type"] == "ARRAYSEL" else (n.get("varScopep") or n.get("varp"),)

    def same_one(a, b): return all(x == y or k and None in (x, y) for k, (x, y) in enumerate(zip(a, b)))
    def reads(n):
        """what is read there: the elements, or whole arrays"""
        if n["type"] in ("ARRAYSEL", "VARREF"): yield text(n)
        for x in n.get("bitp", []) if n["type"] == "ARRAYSEL" else (y for v in n.values() if isinstance(v, list) for y in v if isinstance(y, dict) and "type" in y): yield from reads(x)
    whole = {n["loc"] for n in walk(t.wide.root) if n["type"] == "ASSIGN" and n["loc"] in places and (s := t.wide.shape(n.get("dtypep"))) and s.dims}
    for n in walk(t.root) if whole else ():
        for list_ in [x for x in n.values() if isinstance(x, list)]:
            here, done = None, []
            for x in list_:
                if not isinstance(x, dict) or x.get("type") != "ASSIGN" or x["loc"] not in whole or x["lhsp"][0]["type"] != "ARRAYSEL": here = None; continue
                to = text(x["lhsp"][0])
                if x["loc"] != here or to in done: here, done = x["loc"], []   # another one, or the next round of a loop
                if any(same_one(y, z) for y in reads(x["rhsp"][0]) for z in done): note(ITSELF, x)
                done.append(to)


def listed(t, given, first, lists, note):
    """lists of values (`'{a, b}`) that Verilator puts in the wrong place: one value for each bit of a vector whose first bit is 0, and `default` where the elements of a vector are vectors of vectors"""
    turned = "a list of values (`'{1, 0, 0}`, `'{0: a, default: b}`) for the bits of a vector that goes up (`logic [0:2]`): Verilator, and this circuit, put them there the other way round"
    simple = lambda n: [x for x in n.get("itemsp", []) if not x.get("keyp") and not x.get("isDefault")]; many = lambda n: len(i := simple(n)) > 1 or bool(i) and len(i[0].get("lhssp", [])) > 1   # noqa: E731
    firsts = {x: n for n in lists if many(n) for i in simple(n)[:1] for x in (i["loc"], i["lhssp"][0]["loc"])}
    for x in walk(t.wide.root):
        if x["type"] == "CONCAT" and x["loc"] in firsts: note(turned, firsts[x["loc"]])

    seen = set()

    inner = lambda d: members(t, d)   # noqa: E731
    values = {y["loc"] for n in lists for i in n.get("itemsp", []) for y in i.get("lhssp", []) if y["type"] not in ("PATTERN", "CONST")}; named_ = {}   # {place: the types of the variables that are read there}
    for x in walk(t.wide.root) if values else ():
        if x["loc"] in values and x["type"] in ("VARREF", "VARXREF", "ARRAYSEL", "STRUCTSEL"): named_.setdefault(x["loc"], set()).add(t.wide.struct(t.wide.at.get(x.get("dtypep"), {})).get("addr"))

    def go(n, d):
        """the list n goes to something of type d"""
        if n["type"] == "COND": go(n["thenp"][0], d); go(n["elsep"][0], d)
        if n["type"] != "PATTERN": return
        seen.add(n["loc"]); d = t.wide.struct(d); inside = inner(d)
        if d.get("type") == "BASICDTYPE" and d.get("range") and (r := [int(x) for x in d["range"].split(":")])[0] < r[1] and (many(n) or any(i.get("keyp") for i in n.get("itemsp", []))): note(turned, n)
        for k, i in enumerate(n.get("itemsp", [])):
            for y in i.get("lhssp", []):
                key = (i.get("keyp") or [{}])[0].get("text"); mine = [e for e, x in zip(inside, d.get("membersp", [])) if x.get("name") == key]   # a member by its name, or by its position
                for e in mine or (inside[k:k + 1] if len(inside) > 1 and not i.get("isDefault") and not i.get("keyp") else inside): go(y, e)
                if i.get("isDefault"): fall(y, d, n)

    def fall(y, d, n):
        if y["type"] == "PATTERN" or y["type"] == "CONST" and (number(y) == 0 or y.get("name", "").startswith("'")): return
        for e in inner(d):
            if t.wide.struct(e).get("addr") in named_.get(y["loc"], ()): continue   # `'{default: RESET}` with a RESET of the type of the elements: it goes in each of them as it is
            if e.get("type") == "PACKARRAYDTYPE" or e.get("packed"): note("`'{default: ...}` for something made of vectors of vectors, or of packed structs: for the standard the value goes to each of the smallest ones, Verilator and this circuit put it only once in each of the largest", n)
            else: fall(y, e, n)
    kinds = {}
    for x in walk(t.wide.root):
        if x["type"].startswith("ASSIGN") or x["type"] == "VAR": kinds.setdefault((x["type"] == "VAR", x["loc"]), {})[x.get("dtypep")] = t.wide.at.get(x.get("dtypep"), {})
    for n in first:
        for y in n["rhsp"] if n["type"].startswith("ASSIGN") else n.get("valuep", ()) if n["type"] == "VAR" else ():
            for d in kinds.get((n["type"] == "VAR", n["loc"]), {}).values() if y["type"] in ("PATTERN", "COND") else (): go(y, d)
    for y, v in given:
        for d in declared(t, v) if y["type"] in ("PATTERN", "COND") else (): go(y, t.wide.at[d])
    typed = {x["loc"]: x for x in t.wide.at.values() if x["type"].endswith("DTYPE")} if any(n.get("childDTypep") for n in lists) else {}
    for n in lists:   # `t'{default: 1}`
        for d in n.get("childDTypep", []):
            if d["loc"] in typed: go(n, typed[d["loc"]])
    whole = [{"type": "UNPACKARRAYDTYPE", "refDTypep": d["addr"]} for d in t.wide.at.values() if d.get("type") in ("PACKARRAYDTYPE", "UNPACKARRAYDTYPE", "STRUCTDTYPE") and any(e.get("type") in ("PACKARRAYDTYPE", "STRUCTDTYPE") for e in inner(d))]
    for n in lists:   # nobody has said of what type it is
        for i in n.get("itemsp", []) if whole and n["loc"] not in seen else ():
            for y in i.get("lhssp", []) if i.get("isDefault") else (): fall(y, whole[0], n)


def spills(t, n, w):
    """some numbers in this expression need more than w bits, and it shows in the result: those above come down again with a shift to the right or a division"""
    out = lambda x: not (0 <= (r := span(t, x, lambda *_: None))[0] and r[1] < 1 << w)   # noqa: E731
    if out(n): return True
    todo = [n]
    while todo:
        x = todo.pop(); op = x["type"]; ks = [k for k in ("lhsp", "rhsp", "thenp", "elsep") if x.get(k) and not (k == "rhsp" and (op in SHIFTS or op.startswith("POW")))]
        if op in ("SHIFTR", "SHIFTRS", "DIV", "DIVS", "MODDIV", "MODDIVS") and any(out(x[k][0]) for k in ks): return True
        if op in SHIFTS or op.startswith(("ADD", "SUB", "MUL", "DIV", "MODDIV", "POW", "EXTEND")) or op in ("AND", "OR", "XOR", "COND", "NOT", "NEGATE"): todo += [x[k][0] for k in ks]
    return False


def dropped(t, note):
    """a call of a function that changes a variable, or `i++`, in a place where the bits that it gives are not used: V3Const takes the whole operand away (`15'h100 == 15'(f(a))`, `(f(a) << 4 | b) & 8'hf`), and the change with it.
    From the top of each expression down to the calls, with the bits that whoever is above looks at"""
    cuts(t); wide = t.wide; todo = [(wide.root, None)]; memo = {}
    while todo:
        n, bits = todo.pop(); op = n["type"]; w = width(wide, n) if bits is not None else None
        if bits == 0 and (op == "FUNCREF" and n.get("taskp") in wide.at and (given_back(n, wide.at) or reached(wide.at[n["taskp"]], wide.at)[1]) or op == "EXPRSTMT"):
            note("a function that changes a variable, or a `++`, in an expression where the value that it gives does not count (`15'h100 == 15'(f(a))`): for the standard the variable changes, Verilator and this circuit may leave the whole call out", n); continue
        mine = {}; k = operands(n); may = {x: known(wide, y, memo) for x, y in k.items()} if w else {}
        if not w or not bits: mine = dict.fromkeys(k, 0) if bits == 0 else {}
        elif op in COMPARED or op.startswith("RED"):
            low, high = span(wide, n, lambda *_: None); zero, one = known(wide, n, memo); mine = dict.fromkeys(k, 0) if low == high or zero == one else {}
        elif op == "AND": mine = {"lhsp": bits & may["rhsp"][0], "rhsp": bits & may["lhsp"][0]}
        elif op == "OR": mine = {"lhsp": bits & ~may["rhsp"][1], "rhsp": bits & ~may["lhsp"][1]}
        elif op in ("XOR", "NOT", "COND"): mine = dict.fromkeys(k, bits)
        elif op.startswith("POW") and may["rhsp"][0] == 0: mine = dict.fromkeys(k, 0)
        elif op in ("MUL", "MULS") and any(x[0] == 0 for x in may.values()): mine = dict.fromkeys(k, 0)
        elif op in ("ADD", "SUB", "MUL", "MULS", "NEGATE"): mine = dict.fromkeys(k, ones(bits.bit_length()))
        elif op in ("SHIFTL", "SHIFTR") and may["rhsp"][0] == may["rhsp"][1]: by = min(may["rhsp"][0], w); mine = {"lhsp": bits >> by if op == "SHIFTL" else bits << by & ones(w)}
        elif op == "EXTEND": mine = {"lhsp": bits & ones(width(wide, k["lhsp"]) or 1)}
        elif op == "CONCAT" and (low := width(wide, k["rhsp"])): mine = {"lhsp": bits >> low, "rhsp": bits & ones(low)}
        elif op == "REPLICATE" and w == width(wide, k.get("srcp", n)): mine = dict.fromkeys(k, bits)
        elif op == "SEL" and number(n["lsbp"][0]) is not None: mine = {"fromp": bits << number(n["lsbp"][0])}
        for x, v in n.items():
            for y in v if isinstance(v, list) else ():
                if isinstance(y, dict) and "type" in y: todo.append((y, mine[x] if x in mine else ones(m) if y.get("dtypep") and (m := width(wide, y)) else None))


def width(t, n): return s.width if (s := t.shape(n.get("dtypep"))) and not s.dims else None


def operands(n): return {x: n[x][0] for x in ("lhsp", "rhsp", "thenp", "elsep", "fromp", "srcp") if n.get(x) and isinstance(n[x][0], dict)}


def known(t, n, memo):
    """(the bits of an expression that may be 1, those that always are)"""
    if id(n) in memo: return memo[id(n)]
    op, w = n["type"], width(t, n) or 1; every = ones(w); may, must = every, 0; k = operands(n)
    if op == "CONST": may = must = number(n) & every if number(n) is not None else 0; may = may if number(n) is not None else every
    elif op in ("AND", "OR", "XOR", "NOT", "EXTEND", "CONCAT", "SHIFTL", "SHIFTR", "REPLICATE", "SEL", "COND", "ADD", "SUB", "MUL", "REDAND", "REDOR", "REDXOR") or op in COMPARED:
        a, *b = [known(t, k[x], memo) for x in ("lhsp", "srcp", "fromp", "thenp", "rhsp", "elsep") if x in k]; b = b[0] if b else (0, 0); both = a[0] == a[1] and b[0] == b[1]; size = width(t, next(iter(k.values()))) or 1
        if op == "AND": may, must = a[0] & b[0], a[1] & b[1]
        elif op == "OR": may, must = a[0] | b[0], a[1] | b[1]
        elif op == "COND": may, must = a[0] | b[0], a[1] & b[1]
        elif op == "XOR": may, must = a[0] & ~b[1] | b[0] & ~a[1], a[1] & ~b[0] | b[1] & ~a[0]
        elif op == "NOT": may, must = every & ~a[1], every & ~a[0]
        elif op == "EXTEND" or op == "REPLICATE" and w == size: may, must = a
        elif op == "CONCAT": m = width(t, k["rhsp"]) or 1; may, must = a[0] << m | b[0], a[1] << m | b[1]
        elif op == "SEL" and number(n["lsbp"][0]) is not None: may, must = (x >> number(n["lsbp"][0]) & every for x in a)
        elif op in ("SHIFTL", "SHIFTR") and b[0] == b[1]: by = min(b[0], w); may, must = ((x << by if op == "SHIFTL" else x >> by) & every for x in a)
        elif op in ("ADD", "SUB") and b == (0, 0): may, must = a
        elif op == "ADD" and a == (0, 0): may, must = b
        elif op in ("ADD", "SUB", "MUL") and both: may = must = {"ADD": a[0] + b[0], "SUB": a[0] - b[0], "MUL": a[0] * b[0]}[op] & every
        elif op == "REDAND": may, must = int(a[0] == ones(size)), int(a[1] == ones(size))
        elif op == "REDOR": may, must = int(a[0] > 0), int(a[1] > 0)
        elif op == "REDXOR" and both: may = must = a[0].bit_count() & 1
        elif op in ("EQ", "NEQ") and (a[1] & ~b[0] or b[1] & ~a[0]): may = must = int(op == "NEQ")
        elif op in SURE and not op.endswith("S") and a[0] >= 0 <= b[0]: yes, no = SURE[op](a[1], a[0], b[1], b[0]); may, must = int(not no), int(yes)
    memo[id(n)] = may, must; return may, must


def opened(root):
    """a `let` is written where it is used, as Verilator does later"""
    if not any(n["type"] == "LET" for n in walk(root)): return root
    root = copy.deepcopy(root); packs = {n["addr"]: {x["name"]: x for x in parts(n) if x["type"] == "LET"} for n in parts(root) if n["type"] == "PACKAGE"}; named_ = {n["name"]: packs[n["addr"]] for n in parts(root) if n["type"] == "PACKAGE"}

    def seen_from(n, lets):
        """the `let` that a name means inside of n: its own, then those that it imports, then those around it, if nothing else there has the same name"""
        here = parts(n); own = {x["name"]: x for x in here if x["type"] == "LET"}; hidden_ = {x.get("name") for x in here if x["type"] in ("VAR", "FUNC", "TASK", "TYPEDEF")}
        taken = {k: x for y in here if y["type"] == "PACKAGEIMPORT" for k, x in packs.get(y.get("packagep"), {}).items() if y["name"] in ("*", k)}
        return {**{k: x for k, x in lets.items() if k not in hidden_}, **{k: x for k, x in taken.items() if k not in hidden_}, **own} if own or taken or hidden_ & lets.keys() else lets
    unit = next((n for n in parts(root) if n["type"] == "PACKAGE" and n["name"] == "$unit"), {"type": "PACKAGE"}); todo = [(root, seen_from(unit, {}), 0)]
    while todo:
        n, lets, deep = todo.pop(); lets = seen_from(n, lets); a = parts(n) if n["type"] == "DOT" else []; call = a[1] if len(a) == 2 and a[0]["type"] == "CLASSORPACKAGEREF" else n
        if n["type"] == "DOT": lets = {**lets, **named_.get(a[0].get("name"), {})} if call is not n else {}   # `s.field`: not the name of a `let`
        if call["type"] in ("FUNCREF", "PARSEREF") and call.get("name") in (lets if call is n else named_.get(a[0].get("name"), {})) and deep < 20:   # `near(x)`, or `near` without arguments
            let = lets[call["name"]]; body = next((x["exprp"][0] for x in let["stmtsp"] if x["type"] == "STMTEXPR"), None); names = [x for x in let["stmtsp"] if x["type"] == "VAR"]
            if body is not None:
                given = {v["name"]: x for v in names for x in v.get("valuep", [])}
                for k, g in enumerate(call.get("argsp", [])):
                    v = next((v for v in names if v["name"] == g.get("name")), names[k] if k < len(names) else None)
                    if v and g.get("exprp"): given[v["name"]] = g["exprp"][0]
                body = copy.deepcopy(body); places = [x for x in walk(body) if x["type"] == "PARSEREF" and x["name"] in given]
                for x in places: new = copy.deepcopy(given[x["name"]]); x.clear(); x.update(new)
                n.clear(); n.update(body); deep += 1
        todo += [(x, lets, deep) for x in parts(n) if x["type"] != "LET"]
    return root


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


def itself_inside(t):
    """the module at the top has an instance of itself inside (`rec #(N/2) u(...)`), also through another module: Verilator has already left it out of its first tree"""
    if not t.source: return False
    files, top, *defines = t.source; name = re.escape(top); text = ""
    for path in files if all(f.endswith((".v", ".sv")) for f in files) else ():
        with open(path, errors="replace") as h: text += h.read()
    if len(re.findall(rf"\b{name}\b", re.sub(rf"\b(?:end)?module\s*(?::\s*)?(?:automatic\s+|static\s+)?{name}\b", " ", text))) == 0: return False
    text = re.sub(r"\"[^\"\n]*\"", " ", "\n".join(x for _, x in preprocessed(files, *defines)))
    bodies = {m[1]: m[2] for m in re.finditer(r"\bmodule\s+(?:automatic\s+|static\s+)?(\w+)\b(.*?)\bendmodule\b", text, re.S)}
    has = {m: {x for x in re.findall(r"(?=(?:^|[;:)]|:\s*\w+|\bbegin|\belse|\bgenerate)\s*\b(\w+)\b\s*(?:#\s*\(|\w+\s*(?:\[[^\]]*\]\s*)?\())", body) if x in bodies} for m, body in bodies.items()}; todo, seen = [top], set()
    while todo:
        for x in has.get(todo.pop(), ()):
            if x == top: return True
            if x not in seen: seen.add(x); todo.append(x)
    return False


def hidden(p, at, calls=("FUNCREF", "TASKREF")):
    """process p calls a function (or a task: calls) that reads a variable of the module, or some of its bits, that p itself does not read"""
    own, seen, todo, local, read, written = {}, set(), [(x.get("taskp"), x.get("dotted", "")) for x in walk(p) if x["type"] in calls], set(), {}, set()
    for x, bits in pieces(p, at):
        if x.get("access") != "WR": own.setdefault(who(x), set()).add(bits)
        if x.get("access") in ("WR", "RW"): written.add(who(x))
    while todo:
        f, where = todo.pop()
        if f not in at or (f, where) in seen: continue
        seen.add((f, where)); local |= {x["addr"] for x in walk(at[f]) if x["type"] == "VAR"}; todo += [(x.get("taskp"), who(x, where)[1]) for x in walk(at[f]) if x["type"] in ("FUNCREF", "TASKREF")]
        for x, bits in pieces(at[f], at):
            if x.get("access") != "WR": read.setdefault(who(x, where), set()).add(bits)

    def covered(v, bits):
        """p reads all of them, in one piece or in more of them side by side"""
        there = own.get(v, ()); last = bits[-1:]; beside = [x[-1] for x in there if last and len(x) == len(bits) and x[:-1] == bits[:-1] and x[-1][0] == last[0][0] != "?"]
        if v in written or any(x[:-1] == bits[:len(x) - 1] and (not x or len(x) <= len(bits) and (x[-1] == bits[len(x) - 1] or x[-1][0] == bits[len(x) - 1][0] != "?" and x[-1][1] <= bits[len(x) - 1][1] and bits[len(x) - 1][2] <= x[-1][2])) for x in there): return True
        return bool(beside) and last[0][2] - last[0][1] < LARGE and {*range(last[0][1], last[0][2] + 1)} <= {k for _, low, high in beside for k in range(max(low, last[0][1]), min(high, last[0][2]) + 1)}
    return any(v[0] not in local and not fixed(at.get(v[0], {})) and not covered(v, bits) for v, found in read.items() for bits in found)


LARGE = 1 << 16   # bits looked at one by one


def pieces(n, at):
    """[(a VARREF inside of n, what is taken of it)], from the selection next to the variable to the last one: (field or "", lowest, highest number), or ("?", what is written there) for a place that changes"""
    out, todo = [], [(n, ())]
    while todo:
        x, taken = todo.pop(); op, inside = x["type"], (x.get("fromp") or [None])[0]
        if op in ("VARREF", "VARXREF"): out.append((x, taken)); continue
        if inside and op in (*SELECTS, "MEMBERSEL"):
            places = [x[k][0] for k in (("leftp", "rightp") if op == "SELEXTRACT" else ("bitp", "widthp") if op in ("SELPLUS", "SELMINUS") else ("bitp",) if op == "SELBIT" else ())]; a, b = [*(settled(y, at) for y in places), 0, 0][:2]
            here = (x.get("name", ""), 0, 0) if op == "MEMBERSEL" else ("?", op, *map(written_as, places)) if None in (a, b) else ("", min(a, b), max(a, b)) if op == "SELEXTRACT" else ("", a, a + b - 1) if op == "SELPLUS" else ("", a - b + 1, a) if op == "SELMINUS" else ("", a, a)
            todo.append((inside, (here, *taken))); todo += [(y, ()) for k, v in x.items() if k != "fromp" and isinstance(v, list) for y in v if isinstance(y, dict) and "type" in y]
        else: todo += [(y, ()) for y in parts(x)]
    return out


def settled(n, at):
    """the value of an index of the source made only of numbers and parameters, or None"""
    if n["type"] in ("VARREF", "VARXREF"): v = at.get(n.get("varp"), {}); return settled(v["valuep"][0], at) if fixed(v) and v.get("valuep") else None
    if n["type"] == "CONST" and (m := re.fullmatch(r"\?32\?sh([0-9a-f]+)", n.get("name", ""))): x = int(m[1], 16); return x - (x >> 31 << 32)
    if n["type"] not in ("ADD", "SUB", "MUL"): return literal(n)
    a, b = settled(n["lhsp"][0], at), settled(n["rhsp"][0], at); return None if None in (a, b) else a + b if n["type"] == "ADD" else a - b if n["type"] == "SUB" else a * b


def who(x, where=""):
    """(the variable, the instance that it is in): two instances of the same module, or interface, have the same variables. where: the instance of the function that reads it"""
    return x.get("varp"), ".".join(filter(None, (where, x.get("dotted", ""))))


def expressions(n):
    """the expressions that a statement works out in one go, each one a list of its parts"""
    if n["type"].startswith("ASSIGN"): return [[n]]
    if n["type"] in CASES: return [[*n["exprp"], *(c for i in n.get("itemsp", []) for c in i.get("condsp", []))]]
    return [n[k] for k in ("condp", "exprp", "countp") if n["type"] in ("IF", "LOOPTEST", "WHILE", "REPEAT", "STMTEXPR") and n.get(k)]


def unordered(parts, at):
    """something in the expression changes a variable that is also read, or changed, in another place of it"""
    every = [x for p in parts for x in walk(p)]; found = []
    for x in every:
        if x["type"] == "FUNCREF" and x.get("taskp") in at: read, wrote = reached(at[x["taskp"]], at); wrote = wrote | given_back(x, at)
        elif x["type"] == "EXPRSTMT": read, wrote = reached(x, at)
        else: continue
        found.append((read, wrote, {id(y) for y in walk(x)}, id(x)))
    if not any(wrote for _, wrote, _, _ in found): return False
    if any(x["type"] in ("VARREF", "VARXREF") and x.get("access") != "WR" and x.get("varp") in wrote and id(x) not in within for x in every for _, wrote, within, _ in found): return True
    return any(a[1] & (b[0] | b[1]) and b[3] not in a[2] and a[3] not in b[2] for a in found for b in found if a is not b)


def given_back(n, at):
    """the variables that this call of a function, or of a task, changes because they are given to an `output`, an `inout` or a `ref`"""
    ports = [x for x in at.get(n.get("taskp"), {}).get("stmtsp", []) if x["type"] == "VAR" and x.get("direction") not in (None, "NONE")]; out = set()
    for k, a in enumerate(n.get("argsp", [])):
        v = next((p for p in ports if p["name"] == a.get("name")), ports[k] if k < len(ports) else {})
        if v.get("direction") in ("OUTPUT", "INOUT", "REF"): out |= {x.get("varp") for y in a.get("exprp", []) for x in walk(y) if x["type"] in ("VARREF", "VARXREF") and (x.get("access") != "RD" or y["type"] == "VARREF")}
    return out


def reached(p, at):
    """(the variables that process p reads, those that it writes), by itself or in a function"""
    seen, todo, read, wrote, local = set(), [p], set(), set(), set()
    while todo:
        for x in walk(todo.pop()):
            if x["type"] == "VAR": local.add(x["addr"])
            if x["type"] in ("VARREF", "VARXREF"): (wrote if x.get("access") == "WR" else read).add(x.get("varp"))
            if x["type"] in ("VARREF", "VARXREF") and x.get("access") == "RW": wrote.add(x.get("varp"))
            if x["type"] in ("FUNCREF", "TASKREF"): wrote |= given_back(x, at)
            if x["type"] in ("FUNCREF", "TASKREF") and x.get("taskp") in at and x["taskp"] not in seen: seen.add(x["taskp"]); todo.append(at[x["taskp"]])
    return read - local - wrote, wrote - local


def valued(n, at, deep=True, seen=None):
    """the nodes that the value of this expression is made of, also those of the parameters that it reads. Not what is compared inside of it: that is 0 or 1"""
    if n["type"] in COMPARED | {"EQWILD", "NEQWILD", "EQCASE", "NEQCASE", "INSIDE"}: return
    yield n; seen = set() if seen is None else seen   # the parameters already followed: a module that has itself inside gives them to itself
    if n["type"] in ("VARREF", "VARXREF") and deep and n.get("varp") not in seen and (v := at.get(n.get("varp"), {})).get("isParam"):
        seen.add(n["varp"])
        for x in (*(v.get("valuep") or ()), *at.get(("given", v["addr"]), ())): yield from valued(x, at, deep, seen)
    if n["type"] == "FUNCREF" and deep:   # the numbers that the function gives back
        f = at.get(n.get("taskp"), {"type": "FUNC"})
        for x in walk(f):
            if x["type"] == "RETURN" or x["type"] == "ASSIGN" and x["lhsp"][0].get("name") == f.get("name"): yield from valued(x["lhsp" if x["type"] == "RETURN" else "rhsp"][0], at, False) if x.get("lhsp") else ()
    for k, v in n.items():
        for x in v if isinstance(v, list) and k != "dtp" and n["type"] != "FUNCREF" else ():
            if isinstance(x, dict) and "type" in x: yield from valued(x, at, deep, seen)


def fixed(v): return v.get("isParam") or v.get("varType") == "GENVAR" or v.get("isConst")


def partial(n, items):
    """this selection is not all that the process starts on of its variable"""
    v = next((who(x) for x in walk(n) if x["type"] in ("VARREF", "VARXREF")), None)
    return not any(s["sensp"][0]["type"] in ("VARREF", "VARXREF") and who(s["sensp"][0]) == v for s in items if s.get("sensp"))


def enough(p, n, items):
    """what the process reads of the variable of n is only what it starts on: `always @(r[0] or r[1]) y = r[0] ^ r[1];`"""
    v = next((who(x) for x in walk(n) if x["type"] in ("VARREF", "VARXREF")), None); there = {text(s["sensp"][0]) for s in items if s.get("sensp")}; stack = [*p.get("stmtsp", [])]
    if v is None or any(x["type"] in ("VARREF", "VARXREF") for k in ("bitp", "lsbp") for x in walk(n) if x.get(k) for y in x[k] for x in walk(y)): return False
    while stack:
        x = stack.pop()
        if x["type"] in ("FUNCREF", "TASKREF", "METHODCALL") or x["type"] in ("VARREF", "VARXREF") and who(x) == v: return False
        if text(x) not in there: stack += parts(x)
    return n["type"] in ("ARRAYSEL", "SEL", "SELBIT", "SELEXTRACT")


def text(n):
    """what an expression says, as something that can be compared: also which instance, which function and how many bits"""
    return (n["type"], *(n.get(k) for k in ("name", "varp", "taskp", "dotted", "inlinedDots", "widthConst")), *map(text, parts(n)))


def same(a, b):
    """two expressions with the same text"""
    return text(a) == text(b)


def same_delay(a, b):
    x, y = a.get("timingControlp", []), b.get("timingControlp", []); return len(x) == len(y) and all(map(same, x, y))


def clash(s, q):
    if not s.get("sensp") or not q.get("sensp") or not same(s["sensp"][0], q["sensp"][0]) or not (s.get("condp") or q.get("condp")): return False
    return not (s.get("condp") and q.get("condp") and s["edgeType"] == q["edgeType"] and same(s["condp"][0], q["condp"][0]))


def wider(n):
    """a constant expression whose width or sign Verilator may not give to a parameter without a type: '0, '1, or an operation on numbers that are not of 32 bits with a sign"""
    names = [x.get("name", "") for x in walk(n) if x["type"] == "CONST"]
    return any(x.startswith("'") for x in names) or n["type"] != "CONST" and any(not x.lstrip("?").startswith("32") or "'s" not in x and "?s" not in x for x in names)


FORGOTTEN = "a cast of a whole vector of vectors that is declared with a sign (`40'(v)`, with `logic signed [3:0][7:0] v`), when one of its elements is read somewhere: for the standard the vector has a sign, Verilator has forgotten it, and so does this circuit"


def unsigned_numbers(alone, there, note):
    """the same between numbers (`localparam E = 40'(C);`, after a `localparam D = C[1];`): they are worked out in the order in which they are written"""
    read = {}   # {parameter: where an element of it is read}
    at = lambda n: tuple(int(x) if x.isdigit() else x for x in re.split(r"[,:]", n["loc"])[:3])   # noqa: E731
    named = lambda x: x["varp"] if x["type"] == "VARREF" and x.get("varp") in there else None   # noqa: E731
    for n in (n for x in alone for n in walk(x)):
        if n["type"].startswith("SEL") and n.get("fromp") and (v := named(n["fromp"][0])): read[v] = min(read.get(v, at(n)), at(n))
    for n in (n for x in alone for n in walk(x)) if read else ():
        if n["type"].startswith("CAST") and n.get("lhsp") and (v := named(n["lhsp"][0])) in read and read[v][0] == at(n)[0] and read[v] < at(n):
            d = (there[v].get("childDTypep") or [{}])[0]
            while d.get("type") == "PACKARRAYDTYPE" and d.get("childDTypep"): d = d["childDTypep"][0]
            if d.get("signed") and there[v]["childDTypep"][0]["type"] == "PACKARRAYDTYPE": note(FORGOTTEN, n)


KEEPING = {"LTS", "LTES", "GTS", "GTES", "DIVS", "MODDIVS", "MULS", "POWSS", "POWSU", "SHIFTRS"}
SAME_SIGN = {"ADD", "SUB", "MULS", "DIVS", "MODDIVS", "NEGATE", "NOT", "AND", "OR", "XOR", "CASTWRAP"}


def unsigned_(t, every, at, note):
    """V3WidthSel.cpp takes the sign away from the type of a vector of vectors, and not only from the element that is read"""
    cast = {id(x): x for n in every if n["type"].startswith("CAST") for x in parts(n)[:1]}
    if not cast: return
    cuts(t); _, kind, _ = kinds(t, at); right, there = {}, {}   # {place: the copies of the module where the sign is still there}, {place: those where the expression is}
    for m in t.wide.root.get("modulesp", []):
        for n in walk(m):
            if "loc" in n and not n["type"].endswith("DTYPE"): there.setdefault(n["loc"], set()).add(m["name"])
            if n["type"] == "EXTENDS": right.setdefault(n["lhsp"][0]["loc"], set()).add(m["name"])
            todo = parts(n)[:1 if n["type"].startswith(("POW", "SHIFT")) else 2] if n["type"] in KEEPING else []   # `32'(w) < 5` with a w of 32 bits: nothing is made wider, and the operator says that the sign is still there
            while todo:   # an EXTEND has made something wider without its sign: `$signed(32'(w)) < 5`
                x = todo.pop(); todo += parts(x) if x["type"] in SAME_SIGN else []
                if x["type"] != "EXTEND": right.setdefault(x["loc"], set()).add(m["name"])
    for n in every:   # `t <= 32'(w)`, with a w of 32 bits: nothing is made wider
        if n["type"].startswith("ASSIGN") and n.get("rhsp") and (c := n["rhsp"][0])["type"].startswith("CAST") and (x := next(iter(parts(c)), None)) and None not in (many := kind(x)[0], size := kind(c)[0], into := kind(n["lhsp"][0])[0]) and into <= size <= many: cast.pop(id(x), None)

    def forgotten(x):
        d = whole = at["typed"](x)[0]
        if not isinstance(d, dict) or d["type"] != "PACKARRAYDTYPE": return False
        while d["type"] in ("PACKARRAYDTYPE", "REFDTYPE") and (y := t.wide.at.get(d.get("refDTypep"))): d = y
        return d["type"] == "BASICDTYPE" and not d.get("signed") and bool(at.get(d["addr"], {}).get("signed") or whole.get("signed"))   # whole: a parameter, where another one that reads an element of it has already taken the sign away
    for x in cast.values():
        if (not right.get(x["loc"]) or there[x["loc"]] - right[x["loc"]]) and any(at["copies"]([x], lambda x=x: forgotten(x))): note(FORGOTTEN, x)



WORKED = {"ADD", "SUB", "MUL", "AND", "OR", "XOR", "EQ", "NEQ", "LOGAND", "LOGOR"}
KEYWORDS = {"logic": 1, "bit": 1, "byte": 8, "shortint": 16, "int": 32, "integer": 32, "longint": 64, "time": 64}


def named_sizes(t):
    """a function: an expression of the source where every cast to a size with a name (`W'(n)`, `$clog2(D)'(n)`, `index_t'(n)`) is one to a number. In the tree of the source each copy of a module has its own parameters"""
    at = {x["addr"]: x for x in walk(t.written()) if "addr" in x}; first = lambda n, k: next(iter(n.get(k) or ()), None)   # noqa: E731

    def number_(n, deep=0):
        """the value of a size, None if it is not known"""
        op, both = n["type"] if n else None, [n[k][0] for k in ("lhsp", "rhsp") if n and n.get(k)]
        if deep > 60 or not op: return None
        if op == "CONST": return number(n)
        if op == "VARREF" and (v := at.get(n.get("varp"), {})).get("isParam"): return number_(first(v, "valuep"), deep + 1)
        if op == "ATTROF" and n.get("attrType") == "DIM_BITS" and not n.get("dimp"): return typed(first(n, "fromp"), deep + 1)[0]
        if op == "COND": c = number_(first(n, "condp"), deep + 1); return None if c is None else number_(first(n, "thenp" if c else "elsep"), deep + 1)
        xs = [number_(x, deep + 1) for x in both]
        if not xs or None in xs: return None
        if op == "CLOG2": return (xs[0] - 1).bit_length() if xs[0] else 0
        op = op.removesuffix("S") if op != "MULS" else "MUL"
        if op in ("DIV", "MODDIV"): return (xs[0] // xs[1] if op == "DIV" else xs[0] % xs[1]) if xs[1] and max(xs) < 1 << 31 else None
        if op in ("SHIFTL", "SHIFTR", "POW"): return None if xs[1] > 31 else {"SHIFTL": xs[0] << xs[1], "SHIFTR": xs[0] >> xs[1], "POW": xs[0] ** xs[1]}[op] & ones(32)
        if op == "NEGATE": return -xs[0] & ones(32)
        if op == "LOGNOT": return int(not xs[0])
        a, b = xs if len(xs) == 2 else (None, None); small = b is not None and max(xs) < 1 << 31   # with the highest bit on, who is less than whom depends on the sign
        if small and op in ("LT", "LTE", "GT", "GTE"): return int({"LT": a < b, "LTE": a <= b, "GT": a > b, "GTE": a >= b}[op])
        return None if b is None else {"ADD": a + b, "SUB": a - b, "MUL": a * b, "AND": a & b, "OR": a | b, "XOR": a ^ b, "EQ": a == b, "NEQ": a != b, "LOGAND": a and b and 1, "LOGOR": int(bool(a or b))}[op] & ones(32) if op in WORKED else None

    def typed(d, deep=0):
        """(bits, sign) of a type, or of a variable; None for what is not known"""
        op = d["type"] if d else None; into = lambda x: typed(x, deep + 1)   # noqa: E731
        if deep > 60: return None, False
        if op == "VARREF": return into(first(at.get(d.get("varp"), {}), "childDTypep"))
        if op == "REFDTYPE": return into(at.get(d.get("typedefp") or d.get("refDTypep")))
        if op in ("TYPEDEF", "PARAMTYPEDTYPE", "REQUIREDTYPE", "MEMBERDTYPE"): return into(first(d, "childDTypep") or first(d, "lhsp"))
        if op == "ENUMDTYPE": return into(first(d, "childDTypep")) if d.get("childDTypep") else (32, True)
        if op in ("STRUCTDTYPE", "UNIONDTYPE"):
            xs = [into(x)[0] for x in d.get("membersp", [])]; return (None if None in xs or not d.get("packed") else (sum if op == "STRUCTDTYPE" else max)(xs)), bool(d.get("signed"))
        if op not in ("BASICDTYPE", "PACKARRAYDTYPE") or op == "BASICDTYPE" and d.get("keyword") not in KEYWORDS: return None, False
        one, sign = into(first(d, "childDTypep")) if op == "PACKARRAYDTYPE" else (KEYWORDS[d["keyword"]], bool(d.get("signed"))); r = first(d, "rangep")
        if op == "BASICDTYPE" and re.fullmatch(r"-?\d+:-?\d+", d.get("range", "")): r, ends = None, [int(x) for x in d["range"].split(":")]; one = abs(ends[0] - ends[1]) + 1   # already worked out
        if r: ends = [number_(first(r, k), deep + 1) for k in ("leftp", "rightp")]; one = None if None in (*ends, one) else one * (abs(ends[0] - ends[1]) + 1)
        return one, sign

    def plain(n):
        if not any(x["type"] == "CASTPARSE" and x["dtp"][0]["type"] != "CONST" for x in walk(n)): return n
        n = {k: [plain(x) if isinstance(x, dict) and "type" in x else x for x in v] if isinstance(v, list) else v for k, v in n.items()}
        if n["type"] != "CASTPARSE" or (d := n["dtp"][0])["type"] == "CONST": return n
        bits, sign = typed(d) if d["type"].endswith("DTYPE") else (number_(d), None)
        if not bits or bits >= 10000: return n
        n["dtp"] = [{"type": "CONST", "name": f"?32?sh{bits:x}", "loc": d["loc"]}]
        return n if sign is None else {"type": "SIGNED" if sign else "UNSIGNED", "name": "", "loc": n["loc"], "lhsp": [n]}   # a type has a sign of its own, a size keeps that of what is in it
    return plain


def cuts(t):
    """{place of an index: [(its expression, the bits that the array needs, how many elements it has (elements_of), its shape)]} for the indexes that have more bits than that, from the tree of the pass `width`: later Verilator moves the cut inside of the
    expression, and nobody can see any more that `m[i + 1]` had 32 bits. All the copies that a `generate` makes have the same place"""
    if t.selects is None:
        t.selects, t.turns, t.outlines = {}, {}, {}; source, sorted_ = {}, {}; sized = named_sizes(t); t.wide = type(t)(t.dumped("width"), last=True); rounds(t.wide, t.dumped("cells"))
        t.wide.casts = {y["loc"] for n in walk(t.written()) if n["type"].startswith("CAST") for y in parts(n)}
        for m, n in ((m, n) for v in t.written().values() if isinstance(v, list) for m in v if isinstance(m, dict) for n in walk(m)):   # each copy of a module has its own values, and each round of a `generate for`
            if n["type"] in SELECTS and n.get("bitp"): source.setdefault((m.get("name"), n["loc"]), []).append(sized(n["bitp"][0]))
        own = {}   # {id of a selection: what the source writes there in that copy}, where there are as many in the two trees, one after the other, and their numbers agree
        for m in (m for v in t.wide.root.values() if isinstance(v, list) for m in v if isinstance(m, dict)):
            there = {}
            for x in walk(m):
                if x["type"] in ("SEL", "ARRAYSEL") and len(source.get((m.get("name"), x["loc"]), ())) > 1: there.setdefault(x["loc"], []).append(x)
            for place_, xs in there.items():
                if len(xs) == len(ys := source[m.get("name"), place_]) and all(y in worth_there(t.wide, x, ys, sorted_) for x, y in zip(xs, ys)): own.update({id(x): [y] for x, y in zip(xs, ys)})
        for m, x in ((m, x) for v in t.wide.root.values() if isinstance(v, list) for m in v if isinstance(m, dict) for x in alive(t.wide, m)):
            if x["type"] not in ("SEL", "ARRAYSEL"): continue
            found, all_ = [], (x, *chain(x))   # a bit of an element of a vector, a field of it: later only one selection is left of them all
            for y in all_: found += [f for written in own.get(id(y)) or worth_there(t.wide, y, source.get((m.get("name"), y["loc"]), ()), sorted_) if (f := cut(t.wide, y, {y["loc"]: written})) and (f := (*f, elements_of(t.wide, y))) not in found]
            for shape in dict.fromkeys(outline(t.wide, y) for y in all_):
                if found: t.selects.setdefault(x["loc"], []).extend((*f, shape) for f in found)
                else: t.outlines.setdefault(x["loc"], set()).add(shape)   # in this copy the index fits
        t.joined = [{*x} for x in dict.fromkeys(map(frozenset, joined(t.wide)))]   # once, and not for each copy of a cell
        for group in t.joined:
            all_ = {(id(f[0]), *map(repr, f[1:])): f for k in sorted(group) for f in t.selects.get(k, ())}
            for k in group if all_ else (): mine = {(id(f[0]), *map(repr, f[1:])) for f in t.selects.get(k, ())}; t.selects[k] = t.selects.get(k, []) + [f for x, f in all_.items() if x not in mine]
    return t.selects


def joined(w):
    """[{places}]: of `if (c) m[3'(n)] <= a; else m[n] <= b;` Verilator (V3Const.cpp) makes `m[3'(n)] <= c ? a : b`, and what was lost of the index of the second one has the place of the first"""
    out = []

    def bare(n):
        while n["type"] == "CASTWRAP" or n["type"] == "SEL" and number(n["lsbp"][0]) == 0: n = n["lhsp" if n["type"] == "CASTWRAP" else "fromp"][0]   # what is left when all the cuts are taken away
        return n

    def alike(a, b):
        a, b = bare(a), bare(b); return a["type"] == b["type"] and a.get("name") == b.get("name") and a.get("varp") == b.get("varp") and len(x := parts(a)) == len(y := parts(b)) and all(map(alike, x, y))

    def one(ns):
        """the assignments that end up as one"""
        n = ns[0] if len(ns) == 1 else {}; op = n.get("type")
        if op == "BEGIN": return one(n.get("stmtsp", []))
        if op in ("ASSIGN", "ASSIGNDLY"): return [n]
        if op != "IF": return []
        a, b = one(n.get("thensp", [])), one(n.get("elsesp", [])); return a + b if a and b and a[0]["type"] == b[0]["type"] and alike(a[0]["lhsp"][0], b[0]["lhsp"][0]) else []
    inside = set()
    for n in walk(w.root):
        if n["type"] != "IF" or id(n) in inside: continue
        inside |= {id(x) for x in walk(n) if x["type"] == "IF"} if (all_ := one([n])) else set()
        places = [[x["loc"] for x in walk(a["lhsp"][0]) if x["type"] in ("SEL", "ARRAYSEL")] for a in all_]
        if places and len({len(x) for x in places}) == 1: out += [set(x) for x in zip(*places) if len(set(x)) > 1]
    return out


INNER = {"write": "bits that may be written past the end of a field of a struct, or of an element of a vector with more than one dimension (`r.pend[n] <= 1` with a `logic [4:0] pend`): for the standard nothing is written, for Verilator and here the bits next to it are",
    "read": "bits that may be read past the end of a field of a struct, or of an element of a vector with more than one dimension: for the standard they are x, for Verilator and here those next to it"}


def fields(t):
    """{place of some bits: {(the bits of the field that they are taken from, how many, where the field starts, or None if it is not always the same)}} for those that may be past the end of the field, from the tree of the pass
    `width`: later Verilator makes only one selection of the two, and nobody knows any more where the field ends"""
    if t.inner is None:
        cuts(t); t.inner = {}; w = t.wide
        for x in alive(w, w.root):
            if x["type"] != "SEL" or x["fromp"][0]["type"] != "SEL": continue
            whole, many = width(w, x["fromp"][0]), width(w, x); low, high = place_of(w, x); f, base = x["fromp"][0], 0
            if not whole or not many or 0 <= low and high + many <= whole: continue
            while f["type"] == "SEL": k = place_of(w, f); base = None if base is None or k[0] != k[1] else base + k[0]; f = f["fromp"][0]
            t.inner.setdefault(x["loc"], set()).add((whole, many, base))
    return t.inner


CUT = "an index with more bits than it needs: a write past the end goes to another element for Verilator and here, for the standard it does nothing"
AROUND = "a row past the end of a vector of rows (`v[r][i] = d` with a `logic [2:0][4:0] v` and r = 3): the position has more bits than Verilator, and this circuit, keep, and a bit of another row is written; for the standard nothing is"


def rows(t):
    """the places of the bits of a row whose position in the whole vector may have more bits than Verilator gives it, from the tree of the pass `width`: each index by itself has all of its own"""
    if t.around is None:
        cuts(t); t.around = set(); w = t.wide
        for x in alive(w, w.root):
            if x["type"] != "SEL" or x["fromp"][0]["type"] != "SEL": continue
            low = top = 0; f = x
            while f["type"] == "SEL": a, b = place_of(w, f); low, top, f = min(low, a), top + b, f["fromp"][0]
            if low >= 0 and top >> (width(w, f) - 1).bit_length(): t.around.add(x["loc"])
    return t.around


def arguments(t):
    """{(name, place) of an input of a function, or of a variable of its own: [the variables (name, place) that it is given, each time]}, from the tree of the pass `width`: later Verilator has already put the function where it is called"""
    if t.given is None:
        cuts(t); w = t.wide; t.given = {}
        sources = lambda *es: {(y["name"].split(".")[-1], w.at.get(y.get("varp"), {}).get("loc")) for e in es for y in walk(e) if y["type"] in ("VARREF", "VARXREF") and not w.at.get(y.get("varp"), {}).get("isParam")}   # noqa: E731
        for x in walk(w.root):
            if x["type"] not in ("FUNCREF", "TASKREF") or not (f := w.at.get(x.get("taskp"))): continue
            ports = [y for y in f.get("stmtsp", []) if y["type"] == "VAR" and y.get("direction") == "INPUT"]
            for k, a in enumerate(x.get("argsp", [])):
                port = next((y for y in ports if y["name"] == a["name"]), None) if a.get("name") else ports[k] if k < len(ports) else None
                if port: t.given.setdefault((port["name"], port["loc"]), []).append(sources(*a.get("exprp", [])))
        for x in walk(w.root):   # `logic [7:0] k = l | 1;` in a function: what it begins with
            if x["type"].startswith("ASSIGN") and x["lhsp"][0]["type"] == "VARREF" and (d := w.at.get(x["lhsp"][0]["varp"], {})).get("isFuncLocal") and d.get("direction") == "NONE": t.given.setdefault((d["name"], d["loc"]), []).append(sources(x["rhsp"][0]))
    return t.given


def rounds(t, cells):
    """t.turns = {id of a VARREF: (smallest, largest value)} for the variables that count the rounds of a loop (`for (int i = 0; i < N; i++)`), where they are read inside of it. In a function Verilator has already opened
    the loop when the tree is run, and nobody can see any more what the variable was worth"""
    t.turns, t.loops, t.counted = {}, {}, {}   # loops: {id of the loop: (variable, its values one after the other)}; counted: as turns, with all the values

    def one(n): low, high = span(t, n, lambda *_: None); return low if low == high else None
    named = lambda n: n["varp"] if n["type"] == "VARREF" else None   # noqa: E731
    for n in walk(t.root):
        for list_ in [x for x in n.values() if isinstance(x, list)]:
            for before, loop in itertools.pairwise(list_):
                if not (isinstance(loop, dict) and loop.get("type") == "LOOP" and isinstance(before, dict) and before.get("type") == "ASSIGN"): continue
                v = named(before["lhsp"][0]); body = loop.get("stmtsp") or [{}]; first = (body[0].get("stmtsp") or [{}])[0] if body[0].get("type") == "JUMPBLOCK" else body[0]   # a `continue` goes to the end of a block that has all the rest, the test too
                test = (first.get("condp") or [{}])[0] if first.get("type") == "LOOPTEST" else {}; last = body[-1]
                if v is None or test.get("type") not in COMPARED - {"EQ"} or last.get("type") != "ASSIGN" or named(last["lhsp"][0]) != v or last["rhsp"][0]["type"] not in ("ADD", "SUB"): continue
                start, end, step = one(before["rhsp"][0]), one(test["rhsp"][0]), one(last["rhsp"][0]["rhsp"][0]); first, stop = (span(t, x["rhsp"][0], lambda *_: None) for x in (before, test))
                if step is None or named(test["lhsp"][0]) != v or named(last["rhsp"][0]["lhsp"][0]) != v: continue
                step = -step if last["rhsp"][0]["type"] == "SUB" else step; kind = test["type"].removesuffix("S"); inside = [x for b in body for x in walk(b) if x["type"] == "VARREF" and x["varp"] == v]
                if sum(x.get("access") != "RD" for x in inside) != 1 or not step: continue   # somebody else changes it
                if None in (start, end):   # one of the two is made of what counts the rounds of a loop around this one (`j = i + 1`, `n < 1 << i`)
                    found = (first[0], max(first[1], stop[1] - (kind == "LT"))) if kind in ("LT", "LTE") and step > 0 else (min(first[0], stop[0] + (kind == "GT")), first[1]) if kind in ("GT", "GTE") and step < 0 else None
                elif kind == "NEQ" and (end - start) % step == 0 and (end - start) * step >= 0: found = (start, max(start, end - 1)) if step > 0 else (min(start, end + 1), start)
                elif kind in ("LT", "LTE") and step > 0: found = start, max(start, end - (kind == "LT"))
                elif kind in ("GT", "GTE") and step < 0: found = min(start, end + (kind == "GT")), start
                else: continue
                if found is None: continue
                if None not in (start, end): t.loops[id(loop)] = v, range(start, found[1] + 1 if step > 0 else found[0] - 1, step) if one_round(kind, start, end) else ()
                for x in inside:
                    if x.get("access") == "RD": t.turns[id(x)] = found; t.counted[id(x)] = range(start, found[1] + 1 if step > 0 else found[0] - 1, step) if None not in (start, end) else range(found[0], found[1] + 1)

    given_there(t, cells); growing(t)


def growing(t):
    """the same for a variable with a sign, of 32 bits or more, that starts from 0 or more and to which only something with less than 16 bits is added (`p = 0; for (...) begin b[p +: 8] = s[i]; p = p + l[i]; end`): it is never less than 0"""
    def order(n, first=True):
        """(statement or read, whether every path goes through it) in the order in which they happen"""
        if n["type"].startswith("ASSIGN") and n.get("lhsp"):
            for k in ("rhsp", "lhsp"): yield from ((x, False) for x in walk(n[k][0]) if x["type"] == "VARREF" and not (k == "lhsp" and x is n[k][0]))
            yield n, first; return
        if n["type"] == "VARREF": yield n, False
        for v in n.values():
            for x in v if isinstance(v, list) else ():
                if isinstance(x, dict): yield from order(x, first and n["type"] in ("ALWAYS", "FUNC", "TASK", "BEGIN", "INITIALAUTOMATICSTMT", "PROCEDURE", "JUMPBLOCK"))

    def adds(n, v):
        """how much is added to v, None if it is something else"""
        if n["type"] == "VARREF" and n["varp"] == v: return 0
        if n["type"] != "ADD": return None
        for a, b in (("lhsp", "rhsp"), ("rhsp", "lhsp")):
            if (more := adds(n[a][0], v)) is not None and 0 <= (r := span(t, n[b][0], lambda *_: None))[0] <= r[1] < 1 << 16: return more + r[1]
        return None
    everywhere = collections.Counter(x["varp"] for x in walk(t.root) if x["type"] in ("VARREF", "VARXREF") and "varp" in x)
    for p in walk(t.root):
        if p["type"] not in ("ALWAYS", "FUNC", "TASK"): continue
        there = collections.defaultdict(list)
        for x, first in order(p):
            v = x if x["type"] == "VARREF" else x["lhsp"][0]
            if x["type"] == "ASSIGN" and x["rhsp"][0]["type"] == "CRESET": everywhere[v["varp"]] -= v["type"] == "VARREF"; continue   # `int p;` inside of a block: what follows gives it its value
            if v["type"] == "VARREF": there[v["varp"]].append((x, first))
        for v, xs in there.items():
            s = t.shape(t.at.get(v, {}).get("dtypep")); begins, always = xs[0]
            if not s or s.dims or not 32 <= s.width <= 64 or not always or begins["type"] == "VARREF" or not positive(t, begins["lhsp"][0]) or everywhere[v] != len(xs): continue
            writes = [x["rhsp"][0] for x, _ in xs if x["type"] != "VARREF"]; k = [number(x) for x in writes]
            if k[0] is None or any(x["type"] == "VARREF" and x.get("access") != "RD" or x["type"] == "ASSIGNDLY" for x, _ in xs) or any((adds(x, v) if n is None else 0 if n < 1 << 16 else None) is None for x, n in zip(writes, k)): continue
            for x in (y for x, _ in xs for y in ([x] if x["type"] == "VARREF" else walk(x["rhsp"][0])) if y["type"] == "VARREF" and y["varp"] == v): t.counted.setdefault(id(x), range(1 << s.width - 1))


def given_there(t, cells):
    """the same for the inputs of a function that nobody writes inside of it: from the smallest to the largest value that its calls give them (`lane(x, i)` in a loop that counts i). cells: the tree with all that is written in the source"""
    here = {m["loc"] for m in t.root.get("modulesp", ())}; cells = {"type": "NETLIST", "modulesp": [m for m in cells.get("modulesp", ()) if m["type"] != "MODULE" or m["loc"] in here]}   # a module of a library that this circuit does not have
    calls, bodies = collections.defaultdict(list), {}; left = {n["loc"] for n in walk(t.root) if n["type"] in ("FUNCREF", "TASKREF")}
    before, worth = collections.defaultdict(list), None   # called in a parameter, in a width or in the `if` of a `generate` too: Verilator has already worked it out, and what it gave is only as the source writes it
    for n, around in under_loops(cells):
        if n["type"] in ("FUNCREF", "TASKREF") and n["loc"] not in left: before[n.get("name")].append((n.get("argsp", []), around))
    for n in walk(t.root):
        if n["type"] in ("FUNCREF", "TASKREF"): calls[n.get("taskp")].append(n.get("argsp", []))
        elif n["type"] in ("FUNC", "TASK"): bodies[n["addr"]] = n
    inputs = []   # (the reads of it inside of the function, its smallest and its largest value, what each call gives)
    for f, given in [*calls.items(), *((f, []) for f, x in bodies.items() if f not in calls and x.get("name") in before)]:
        early = before.get(bodies.get(f, {}).get("name"), [])
        ports_ = [x for x in bodies.get(f, {}).get("stmtsp", []) if x["type"] == "VAR" and x.get("direction") not in (None, "NONE")]; read = collections.defaultdict(list)
        for x in walk(bodies[f]) if ports_ else (): read[x.get("varp")].append(x) if x["type"] == "VARREF" else None
        for k, v in enumerate(ports_):
            s = t.shape(v.get("dtypep"))
            if v["direction"] != "INPUT" or not s or s.dims or s.width > 64 or any(x.get("access") != "RD" for x in read[v["addr"]]) or any(len(g) != len(ports_) or any(a.get("name") for a in g) or not g[k].get("exprp") for g in given): continue
            signed = t.struct(t.at.get(v["dtypep"], {})).get("signed", False); least, most = -(1 << s.width - 1) if signed else 0, (1 << s.width - signed) - 1; known = []
            if early:
                worth = worth or as_written(t, cells); known = [worth(g[k]["exprp"][0], around) if len(g) == len(ports_) and not any(a.get("name") for a in g) and g[k].get("exprp") else None for g, around in early]
                if any(not x or x[0] < least or x[1] > most for x in known): continue
            inputs.append((read[v["addr"]], least, most, [g[k]["exprp"][0] for g in given], known))
    for _ in range(4):   # a function that calls another one: each time what is known is right, and a little more is
        for read, least, most, given, known in inputs:
            low, high = (f(x) for f, x in zip((min, max), zip(*(span(t, x, lambda *_: None) for x in given), *known)))
            if least <= low <= high <= most and (low, high) != (least, most):
                for x in read: t.turns[id(x)] = low, high; t.counted[id(x)] = range(low, high + 1)


def under_loops(cells):
    """(node, loops around it) for the nodes of the tree `cells`. The loops: {name of what counts the rounds: (comparison, where it starts, where it ends, loops around this one)}"""
    todo = [(cells, {})]
    while todo:
        n, around = todo.pop(); yield n, around
        for k, v in n.items():
            if not isinstance(v, list): continue
            for before, x in zip((None, *v), v):
                if not isinstance(x, dict) or "type" not in x: continue
                inside = around; start = x.get("initsp", [None])[0] if x["type"] == "GENFOR" else before; test = (x.get("condp") if x["type"] == "GENFOR" else x["stmtsp"][0].get("condp") if x["type"] == "LOOP" and x.get("stmtsp") else None) or [{}]
                if x["type"] in ("GENFOR", "LOOP") and isinstance(start, dict) and start.get("type") == "ASSIGN" and test[0].get("type", "").removesuffix("S") in ("LT", "LTE", "GT", "GTE"):
                    name = test[0]["lhsp"][0].get("name"); body = x.get("itemsp" if x["type"] == "GENFOR" else "stmtsp", [])
                    if name and start["lhsp"][0].get("name") == name and test[0]["lhsp"][0]["type"] == "PARSEREF" and not any(y["type"].startswith("ASSIGN") and y["lhsp"][0].get("name") == name or y["type"].startswith(("PRE", "POST")) and y["lhsp"][0].get("name") == name for b in body for y in walk(b)):
                        inside = {**around, name: (test[0]["type"].removesuffix("S"), start["rhsp"][0], test[0]["rhsp"][0], around)}
                todo.append((x, inside))


def as_written(t, cells):
    """a function that gives the smallest and the largest value of an expression of the tree `cells`, where a name is only a name: a number, a parameter, an item of an enum, what counts the rounds of a loop, and sums and casts of them. None if it is not one of these"""
    names, casts = collections.defaultdict(list), collections.defaultdict(list); read = collections.defaultdict(list)
    for n in walk(cells):
        if n["type"] == "VAR" and n.get("varType") == "GENVAR": names[n["name"]].append(None)   # its values are not here
    for n in walk(t.root):
        if n["type"] == "VARREF" and n.get("access") == "RD": read[n["varp"]].append(t.turns.get(id(n)))
    for n in walk(t.root):
        if n["type"] == "ENUMITEM" or n["type"] == "VAR" and n.get("isParam"): v = number(n["valuep"][0]) if n.get("valuep") else None; names[n["name"]].append(None if v is None else (v, v))
        elif n["type"] == "VAR": names[n["name"]] += read[n["addr"]] or [None]
        elif n["type"] == "TYPEDEF": casts[n["name"]].append(n.get("dtypep"))

    def most(name): widths = [s.width - bool(t.struct(t.at.get(d, {})).get("signed")) if (s := t.shape(d)) and not s.dims else 0 for d in casts.get(name, ())]; return (1 << min(widths)) - 1 if widths else -1

    def worth(e, around):
        kind = e["type"]
        if kind == "PARSEREF" and e["name"] in around:
            test, start, end, outer = around[e["name"]]; a, b = worth(start, outer), worth(end, outer); one_ = test in ("LT", "GT")
            return a and b and ((a[0], max(a[0], b[1] - one_)) if test in ("LT", "LTE") else (min(a[1], b[0] + one_), a[1]))
        if kind == "CONST": v = number(e); return None if v is None else (v, v)
        if kind == "PARSEREF": found = names.get(e["name"]) or [None]; return None if None in found else (min(x for x, _ in found), max(x for _, x in found))
        if kind == "CASTPARSE" and e.get("dtp") and e["dtp"][0]["type"] == "PARSEREF": v = worth(e["lhsp"][0], around); return v if v and 0 <= v[0] and v[1] <= most(e["dtp"][0]["name"]) else None
        if kind in ("ADD", "SUB"):
            a, b = worth(e["lhsp"][0], around), worth(e["rhsp"][0], around); return a and b and ((a[0] + b[0], a[1] + b[1]) if kind == "ADD" else (a[0] - b[1], a[1] - b[0]))
        return None
    return worth


def one_round(kind, a, b):
    """the comparison is true for these two numbers: the loop does something"""
    return {"NEQ": a != b, "LT": a < b, "LTE": a <= b, "GT": a > b, "GTE": a >= b}[kind]


def still(t, leaf=lambda *_: None):
    """[(kind, place, places of what is around it from the nearest one to the whole process, {(name, place) of the variables})] of what Verilator may have worked out in one way or another before anybody sees the tree, if these variables never change: bits past the end of a vector at a
    position that is a number, something divided by itself (that is 1, also for 0 / 0), 0 divided by something (that is 0, also for 0 / 0), and, wherever `* 0`, `% 1` or `x - x` may have
    taken them away, bits past the end, divisions by 0 and 0 to a negative power, at positions and with numbers made of such variables. leaf: as in `span`. The kinds are those of Netlist.unfolded"""
    cuts(t); out = []; w = t.wide; moving = {v["addr"] for v in w.at.values() if v["type"] == "VAR" and v.get("isUsedLoopIdx")}; times = collections.Counter(x["varp"] for n in w.at.values() if n["type"].startswith("ASSIGN") and "lhsp" in n for x in walk(n["lhsp"][0]) if x["type"] == "VARREF" and x.get("access") != "RD")
    moving |= {x["varp"] for n in w.at.values() if n["type"] == "LOOP" for x in walk(n) if x["type"] == "VARREF" and x.get("access") != "RD"} | {v for v, n in times.items() if n > 1 and ((d := w.at[v]).get("isFuncLocal") or d.get("varType") == "BLOCKTEMP" or d.get("lifetime") == "VAUTOM")}

    def named(n):
        """the variables of n, without the parameters; none if one of them counts the rounds of a loop, or is written more than once by its process: it is worth always the same only at the end"""
        read = [x for x in walk(n) if x["type"] in ("VARREF", "VARXREF") and not w.at.get(x.get("varp"), {}).get("isParam")]
        return frozenset() if any(x.get("varp") in moving for x in read) else frozenset((x["name"].split(".")[-1], w.at.get(x.get("varp"), {}).get("loc")) for x in read)
    near, known, kept, found_at, singles, pulled = {}, {}, {}, {}, {}, {}

    def gather(n):
        """({places in `names` of the variables read in n} or None if one of them is moving, those of each condition inside of n), worked out once for each node, from the innermost"""
        todo = [n]
        while todo:
            y = todo[-1]; inner = parts(y); left = [i for i in inner if i["addr"] not in kept]
            if left and y["addr"] not in kept: todo += left; continue
            todo.pop(); sets = {kept[i["addr"]] for i in inner}; read = join({r for r, _ in sets}) if y["type"] not in ("VARREF", "VARXREF") else None if y.get("varp") in moving and not w.at.get(y.get("varp"), {}).get("isParam") else named(y)
            deciding = [y["condp"][0]] if y["type"] == "COND" else decides(y)
            if deciding and y["type"] != "COND" and read != frozenset(): read = kept[deciding[0]["addr"]][0]   # 0 / a is 0 also when a changes
            kept[y["addr"]] = read, join({c for _, c in sets} | ({frozenset(kept[i["addr"]][0] or frozenset() for i in deciding)} if deciding else set()))
        return kept[n["addr"]]

    def decides(n):
        """the operands of n, made only of variables that are worth always the same, that make it a number whatever the other operand is (`a << 40`, `a & 0`, `a * 0`, `a | '1`, `0 / a`, `a % 1`)"""
        if n["type"] not in ABSORB: return []
        out = []; size = width(w, n)
        for k, wanted in ABSORB[n["type"]]:
            x = n[k][0]; read = kept[x["addr"]][0]
            if not read or not all(steady(i) for i in read): continue
            low, high = span(w, x, leaf)
            if low >= size if wanted == "size" else (low, high) in ((ones(width(w, x)),) * 2, (-1, -1)) if wanted == "ones" else low == high == wanted: out.append(x)
        return out

    def steady(variable):
        """it has a value for `leaf`"""
        if not found_at: found_at.update({(x["name"].split(".")[-1], w.at.get(x.get("varp"), {}).get("loc")): x for x in w.at.values() if x["type"] in ("VARREF", "VARXREF") and w.shape(x["dtypep"])})
        x = found_at.get(variable); return x is not None and leaf(x, width(w, x), False) is not None

    def join(sets):
        """the union, without making a new set when one of them has all the others"""
        if None in sets: return None
        most = max(sets, key=len, default=frozenset()); return most if all(x <= most for x in sets) else most.union(*sets)

    def stays(n):
        """a constant, or a parameter"""
        while n["type"] in ("EXTEND", "EXTENDS"): n = n["lhsp"][0]
        return n["type"] == "CONST" or w.at.get(n.get("varp"), {}).get("isParam")

    def a_bit(n):
        """sets of variables: if those of one of them are worth always the same, n may be one bit made wider, with something that is 0 at its side (`a[2] - p[n]`)"""
        inner = n["rhsp"][0] if n["type"] == "CONCAT" and number(n["lhsp"][0]) == 0 else n["lhsp"][0] if n["type"] == "EXTEND" else None
        if inner: return [frozenset()] if width(w, inner) == 1 else a_bit(inner)
        if n["type"] not in LEAVES: return []
        a, b = n["lhsp"][0], n["rhsp"][0]; return [found | read for one, other in ((a, b), *(((b, a),) if LEAVES[n["type"]] else ())) if (read := gather(other)[0]) is not None for found in a_bit(one)]

    def against_a_bit(x, above):
        """sets of variables: if those of one of them are worth always the same, these bits past the end are, all of them, digits x that are compared with one bit made wider (`v[9:8] == a`): then V3Const.cpp cuts both sides to one bit, and
        there makes logic of the comparison, that is 0 with an x. If they come from something that changes, or with -O0, they are 0 before that"""
        read = named(x["fromp"][0]); n = x
        while (read or stays(x["fromp"][0])) and above and above[0].get("dtypep") and not above[0]["type"].startswith("ASSIGN"):
            up, above = above; others = [z for z in parts(up) if z is not n]
            if up["type"] in BIT_COMPARED and len(others) == 1:
                return [found for more in a_bit(others[0]) if (found := read | more)] if width(w, n) > 1 else []
            for z in others:
                if gather(z)[0] is None: return []
                read |= gather(z)[0]
            n = up
        return []

    def apart_from_0(y, n, above):
        """n is in the part of a `?:`, or of an `if`, that is taken only when y is not 0 (`k == 0 ? 0 : a / k`)"""
        plain = lambda z: plain(z["lhsp"][0]) if z["type"] in ("EXTEND", "EXTENDS") else z; y = plain(y)   # noqa: E731
        while above:
            up, above = above; z = plain(up["condp"][0]) if up["type"] in ("COND", "IF") else {}; no = z.get("type") in ("LOGNOT", "EQ"); inside = up.get("elsep" if up["type"] == "COND" else "elsesp") if no else up.get("thenp" if up["type"] == "COND" else "thensp")
            if z and any(i is n for i in inside or ()):
                sides = [plain(z[k][0]) for k in ("lhsp", "rhsp")] if z["type"] in ("EQ", "NEQ") else []; one = next((i for i, j in (sides, sides[::-1]) if number(j) == 0), None) if sides else plain(z["lhsp"][0]) if z["type"] in ("LOGNOT", "REDOR") else z
                if one and same(one, y): return True
            n = up
        return False

    def brought(z):
        """the variables of what never changes in a chain of the same operator, or in a part of `{b, k}`: Verilator brings it out, beside what is at the side of the whole chain (`(a | k) << x` is `a << x | k << x`,
        `(a >> k) >> x` is `a >> k + x`, `x ^ {b, k}` is `{x ^ b, x ^ k}`)"""
        if z["addr"] not in pulled:
            shifts = ("SHIFTL", "SHIFTR", "SHIFTRS"); start = z
            while z["type"] in ("REPLICATE", "EXTEND", "EXTENDS"): z = (z.get("srcp") or z["lhsp"])[0]   # `({b, k})` is a REPLICATE of one time
            kinds = {*(shifts if z["type"] in shifts else (z["type"],)), "CONCAT"}; todo, out = [z] if z["type"] in ("AND", "OR", "XOR", "ADD", "SUB", "MUL", "MULS", "CONCAT", *shifts) else [], set()
            while todo:
                for i in parts(todo.pop()):
                    if i["type"] in kinds: todo.append(i)
                    elif (read := gather(i)[0]): out.add(read)
            z = start; pulled[z["addr"]] = frozenset(out)
        return pulled[z["addr"]]

    def anywhere(n, above):
        """each of the variables of the whole expression that has n: what a division by a 0 written there does to it depends on every rule that Verilator has for each operator, too many to follow them one by one, and nobody writes one in a true circuit"""
        while above and above[0].get("dtypep") and not above[0]["type"].startswith("ASSIGN"): n, above = above
        if n["addr"] not in singles: singles[n["addr"]] = {read for x in walk(n) if x["type"] in ("VARREF", "VARXREF") and (read := named(x))}
        return singles[n["addr"]]

    def beside(n, above):
        """the variables of what is at the side of n, or of something that n is in, up to the whole expression: one set for each operand, and one for each condition in it. Kept for each node: in a long chain of `?:` they are the same ones for all"""
        way = []
        while above and above[0].get("dtypep") and not above[0]["type"].startswith("ASSIGN") and n["addr"] not in near: way.append((n, above[0])); n, above = above
        found = near.get(n["addr"], frozenset())
        for n, up in way[::-1]:
            for z in (z for z in parts(up) if z is not n):
                if z["addr"] not in known: read, conditions = gather(z); known[z["addr"]] = (conditions | {read or frozenset()}) - {frozenset()}
            found = near[n["addr"]] = join({found, *(known[z["addr"]] for z in parts(up) if z is not n), *(brought(z) for z in parts(up) if z is not n and up["type"] != "COND")})   # nothing is done to a branch of a `?:`
        return found
    for m in t.wide.root.get("modulesp", []):
        todo = [(x, (), None) for v in m.values() if isinstance(v, list) for x in v if isinstance(x, dict)]
        while todo:
            x, around, above = todo.pop(); around = (x["loc"], *around) if x.get("loc") not in around[:1] else around; todo += [(y, around, (x, above)) for y in alive(t.wide, x, False, leaf)]   # above: (what it is an operand of, what that is an operand of...)
            k = x["lsbp"][0] if x["type"] == "SEL" else None; k = k and (number(k) if k["type"] != "SEL" or number(k["lsbp"][0]) != 0 or (low := begins(t.wide, k["fromp"][0]))[0] != low[1] else low[0] & ones(t.wide.shape(k["dtypep"]).width))   # -29, as many bits of it as the position has
            if k is not None:
                y = x["fromp"][0]
                while y["type"] in ("EXTEND", "EXTENDS"): y = y["lhsp"][0]
                if (s := t.wide.shape(y["dtypep"])) and k + t.wide.shape(x["dtypep"]).width > s.width:
                    if named(y): out.append(("sel", place(x), around, named(y)))
                    elif y["type"] == "CONST" or w.at.get(y.get("varp"), {}).get("isParam"): out.extend(("sel", place(x), around, read) for read in beside(x, above))   # of a constant: beside something that never changes Verilator has the whole expression to work out, and finds 0 where with -O0 it finds the bits
            if x["type"] in ("DIV", "DIVS", "MODDIV", "MODDIVS") and (same(x["lhsp"][0], x["rhsp"][0]) or span(t.wide, x["lhsp"][0], lambda *_: None) == (0, 0)) and named(x["rhsp"][0]): simple = walk(x["rhsp"][0]); low, high = span(t.wide, x["rhsp"][0], leaf); out += [("zero", place(x), around, named(x["rhsp"][0]), *(() if all(y["type"] in ("VARREF", "VARXREF", "EXTEND", "EXTENDS") for y in simple) else (True,)))] if low <= 0 <= high else []   # one variable has to be 0; what is made of them may be, or may have digits x
            elif x["type"] == "SEL" and k is None and (s := t.wide.shape(x["fromp"][0]["dtypep"])):
                if span(t.wide, x["lsbp"][0], leaf)[1] + t.wide.shape(x["dtypep"]).width > s.width and named(x["lsbp"][0]): out.append(("sel", place(x), around, named(x["lsbp"][0])))
            elif x["type"] in ("DIV", "DIVS", "MODDIV", "MODDIVS", "POWSS", "POWUS"):
                a, b = (span(t.wide, x[k][0], leaf) for k in ("lhsp", "rhsp")); y = x["lhsp" if x["type"][0] == "P" else "rhsp"][0]; low, high = a if x["type"][0] == "P" else b
                if low <= 0 <= high and named(y) and (x["type"][0] != "P" or b[0] < 0) and not (x["type"][0] != "P" and apart_from_0(y, x, above)): out.append(("zero", place(x), around, named(y), True))
                if x["type"] == "DIVS" and low <= -1 <= high and named(y) and a[0] == -(1 << t.wide.shape(x["dtypep"]).width - 1): out.append(("divs", place(x), around, named(x), True))
            if unsure(t.wide, x, leaf) and not masks(x, above) and not lets_go(x, above):   # beside something that never changes, or a value chosen by it: with -O0 Verilator does the sum with a 0
                out.extend(("zero", place(x), around, read, True) for read in (beside(x, above) if x["type"] in ("SEL", "CONST") else beside(x, above) | anywhere(x, above)))
                if x["type"] == "SEL": out.extend(("zero", place(x), around, read, True) for read in against_a_bit(x, above))
    return out


LEAVES = {"ADD": True, "SUB": False, "OR": True, "XOR": True, "SHIFTL": False, "SHIFTR": False}   # what gives back its first operand when the second one is 0, or also the other way round
ABSORB = {"SHIFTL": [("rhsp", "size")], "SHIFTR": [("rhsp", "size")], **dict.fromkeys(("AND", "LOGAND", "MUL", "MULS"), [("lhsp", 0), ("rhsp", 0)]), **dict.fromkeys(("OR", "LOGOR"), [("lhsp", "ones"), ("rhsp", "ones")]),
          **dict.fromkeys(("LTE", "GT"), [("lhsp", 0), ("rhsp", "ones")]), **dict.fromkeys(("GTE", "LT"), [("lhsp", "ones"), ("rhsp", 0)]),   # 0 <= a
          **dict.fromkeys(("DIV", "DIVS"), [("lhsp", 0)]), **dict.fromkeys(("MODDIV", "MODDIVS"), [("lhsp", 0), ("rhsp", 1)])}   # {operation: [(operand, what it has to be worth)]}: then the other operand does not matter
BIT_COMPARED = {"EQ", "NEQ", "LT", "LTE", "GT", "GTE", "EQCASE", "NEQCASE"}


def loses(t, x):
    """x: a power of a number with a sign. It is another one if the sign of its base is taken away: its bits are made wider in another way, or a shift to the right or a division in it is another one, or -1, that to a negative power is 1 or -1,
    becomes a large number, that gives 0"""
    any_ = lambda *_: None; low, high = span(t, x["lhsp"][0], any_); todo = [x["lhsp"][0]]   # noqa: E731
    while todo:   # what takes its sign from the base
        y = todo.pop(); op = y["type"]; inside = [y[k][0] for k in ("lhsp", "rhsp", "thenp", "elsep") if y.get(k)]
        if op in ("SHIFTRS", "DIVS", "MODDIVS") and any(span(t, z, any_)[0] < 0 for z in (inside[:1] if op == "SHIFTRS" else inside)) and not (op == "SHIFTRS" and span(t, inside[1], any_) == (0, 0)): return True
        if op in SHIFTS or op in ("SHIFTRS", "POWSS", "POWSU"): todo += inside[:1]
        elif op in ("ADD", "SUB", "MUL", "MULS", "DIVS", "MODDIVS", "NEGATE", "NOT", "AND", "OR", "XOR", "XNOR", "COND"): todo += inside
    return any(y["type"] == "EXTENDS" for y in walk(x["lhsp"][0])) or x["type"] == "POWSS" and span(t, x["rhsp"][0], any_)[0] < 0 and low <= -1 <= high


def masks(n, above):
    """n is in an item of a `casez`, or at the right of `==?`: its digits x and z are not a value. above: as in `still`"""
    while above:
        up, above = above
        if up["type"] == "CASEITEM": return any(n is x for x in up.get("condsp", [])) and above[0].get("caseType") in ("CASEZ", "CASEX", "CASEINSIDE")
        if up["type"] in ("EQWILD", "NEQWILD"): return n is up["rhsp"][0]
        n = up
    return False


def lets_go(n, above):
    """n is a z that a wire is given by itself, or in a branch of a `?:` (`assign b = en ? vss : 1'bz`): nothing is worked out from it"""
    if n["type"] != "CONST" or not re.search(r"'s?[hbod][z_]+$", n.get("name", ""), re.I): return False
    while above and above[0]["type"] == "COND" and n is not above[0]["condp"][0]: n, above = above
    return bool(above) and above[0]["type"].startswith("ASSIGN")


def at_least(t, k, leaf=lambda *_: None):
    """as `span`, for a position. A number there, and some bits taken from something, have no sign, whatever their type says: the bit 3'h4 is the fourth, not the one before the first by 4"""
    low, high = span(t, k, leaf)
    if k["type"] not in ("CONST", "SEL") or low >= 0 or k["type"] == "CONST" and number(k) is None: return low, high
    all_ = ones(t.shape(k["dtypep"]).width); return (low & all_,) * 2 if low == high else (0, all_)


def place_of(t, n, leaf=lambda *_: None):
    """the smallest and the largest position of the first bit that a selection takes"""
    return at_least(t, n["lsbp"][0], leaf)


def unsure(t, n, leaf):
    """a number that Verilator 5.054 works out with x digits in it: written so, divided by 0, or bits taken at a number from outside of a vector"""
    if n["type"] == "SEL" and (s := t.shape(n["fromp"][0]["dtypep"])):
        low, high = place_of(t, n, leaf)
        return low == high and not 0 <= low <= s.width - t.shape(n["dtypep"]).width
    return n["type"] == "CONST" and number(n) is None and not n["name"].startswith("'") or n["type"] in ("DIV", "DIVS", "MODDIV", "MODDIVS") and span(t, n["rhsp"][0], leaf) == (0, 0)


def chain(n):
    """the selections that this selection is made from (`g[i]` for `g[i][j]`)"""
    while (n := n["fromp"][0])["type"] == "SEL": yield n


def elements_of(t, n):
    """how many positions there are where this selection of one element, or of one bit, finds something; all those that its index may have when it is something else"""
    s = t.shape(n["fromp"][0].get("dtypep")); k = n["bitp"][0] if n["type"] == "ARRAYSEL" else n["lsbp"][0]
    return s.dims[0] if s and s.dims and n["type"] == "ARRAYSEL" else s.width if s and not s.dims and width(t, n) == 1 else 1 << t.shape(k["dtypep"]).width


def begins(t, n):
    """as `span`, for a position that Verilator has turned round because the vector goes up: 2 - 3 without a sign is -1"""
    a, b = (number(n[k][0]) for k in ("lhsp", "rhsp")) if n["type"] == "SUB" else (None, None); return span(t, n, lambda *_: None) if None in (a, b) else (a - b, a - b)


def outline(t, n):
    """the shape of what an element, or some bits, are taken from"""
    s = t.shape(n["fromp"][0].get("dtypep")); return s and (s.width, *s.dims)


def alive(t, n, every=True, leaf=lambda *_: None):
    """the nodes inside of this one (every: also those inside of them), without what comes after a condition that is known never to be true (`if (P > 0) m[P - 1] <= d`). leaf: as in `span`"""
    todo = [n]
    while todo:
        n = todo.pop(); dead = ()
        if n["type"] in ("IF", "COND") and n.get("condp"):
            low, high = span(t, n["condp"][0], leaf); dead = ("thensp", "thenp") if low == high == 0 else ("elsesp", "elsep") if low > 0 or high < 0 else ()
        found = [x for k, v in n.items() if isinstance(v, list) and k not in dead for x in v if isinstance(x, dict) and "type" in x]; yield from found
        if every: todo += found


def signed_source(n, names):
    """an expression of the source has a sign, if these variables do and the others do not"""
    op = n["type"]; both = [n[k][0] for k in ("lhsp", "rhsp", "thenp", "elsep") if n.get(k)]
    if op == "CONST": return "s" in n.get("name", "").partition("'" if "'" in n.get("name", "") else "?")[2]
    if op in ("VARREF", "PARSEREF", "MEMBERSEL"): return n["name"].split(".")[-1] in names
    if op in SHIFTS or op == "CASTPARSE" and n["dtp"][0]["type"] == "CONST": return signed_source(n["lhsp"][0], names)   # `3'(u ^ x)` has the sign of what is in it
    return op == "SIGNED" or op in ("ADD", "SUB", "MUL", "DIV", "MODDIV", "AND", "OR", "XOR", "COND", "NEGATE", "NOT") and all(signed_source(x, names) for x in both)


def worth_there(wide, x, written, sorted_):
    """of what the source writes as the index of x, once for each round of a `generate for`, what the index of this round may come from: when it is a number, those that are worth as much once they are cut.
    sorted_: what this function keeps between one call and the next: {(place of the index, bits): {what is left of the number: [index]}}"""
    k = x["bitp"][0] if x["type"] == "ARRAYSEL" else x["lsbp"][0]
    if not written: return [{}]
    if k["type"] != "CONST" or number(k) is None or len(written) == 1: return written[-1:]
    low = ones(wide.shape(k["dtypep"]).width); key = id(written), low
    if key not in sorted_:
        sorted_[key] = {}
        for y in written:
            if (v := literal(y)) is not None: sorted_[key].setdefault(v & low, {}).setdefault((y["name"], y["loc"]) if y["type"] == "CONST" else v, y)   # `x[i][j]`: the same i comes back once for each j
        sorted_[key] = {v: [*ys.values()] for v, ys in sorted_[key].items()}
    return sorted_[key].get(number(k) & low) or written[-1:]   # none: the array does not begin at 0


def cut(wide, x, source):
    """(the whole expression, the bits that the array needs) of the index of x, or None if nothing of it is lost"""
    k = x["bitp"][0] if x["type"] == "ARRAYSEL" else x["lsbp"][0] if x["type"] == "SEL" else None; written = source.get(x["loc"], {}); kind = written.get("type")
    if not k: return None
    w = wide.shape(k["dtypep"]).width
    if k["type"] == "CONST":
        if kind != "CONST" and (x := literal(written)) is not None: below = cast_below_0(written); written = {"type": "CONST", "name": f"64'h{x & ones(64):x}" if below is None else f"64'sh{below & ones(64):x}"}   # m[4'(7)]
        return (written, w) if number(written) is not None else None   # already cut: only the source has all of it
    y = k["lhsp"][0] if k["type"] == "EXTEND" else k; low = y["lhsp"][0] if y["type"] == "AND" else y
    if k["type"] not in ("SEL", "EXTENDS") and written and not positive(wide, y) and (number(low) is None or number(low) >> width(wide, y) - 1) and (v := [x for x in walk(y) if x["type"] in ("VARREF", "SEL", "ARRAYSEL") and positive(wide, x)]) and signed_source(written, {x["name"].split(".")[-1] for x in v if x["type"] == "VARREF"} | {x["name"] for x in walk(written) if x["type"] == "MEMBERSEL"}): return v[0], w   # v[((p >> 1) << 1) +: 2]: Verilator has made `p & 6` of it, and there the sign is lost
    if k["type"] != "SEL": return (k, w) if span(wide, k, lambda *_: None)[0] < 0 else None   # with a sign: Verilator takes the negative ones for large ones
    chosen = (k, w) if positive(wide, k) else None   # m[$signed(a[3:0])], or a field with a sign
    if number(k["lsbp"][0]) != 0: return chosen
    if k["loc"] != k["fromp"][0]["loc"] and k["loc"] not in {y["loc"] for y in (walk(written) if written else ()) if y["type"] in STILL}: return chosen   # a field of a struct, or bits that somebody has chosen
    inner = written
    while inner.get("type") in ("SIGNED", "UNSIGNED") and inner.get("lhsp"): inner = inner["lhsp"][0]   # m[$signed(3'(n))]
    size = inner["dtp"][0] if inner.get("type") == "CASTPARSE" else None
    if moved(k["fromp"][0]) or k["fromp"][0]["type"] == "SUB" and k["fromp"][0]["loc"] in (x["loc"], written.get("loc")) and kind != "SUB": return k["fromp"][0], w   # m[3'(n)] of an array [2:6]: Verilator takes 2 away, and what is left may be less than 0
    if size and size["type"] != "CONST":   # a size that nobody can work out here (it is made by a function): Verilator has, and if it is more than w the cast is still there, under the cut
        under = k["fromp"][0]; return (under, w) if under["type"] == "CASTWRAP" or under["type"] == "SEL" and under["loc"] == k["loc"] and number(under["lsbp"][0]) == 0 else chosen
    return chosen if size and ((number(size) or 0) <= w) and k["loc"] != x["loc"] else (k["fromp"][0], w)   # m[4'(n)]: the cut is that of the source


def fitting(t, place, index, leaf, key, array):
    """[(width, always)] of the array, among those of the indexes written at this place, that the index may be too large for, or always is. index: its value, if it is only one. leaf: as in `span`; key: what it knows; array: its shape,
    because another copy of the module may have another one. They are kept, because each round of a loop in each copy of a `generate` asks for the same ones"""
    asked = place, index is None, key, array
    if asked not in t.fits:
        fallen(t); found = t.fits[asked] = set() if index is None else {}; there = cuts(t).get(place, ())
        for x, w, many, _ in [y for y in there if y[3] == array] or (there if array not in t.outlines.get(place, ()) else ()):
            if t.fell.get(id(x)) == set(): continue   # whatever its value is, Verilator finds the right place, or none where there is none
            low, high = span(t.wide, x, leaf)
            if low != high and x["type"] == "SUB" and (away := number(x["rhsp"][0])) is not None: low, high = (y - away for y in span(t.wide, x["lhsp"][0], leaf))   # without a sign what is less than 0 is a number too large, and nothing is there either
            good = low >= many - (1 << w) and high < 1 << w   # y[a - 1] of a `reg [10:1] y`: what is less than 0 becomes 15, and nothing is there either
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


def cast_below_0(n):
    """the value of a number with a sign that a cast has made less than 0 (`2'(3)`, `2'(i)` where a `generate for` counts i), None for all the others"""
    if n.get("type") != "CASTPARSE" or None in (v := literal(n), bits := literal(n["dtp"][0])) or not bits: return None
    x = n["lhsp"][0]
    while x["type"] == "CASTPARSE": x = x["lhsp"][0]
    return v - (1 << bits) if x["type"] == "CONST" and re.search(r"[?']s", x["name"]) and v >> bits - 1 else None


def scaled(t, n):
    """the position of an element of more bits (`o[p] <= d` with a `logic [15:0][1:0] o`), made by Verilator from an index with a sign as if it had none"""
    y = n["rhsp"][0] if n["type"] == "MUL" and number(n["lhsp"][0]) is not None else {}
    if y.get("type") == "EXTEND" and (x := y["lhsp"][0])["type"] == "SUB" and moved(x): return any(z["type"] in ("EXTENDS", "VARREF") and positive(t, z) and span(t, z, lambda *_: None)[0] < 0 for z in walk(x))
    return y.get("type") == "EXTEND" and positive(t, y["lhsp"][0]) and span(t, y["lhsp"][0], lambda *_: None)[0] < 0


def moved(n):
    """the index that Verilator has turned into a position, because the vector does not begin at 0 (n is `index - 1`) or because it goes up (`15 - index`); None if n is something that the source writes. The number that it puts there has no
    size and no sign: one of the source without a size has a sign. With an index of more than 32 bits it has that size (position.falls looks whether it is one of the source)"""
    if n["type"] not in ("SUB", "ADD"): return None   # ADD: a vector that begins below 0
    return next((n[b][0] for a, b in (("rhsp", "lhsp"), ("lhsp", "rhsp")) if n[a][0]["type"] == "CONST" and re.match(r"\?32\?h|(3[3-9]|[4-9]\d|\d{3,})'h", n[a][0].get("name", ""))), None)


TURNED = "an index made of a sum, or of a difference, in a vector that does not begin at 0 or that goes up, or before a `-:` (`q[i + n]` with a `logic [8:1] q`): for the standard it has only its own bits, and after the last number it starts again from 0; Verilator, and this circuit, work it out with more bits, and take it for one past the end"


SIGNLESS = "an index with a sign, in a vector or an array that does not begin at 0 or that goes up (`v[n]` with 3 bits, a sign, and a `logic [7:-8] v`): for the standard it may be less than 0; Verilator, and this circuit, lose its sign when they work out the position, and another place is read or written"
PART_BELOW = "some bits of a vector, partly outside of it on the side of its lowest number (`v[u +: 2]` with u = 0 and a `logic [8:1] v`, or with u = -1): for the standard those that are inside are read, or written; Verilator, and this circuit, take none of them"


def fallen(t):
    """[(selection, what `position.falls` says)] for the selections of the tree of the pass `width` whose position Verilator has worked out from an index; t.fell: {id of each node that makes such a position: the same}"""
    if t.falls is None:
        cuts(t); t.falls, t.fell, kept, sources, budget = [], {}, {}, {}, [ENOUGH]; modules = lambda root: [m for v in root.values() if isinstance(v, list) for m in v if isinstance(m, dict)]   # noqa: E731
        numbers = {m.get("name"): {x["name"]: number(x["valuep"][0]) for x in m.get("stmtsp", []) if x["type"] == "VAR" and x.get("isParam") and x.get("valuep") and number(x["valuep"][0]) is not None} for m in modules(t.wide.root)}
        items = collections.defaultdict(dict)
        for x in walk(t.wide.root):
            if x["type"] == "ENUMITEM" and x.get("valuep"): items[x["name"]][x["valuep"][0].get("name")] = x["valuep"][0]
        items = {name: next(iter(values.values())) for name, values in items.items() if len(values) == 1}   # a name that two `enum` give to two numbers says nothing
        named = {m.get("name"): items | {x["name"]: x["valuep"][0] for x in walk(m) if x["type"] == "VAR" and x.get("isParam") and x.get("valuep") and number(x["valuep"][0]) is not None} for m in modules(t.wide.root)}
        for m, n in ((m, n) for m in modules(t.written()) for n in walk(m)):
            if n["type"] in ("SELBIT", "SELPLUS", "SELMINUS") and n.get("bitp"): sources.setdefault((m.get("name"), n["loc"]), []).append(n)
        for m in modules(t.wide.root):
            taken = [x for x in walk(m) if x["type"] in ("SEL", "ARRAYSEL")]; cut_ = {id(y) for x in taken for y in path_of(x["bitp"][0] if x["type"] == "ARRAYSEL" else x["lsbp"][0]) if y["loc"] == x["loc"]}   # Verilator's own cuts of a position
            taken = [x for x in taken if id(x) not in cut_]; guards = guarded(m); copies, seen = collections.Counter(x["loc"] for x in taken), collections.Counter(); living = {id(x) for x in alive(t.wide, m)}
            for x in taken:
                if not (there := sources.get((m.get("name"), x["loc"]))): continue
                turn = seen[x["loc"]]; seen[x["loc"]] += 1; k = x["bitp"][0] if x["type"] == "ARRAYSEL" else x["lsbp"][0]
                if id(x) not in living: continue
                if k["type"] == "CONST" or k["type"] in ("EXTEND", "EXTENDS") and k["lhsp"][0]["type"] == "CONST":
                    if all(elsewhere(t.wide, x, span(t.wide, k, lambda *_: None)[0] if k["type"] != "CONST" else number(k), y, named.get(m.get("name"), {})) for y in (there[turn:turn + 1] if len(there) == copies[x["loc"]] else there)): t.falls.append((x, {"number"}))
                    continue
                there = there[turn:turn + 1] if len(there) == copies[x["loc"]] else list({written_as(y): y for y in there}.values())   # each round of a `generate for` has its own numbers
                key = x["type"], x["loc"], written_as(k), x["fromp"][0].get("dtypep"), x.get("dtypep"), written_as(there[0]) if len(there) == 1 else None, tuple((written_as(c), yes) for c, yes in guards.get(id(x), ()))
                if key not in kept: kept[key] = found = next((y for y in (falls(t.wide, positive, x, y, moved, numbers.get(m.get("name"), {}), budget, len(there) == 1, guards.get(id(x), ())) for y in there) if y is not None), None)
                elif (found := kept[key]) is not None: found = found[0], found[1] and path_of(k)
                if found is None: continue
                t.falls.append((x, found[0]))
                for n in found[1]: t.fell[id(n)] = found[0]
    return t.falls


NUMBERED = "a number with a size of its own as an index, in a vector or an array that begins below 0 (`v[2'd2]` with a `logic [5:-2] v`): Verilator, and this circuit, work out the position with the bits of that number alone, and another place is read or written"


def elsewhere(wide, x, at, source, named):
    """the selection x, that starts at the position `at`, does not start where the index of the source says, a number that is one of a vector that begins below 0. named: {name of a parameter or of an `enum`: its value}"""
    k = source["bitp"][0]; d = wide.at.get(x["fromp"][0].get("dtypep"), {}); m = re.fullmatch(r"\[?(-?\d+):(-?\d+)\]?", d.get("declRange") or d.get("range") or ""); bits = 0
    if at is None or not m or min(a := int(m[1]), b := int(m[2])) >= 0: return False
    while k["type"] == "CASTPARSE" and (n := number(k["dtp"][0])): bits = n if not bits else min(bits, n); k = k["lhsp"][0]   # `2'(1)` has the sign of what is in it
    if k["type"] in ("VARREF", "PARSEREF", "ENUMITEMREF"): k = named.get(k["name"], {})
    if k.get("type") != "CONST" or (v := number(k)) is None or not (size := re.match(r"(?:(\d+)'|\?32\?)(s?)", k["name"])) or not (size[1] or bits): return False   # one without a size has 32 bits, that are always enough
    bits = bits or int(size[1]); v &= ones(bits); v -= (v >> bits - 1 << bits) if size[2] else 0; low, top = sorted((a, b)); w = width(wide, x)
    if not low <= v <= top: return False
    if x["type"] == "ARRAYSEL": return at != v - low
    if source["type"] == "SELBIT": return at != (v - low if a > b else top - v) * w
    return a > b and v - (w - 1) * (source["type"] == "SELMINUS") >= low and at != v - low - (w - 1) * (source["type"] == "SELMINUS")


def guarded(root):
    """{id of a selection: [(condition of a `? :` that it is a side of, whether it is the side of the true one)]}"""
    out, todo = {}, [(root, ())]
    while todo:
        n, above = todo.pop()
        if above and n["type"] in ("SEL", "ARRAYSEL"): out[id(n)] = above
        for k, v in n.items():
            if isinstance(v, list): here = (*above, (n["condp"][0], k == "thenp")) if n["type"] == "COND" and k in ("thenp", "elsep") else above; todo += [(x, here) for x in v if isinstance(x, dict) and "type" in x]
    return out


def turned_wide(t, every, note):
    """see TURNED, SIGNLESS and PART_BELOW"""
    known = {id(x): how for x, how in fallen(t)}; w = t.wide; consts = sizes(every)
    for x in walk(w.root):
        if x["type"] not in ("SEL", "ARRAYSEL"): continue
        if (how := known.get(id(x))) is not None:
            whole = x["fromp"][0]
            while whole["type"] in ("SEL", "ARRAYSEL"): whole = whole["fromp"][0]
            if "sign" in how or "negative" in how and whole.get("access") != "RD": note(SIGNLESS, x)
            if "bits" in how or "wrapped" in how and whole.get("access") != "RD": note(TURNED, x)
            if "part" in how: note(PART_BELOW, x)
            if "number" in how: note(NUMBERED, x)
            continue
        k = x["bitp"][0] if x["type"] == "ARRAYSEL" else x["lsbp"][0]
        while k["type"] in ("SEL", "EXTEND", "MUL"): k = k["fromp"][0] if k["type"] == "SEL" else k["lhsp"][0] if k["type"] == "EXTEND" else k["rhsp"][0]
        if (y := moved(k)) is None or not any(z["type"] in ("ADD", "SUB", "MUL", "NEGATE", "SHIFTL", "NOT", "XNOR") or z["type"].startswith("POW") for z in walk(y)): continue
        own = own_width(w, y, consts)
        if own < 32 and any(not 0 <= (r := span(w, z, lambda *_: None))[0] <= r[1] <= ones(own) for z in same_width(y)): note(TURNED, x)


def sizes(nodes):
    """{place of a number: the bits that it has where it is written}, for those that have a size"""
    return {n["loc"]: int(m[1]) for n in nodes if n["type"] == "CONST" and (m := re.match(r"(\d+)'", n.get("name", "")))}


def same_width(n):
    """an expression and the ones inside it whose bits, above the ones it should have, reach its result: `(a + b) >> 1` is small also when a + b is not"""
    yield n; op = n["type"]
    for k in ("lhsp", "rhsp") if op in ("DIV", "DIVS", "MODDIV", "MODDIVS", "AND", "OR", "XOR", "XNOR") else ("lhsp",) if op in ("SHIFTR", "SHIFTRS") else ("thenp", "elsep") if op == "COND" else (): yield from same_width(n[k][0])


def taken_from(t, place, low):
    """how many bits the index written at this place has, when it is some bits of a variable from the bit `low` on (`m[ad[11:2]]`): Verilator has made one selection of these and of its cut. None if it is something else"""
    found = cuts(t).get(place, ()); return max(width(t.wide, y[0]) for y in found) if found and all(y[0]["type"] == "SEL" and number(y[0]["lsbp"][0]) == low and y[0]["fromp"][0]["type"] == "VARREF" for y in found) else None


def signed_bits(t, place):
    """(the first bit, how many) of the index written at this place, when it is some bits of a variable that are read with a sign: a field of a struct, or `$signed(a[3:0])`. None if it is something else"""
    def first(x):
        """counted from the beginning of the variable: `f[1].i`"""
        low = 0
        while x["type"] == "SEL":
            a, b = span(t.wide, x["lsbp"][0], lambda *_: None)
            if a != b: return None
            low += a; x = x["fromp"][0]
        return low
    return next(((first(x), width(t.wide, x)) for x, *_ in cuts(t).get(place, ()) if x["type"] == "SEL" and not own_cut(t.wide, x) and positive(t.wide, x)), None)


def from_below(t, place):
    """an index with a sign has become the position of an element as if it had none"""
    return any(scaled(t.wide, y[0]) for y in cuts(t).get(place, ()))


def intact(t, place, here, signed=False):
    """the index that is run still has all the operations of the one of the source: Verilator has taken away none of the bits that are cut. `y[k++]` has by now a variable of Verilator's own in the place of `k++`"""
    left, own = {x["type"] for x in walk(here)}, any("__Vincrement" in x.get("name", "") for x in walk(here))

    def kept(x): return {x["type"]}.union(*(kept(y) for y in parts(x))) if not own or x["type"] != "EXPRSTMT" else set().union(*(kept(y) for y in x.get("resultp", [])))
    return (signed or not from_below(t, place)) and all(kept(y[0]) - PLAIN <= left for y in cuts(t).get(place, ()))


def constant_element(t, n):
    """the number, in the tree, that an element of a parameter is, or None. The place, in the tree, already starts from 0"""
    d = t.at.get(n["fromp"][0].get("varp"), {}); a = t.struct(t.at.get(d.get("dtypep"), {})); x = (d.get("valuep") or [{}])[0]; k = number(n["bitp"][0])
    if not d.get("isParam") or k is None or a.get("type") != "UNPACKARRAYDTYPE" or x.get("type") not in ("CONSARRAY", "INITARRAY"): return None
    size = t.shape(a["addr"]).dims[0]; found = {int(i.get("index", 0)): i["valuep"][0] for i in x.get("itemsp", x.get("initsp", []))}.get(k, (x.get("defaultp") or [None])[0]) if 0 <= k < size else None
    return found if found and found["type"] == "CONST" else None


def span(t, n, leaf):
    """the smallest and the largest value that an expression of the tree t may have; leaf: the same for a variable, or None"""
    shape = t.shape(n.get("dtypep")); w = shape.width if shape else 64; signed = not own_cut(t, n) and t.struct(t.at.get(n.get("dtypep"), {})).get("signed", False) or "'s" in n.get("name", "") or "?s" in n.get("name", "")
    whole = (-(1 << w - 1), (1 << w - 1) - 1) if signed else (0, (1 << w) - 1); op = n["type"]
    if op == "CONST":
        x = number(n)
        if x is None: return whole
        x -= x >> w - 1 << w if signed else 0; return x, x
    if op == "ARRAYSEL" and shape and not shape.dims and (x := constant_element(t, n)): return span(t, x, leaf)
    if shape is None or shape.dims or op == "ARRAYSEL": return whole   # an element of an array, not a number made of numbers
    if op == "VARREF":
        d = t.at.get(n.get("varp"), {}); given = (d.get("valuep") or [{}])[0] if d.get("isParam") else {}
        return span(t, given, leaf) if given.get("type") == "CONST" else leaf(n, w, signed) or (t.turns or {}).get(id(n), whole)
    if op == "SEL" and not signed and hasattr(leaf, "piece") and (found := leaf.piece(n, w)): return found
    if op == "FUNCREF": return leaf(n, w, signed) or whole   # the leaf is what comes out of it
    if op == "ENUMITEMREF": given = (t.at.get(n.get("itemp"), {}).get("valuep") or [{}])[0]; return span(t, given, leaf) if given.get("type") == "CONST" else whole
    if op == "REPLICATE" and (many := number(n["countp"][0])):   # `{x, y}` is one time, and `$signed({x, y})`
        low, high = span(t, n["srcp"][0], leaf); each = t.shape(n["srcp"][0]["dtypep"]).width
        if low == high and many * each == w: x = sum((low & ones(each)) << each * k for k in range(many)); x -= x >> w - 1 << w if signed else 0; return x, x
        if many > 1: return whole
        return (low, high) if not positive(t, n["srcp"][0]) and high <= whole[1] else whole
    if op == "INSIDE" and n.get("exprp"):   # `v inside {1, [4:7]}`, when all of them are known
        items = [(y["lhsp"][0], y["rhsp"][0]) if y["type"] == "INSIDERANGE" else (y, y) for y in n.get("itemsp", [])]; every = [n["exprp"][0], *(z for y in items for z in y)]; (x, top), *ends = [span(t, y, leaf) for y in every]
        return whole if x != top or any(a != b for a, b in ends) or min([x, *(a for a, _ in ends)]) < 0 or any(number(z) is None for z in every if z["type"] == "CONST") else (int(any(a[0] <= x <= b[0] for a, b in zip(ends[::2], ends[1::2]))),) * 2
    known = lambda k: leaf if op != "COND" or k == "condp" else narrowed(t, n["condp"][0], leaf, k == "thenp")   # noqa: E731
    inside = [with_sign(t, n[k][0], span(t, n[k][0], leaf)) if k in ("lhsp", "rhsp") and op in WITH_SIGN else span(t, n[k][0], known(k)) for k in ("condp", "lhsp", "rhsp", "fromp", "thenp", "elsep") if n.get(k)]; chosen = inside.pop(0) if n.get("condp") else (0, 1)
    if not inside: return whole
    a, b = inside[0][0], inside[0][1]; c, d = inside[1] if len(inside) > 1 else (0, 0); low, high = whole
    op = {"EQWILD": "EQ", "NEQWILD": "NEQ"}.get(op, op)   # `v inside {3, 5}`. With an x the number is not known
    if op in ("SUB", "XOR") and same(n["lhsp"][0], n["rhsp"][0]): return 0, 0
    if op == "ADD": low, high = a + c, b + d
    elif op in OF_BITS: low, high = (int(OF_BITS[op](a & ones(m), m)),) * 2 if a == b and (m := width(t, n["lhsp"][0])) else whole
    elif op == "CLOG2" and a >= 0: low, high = (max(x - 1, 0).bit_length() for x in (a, b))
    elif op == "SUB": low, high = a - d, b - c
    elif op in ("MUL", "MULS"): low, high = min(a * c, a * d, b * c, b * d), max(a * c, a * d, b * c, b * d)
    elif op == "EXTEND" and a < 0:   # zeros in front of a negative number
        if a < b or n["lhsp"][0]["type"] != "CONST": return whole   # an index that may be less than 0 is known by this: the place where it falls has all these bits
        low = high = a & ones(width(t, n["lhsp"][0]))
    elif op in ("EXTEND", "EXTENDS", "SIGNED", "UNSIGNED", "CASTWRAP"): low, high = a, b
    elif op == "NEGATE": low, high = -b, -a
    elif op == "REDOR": low, high = int(a > 0 or b < 0), int(not a == b == 0)
    elif op == "COND": low, high = (a, b) if chosen[0] > 0 or chosen[1] < 0 else (c, d) if chosen == (0, 0) else (min(a, c), max(b, d))
    elif op in COMPARED and min(a, c) < 0 and not all(positive(t, n[k][0]) for k in ("lhsp", "rhsp")): low, high = 0, 1   # one of the two has no sign: then -1 is the largest number
    elif op in SURE:
        (yes, no) = SURE[op](a, b, c, d); low, high = int(yes), int(not no)
    elif op == "SEL" and a == b and (at := span(t, n["lsbp"][0], leaf))[0] == at[1] >= 0: low = high = (a & ones(t.shape(n["fromp"][0]["dtypep"]).width)) >> at[0] & ones(w)
    elif op == "SEL" and (at := number(n["lsbp"][0])) is not None and (at == 0 or a >= 0 and b >> at <= ones(w)): low, high = a >> at, b >> at
    elif min(a, c) >= 0:
        if op.startswith("POW") and a == b and c == d < 64: low = high = a ** c
        elif op == "SHIFTL" and d < 64: low, high = a << c, b << d
        elif op in ("SHIFTR", "SHIFTRS"): low, high = a >> min(d, 64), b >> min(c, 64)
        elif op == "XOR" and a == b and c == d: low = high = a ^ c
        elif op == "AND" and a == b and c == d: low = high = a & c
        elif op in ("OR", "XOR"): low, high = max(a, c) if op == "OR" else 0, max((1 << max(b, d).bit_length()) - (1 << min(zeros_below(n["lhsp"][0]), zeros_below(n["rhsp"][0]))), 0)
        elif op == "AND": low, high = 0, min(b, d, *(ones(width(t, n[k][0]["lhsp"][0])) for k in ("lhsp", "rhsp") if n[k][0]["type"] == "EXTEND"))   # `g & e` with a sign only in e: it has zeros on the left
        elif op in ("MODDIV", "MODDIVS") and c > 0: low, high = (a % c,) * 2 if a == b and c == d else (0, min(b, d - 1))
        elif op in ("DIV", "DIVS") and c > 0: low, high = a // d, b // c
        elif op == "CONCAT": m = t.shape(n["rhsp"][0]["dtypep"]).width; low, high = a << m | c, b << m | d
    if low == high and shape and not whole[0] <= low <= whole[1] and op in ("ADD", "SUB", "MUL", "MULS", "NEGATE", "SHIFTL"): low &= ones(w); low = high = low - (low >> w - 1 << w if signed else 0)   # a number, without the bits that come out
    return (low, high) if whole[0] <= low and high <= whole[1] else whole


def zeros_below(n):
    """how many bits at the bottom are 0 whatever the variables are worth: 6 for `p << 6`"""
    if n["type"] == "CONST": x = number(n); return (x & -x).bit_length() - 1 if x else 64 if x == 0 else 0
    if n["type"] == "EXTEND": return zeros_below(n["lhsp"][0])
    if n["type"] == "SHIFTL" and (x := number(n["rhsp"][0])) is not None: return min(x + zeros_below(n["lhsp"][0]), 64)
    return min(zeros_below(n["lhsp"][0]) + zeros_below(n["rhsp"][0]), 64) if n["type"] in ("MUL", "MULS") else 0


MIRROR = {"LT": "GT", "GT": "LT", "LTE": "GTE", "GTE": "LTE", "EQ": "EQ"}
OPPOSITE = {"LT": "GTE", "GTE": "LT", "GT": "LTE", "LTE": "GT"}


def narrowed(t, n, leaf, yes):
    """what `leaf` says of the variables where the condition n is true (yes) or false: `i < 4 ? i : 0` never takes a larger i"""
    ends, todo = {}, [(n, yes)]
    while todo:
        x, yes = todo.pop(); op = x["type"]
        if op in ("LOGNOT", "NOT") and width(t, x) == 1: todo.append((x["lhsp"][0], not yes)); continue
        if op in ("LOGAND", "AND") and yes and width(t, x) == 1 or op in ("LOGOR", "OR") and not yes and width(t, x) == 1: todo += [(x[k][0], yes) for k in ("lhsp", "rhsp")]; continue
        sign = op.endswith("S") and op[:-1] in MIRROR; op = op[:-1] if sign else op
        for a, b, way in (("lhsp", "rhsp", op), ("rhsp", "lhsp", MIRROR.get(op))) if op in MIRROR else ():
            v, way = x[a][0], way if yes else OPPOSITE.get(way)
            while v["type"] in ("EXTEND", "EXTENDS"): v = v["lhsp"][0]
            if v["type"] != "VARREF" or way is None or not (s := t.shape(v.get("dtypep"))) or s.dims or positive(t, v): continue   # one with a sign may be less than 0
            low, high = span(t, x[b][0], leaf); old = ends.get(v.get("varp"), (0, 1 << 64))
            if low >= 0: ends[v.get("varp")] = max(old[0], low + (way == "GT") if way in ("GT", "GTE", "EQ") else 0), min(old[1], high - (way == "LT") if way in ("LT", "LTE", "EQ") else 1 << 64)
    if not ends: return leaf

    def inside(y, w, signed):
        found = leaf(y, w, signed)
        if y.get("varp") not in ends or y["type"] != "VARREF": return found
        a, b = found or (t.turns or {}).get(id(y), (0, (1 << w) - 1)); low, high = ends[y["varp"]]; a, b = max(a, low), min(b, high); return (a, b) if a <= b else found   # never here: any answer is right
    return inside


def own_cut(t, n):
    """the bits that an array needs of an index, cut by Verilator: they have no sign, also when it writes there the one of the whole index. A cut of the source has a place of its own (`$signed(a[3:0])`), or is in t.casts (`3'(a - b)`)"""
    return n["type"] == "SEL" and n["loc"] == n["fromp"][0]["loc"] and (n["fromp"][0]["type"] == "VARREF" if t.casts is None else n["loc"] not in t.casts)


WITH_SIGN = {"LTS", "GTS", "LTES", "GTES", "DIVS", "MODDIVS", "MULS", "EXTENDS"}   # they read their operands with a sign, whatever these are


def with_sign(t, n, found):
    """the ends of a number, if it is read with a sign: `$signed({c, n})`, of which Verilator leaves only `{c, n}`"""
    w = s.width if (s := t.shape(n.get("dtypep"))) and not s.dims else 64; top = 1 << w - 1; return found if found[1] < top else (-top, top - 1)


def positive(t, n):
    """this operand has a sign"""
    return bool(t.struct(t.at.get(n.get("dtypep"), {})).get("signed")) or bool(re.search(r"['?]s", n.get("name", "") if n["type"] == "CONST" else ""))


def own_width(t, n, consts):
    """the bits that an expression has by itself for the standard, before Verilator makes it wider for what is around it. consts: those of the numbers, as they are written"""
    if n["type"] in ("EXTEND", "EXTENDS"): return own_width(t, n["lhsp"][0], consts)
    if n["type"] == "CONST": return consts.get(n["loc"], 32)
    if n["type"] in ("ADD", "SUB", "MUL", "MULS", "DIV", "DIVS", "MODDIV", "MODDIVS", "AND", "OR", "XOR"): return max(own_width(t, n[k][0], consts) for k in ("lhsp", "rhsp"))
    if n["type"] == "COND": return max(own_width(t, n[k][0], consts) for k in ("thenp", "elsep"))
    if n["type"] in ("NEGATE", "NOT", *SHIFTS) or n["type"].startswith("POW"): return own_width(t, n["lhsp"][0], consts)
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
