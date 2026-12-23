"""Constants computed from x or z digits, or with a division by zero, inside parameters, enum values, ranges and generate conditions. The two
programs give them different values (`8'b1x >= 1`, `byte'(1'bx)`), and there the difference changes the shape of the circuit. The converter stops.
A plain `localparam DC = 4'bxx01;`, also inside { }, is fine: both programs keep the digits."""
import re

X = re.compile(r"['?](?:s?[bodh][0-9a-f_]*[xz]|[xz]$)", re.I)   # Verilator writes 4'bx0 or, without a width, ?32?bx0
TYPES = {"BASICDTYPE", "REFDTYPE", "PACKARRAYDTYPE", "UNPACKARRAYDTYPE", "ENUMDTYPE", "STRUCTDTYPE", "UNIONDTYPE", "RANGE", "PARAMTYPEDTYPE", "MEMBERDTYPE", "BRACKETARRAYDTYPE", "CONSTDTYPE"}
TWO_STATES = {"byte", "shortint", "int", "longint", "bit"}
BINARY = {"ADD": lambda a, b: a + b, "SUB": lambda a, b: a - b, "MUL": lambda a, b: a * b, "MULS": lambda a, b: a * b, "DIV": lambda a, b: a // b if b else None, "DIVS": lambda a, b: a // b if b else None,
          "MODDIV": lambda a, b: a % b if b else None, "MODDIVS": lambda a, b: a % b if b else None, "SHIFTL": lambda a, b: a << b if 0 <= b < 999 else None, "SHIFTR": lambda a, b: a >> b if b >= 0 else None, "POW": lambda a, b: a ** b if 0 <= b < 999 else None,
          "GT": lambda a, b: a > b, "LT": lambda a, b: a < b, "GTE": lambda a, b: a >= b, "LTE": lambda a, b: a <= b, "EQ": lambda a, b: a == b, "NEQ": lambda a, b: a != b, "LOGAND": lambda a, b: bool(a and b), "LOGOR": lambda a, b: bool(a or b)}


SPREAD = {"ADD", "SUB", "MUL", "MULS", "DIV", "DIVS", "MODDIV", "MODDIVS", "NEGATE"}   # one x digit makes the whole result x, in both programs


class Doubt(Exception):
    """(line, reason)"""


def kids(n): return [x for v in n.values() if isinstance(v, list) for x in v if isinstance(x, dict)]
def line(n): return n.get("loc", "?,0:").split(",")[1].split(":")[0]


def number(n):
    m = re.search(r"['?](s?)([bodh])([0-9a-f_]+)$", n.get("name") or "", re.I)
    if not m: return None
    v = int(m.group(3).replace("_", ""), {"b": 2, "o": 8, "d": 10, "h": 16}[m.group(2).lower()])
    w = re.match(r"\??(\d+)", n["name"])
    return v - (1 << int(w.group(1))) if m.group(1) and w and v >> int(w.group(1)) - 1 else v


def parameters(tree):
    """{original module name: [{parameter: value}, one for every copy]} after Verilator has computed them"""
    out = {}
    def walk(n, env):
        if n.get("type") in ("MODULE", "PACKAGE", "IFACE", "CLASS"): 
            env = {}
            for k in {n.get("origName") or n["name"], n["name"]}: out.setdefault(k, []).append(env)
        if n.get("type") == "VAR" and n.get("isParam") and n.get("valuep"): env[n["name"]] = number(n["valuep"][0]) if n["valuep"][0].get("type") == "CONST" else None
        for x in kids(n): walk(x, env)
    walk(tree, {})
    return out


def check(before, after):
    """before: tree before the parameters are computed; after: a tree with their values. Returns the parameters and enum items whose value
    depends on x digits, by name; raises Doubt where the shape of the circuit depends on them"""
    values, names = parameters(after), {}
    shared = {}
    for envs in values.values():
        for env in envs:
            for k, v in env.items(): shared.setdefault(k, set()).add(v)

    def value(n, env):
        t = n.get("type")
        if t == "CONST": return number(n)
        if t in ("VARREF", "VARXREF"):
            if n["name"] in env: return env[n["name"]]
            return next(iter(shared[n["name"]])) if len(shared.get(n["name"], ())) == 1 else None
        a = [value(x, env) for x in kids(n) if x.get("type") not in TYPES]
        if t == "COND": return None if len(a) != 3 or a[0] is None else a[1] if a[0] else a[2]
        if None in a: return None
        if t in BINARY and len(a) == 2: return BINARY[t](*a)
        if t == "NEGATE": return -a[0]
        if t == "CLOG2": return max(a[0] - 1, 0).bit_length()
        if t in ("CAST", "CASTSIZE", "SIGNED", "UNSIGNED", "CASTPARSE") and a: return a[0]
        return None

    def level(n, module):
        """0: no x digits. 1: x only if a divisor that we cannot compute is zero. 2: x digits, the same in the two programs. 3: made from x digits
        by an operation that the two programs may compute differently"""
        t = n.get("type")
        if t == "CONST": return 2 if X.search(n.get("name") or "") else 0
        if t in ("VARREF", "VARXREF", "ENUMITEMREF"): return names.get(n.get("name"), 0)
        inner = [x for x in kids(n) if x.get("type") not in TYPES]
        found = [level(x, module) for x in inner]; top = max(found, default=0)
        if t in ("DIV", "DIVS", "MODDIV", "MODDIVS") and len(inner) == 2 and not top:
            divisors = [value(inner[1], env) for env in values.get(module) or [{}]]
            return 2 if 0 in divisors else 1 if None in divisors else 0
        if t in SPREAD or t == "CONCAT" or t == "REPLICATE" and not found[-1] or t == "COND" and not found[0]: return top
        if t in ("EQCASE", "NEQCASE", "ISUNKNOWN") and top < 3: return 0
        return 3 if top else 0

    def walk(n, module):
        t = n.get("type")
        if t in ("MODULE", "PACKAGE", "IFACE", "CLASS"):
            module = n["name"]
            if module not in values and t == "MODULE": return   # not part of this chip
        if t == "VAR" and n.get("isParam") and module in values and not any(n["name"] in env for env in values[module]): return   # in a generate branch that is not taken
        if t == "VAR" and n.get("isParam") or t == "ENUMITEM":
            for v in n.get("valuep", []):
                x = level(v, module) if v.get("type") not in TYPES else 0
                if x == 1: x = 2 if any(env.get(n["name"]) is None for env in values.get(module, [])) else 0   # the value itself tells
                if x and any(y.get("type") == "BASICDTYPE" and y.get("name") in TWO_STATES for y in kids(n)): x = 3
                if x > names.get(n["name"], 0): names[n["name"]] = x
        elif t in ("GENIF", "GENCASE", "GENFOR", "RANGE") or t == "PIN" and n.get("param"):
            for k in ("condp", "exprp", "initsp", "incsp", "leftp", "rightp"):
                for v in n.get(k) or []:
                    x = level(v, module) if v.get("type") not in TYPES else 0
                    if t == "PIN" and x > names.get(n["name"], 0): names[n["name"]] = max(x, 2)
                    if t != "PIN" and x > (t == "RANGE"): raise Doubt(line(n), "x digits, or a divisor that could be zero, decide the shape of the circuit")
        for x in kids(n): walk(x, module)
    size = -1
    while size != sum(names.values()): size = sum(names.values()); walk(before, None)
    return names
