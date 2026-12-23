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
        if name in TWO: return TWO[name](*v)
    except (ValueError, ArithmeticError, TypeError): pass
    return None


def to_integer(v, cut):
    if not math.isfinite(v): return None
    whole = math.trunc(v)
    return whole + (0 if cut or abs(v - whole) < .5 else 1 if v > 0 else -1)
