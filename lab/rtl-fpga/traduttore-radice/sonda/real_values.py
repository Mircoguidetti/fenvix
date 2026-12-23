"""Real numbers turned into integers. The standard (and Verilator) round to the nearest, halves away from zero; circt-verilog cuts the fraction.
In a circuit the real is always a constant: it is computed here. $rtoi does cut."""
import math
import re
import struct

TWO = {"fadd": lambda a, b: a + b, "fsub": lambda a, b: a - b, "fmul": lambda a, b: a * b, "fdiv": lambda a, b: a / b, "fpow": lambda a, b: a ** b}


def compute(op, rest, reals, integers):
    """value of one real operation of circt-verilog; None if it is not a constant"""
    name = op.split(".", 1)[1]
    x = re.findall(r"%[\w$.]+", rest)
    try:
        if name == "constant_real":
            t = rest.split(" : ")[0].strip()
            return struct.unpack(">d", bytes.fromhex(t[2:].zfill(16)))[0] if t.startswith("0x") else float(t)
        if name in ("sint_to_real", "uint_to_real"):
            b = integers.get(x[0])
            if not b or set(b) - {"0", "1"}: return None
            return float(int(b, 2) - (1 << len(b) if name[0] == "s" and b[0] == "1" else 0))
        v = [reals.get(k) for k in x]
        if None in v: return None
        if name == "fneg": return -v[0]
        if name in TWO: x = TWO[name](*v); return x if isinstance(x, float) else None   # (-8.0) ** 0.5 is a complex number for Python
    except (ValueError, ArithmeticError, TypeError): pass
    return None


def to_integer(v, cut):
    if not math.isfinite(v): return None
    whole = math.trunc(v)
    if cut and not -1 << 31 <= whole < 1 << 31: return None   # $rtoi gives an integer: nobody says what is left of a wider number
    return whole + (0 if cut or abs(v - whole) < .5 else 1 if v > 0 else -1)



def tree(n):
    """value of a real expression of constants in Verilator's tree, or None"""
    t = n.get("type"); x = [v for k in ("lhsp", "rhsp") for v in n.get(k, [])]
    if t == "CONST": return float(n["name"]) if re.fullmatch(r"-?[\d.]+(?:e[-+]?\d+)?", n["name"]) else None
    if t in ("ISTORD", "ITORD") and x[0].get("type") == "CONST":
        m = re.fullmatch(r"\??(\d+)\??'?s?h([0-9a-f]+)", x[0]["name"])
        if not m: return None
        v = int(m.group(2), 16); return float(v - (1 << int(m.group(1))) if t == "ISTORD" and v >> int(m.group(1)) - 1 else v)
    v = [tree(k) for k in x]
    if not v or None in v: return None
    try: return -v[0] if t == "NEGATED" else TWO[{"ADDD": "fadd", "SUBD": "fsub", "MULD": "fmul", "DIVD": "fdiv"}[t]](*v)
    except (KeyError, ArithmeticError): return None


def fits(n):
    """$rtoi gives an integer: True when the number that Verilator cuts fits in 32 bits. Verilator and circt-verilog cut a wider one in two ways"""
    v = tree(n); return v is not None and math.isfinite(v) and -1 << 31 <= math.trunc(v) < 1 << 31
