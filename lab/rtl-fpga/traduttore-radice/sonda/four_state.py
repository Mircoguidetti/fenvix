"""Constant folding with X and Z the way Verilator 5.054 does it (V3Number.cpp), used on circt's "moore" text.

Verilator folds constant expressions with four values and turns X into 0 only at the end (V3Unknown.cpp:330). circt-verilog turns
every X into 0 first, so ~(4'd3 / 4'd0) is 0 in Verilator and 4'hf in circt. Here every operation whose operands are all constants,
gets the value that Verilator gives it. The text changes only where an X or Z takes part. If an X constant meets a value that is
not constant inside an arithmetic or bitwise operation we stop: Verilator's result then depends on the order of its rewrites.

A value is a string of '0', '1', 'X', 'Z', most significant bit first.
"""
import re

CONST = re.compile(r"(-?\d+|b[01XZxz]+|h[0-9a-fA-FXZxz]+) : ([li])(\d+)$")


class Unknown(Exception):
    pass


def parse(text):
    """'5 : l4', 'b1X0Z : l4' or 'hXF : l8' -> (bits, domain); None if it is not an integer constant"""
    m = CONST.match(text)
    if not m: return None
    v, dom, w = m.group(1), m.group(2), int(m.group(3))
    if v[0] == "b": s = v[1:].upper()
    elif v[0] == "h": s = "".join(c.upper() * 4 if c in "xXzZ" else f"{int(c, 16):04b}" for c in v[1:])
    else: return (f"{int(v) % (1 << w):0{w}b}" if w else ""), dom
    return (s[len(s) - w:] if len(s) >= w else "0" * (w - len(s)) + s), dom   # circt leaves out the zeros in front: bX : l8 is 0000000X


def show(bits, dom):
    """the constant as circt prints it"""
    w = len(bits)
    if dom == "i": bits = bits.replace("X", "0").replace("Z", "0")
    if "X" in bits or "Z" in bits: return f"b{bits} : {dom}{w}"
    v = int(bits, 2)
    return f"{v - (1 << w) if w > 1 and v >> (w - 1) else v} : {dom}{w}"


def has_x(b): return "X" in b or "Z" in b
def unsigned(b): return int(b, 2)
def signed(b): return int(b, 2) - (1 << len(b) if b[0] == "1" else 0)
def bits(v, w): return f"{v % (1 << w):0{w}b}"


def _or(cs):
    return "1" if "1" in cs else "X" if set(cs) - {"0"} else "0"


def _and(cs):
    return "0" if "0" in cs else "X" if set(cs) - {"1"} else "1"


def _xor(cs):
    return "X" if set(cs) - {"0", "1"} else str(cs.count("1") % 2)


def _not(c): return {"0": "1", "1": "0"}.get(c, "X")


def _eq(a, b):
    if any({x, y} == {"0", "1"} for x, y in zip(a, b)): return "0"
    return "X" if has_x(a) or has_x(b) else "1"


def _gt(a, b, sign):
    """V3Number::opGt / opGtS: the highest bit that differs, or is not known, decides"""
    if sign:
        if a[0] in "XZ" or b[0] in "XZ": return "X"
        if a[0] != b[0]: return "1" if a[0] == "0" else "0"
    for x, y in zip(a, b):
        if x in "XZ" or y in "XZ": return "X"
        if x != y: return "1" if x == "1" else "0"
    return "0"


def _ge(a, b, sign): return "1" if _eq(a, b) == "1" else _gt(a, b, sign)


def _wild(a, b):
    for x, y in zip(a[::-1], b[::-1]):
        if y in "01":
            if x in "XZ": return "X"
            if x != y: return "0"
    return "1"


def _shift(op, a, n):
    w = len(a)
    if has_x(n): return "X" * w
    k = min(unsigned(n), w); fill = a[0] if op == "moore.ashr" else "0"
    return a[k:] + "0" * k if op == "moore.shl" else fill * k + a[:w - k]


def _arith(op, a, b):
    w = len(a); x = "X" * w
    if has_x(a) or has_x(b): return x
    if op == "moore.add": return bits(unsigned(a) + unsigned(b), w)
    if op == "moore.sub": return bits(unsigned(a) - unsigned(b), w)
    if op == "moore.mul": return bits(unsigned(a) * unsigned(b), w)
    f = signed if op in ("moore.divs", "moore.mods") else unsigned; p, q = f(a), f(b)
    if not q: return x
    k = abs(p) // abs(q) * (1 if (p < 0) == (q < 0) else -1)
    return bits(k if op in ("moore.divs", "moore.divu") else p - k * q, w)


def _pow(a, b, w, sign):
    if has_x(a) or has_x(b): return "X" * w
    x, y = (signed(a), signed(b)) if sign else (unsigned(a), unsigned(b))
    if y >= 0: return bits(pow(x, y, 1 << w), w)
    return "X" * w if not x else bits(1 if x == 1 or x == -1 and y % 2 == 0 else -1 if x == -1 else 0, w)


def absorbs(op, args, width):
    """the constant that the result has even if the other operand is not known (None in args), or None: Verilator folds these too"""
    zero = [a is not None and not has_x(a) and not unsigned(a) for a in args]
    if op in ("moore.and", "moore.mul") and any(zero) or op in ("moore.divu", "moore.divs") and zero[0]: return "0" * width
    return None


MIXED = {"moore." + x for x in "not neg and or xor add sub mul divu divs modu mods powu pows shl shr ashr reduce_or reduce_and reduce_xor ult ule ugt uge slt sle sgt sge".split()}


def fold(op, args, rest, width):
    """the constant (bits) that Verilator gets for `op` on constant operands; Unknown if we do not know the operation"""
    a = args[0]; b = args[1] if len(args) > 1 else None
    if op == "moore.not": return "".join(map(_not, a))
    if op == "moore.neg": return "X" * width if has_x(a) else bits(-unsigned(a), width)
    if op in ("moore.and", "moore.or", "moore.xor"): return "".join({"and": _and, "or": _or, "xor": _xor}[op[6:]](x + y) for x, y in zip(a, b))
    if op in ("moore.reduce_or", "moore.bool_cast"): return _or(a)
    if op == "moore.reduce_and": return _and(a)
    if op == "moore.reduce_xor": return _xor(a)
    if op in ("moore.add", "moore.sub", "moore.mul", "moore.divu", "moore.divs", "moore.modu", "moore.mods"): return _arith(op, a, b)
    if op in ("moore.powu", "moore.pows"): return _pow(a, b, width, op == "moore.pows")
    if op in ("moore.shl", "moore.shr", "moore.ashr"): return _shift(op, a, b)
    if op == "moore.eq": return _eq(a, b)
    if op == "moore.ne": return _not(_eq(a, b))
    if op == "moore.case_eq": return str(int(a == b))
    if op == "moore.case_ne": return str(int(a != b))
    if op == "moore.wildcard_eq": return _wild(a, b)
    if op == "moore.wildcard_ne": return _not(_wild(a, b))
    m = re.match(r"moore\.([us])(lt|le|gt|ge)$", op)
    if m:
        s = m.group(1) == "s"
        if has_x(a) != has_x(b) and (set(b if has_x(a) else a) in ({"0"}, {"1"})): raise Unknown(op)   # `0 <= x` is 1 or X, it depends on which rewrite comes first
        if m.group(2) in ("lt", "le"): a, b = b, a
        return (_gt if m.group(2) in ("lt", "gt") else _ge)(a, b, s)
    if op == "moore.concat": return "".join(args)
    if op == "moore.replicate": return a * (width // len(a))
    if op == "moore.extract":
        lo = int(re.search(r" from (-?\d+) :", rest).group(1))
        if lo < 0 or lo + width > len(a): raise Unknown(op)
        return a[len(a) - lo - width:len(a) - lo]
    if op == "moore.zext": return "0" * (width - len(a)) + a
    if op == "moore.sext": return a[0] * (width - len(a)) + a
    if op == "moore.trunc": return a[len(a) - width:]
    if op in ("moore.int_to_logic", "moore.logic_to_int"): return a   # int'(4'bx) keeps its X in Verilator, until the end
    raise Unknown(op)
