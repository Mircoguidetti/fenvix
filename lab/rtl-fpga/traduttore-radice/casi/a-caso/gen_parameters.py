"""Sixth generator: the constants that decide the shape of the circuit. Child modules with parameters of every kind (no type, sized, signed, two
states, real) and a default value or a value from outside (by name, by place, defparam) of another width or sign, '0 and '1 included; localparams
computed from them, also by functions with loops, `if`, `case` and variables that may stay without a value; all of them used in `generate`,
ranges, repetitions and plain expressions. It also writes divisions with the same operand spelled in two ways. The reviewers of round 7 found
wrong values in all these places, and none of the five generators before this one wrote them. Usage: gen_parameters.py DIR COUNT SEED"""
import os
import random
import sys

KINDS = ["", "", "", "", "[{w}:0] ", "signed ", "signed [{w}:0] ", "int ", "integer ", "bit [{w}:0] ", "logic signed [{w}:0] ", "byte ", "shortint ", "real ", "shortreal "]


def number(r, odd=.25, kind=""):
    """a constant without names"""
    k = r.random()
    if "real" in kind: return r.choice(["2.5", "0.7", "-3.5", "1.0", "4", "16777217.0", "0.1", "3.49"])
    if k < odd: return r.choice(["'1", "'0", "'1", "'1", f"{r.randint(1, 6)}'bx{r.getrandbits(1)}", "-1", "8'shff", "1'b1", "1'sb1"])
    if k < .6: return str(r.randint(0, 9))
    w = r.choice([1, 2, 3, 4, 5, 8, 16, 33]); return f"{w}'{r.choice(['', 's'])}h{r.getrandbits(w):x}"


def formula(r, names, depth=0):
    """a constant expression"""
    if depth > 1 or r.random() < .3: return r.choice(names) if names and r.random() < .75 else number(r, .08)
    x, y = formula(r, names, depth + 1), formula(r, names, depth + 1); k = r.random()
    if k < .5: return f"({x} {r.choice(['+', '-', '*', '&', '|', '^', '<', '>', '>=', '==', '!=', '&&', '||', '/', '%'])} {y})"
    if k < .58: return f"({x} {r.choice(['<<', '>>', '>>>'])} {r.randint(0, 4)})"
    if k < .7: return f"({x} ? {y} : {formula(r, names, depth + 1)})"
    if k < .78: return f"{r.choice(['~', '-', '!', '^', '|', '&'])}({x})"
    if k < .84: return f"$clog2({x})"
    if k < .88: return f"$bits({r.choice(names) if names else number(r)})"
    if k < .92: return f"{r.choice(['int', 'signed', 'unsigned', 'byte', chr(52), chr(57)])}'({x})"
    if k < .94: return f"$rtoi({x} * 1.5)"
    if k < .97: return f"f({x}, {y})"
    return f"({x} ** {r.randint(0, 3)})"


def function(r):
    """a function of two integers, used both for parameters and in the circuit"""
    start = r.choice(["s = 0;", "s = a;", "s = 3;", "s = 0;", ""])   # sometimes nothing: s stays x for circt-verilog
    body = r.choice(["for (i = 0; i < (b & 7); i = i + 1) s = s + (a >> i);",
                     "if (a > b) s = a - b; else if (a == 3) s = 9;",
                     "case (a & 3) 0: s = b; 1: s = s + 1; 2: s = 7; endcase",
                     "case (a & 3) 0: s = b; 1: s = s + 1; default: s = 5; endcase",
                     "unique if ((a & 1) == 1) s = 1; else if ((b & 1) == 1) s = 2; else s = 4;",
                     "for (i = 0; i < 4; i = i + 1) if (a[i]) s = i;",
                     "i = a; while (i > 1) begin i = i >> 1; s = s + 1; end"])
    head = r.choice(["function integer f(input integer a, input integer b); integer s, i;", "function automatic integer f(input integer a, input integer b); integer s, i;",
                     "function automatic int f(input int a, input int b); int s, i;"])
    return f"  {head} begin {start} {body} f = s; end endfunction"


def usable(r, name, kind):
    """a real cannot be an operand of most operators: it is turned into an integer"""
    return name if "real" not in kind else r.choice([f"int'({name})", f"$rtoi({name})", f"int'({name} * 3)", f"({name} > 1.5)"])


def twin(r, x):
    """the operand x (8 bits) written in another way with the same value: Verilator may see that they are the same"""
    return r.choice([x, f"({x} | 8'h0)", f"(8'hff & {x})", f"({x} + 8'd0)", f"({x} * 8'd1)", f"(1'b1 ? {x} : 8'd3)", f"{{{x}[7:4], {x}[3:0]}}", f"{x}[7:0]", f"({x} << 0)", f"({x} ^ 8'd0)", f"({x} / 8'd1)", f"~(~{x})", f"({x} == 8'd0 ? 8'd0 : {x})"])


def child(r, name):
    """(text, parameters that can be set from outside)"""
    names, header, inside, kinds = [], [], [], []
    for k in range(r.randint(1, 3)):
        kind = r.choice(KINDS).format(w=r.choice([0, 1, 2, 3, 7, 15]))
        word = "parameter " if k == 0 and r.random() < .8 or kind or r.random() < .5 else ""
        header.append(f"{word}{kind}P{k} = {number(r, .25, kind)}"); names.append(usable(r, f"P{k}", kind)); kinds.append(kind)
    text = [function(r)] if r.random() < .7 else ["  function integer f(input integer a, input integer b); f = a + b; endfunction"]
    for k in range(r.randint(1, 3)):
        kind = r.choice(KINDS).format(w=r.choice([0, 2, 5, 9]))
        inside.append(f"  localparam {kind}L{k} = {formula(r, names)};"); names.append(usable(r, f"L{k}", kind))
    loops = " for" in text[0] or "while" in text[0]
    n = r.choice(names); m = r.choice(names); c = formula(r, names, 1)
    text += inside + [f"  localparam W = ({n} & 7) + 1;", "  wire [15:0] g;"]
    k = r.random()
    if k < .35: text.append(f"  generate if ({r.choice([n, c, f'{n} > {number(r)}', f'{n} == {m}'])}) assign g = d + 1; else assign g = ~d; endgenerate")
    elif k < .65: text.append(f"  generate case ({r.choice([n, c])}) {number(r, .1)}: assign g = d + 2; {number(r, .1)}: assign g = d ^ 5; default: assign g = d - 3; endcase endgenerate")
    elif k < .8:
        text[-1] = "  reg [15:0] g;"
        text.append(f"  genvar i; generate for (i = 0; i < 16; i = i + 1) begin : b if (i < ({n} & 15)) always @(posedge clk) g[i] <= d[i % 8]; else always @(posedge clk) g[i] <= d[0] ^ a; end endgenerate")
    else: text.append(f"  assign g = {{W{{a}}}} + d;")
    uses = [f"d + {n}", f"{{{n}, a}}", f"{n} ? d : 3", f"d > {m}", f"$signed(d) < {m}", f"{{2{{{n}}}}} ^ d", f"d * {m}", c, f"d[{n} & 7]"] + ([] if loops else [f"f(d, {n})"])
    size = r.choice(["W-1", "W-1", f"({formula(r, names, 1)}) & 7", f"({formula(r, names, 1)}) ? 5 : 2"])   # a constant that has no name
    text += [f"  reg [{size}:0] q; reg [W:0] z;", f"  always @(posedge clk) begin q <= {r.choice(uses)}; z <= {r.choice(uses)}; end",
             f"  assign y = {{{r.choice(uses[:1] + uses[2:5])}}} + g;", f"  assign v = q + (z << 4);" if r.random() < .8 else "  assign v = {q, z};"]
    return f"module {name} #({', '.join(header)}) (input clk, input a, input [7:0] d, output [40:0] y, output [40:0] v);\n" + "\n".join(text) + "\nendmodule\n", kinds


def module(name, r, n):
    out, body, ports, regs = [], [], [], []
    for k in range(r.randint(1, 2)):
        text, kinds = child(r, f"{name}_c{k}"); out.append(text); count = len(kinds)
        for j in range(r.randint(1, 3)):
            t = r.random(); pick = sorted(r.sample(range(count), r.randint(0, count))); u = f"u{k}_{j}"; late = ""
            if t < .5 or not pick: over = f"#({', '.join(f'.P{p}({number(r, .3, kinds[p])})' for p in pick)}) " if pick else ""
            elif t < .8: over = f"#({', '.join(number(r, .3, kinds[p]) for p in range(pick[-1] + 1))}) "
            else: over = ""; late = "".join(f" defparam {u}.P{p} = {number(r, .3, kinds[p])};" for p in pick)
            ports += [f"output [40:0] y{k}_{j}", f"output [40:0] v{k}_{j}"]
            body.append(f"  {name}_c{k} {over}{u}(clk, a, {r.choice(['d', 'e', 'd ^ e'])}, y{k}_{j}, v{k}_{j});{late}")
    for k in range(n):
        x, y = r.choice([("d", "d"), ("e", "e"), ("d", "e")]); s = r.random()
        ports.append(f"output reg [{r.choice([4, 7, 8, 12])}:0] r{k}"); q = f"{twin(r, x)} / {twin(r, y)}"
        regs.append(f"    r{k} <= {q if s < .5 else f'({q}) + e' if s < .7 else f'{{a, {q}}}' if s < .85 else f'$signed({twin(r, x)}) / $signed({twin(r, y)})'};")
    return "".join(out) + f"module {name}(input clk, input a, input [7:0] d, input [7:0] e, {', '.join(ports)});\n" + "\n".join(body) + "\n  always @(posedge clk) begin\n" + "\n".join(regs) + "\n  end\nendmodule\n"


if __name__ == "__main__":
    folder, count, first = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
    os.makedirs(folder, exist_ok=True)
    for k in range(count):
        with open(f"{folder}/par_{first + k}.sv", "w") as f:
            f.write(module(f"par_{first + k}", random.Random(f"par{first + k}"), 4))
