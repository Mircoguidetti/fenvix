"""Fifth generator: structure instead of expressions. Child modules with ports of another width or sign and parameters set from outside,
generate loops, functions with loops and local variables, tasks, case/casez/casex, partial registers, initial values, both clock edges,
synchronous and asynchronous resets, memories. Usage: gen_structure.py DIR COUNT SEED"""
import os
import random
import sys

STOPS = [False]   # one module in 12 also uses the forms where the converter is known to stop: loops, tasks, inverted clocks, signed outputs on wider wires, `initial` with partial writes
INPUTS = [("a", 1, ""), ("b", 4, ""), ("c", 4, "signed "), ("d", 8, ""), ("e", 8, "signed "), ("f", 13, "signed "), ("g", 32, "")]


def leaf(r, extra=()):
    n, w, _ = r.choice(INPUTS)
    k = r.random()
    if k < .55 or w == 1: return n if not extra or r.random() < .5 else r.choice(extra)
    if k < .75:
        lo = r.randrange(w); return f"{n}[{r.randrange(lo, w)}:{lo}]"
    return r.choice([f"{r.randint(1, 9)}", f"4'd{r.randrange(16)}", f"5'sd{r.randrange(16)}", f"-{r.randint(1, 5)}", f"{{{n}, b}}", f"$signed({n})"])


def expr(r, extra=(), depth=0):
    if depth > 1 or r.random() < .25: return leaf(r, extra)
    x, y = expr(r, extra, depth + 1), expr(r, extra, depth + 1)
    k = r.random()
    if k < .6: return f"({x} {r.choice(['+', '-', '&', '|', '^', '*', '<', '>=', '==', '!='])} {y})"
    if k < .75: return f"({x} {r.choice(['<<', '>>', '>>>'])} {r.randint(0, 5)})"
    if k < .9: return f"({x} ? {y} : {expr(r, extra, depth + 1)})"
    return f"{r.choice(['~', '-', '!', '^', '|', '&'])}({x})"


def sign(r): return r.choice(["", "signed "])


def literal(r, w): return f"{w}'d{r.getrandbits(w)}"


def edge(r): return "posedge clk" if r.random() < .8 else "negedge clk"


def wildcard(r, w, digits): return f"{w}'b" + "".join(r.choice("01" + digits) for _ in range(w))


def child(r, k, name, top, kids):
    """an instance with ports and parameters that do not match the connected expressions"""
    wi, wo, wp, ww = r.choice([1, 3, 6, 12, 33]), r.choice([2, 5, 9, 20, 34]), r.choice([3, 8]), r.choice([3, 7, 16, 40])
    si, so, sw = sign(r), sign(r), sign(r)
    if not STOPS[0] and so: ww = wo
    how = r.randrange(3)
    body = {0: f"  always @({edge(r)}) o <= x + P;", 1: "  always @* o = (x ^ P) - y;", 2: f"  reg [W-1:0] t = P; always @({edge(r)}) begin t <= t + x; o <= t ^ y; end"}[how]
    typed = r.choice(["", "", "signed [5:0] ", "int ", "[2:0] "])
    kids.append(f"module {name}_c{k} #(parameter {typed}P = {r.randint(0, 20)}, parameter W = {wp}) (input clk, input {si}[W-1:0] x, input {sign(r)}[{wi - 1}:0] y, output reg {so}[{wo - 1}:0] o);\n{body}\nendmodule\n")
    par = r.choice(["", f"#(.P({r.choice(['-3', '9', '6', chr(39) + 'd30', '4' + chr(39) + 'sd12'])})) ", f"#(.W({r.choice([2, 5, 11, 36])}), .P({r.randint(-9, 60)})) "])
    top.append(f"  wire {sw}[{ww - 1}:0] w{k}; {name}_c{k} {par}u{k} (.clk({'~clk' if STOPS[0] and r.random() < .5 else 'clk'}), .x({expr(r)}), .y({expr(r)}), .o(w{k}));")
    top.append(f"  always @(posedge clk) q{k} <= w{k};")


def two_copies(r, k, name, top, kids):
    """the same child twice with different parameters: one body, two meanings"""
    kids.append(f"module {name}_p{k} #(parameter N = 4, parameter [3:0] K = 1) (input clk, input [7:0] x, output reg [N-1:0] o);\n  reg {sign(r)}[N-1:0] t = K;\n"
                f"  generate if (N > {r.choice([4, 6])}) begin : g always @({edge(r)}) t <= t + x; end else begin : g always @(posedge clk) t <= t - x[3:0]; end endgenerate\n"
                f"  always @(posedge clk) o <= t {r.choice(['>> 1', '+ K', '^ x'])};\nendmodule\n")
    n1, n2 = r.sample([2, 4, 5, 8, 11], 2)
    top.append(f"  wire [{n1 - 1}:0] y{k}; wire [{n2 - 1}:0] z{k}; {name}_p{k} #(.N({n1})) a{k} (clk, d, y{k}); {name}_p{k} #(.N({n2}), .K({r.randint(0, 20)})) b{k} (.clk(clk), .x(e), .o(z{k}));")
    top.append(f"  always @(posedge clk) q{k} <= y{k} - z{k};")


def loop(r, k, name, top, kids):
    n = r.choice([2, 3, 4]); w = r.choice([2, 4, 5])
    init = r.choice(["", f" = {r.randrange(1 << w)}", " = i"])
    top.append(f"  genvar i{k}; wire [{n * w - 1}:0] v{k}; generate for (i{k} = 0; i{k} < {n}; i{k} = i{k} + 1) begin : g{k}\n    reg [{w - 1}:0] r{init.replace(' = i', f' = i{k}')};"
               f" always @({edge(r)}) if (d[i{k}]) r <= {r.choice(['r + i' + str(k), 'b ^ i' + str(k), 'd >> i' + str(k), 'e[i' + str(k) + ' +: 3] - r'])};\n    end endgenerate")
    top.append(f"  always @(posedge clk) q{k} <= {{{', '.join(f'g{k}[{j}].r' for j in reversed(range(n)))}}};")


def function(r, k, name, top, kids):
    w, m = r.choice([3, 8, 12]), r.choice([3, 5, 8])
    if not STOPS[0]:   # no loop
        case = " ".join(f"{j}: t = {r.choice(['x + y', 'x - y', '~x', 'y', 'x * y', '-x', 'x >>> 1', '{x, y}'])};" for j in range(r.randint(1, 3)))
        top.append(f"  function automatic {sign(r)}[{w - 1}:0] f{k}(input {sign(r)}[{m - 1}:0] x, input {sign(r)}[3:0] y); reg {sign(r)}[{r.choice([w, w + 3, 2])}:0] t; begin t = {r.choice(['x', 'y', '-1', '0'])}; "
                   f"case (y[1:0]) {case} default: ; endcase if ({r.choice(['t > y', 'x < 2', 't[1]', 'x == y'])}) f{k} = t; else f{k} = {r.choice(['~t', 't >>> 1', 'x', 't - y'])}; end endfunction")
        top.append(f"  always @(posedge clk) q{k} <= f{k}({expr(r)}, {expr(r)}){r.choice(['', ' + f' + str(k) + '(c, e)', ' - 1'])};")
        return
    top.append(f"  function automatic {sign(r)}[{w - 1}:0] f{k}(input {sign(r)}[{m - 1}:0] x, input [3:0] y); {r.choice(['integer', 'int', 'reg [4:0]'])} j; reg {sign(r)}[{w}:0] t; begin\n"
               f"    t = {r.choice(['0', 'x', 'y', '-1'])}; for (j = 0; j < {m}; j = j + 1) {r.choice(['if (x[j]) ', ''])}t = {r.choice(['t + 1', 't ^ (x << j)', '{t, x[j]}', 't + (y >> j)', 't - j'])};\n"
               f"    if ({r.choice(['t > y', 'x < 2', 't[1]', 'x == y'])}) f{k} = t; else f{k} = {r.choice(['~t', 't >>> 1', 'x', 't - y'])}; end endfunction")
    top.append(f"  always @(posedge clk) q{k} <= f{k}({expr(r)}, {expr(r)}){r.choice(['', ' + f' + str(k) + '(c, e)', ' - 1'])};")


def cases(r, k, name, top, kids):
    kind, w = r.choice(["case", "casez", "casex", "unique case", "priority casez"]), r.choice([3, 4])
    s = r.choice(["b", "c", "d[5:2]", "{a, b[1:0]}", f"4'({expr(r)})"]) if w == 4 else r.choice(["b[2:0]", "d[7:5]", "{a, c[1:0]}"])
    items = [wildcard(r, w, "?" if "z" in kind else "?x" if "x" in kind else "") if r.random() < .8 else f"{w}'d{r.randrange(1 << w)}" for _ in range(r.randint(2, 5))]
    if "unique" in kind: items = sorted(set(items))
    if r.random() < .5:
        top.append(f"  reg {sign(r)}[8:0] t{k}; always @* begin t{k} = {expr(r)}; {kind} ({s}) " + " ".join(f"{i}: t{k} = {expr(r)};" for i in items) + f" default: {r.choice(['', f't{k} = {expr(r)}'])}; endcase end")
        top.append(f"  always @(posedge clk) q{k} <= t{k};")
    else:
        top.append(f"  always @({edge(r)}) {kind} ({s}) " + " ".join(f"{i}: q{k} <= {expr(r)};" for i in items) + f" default: {r.choice(['', f'q{k} <= {expr(r)}'])}; endcase")


def fsm(r, k, name, top, kids):
    names = [f"S{k}{c}" for c in "ABCD"]; codes = r.sample(range(8), 4) if r.random() < .6 else [None] * 4
    dec = ", ".join(n + ("" if c is None else f" = {c}") for n, c in zip(names, codes)); start = r.choice(names)
    go = lambda: f"n{k} = {r.choice(names)};"
    top.append(f"  typedef enum logic [2:0] {{{dec}}} t{k}; t{k} s{k}, n{k};")
    top.append(f"  always_comb begin n{k} = s{k}; case (s{k}) " + " ".join(f"{n}: if ({expr(r)}) {go()}" + (f" else {go()}" if r.random() < .5 else "") for n in r.sample(names, r.randint(2, 4))) + f" default: {r.choice(['', go()])} endcase end".replace("default:  endcase", "default: ; endcase"))
    top.append(f"  always_ff @({edge(r)} or negedge rst_n) if (!rst_n) s{k} <= {start}; else s{k} <= n{k};")
    top.append(f"  always_ff @(posedge clk) q{k} <= s{k} == {r.choice(names)} ? {expr(r)} : s{k};")


def split(r, k, name, top, kids):
    w1, w2 = r.choice([1, 4, 9]), r.choice([3, 8, 20])
    top.append(f"  wire {sign(r)}[{w1 - 1}:0] h{k}; wire {sign(r)}[{w2 - 1}:0] l{k}; assign {{h{k}, l{k}}} = {expr(r)};")
    top.append(f"  always @({edge(r)}) q{k} <= h{k} {r.choice(['+', '^', '-', '<', '*'])} l{k};")


def register(r, k, name, top, kids):
    w = r.choice([4, 7, 16, 33]); v = literal(r, w)
    rst = r.choice(["", "", "posedge rst", "negedge rst_n"])
    init = r.choice([f" = {literal(r, w)}", "", ""])
    top.append(f"  reg {sign(r)}[{w - 1}:0] r{k}{init};" + (f" initial r{k} = {literal(r, w)};" if not init and r.random() < .5 else ""))
    lo = r.randrange(1, w)
    if "initial" in top[-1] and not STOPS[0]: top[-1] = top[-1].split(";")[0] + ";"
    do = r.choice([f"r{k} <= {expr(r, (f'r{k}',))};", f"r{k}[{lo}:0] <= {expr(r)};", f"begin r{k}[{lo - 1}:0] <= {expr(r)}; if (a) r{k}[{w - 1}:{lo}] <= {expr(r)}; end", f"if (d[3]) r{k} <= {expr(r, (f'r{k}',))}; else if (a) r{k} <= r{k} + 1;"])
    if rst: top.append(f"  always @({edge(r)} or {rst}) if ({'rst' if 'pos' in rst else '!rst_n'}) r{k} <= {v}; else {do}")
    elif r.random() < .4: top.append(f"  always @({edge(r)}) if (rst) r{k} <= {v}; else {do}")
    else: top.append(f"  always @({edge(r)}) {do}")
    top.append(f"  always @(posedge clk) q{k} <= r{k};")


def blocking(r, k, name, top, kids):
    w = r.choice([5, 8, 17])
    top.append(f"  reg {sign(r)}[{w - 1}:0] x{k}, y{k}; always @({edge(r)}) begin x{k} = {expr(r)}; if ({expr(r)}) x{k}[{r.randrange(1, w)}:0] = {expr(r, (f'x{k}',))}; y{k} = x{k} {r.choice(['+', '^', '-'])} {expr(r, (f'x{k}',))}; q{k} <= y{k}{r.choice(['', ' >>> 2', f' - x{k}'])}; end")


def memory(r, k, name, top, kids):
    w, n = r.choice([4, 8, 18]), r.choice([4, 8, 16])
    a = {4: "2:0", 8: "2:0", 16: "3:0"}[n].replace("2:0", "1:0") if n == 4 else {8: "2:0", 16: "3:0"}[n]
    top.append(f"  reg {sign(r)}[{w - 1}:0] m{k} [{r.choice([f'0:{n - 1}', f'{n - 1}:0'])}]; always @(posedge clk) begin if ({leaf(r)}) m{k}[{r.choice(['b', 'd', 'g'])}[{a}]] <= {expr(r)}; q{k} <= m{k}[{r.choice(['b', 'c', 'e'])}[{a}]]; end")


def task(r, k, name, top, kids):
    top.append(f"  reg [9:0] n{k}; task automatic t{k}(input {sign(r)}[5:0] x, output [9:0] o); begin o = x {r.choice(['+', '^', '*'])} {r.choice(['b', 'c', '3', '5' + chr(39) + 'sd30'])}; end endtask\n  always @(posedge clk) begin t{k}({expr(r)}, n{k}); q{k} <= n{k}; end")


KINDS = [child, child, two_copies, loop, function, cases, cases, register, register, blocking, memory, fsm, fsm, split]


def module(name, r, n):
    top, kids, outs = [], [], []
    STOPS[0] = r.random() < 1 / 12
    for k in range(n):
        outs.append(f"output reg {sign(r)}[{r.choice([1, 3, 8, 12, 20, 33]) - 1}:0] q{k}")
        r.choice(KINDS + [task, task] * STOPS[0])(r, k, name, top, kids)
    ports = ["input clk", "input rst", "input rst_n"] + [f"input {s}[{w - 1}:0] {n_}" for n_, w, s in INPUTS]
    return "".join(kids) + f"module {name}(" + ", ".join(ports + outs) + ");\n" + "\n".join(top) + "\nendmodule\n"


if __name__ == "__main__":
    where, count, seed = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
    os.makedirs(where, exist_ok=True)
    for k in range(seed, seed + count):
        with open(f"{where}/struct_{k}.sv", "w") as h: h.write(module(f"struct_{k}", random.Random(f"struct{k}"), 4))
