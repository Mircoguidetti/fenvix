"""Fourth generator: constant expressions, for the values that circt-verilog and Verilator compute at compile time.
Literals with and without sign, with x and z digits, parameters, casts, divisions by zero, constants widened by their context, alone or
next to a variable. Rewritten expressions of this kind were wrong in the first two big runs (shortint'('1), 4'd3 / 4'd0)."""
import os
import random
import sys

WIDTHS = (1, 2, 3, 4, 5, 6, 8, 11, 16, 31, 32, 33, 40, 65)
OPS = ["+", "-", "*", "&", "|", "^", "~^", "/", "%", "<", "<=", ">", ">=", "==", "!=", "===", "!==", "&&", "||"]
INPUTS = [("a1", 1, ""), ("a3", 3, ""), ("a5", 5, ""), ("a8", 8, ""), ("a33", 33, ""), ("s1", 1, "signed "), ("s3", 3, "signed "), ("s5", 5, "signed "), ("s8", 8, "signed "), ("s33", 33, "signed ")]


def literal(r, x):
    w = r.choice((1, 2, 3, 4, 5, 6, 8, 16, 32, 33))
    s = r.choice(["", "s"])
    if r.random() < x:
        return f"{w}'{s}b" + "".join(r.choice("01xxz" if r.random() < .1 else "0011x") for _ in range(w))
    k = r.random()
    if k < .1: return r.choice(["'1", "'0"])
    if k < .25: return str(r.randint(0, 200))
    if k < .45: return f"{w}'{s}d0"
    return f"{w}'{s}h{r.getrandbits(w):x}"


def const(r, params, x, p=0):
    """a constant expression"""
    if p > 3 or r.random() < .15 + .15 * p:
        return r.choice(params) if params and r.random() < .4 else literal(r, x)
    a = const(r, params, x, p + 1); k = r.random()
    if k < .5: return f"({a} {r.choice(OPS)} {const(r, params, x, p + 1)})"
    if k < .6: return f"({a} {r.choice(['<<', '>>', '<<<', '>>>'])} {r.choice([str(r.randint(0, 9)), literal(r, x / 2)])})"
    if k < .68: return f"({a} ? {const(r, params, x, p + 1)} : {const(r, params, x, p + 1)})"
    if k < .8: return r.choice(["-", "~", "!", "&", "|", "^", "~&", "~|", "~^", "+"]) + f"({a})"
    if k < .86: return r.choice(["$signed", "$unsigned"]) + f"({a})"
    if k < .95: return r.choice([f"{r.choice([2, 3, 5, 8, 17, 40])}'", "signed'", "unsigned'", "int'", "byte'", "shortint'"]) + f"({a})"
    b = [f"{r.randint(1, 9)}'({const(r, params, x, p + 2)})" for _ in range(2)]
    return "{" + ", ".join(b) + "}" if r.random() < .6 else f"{{{r.randint(2, 3)}{{{b[0]}}}}}"


def module(name, r, n):
    x = r.choice([0, 0, .08, .25])   # half of the modules have no x digits: with them the converter often stops
    lines, params = [], []
    for k in range(3):
        t = r.choice(["", "signed ", None])
        lines.append(f"  localparam {'' if t is None else f'{t}[{r.choice(WIDTHS) - 1}:0] '}P{k} = {const(r, params, x, 1)};"); params.append(f"P{k}")
    body, ports = [], [f"input {s}[{w - 1}:0] {v}" for v, w, s in INPUTS]
    for k in range(n):
        q = f"q{k}"; v, u = r.choice(INPUTS)[0], r.choice(INPUTS)[0]; c = const(r, params, x); t = r.random()
        ports.append(f"output reg {r.choice(['', 'signed '])}[{r.choice(WIDTHS) - 1}:0] {q}")
        if t < .3: body.append(f"    {q} <= {c};")
        elif t < .6: body.append(f"    {q} <= " + r.choice([f"{c} {r.choice(OPS)} {v}", f"{v} {r.choice(OPS)} {c}"]) + ";")
        elif t < .7: body.append(f"    {q} <= ({v} {r.choice(OPS)} {c}) {r.choice(OPS)} {u};")
        elif t < .8: body.append(f"    {q} <= {v} ? {c} : {r.choice([u, const(r, params, x)])};")
        elif t < .9: body.append(f"    if ({r.choice([c, f'{v} == {c}'])}) {q} <= {v}; else {q} <= {const(r, params, x)};")
        else: body.append(f"    case ({v}) {c}: {q} <= {u}; {const(r, params, x, 2)}: {q} <= {const(r, params, x, 1)}; default: {q} <= {literal(r, x)}; endcase")
    return f"module {name}(input clk, " + ", ".join(ports) + ");\n" + "\n".join(lines) + "\n  always @(posedge clk) begin\n" + "\n".join(body) + "\n  end\nendmodule\n"


if __name__ == "__main__":
    out, count, n, seed = sys.argv[1], *map(int, sys.argv[2:5])
    os.makedirs(out, exist_ok=True)
    for k in range(count):
        with open(f"{out}/const_{seed + k}.sv", "w") as f:
            f.write(module(f"const_{seed + k}", random.Random(f"const{seed + k}"), n))
