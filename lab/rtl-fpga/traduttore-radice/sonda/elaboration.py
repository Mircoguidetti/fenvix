"""Everything that decides the shape of the circuit is computed twice, once by each program, before any of our tables: parameters, widths, branches of
`generate`. Here the two results are compared, module copy by module copy, and the converter stops if they are not the same.
circt-verilog -g prints every parameter with its value; Verilator keeps them in the tree it writes after the widths."""
import re
import struct
from collections import Counter

from normalize import TOKEN
from radice import CB, W_CIRCT, esegui

LINE = re.compile(r"\s*(?:(%[\w.$\\\"-]+) = )?([\w.]+)\s?(.*?)(?: loc\((#loc\d+)\))?$")
WORDS = {"integer": 32, "int": 32, "time": 64, "longint": 64, "shortint": 16, "byte": 8, "real": 64, "string": 0}


class Different(Exception): pass


def split(t):
    """the pieces of `a, b<c, d>, e` at the outer level"""
    out, depth, start = [], 0, 0
    for i, c in enumerate(t):
        depth += (c in "<{(") - (c in ">})")
        if c == "," and not depth: out.append(t[start:i].strip()); start = i + 1
    return out + [t[start:].strip()] if t.strip() else []


def bits(t):
    """total width of a type as circt-verilog writes it; None if it has none (class, event, queue)"""
    t = t.strip().removeprefix("!moore.")
    if re.fullmatch(r"[li]\d+", t): return int(t[1:])
    if t in ("f64", "time"): return 64
    if t == "f32": return 32
    if t == "string": return 0
    m = re.fullmatch(r"(?:u?array)<(\d+) x (.*)>", t)
    if m: w = bits(m.group(2)); return None if w is None else int(m.group(1)) * w
    m = re.fullmatch(r"(u?)(struct|union)<\{(.*)\}>", t)
    if m:
        ws = [bits(x.split(": ", 1)[1]) for x in split(m.group(3))]
        return None if None in ws else sum(ws) if m.group(2) == "struct" else max(ws)
    return None


def circt_side(text, position):
    """{module: {"parameters": [(name, width, value)], "variables": [(name, width)], "operations": Counter of (operation, type, place)}}; parameters of a package are under its name"""
    out, now, value = {}, None, {}
    for l in text.split("\n"):
        m = re.match(r"\s*moore\.module (?:private )?@(\"[^\"]*\"|\S+?)\(", l)
        if m:
            now = out.setdefault(m.group(1).strip('"'), {"parameters": [], "variables": [], "operations": Counter()}); value = {}
            head = l[m.end():]; depth, i = 1, 0
            while depth and i < len(head): depth += (head[i] == "(") - (head[i] == ")"); i += 1
            now["ports"] = {q.group(1).strip('"'): bits(q.group(2)) for x in split(head[:i - 1]) for q in [re.match(r"(?:in|out|inout) %?(\"[^\"]*\"|\S+) : (.*)$", x)] if q}; continue
        if re.match(r"\s*(?:func\.func|moore\.class|moore\.coroutine)", l): now = None; continue
        m = LINE.match(l)
        if not m: continue
        name, op, rest, lo = m.groups()
        if now is not None and position.get(lo): now["operations"][(op, rest.rsplit(" : ", 1)[-1], position[lo])] += 1
        if op == "dbg.variable":
            q = re.match(r'"((?:[^"\\]|\\.)*)", (\S+) : (.*)$', rest); full = q.group(1); where = now
            if "::" in full and now is None: k, full = full.split("::", 1); where = out.setdefault(k, {"parameters": [], "variables": [], "operations": Counter()})
            if where is not None: where["parameters"].append((full, bits(q.group(3)), value.get(q.group(2))))
        elif op == "moore.constant": q = re.match(r"(\S+) : ([li])(\d+)$", rest); value[name] = digits(q.group(1), int(q.group(3))) if q else None
        elif op == "moore.constant_real": value[name] = real(rest.split(" : ")[0])
        elif op in ("moore.array_create", "moore.struct_create", "moore.sbv_to_packed", "moore.int_to_logic", "moore.logic_to_int", "moore.concat"):
            value[name] = together([value.get(x) for x in re.findall(r"%[\w.$]+", rest.split(" : ")[0])])
        elif op == "moore.constant_string": value[name] = written(rest.rsplit(" : ", 1)[0][1:-1], 16)
        elif op in ("moore.packed_to_sbv", "moore.int_to_string"): value[name] = value.get(rest.split(" : ")[0])
        elif now is not None and op in ("moore.net", "moore.variable") and re.match(r"    \S", l): now["variables"].append((position.get(lo, (0, 0))[:2], name, bits(re.sub(r"^(?:.* )?<(.*)>$", r"\1", rest.split(" : ", 1)[-1]))))
    return out


def together(xs):
    """the value of an array or of a struct: bits if everything in it is bits, otherwise the list of the values"""
    if not xs or None in xs: return None
    return "".join(xs) if all(isinstance(x, str) for x in xs) else tuple(xs)


def written(t, base):
    """a string, from the way circt-verilog (base 16) or Verilator (base 8) writes it"""
    def one(m):
        k = m.group(1)
        return {"n": "\n", "t": "\t", "\\": "\\", '"': '"'}.get(k) or chr(int(k, base))
    known = r'\\([0-9A-Fa-f]{2}|[\\"nt])' if base == 16 else r'\\([0-7]{3}|[\\"nt])'
    return ("string", re.sub(known, one, t)) if "\\" not in re.sub(known, "", t) else None


def digits(t, w):
    if t[0] == "b" or t.startswith("-b"): return t.lstrip("-b").upper().rjust(w, "0")[-w:]
    if t[0] == "h": return "".join(c * 4 if c in "XZ" else f"{int(c, 16):04b}" for c in t[1:].upper()).rjust(w, "0")[-w:]
    return f"{int(t) % (1 << w):0{w}b}" if re.fullmatch(r"-?\d+", t) else None


def real(t): return struct.unpack(">d", bytes.fromhex(t[2:].zfill(16)))[0] if t.startswith("0x") else float(t)


def verilator_side(tree, const_bits):
    ad, todo = {}, [tree]
    while todo:
        x = todo.pop()
        if isinstance(x, dict):
            if "addr" in x: ad[x["addr"]] = x
            todo.extend(v for v in x.values() if isinstance(v, (dict, list)))
        elif isinstance(x, list): todo.extend(x)

    def width(n):
        d = ad.get(n.get("dtypep"), {}) if "type" in n and n.get("type") not in KINDS else n
        t = d.get("type")
        if t in ("REFDTYPE", "ENUMDTYPE", "CONSTDTYPE", "DEFIMPLICITDTYPE") and d.get("refDTypep"): return width(ad.get(d["refDTypep"], {}))
        if t == "BASICDTYPE":
            if d.get("range"): a, b = d["range"].split(":"); return abs(int(a) - int(b)) + 1
            return WORDS.get(d.get("keyword"), 1 if d.get("keyword") in ("logic", "bit", "LOGIC_IMPLICIT", None) else None)
        if t in ("PACKARRAYDTYPE", "UNPACKARRAYDTYPE"): a, b = d["declRange"][1:-1].split(":"); w = width(ad.get(d["refDTypep"], {})); return None if w is None else w * (abs(int(a) - int(b)) + 1)
        if t in ("STRUCTDTYPE", "UNIONDTYPE", "NODEUORSTRUCTDTYPE"):
            ws = [width(ad.get(x.get("refDTypep") or x.get("dtypep"), {})) for x in d.get("membersp", [])]
            return None if None in ws or not ws else sum(ws) if t == "STRUCTDTYPE" else max(ws)
        return None

    def content(v, w):
        if v.get("type") == "CONST":
            t = v.get("name", "")
            if t[:2] == t[-2:] == '\\"' and len(t) > 3: return written(t[2:-2], 8)
            if re.fullmatch(r"-?[\d.]+(?:e[-+]?\d+)?|-?inf", t): return float(t)
            return const_bits(v, w)
        if v.get("type") == "CONSARRAY":   # by index, while circt-verilog writes them from the left
            d = ad.get(v.get("dtypep"), {})
            while d.get("type") in ("REFDTYPE", "CONSTDTYPE") and d.get("refDTypep"): d = ad.get(d["refDTypep"], {})
            if d.get("type") != "UNPACKARRAYDTYPE": return None
            a, b = (int(x) for x in d["declRange"][1:-1].split(":")); w = width(ad.get(d["refDTypep"], {})); items = {x.get("index", 0): x["valuep"][0] for x in v.get("itemsp", [])}; rest = (v.get("defaultp") or [{}])[0]
            xs = [content(items.get(k, rest), w) for k in range(abs(a - b) + 1)]; return together(xs[::-1] if a > b else xs)
        return None
    out = {}
    for m in tree["modulesp"]:
        now = out[m["name"]] = {"parameters": [], "variables": [], "assignments": Counter(), "genvars": set(), "instances": set(), "ports": {}, "original": m.get("origName") or m["name"]}

        def walk(n, inside):
            t = n.get("type")
            if t in ("FUNC", "TASK", "CLASS", "TYPEDEF", "NODEFTASK"): return
            if t == "GENBLOCK" and re.search(r"\[-?\d+\]$", n.get("name", "")): now["parameters"].append(("#", None, int(re.search(r"\[(-?\d+)\]$", n["name"]).group(1))))
            if t == "VAR" and n.get("varType") == "GENVAR": now["genvars"].add(n["name"])
            elif t == "VAR" and n.get("isParam"): w = width(n); v = (n.get("valuep") or [{}])[0]; now["parameters"].append((n["name"], w, content(v, w)))
            elif t == "VAR" and not inside: (now["ports"].__setitem__(n["name"], width(n)) if n.get("direction") not in (None, "NONE") else now["variables"].append((place(n), n["name"], width(n))))
            if t == "CELL": now["instances"].add(place(n))
            if (t or "").startswith("ASSIGN"): now["assignments"][place(n)] += 1
            for v in n.values():
                if isinstance(v, list):
                    for x in v:
                        if isinstance(x, dict): walk(x, inside or t in ("ALWAYS", "INITIAL", "FINAL", "INITIALSTATIC"))
        walk(m, False)
    return out


SAME_VALUE = {"zext", "sext", "trunc", "int_to_logic", "logic_to_int", "sbv_to_packed", "packed_to_sbv", "conversion"}   # may be there or not, following the widths
KINDS = {"REFDTYPE", "ENUMDTYPE", "CONSTDTYPE", "DEFIMPLICITDTYPE", "BASICDTYPE", "PACKARRAYDTYPE", "UNPACKARRAYDTYPE", "STRUCTDTYPE", "UNIONDTYPE"}


def place(n): m = re.match(r"\w+,(\d+):(\d+)", n.get("loc", "")); return (int(m.group(1)), int(m.group(2))) if m else (0, 0)


def generated(first):
    """{original module: places of the assignments written inside a `generate`}, taken from every branch"""
    out = {}

    def walk(n, module, inside, parent=None):
        t = n.get("type")
        if t == "MODULE": module = n.get("origName") or n["name"]
        if t in ("FUNC", "TASK"): return
        inside = inside or t in ("GENIF", "GENCASE", "GENFOR")
        if inside and (t or "").startswith("ASSIGN") and parent != "GENFOR": out.setdefault(module, set()).add(place(n))
        for v in n.values():
            if isinstance(v, list):
                for x in v:
                    if isinstance(x, dict): walk(x, module, inside, t)
    walk(first, None, False)
    return out


def compare(circt, verilator, pairs, places, ends, blocks):
    """pairs: {module of circt-verilog: modules of Verilator}"""
    for a, bs in pairs.items():
        for b in bs:
            c, v = circt.get(a), verilator.get(b)
            if c is None or v is None: raise Different(f"module {a}: not found in {'circt-verilog -g' if c is None else 'the tree of Verilator'}")
            ours = [("#", None, int(x, 2) - (1 << 32 if x[0] == "1" else 0)) if n in v["genvars"] and isinstance(x, str) and set(x) <= {"0", "1"} else (n, w, x) for n, w, x in c["parameters"]]
            if len(ours) != len(v["parameters"]): raise Different(f"module {v['original']}: circt-verilog has {len(ours)} parameters and Verilator {len(v['parameters'])} [{[x[0] for x in ours][:12]} {[x[0] for x in v['parameters']][:12]}]")
            for (n, w, x), (n2, w2, x2) in zip(ours, v["parameters"]):
                if (n == "#") != (n2 == "#"): raise Different(f"module {v['original']}: `generate for` with a different number of rounds")
                if x is None or x2 is None: raise Different(f"module {v['original']}, parameter {n}: a value that this program cannot read, in {'circt-verilog' if x is None else 'Verilator'}")
                if not same(x, x2): raise Different(f"module {v['original']}, parameter {n}: {show(x)} for circt-verilog, {show(x2)} for Verilator")
            for n, w2 in v["ports"].items():
                w = c["ports"].get(n)
                if w is not None and w2 is not None and w != w2: raise Different(f"module {v['original']}, port {n}: {w} bits for circt-verilog, {w2} for Verilator")
            ours, theirs = {}, {}
            for d, side in ((ours, c), (theirs, v)):
                for p, n, w in side["variables"]:
                    if side is v or re.sub(r"_\d+$", "", n[1:]) not in v["ports"] and n[1:] not in v["ports"]: d.setdefault(p, []).append((w, n))   # the variable behind a port has its width
            for p in sorted((ours.keys() | theirs.keys()) - v["instances"]):   # the variables of an interface are at the place of its instance
                x, y = ours.get(p, []), theirs.get(p, [])
                if len(x) != len(y): raise Different(f"module {v['original']}, line {p[0]}: {(x or y)[0][1]} declared {len(x)} times by circt-verilog and {len(y)} by Verilator")
                for (w, n), (w2, n2) in zip(x, y):
                    if w is not None and w2 is not None and w != w2: raise Different(f"module {v['original']}, {n2}: {w} bits for circt-verilog, {w2} for Verilator")
            if not places.get(v["original"]): continue
            by_line, written_by = {}, Counter()
            for (op, kind, q), k in c["operations"].items():
                if op.removeprefix("moore.") not in SAME_VALUE: by_line.setdefault(q[0], Counter())[(op, kind if op == "moore.constant" else "", q[:2])] += k   # the types change from one round of a `generate for` to the next; the same constant can be there twice with two types
                if op.endswith("_assign"): written_by[q] += k
            for p in sorted(places[v["original"]]):
                want = v["assignments"].get(p, 0)
                around = [q for q in written_by if q[:2] <= p < q[2:]]   # in a process: the assignment itself, the smallest one around this place
                if around and written_by[min(around, key=lambda q: (q[2] - q[0], q[3] - q[1]))] == want: continue
                n = min((k for row in range(p[0], ends[p][0] + 1) for (op, kind, q), k in by_line.get(row, {}).items() if p <= q <= ends[p]), default=0)   # what is written once is there once
                if n == want: continue
                # `assign a = other.name` leaves nothing at its own place: circt-verilog puts it at the `begin` of its block, with the other assignments of the block
                block = blocks.get(p)
                if not n and block and sum(k for (op, kind, q), k in c["operations"].items() if op == "moore.assign" and q[:2] == block) == sum(v["assignments"].get(q, 0) for q in places[v["original"]] if blocks.get(q) == block): continue
                raise Different(f"module {v['original']}, line {p[0]}: assignment built {n} times by circt-verilog and {want} by Verilator")


def same(x, y):
    if isinstance(x, tuple) and isinstance(y, tuple): return len(x) == len(y) and all(map(same, x, y))
    return x == y or isinstance(x, float) and isinstance(y, float) and abs(x - y) <= 1e-5 * abs(x)


def show(x): return x if not isinstance(x, str) else f"{len(x)}'b{x}" if len(x) < 9 or set(x) - {"0", "1"} else f"{len(x)}'h{int(x, 2):x}"


def check(T, top, width_tree, first_tree, pairs, const_bits):
    text = esegui([CB + "circt-verilog", "-g", "--import-only", "--mlir-print-debuginfo", "--timescale=1ns/1ps", f"--top={top}", *W_CIRCT, T])
    position = {}
    for l in text.split("\n"):
        m = re.match(r'(#loc\d+) = loc\("(?:[^"\\]|\\.)*":(\d+):(\d+)(?: to (?:(\d+))?:(\d+))?\)$', l)
        if m: a, b = int(m.group(2)), int(m.group(3)); position[m.group(1)] = (a, b, int(m.group(4) or a), int(m.group(5) or b))
    circt = circt_side(text, position); verilator = verilator_side(width_tree, const_bits); pairs = dict(pairs)
    for k in circt:   # packages
        if k not in pairs and k in verilator: pairs[k] = {k}
    places = generated(first_tree); source = open(T).read(); lines = source.split("\n"); ends, blocks, opened, events = {}, {}, [], []
    row, start = 1, 0
    for m in TOKEN.finditer(source):
        if m.group() not in ("begin", "end"): continue
        named = re.compile(r"begin\s*:\s*").match(source, m.start()); at = named.end() if named else m.start()   # circt-verilog gives the place of the name
        row += source.count("\n", start, at); start = at; events.append(((row, at - source.rfind("\n", 0, at)), m.group()))
    for p, what in sorted(events + [(p, "") for p in set().union(*places.values())]):   # the innermost `begin` around every assignment
        if what == "begin": opened.append(p)
        elif what == "end": opened = opened[:-1]
        elif opened: blocks[p] = opened[-1]
    for p in set().union(*places.values()):   # where the statement of every assignment ends
        row, k = p[0], lines[p[0] - 1].find(";", p[1] - 1)
        while k < 0 and row < len(lines): row += 1; k = lines[row - 1].find(";")
        ends[p] = (row, k + 1)
    compare(circt, verilator, pairs, places, ends, blocks)
