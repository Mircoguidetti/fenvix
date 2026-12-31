"""How the time of the translation and of the notes grows with the size of the circuit. Every family of circuits is made at three sizes, each one twice the one before: where the time grows like the square, the
last doubling costs about four times as much. The time of Verilator is not counted.

  python3 -I scale.py grid FIRST COUNT SIDE [JOBS]          (or `loops`) the grids FIRST ... of gen_grid.py, or the processes of gen_loops.py, with SIDE, 2 SIDE and 4 SIDE cells on a side: SLOW where twice the side costs more than CELLS times
  python3 -I scale.py [PART/PARTS] [JOBS] [FAMILY ...]      prints a line for each family, with SLOW where the last doubling costs more than LIMIT times and the last circuit more than LEAST seconds, or where that one needs more than MOST megabytes and MORE times those of the one before"""
import os
import resource
import shutil
import signal
import sys
import tempfile
import time
from concurrent.futures import ProcessPoolExecutor

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.setrecursionlimit(20000)
import check  # noqa: E402
import gen_grid  # noqa: E402
import gen_loops  # noqa: E402
import netlist  # noqa: E402
import tree  # noqa: E402

LIMIT, LEAST, BOTH, MOST, MORE, CELLS = 3.2, 5, 4.6, 1000, 2.8, 5.6   # MOST: megabytes; MORE: times those of the circuit of half the size
J = "\n".join
REG = "module r(input clk, en, input [7:0] d, output logic [7:0] q); always_ff @(posedge clk) if (en) q <= d; endmodule\n"
GATE = "module g(input clk, en, input [7:0] d, output logic [7:0] q); logic l; always_latch if (!clk) l = en; wire c = clk & l; always_ff @(posedge c) q <= d; endmodule\n"


def side(n): return round(n ** .5)


def many(inside, n, before=""):
    """n copies of a module, each one with its part of the data"""
    return f"{before}module t(input clk, input [63:0] a, input [7:0] d, output [{8*n-1}:0] o); for (genvar i = 0; i < {n}; i++) begin : x {inside} end endmodule\n"


def flat(body, n, out=8): return f"module t(input clk, input [63:0] a, input [31:0] s, input [7:0] d, output logic [{out-1}:0] o);\n{body}\nendmodule\n"



def behind(n, open_, clock, edge, start_from=""):
    """n signals that start a register, each one behind the same 20 n gates"""
    deep, last = 20 * n, range(20 * n); start = lambda i: f"if (c{i}) o[{i}] <= 0; else " if "or" in edge else ""   # noqa: E731
    return flat(J([f" /* gates */ logic [63:0] s0{start_from}; always_ff @(posedge clk) s0 <= a;", *(f" wire w{i} = {f'w{i-3}' if i > 9 else f's0[{i}]'} {'&|^'[i % 3]} ~{f'w{i-7}' if i > 9 else f's0[{i + 9}]'};" for i in last),
                   *(f" logic l{i}; always_latch {open_} l{i} = w{deep - 1 - i}; wire c{i} = {clock.format(i=i, j=deep - 1 - i)}; always_ff @({edge} c{i}) {start(i)}o[{i}] <= d[{i % 8}];" for i in range(n))]), n, n)


FAMILIES = {   # name: (first size, text of the circuit of this size)
    "values given with `defparam`": (500, lambda n: "module lut(output O, input I0, I1, I2, I3); parameter INIT = 16'h0; wire [3:0] k = {I3, I2, I1, I0}; assign O = INIT[k]; endmodule\n" + flat(J(f" defparam u{i}.INIT = 16'h{i * 40503 % 65536:x}; lut u{i}(o[{i}], a[{i % 64}], a[{(i + 7) % 64}], s[{i % 4}], d[{i % 8}]);" for i in range(n)), n, n)),
    "registers": (1000, lambda n: many("r u(clk, a[i%64], d + 8'(i), o[8*i +: 8]);", n, REG)),
    "gated clocks": (200, lambda n: many("g u(clk, a[i%64], d + 8'(i), o[8*i +: 8]);", n, GATE)),
    "gates behind logic": (40, lambda n: behind(n, "if (!clk)", "clk & l{i}", "posedge")),
    "gates that rest high": (40, lambda n: behind(n, "if (clk)", "clk | l{i}", "posedge")),
    "gates that turn the clock": (40, lambda n: behind(n, "if (!clk)", "~(clk & l{i})", "negedge")),
    "resets behind logic": (40, lambda n: behind(n, "if (!clk)", "~a[0] | w{j}", "posedge clk or posedge")),
    "resets made of logic": (40, lambda n: behind(n, "if (!clk)", "w{j}", "posedge clk or posedge")),
    "resets made of registers that start from 1": (20, lambda n: behind(n, "if (!clk)", "w{j}", "posedge clk or posedge", " = 64'hdeadbeef0badf00d")),
    "clocks made of registers that start from 1": (20, lambda n: behind(n, "if (!clk)", "clk & w{j}", "posedge", " = '1")),
    "clocks turned by logic": (40, lambda n: behind(n, "if (!clk)", "clk ^ w{j}", "posedge")),
    "clocks chosen by logic": (20, lambda n: behind(n, "if (!clk)", "w{j} ? clk : ~clk", "posedge")),
    "latches with one process": (128, lambda n: flat(J([*(f" logic [7:0] m{i}; logic w{i}; always_latch if (w{i}) m{i} = d;" for i in range(n)), " always_comb begin o = 0;", *(f" w{i} = ~clk & a[20] & a[15:0] == {i}; if (a[31:16] == {i}) o = m{i};" for i in range(n)), " end"]), n)),
    "latches that close each other": (120, lambda n: flat(J([" logic l0; assign l0 = a[0];", *(f" logic e{i}, l{i}; always_comb begin e{i} = l{i-1} & ~clk; end always_latch if (e{i}) l{i} = ~l{i-1} ^ a[{i % 64}];" for i in range(1, n)), f" always_ff @(posedge clk) o <= {{8{{l{n-1}}}}};"]), n)),
    "large processes in a row": (200, lambda n: flat(J([f" logic {', '.join(f'x{i}, y{i}, z{i}' for i in range(n))};", *(f" always_comb begin {' '.join(f'{b}{i} = {c(i)};' for i in range(n))} end" for b, c in (("x", lambda i: f"a[{i % 64}] ^ s[{(i * 7 + 3) % 32}]"), ("y", lambda i: f"x{i} & x{(i * 3 + 1) % n}"), ("z", lambda i: f"y{i} ^ y{(i * 5 + 2) % n}"))),
                                                       f" always_ff @(posedge clk) o <= {{{', '.join(f'z{i}' for i in range(8))}}};"]), n)),
    "clocks behind wires": (40, lambda n: flat(J([" wire k0 = clk;", *(f" wire k{i} = k{i-1};" for i in range(1, 4 * n)), *(f" always_ff @(posedge k{4 * i}) o[{i}] <= d[{i % 8}];" for i in range(n))]), n, n)),
    "else if": (200, lambda n: flat(f" always_ff @(posedge clk) {' else '.join(f'if (s == {7 * i}) o <= d + {i % 9}' + ';' for i in range(n))} else o <= 0;", n)),
    "case": (200, lambda n: flat(f" logic [7:0] x, y; always_comb begin x = 0; y = d; casez (s) {' '.join(f'32{chr(39)}b{i:016b}????????????????: begin x = d + {i % 9}; y = {i % 200}; end' for i in range(n))} default: x = 1; endcase end always_ff @(posedge clk) o <= x ^ y;", n)),
    "delay line": (500, lambda n: flat(f" logic [7:0] p [{n}]; always_ff @(posedge clk) begin p[0] <= d / (a[7:0] | 1); for (int i = 1; i < {n}; i++) p[i] <= p[i-1]; end assign o = p[{n-1}];", n)),
    "divisions": (8, lambda n: many("logic [7:0] q; always_ff @(posedge clk) q <= (a[7:0] + 8'(i)) / (d | 1); assign o[8*i +: 8] = q;", n)),
    "one process for each bit": (500, lambda n: f"module t(input clk, input [63:0] a, output logic [{n-1}:0] o); for (genvar i = 0; i < {n}; i++) begin : x always_ff @(posedge clk) o[i] <= a[i%64] ^ o[(i + 1) % {n}]; end endmodule\n"),
    "one process for all the bits": (500, lambda n: flat(f" always_ff @(posedge clk) for (int i = 0; i < {n}; i++) if (a[i%64]) o[i] <= d[i%8];", n, n)),
    "adders of one bit": (200, lambda n: flat(f" wire [{n}:0] c; assign c[0] = 0; for (genvar i = 0; i < {n}; i++) begin : x wire p = a[i%64] ^ s[i%32]; assign c[i+1] = p ? c[i] : a[i%64]; always_ff @(posedge clk) o[i] <= p ^ c[i]; end", n, n)),
    "lanes with a stall": (100, lambda n: flat(f" logic [7:0] q [{n}]; logic [{n-1}:0] full; wire stall = &full; for (genvar i = 0; i < {n}; i++) begin : x always_ff @(posedge clk) begin if (!stall) q[i] <= q[i] + d; full[i] <= q[i] > a[7:0]; end end assign o = q[0] ^ q[{n-1}];", n)),
    "register file": (32, lambda n: flat(f" logic [31:0] m [{n}]; always_ff @(posedge clk) for (int i = 0; i < {n}; i++) if (s[$clog2({n})-1:0] == i) m[i] <= a[31:0]; assign o = m[a[$clog2({n})-1:0]][7:0];", n)),
    "an index of its own in each copy": (512, lambda n: f"module t(input clk, input [0:{2*n-1}] a, input [{n.bit_length()-1}:0] row, input [3:0] col, output logic [{n-1}:0] q); for (genvar i = 0; i < {n}; i++) begin : x always_ff @(posedge clk) q[i] <= a[(row + col * 32 + i) % {2*n}]; end endmodule\n"),
    "a copy of what is some places before": (256, lambda n: f"module t(input clk, input [{n-1}:0] a, b, input [{n.bit_length()-2}:0] away, output logic [{n-1}:0] q); logic [{n-1}:0] x; always_comb begin x = 0; for (int i = 0; i < {n}; i++) x[i] = b[i] ? a[i] : x[{n.bit_length()-1}'(i - away)]; end always_ff @(posedge clk) q <= x; endmodule\n"),
    "a vector that changes while it is read": (128, lambda n: f"module t(input clk, input [{n-1}:0] a, input [{n.bit_length()-2}:0] p, output logic [{n-1}:0] y); logic [{n-1}:0] x; always_comb begin x = a; for (int i = 0; i < {n}; i++) begin y[i] = x[(p + i) % {n}]; x[i] = x[i] ^ y[i]; end end endmodule\n"),
    "an index made of a long sum": (64, lambda n: flat(f" logic [255:0] m; always_ff @(posedge clk) begin m <= {{m[191:0], a}}; o <= m[({' + '.join(f'(s[{i % 28} +: 4] & 4{chr(39)}d{i % 15 + 1})' for i in range(n))}) & 8'hff]; end", n)),
    "a loop in each copy": (32, lambda n: f"module t(input clk, input [{n-1}:0] we, input [31:0] d, input [3:0] be, output logic [{32*n-1}:0] q); for (genvar i = 0; i < {n}; i++) for (genvar b = 0; b < 4; b++) always_ff @(posedge clk) if (we[i] & be[b]) for (int k = 0; k < 8; k++) q[i*32+b*8+k] <= d[b*8+k]; endmodule\n"),
    "a memory in each copy": (100, lambda n: many("logic [7:0] m [16]; initial for (int k = 0; k < 16; k++) m[k] = k * 3; always_ff @(posedge clk) if (a[i%64]) m[d[3:0] + 1] <= d; assign o[8*i +: 8] = m[a[3:0]];", n)),
    "a reset in each copy": (64, lambda n: many("logic [7:0] m [32]; always_ff @(posedge clk) if (a[63]) for (int k = 0; k < 32; k++) m[k] <= 0; else if (a[i%64]) m[d[4:0]] <= d; assign o[8*i +: 8] = m[a[4:0]];", n)),
    "byte enables": (64, lambda n: f"module t(input clk, input [{8*n-1}:0] d, input [{n-1}:0] be, input [3:0] a, output logic [{8*n-1}:0] o); logic [{8*n-1}:0] m [16]; always_ff @(posedge clk) begin for (int i = 0; i < {n}; i++) if (be[i]) m[a][8*i +: 8] <= d[8*i +: 8]; o <= m[a]; end endmodule\n"),
    "values set and changed": (100, lambda n: flat(J([" logic [7:0] " + ", ".join(f"v{i}" for i in range(n)) + ";", " always_comb begin " + " ".join(f"v{i} = {f'v{i-1}' if i else 'd'}; if (a[{i % 64}]) v{i} = v{i} + 1;" for i in range(n)) + " end", f" always_ff @(posedge clk) o <= v{n-1};"]), n)),
    "writes with = that wires read": (100, lambda n: flat(J(f" logic [7:0] x{i} = 0, y{i}; wire [7:0] w{i} = x{i} + {f'w{i-1}' if i else 'd'}; always @(posedge clk) begin y{i} = w{i}; x{i} = x{i} + d; end" for i in range(n)) + f" assign o = y{n-1};", n)),
    "initial": (300, lambda n: flat(J([*(f" logic [7:0] q{i}; wire k{i} = {i % 2}; wire h{i} = ~k{i}; initial q{i} = h{i} ? {i % 200} : 1; always_ff @(posedge clk) q{i} <= q{i} + d;" for i in range(n))]) + " assign o = " + " ^ ".join(f"q{i}" for i in range(n)) + ";", n)),
    "resets that never come": (300, lambda n: many("wire k = 0; wire h = ~k; logic [7:0] q; always_ff @(posedge clk or negedge h) if (!h) q <= 1; else q <= d; assign o[8*i +: 8] = q;", n)),
    "clocks made by registers": (100, lambda n: many("logic c; always_ff @(posedge clk) c <= ~c ^ a[i%64]; logic [7:0] q; always_ff @(posedge c) q <= d; assign o[8*i +: 8] = q;", n)),
    "a filter and a division that is off": (8, lambda n: f"module t(input clk, input signed [31:0] d, k, output logic signed [31:0] o); localparam signed [31:0] TOP = 1000000; wire average = 1'b0; logic signed [31:0] z [{n}]; always_ff @(posedge clk) begin z[0] <= d; for (int i = 1; i < {n}; i++) z[i] <= z[i-1]; end for (genvar i = 0; i < {n}; i++) begin : tap wire signed [31:0] x, s; if (i == 0) assign x = z[0]; else assign x = tap[i-1].s + z[i]; assign s = x > TOP ? TOP : x < -TOP ? -TOP : x; end always_ff @(posedge clk) if (average) o <= tap[{n-1}].s / k; else o <= tap[{n-1}].s; endmodule\n"),
    "a reset behind a latch and a row of gates": (400, lambda n: flat(J([" logic l; always_latch if (!clk) l = a[0]; wire w0 = l ^ a[1];", *(f" wire w{i} = w{i-1} ^ a[{i % 64}];" for i in range(1, n)), f" always_ff @(posedge clk or posedge w{n-1}) if (w{n-1}) o <= 0; else o <= d;"]), n)),
    "a reset made of many wires": (16, lambda n: flat(J([f" logic [{n-1}:0] q = '1; always_ff @(posedge clk) q <= {n}'(a);", *(f" wire w{i} = ^(q[{i}] + a[{i % 32}]) | (q[{i}] & ~a[{i % 32}]);" for i in range(n)), f" wire r = {' & '.join(f'w{i}' for i in range(n))}; always_ff @(negedge r) o <= o + 1;"]), n)),
    "bits past the end of a number": (100, lambda n: many("wire [15:0] m = 16'hf731; logic [7:0] q; always_ff @(posedge clk) if (a[i%64]) q <= m[12 +: 8] ^ d; else q <= m[14 +: 4]; assign o[8*i +: 8] = q;", n)),
    "cells with parameters of their own": (50, lambda n: many("c #(.R(i / 8), .C(i % 8)) u(clk, a[31:0], d, o[8*i +: 8]);", n, "module c #(parameter R = 0, C = 0)(input clk, input [31:0] a, input [7:0] d, output logic [7:0] q); wire [5:0] k = 6'h2a; wire [3:0] s = k[7:4]; always_ff @(posedge clk) q <= d * 8'(R + C) + (a[7:0] >> s); endmodule\n")),
    "what is not as in the standard": (50, lambda n: many("c #(.L('{1, 0, a0(i)}), .P(4'd9 + 4'd8)) u(clk, a[2:0], {<<{d[3:0]}}, o[8*i +: 8]);", n, "module c #(parameter logic [0:2] L = 0, parameter logic [7:0] P = 0)(input clk, input [2:0] a, input [7:0] d, output logic [7:0] q); logic [3:0] v [3]; always_comb v = '{d[3:0], v[0], v[1]}; always_ff @(posedge clk) for (int k = 0; k < 3; k++) if ($rose(a[k])) q <= v.sum() ^ (L[k] ? P : d + $signed(a) ** 2); endmodule\n").replace("a0(i)", "1'(i)")),
    "parameters from a sum": (100, lambda n: many("localparam logic [31:0] BASE = 32'h1000; c #(" + ", ".join(f".A{k}(BASE + i * 64 + 32'd{k * 4})" for k in range(16)) + ") u(clk, d, o[8*i +: 8]);", n, "module c #(" + ", ".join(f"parameter logic [31:0] A{k} = 0" for k in range(16)) + ")(input clk, input [7:0] d, output logic [7:0] q); always_ff @(posedge clk) q <= d ^ 8'(" + " ^ ".join(f"A{k}" for k in range(16)) + "); endmodule\n")),
    "rows written through a task": (250, lambda n: flat(J([f" logic [7:0] r [{n}]; task automatic k(input [7:0] x, output [7:0] y); y = x ^ 8'h5a; endtask", *(f" always_ff @(posedge clk) begin logic [7:0] z; k(d + 8'd{i % 200}, z); r[{i}] <= z; end" for i in range(n)), f" assign o = r[s % {n}];"]), n)),
    "constants in a row": (50, lambda n: flat(" localparam logic [31:0] S0 = 1; " + J(f" localparam logic [31:0] A{i} = S{i} ^ (S{i} << 13), B{i} = A{i} ^ (A{i} >> 17), S{i+1} = B{i} ^ (B{i} << 5);" for i in range(n)) + f" c #(.P(S{n})) u(clk, d, o); endmodule module c #(parameter P = 1)(input clk, input [7:0] d, output logic [7:0] q); always_ff @(posedge clk) q <= d ^ 8'(P);", n)),
    "a module inside of itself": (32, lambda n: flat(f" c #(.N({n})) u({{{n}{{d}}}}, o); endmodule module c #(parameter N = 1)(input [N*8-1:0] d, output [7:0] q); generate if (N == 1) assign q = d; else begin wire [7:0] x, y, z, w = 0; c #(.N(N/4 + (N < 4))) i(d[(N/4 + (N < 4))*8-1:0], x); c #(.N(N/2 - N/4 + 0*N)) j(d[N*8-1 -: (N/2 - N/4)*8], y); c #(.N((3*N)/4 - N/2 + (N < 4))) k(d[((3*N)/4 - N/2 + (N < 4))*8-1:0], z); assign q = x ^ y ^ z ^ w; end endgenerate", n)),
    "a module inside of itself that hands on its width": (4, lambda n: flat(f" c #(.N(3), .W(8)) u(clk, d, o); endmodule module r #(parameter int WIDTH = 8)(input clk, input [WIDTH-1:0] d, output logic [WIDTH-1:0] q); always_ff @(posedge clk) q <= d; endmodule module c #(parameter N = 1, parameter W = 8, localparam T = {{W, 8'd1}})(input clk, input [W-1:0] d, output [W-1:0] q); generate if (N == 1) assign q = d; else begin wire [W-1:0] w [{n}]; " + J(f"if (N > {k + 1}) c #(.N(N - 1), .W(W)) i{k}(clk, d, w[{k}]); else assign w[{k}] = {k % 200}; " for k in range(n)) + f"r #(.WIDTH(W)) p(clk, w[0] ^ w[{n - 1}], q); end endgenerate", n)),
    "a function that fills a table": (64, lambda n: flat(f" function automatic logic [{8 * n - 1}:0] f(input int x); for (int i = 0; i < x; i++) for (int j = 0; j < 8; j++) f[8 * i + j] = (i * 7 >> j) & 1; endfunction localparam logic [{8 * n - 1}:0] T = f({n}); always_ff @(posedge clk) o <= T[s % {n} * 8 +: 8];", n)),
    "a function called for many parameters": (100, lambda n: flat(" function automatic logic [7:0] f(input int x); f = x; for (int i = 0; i < 8; i++) f[(i + x) % 8] = f[i] ^ x[i]; endfunction " + J(f" localparam logic [7:0] K{i} = f({i});" for i in range(n)) + " assign o = d" + "".join(f" ^ K{i}" for i in range(n)) + ";", n)),
    "a `unique if` with many conditions": (100, lambda n: flat(" always_comb begin o = 0; unique " + " else ".join(f"if (a[31:0] == {i} && s[3:0] != {i % 16} && d == {i % 256}) o = {i % 255};" for i in range(n)) + " end", n)),
    "writes at a sum that an `if` has looked at": (32, lambda n: f"module t(input clk, input [15:0] base, input [2:0] off, input we, input [{n-1}:0][7:0] d, output logic [{4*n-1}:0][7:0] q); int p; assign p = base + off; always_ff @(posedge clk) if (we && p < {3*n}) for (int i = 0; i < {n}; i++) q[p + i] <= d[i]; endmodule"),
    "clock gates with a latch written with <=": (32, lambda n: many("reg l, r; always @(clk or d or r) if (!clk) l <= d[i % 8] & r; wire g = clk & l; always @(posedge clk) begin if (d[0]) r <= 1; if (d[1]) r <= 0; end logic [7:0] q; always_ff @(posedge g) q <= q + d; assign o[8*i +: 8] = q;", n)),
    "two ports and a loop on the bytes": (32, lambda n: f"module t(input clk, wa, wb, input [9:0] a, b, input [{n-1}:0] ba, bb, input [{8*n-1}:0] da, db, output logic [{8*n-1}:0] qa, qb); logic [{8*n-1}:0] m [1024]; always_ff @(posedge clk) begin for (int i = 0; i < {n}; i++) begin if (wa && ba[i]) m[a][8*i +: 8] <= da[8*i +: 8]; if (wb && bb[i]) m[b][8*i +: 8] <= db[8*i +: 8]; end qa <= m[a]; qb <= m[b]; end endmodule"),
    "digits x in a long choice": (400, lambda n: flat(" assign o = " + "".join(f"a[11:0] == {i} ? 8'h{i % 16:x}x : " for i in range(n)) + "d;", n)),
    "a decoder with digits x": (200, lambda n: flat(" logic [23:0] c; wire [3:0] z = 0; always_comb begin c = 'x; casez (a[31:0]) " + " ".join(f"32'b{i:012b}????????{i % 16:04b}????????: c = {{z, 12'd{i}, 8'b{i % 8:04b}xx01}};" for i in range(n)) + " endcase end assign o = c[7:0];", n)),
    "functions": (200, lambda n: many("function automatic [7:0] f(input [7:0] x); f = x[0] ? (x >> 1) ^ 8'h8c : x >> 1; endfunction logic [7:0] q; always_ff @(posedge clk) q <= f(f(f(q ^ d))); assign o[8*i +: 8] = q;", n)),
    "cells with a number of their own": (32, lambda n: "module node #(parameter X = 0, Y = 0)(input clk, input rst, input [31:0] in, output logic [31:0] out);\n logic [31:0] h; logic [3:0] c;\n wire [3:0] dx = in[3:0], dy = in[7:4]; wire [7:0] len = in[15:8]; wire [15:0] pay = in[31:16];\n always_ff @(posedge clk) if (rst) begin h <= 0; c <= 0; end else begin h[7:0] <= pay[7:0]; h[15:8] <= len; h[31:16] <= {pay[3:0], pay[15:4]}; if (dx == X[3:0]) c[1:0] <= 1; else c[3:2] <= dy == Y[3:0] ? 2 : 3; end\n always_comb begin out[31:24] = h[7:0]; out[23:16] = h[15:8] ^ {4'd0, c}; out[15:0] = h[31:16]; end endmodule\n"+f"module t(input clk, input rst, input [31:0] a, output logic [{32*n-1}:0] y); genvar i; generate for (i = 0; i < {n}; i++) begin : G node #(.X(i % 32), .Y(i / 32)) s(clk, rst, a ^ i, y[32*i +: 32]); end endgenerate endmodule"),
    "selections in many copies": (32, lambda n: f"module sub #(parameter I = 0, W = 8)(input clk, input [15:0] a, output logic [15:0] y); wire [W-1:0] v = a; localparam K = I % 4; always_ff @(posedge clk) begin y[3:0] <= v[K +: 4]; y[7:4] <= v[K+1 +: 4]; y[11:8] <= a[K+2 +: 4]; y[15:12] <= a[K+7 +: 4] ^ v[K +: 4]; end endmodule\nmodule t(input clk, input [15:0] a, output logic [{16*n-1}:0] y); genvar i; generate for (i = 0; i < {n}; i++) begin : G sub #(.I(i)) s(clk, a ^ i, y[16*i +: 16]); end endgenerate endmodule"),
    "a guard in each branch": (50, lambda n: f"module t(input clk, input [15:0] s, input [4:0] i, input [15:0] a, output logic [15:0] y, output logic [19:0] v); logic [15:0] m [20]; always_ff @(posedge clk) " + " else ".join(f"if (s == {k*3} && i < {k%20+1}) begin m[i] <= a + {k}; v[i] <= a[{k%16}]; end" for k in range(n)) + " assign y = m[a[3:0]]; endmodule"),
    "a wide guard in each branch": (100, lambda n: f"module t(input clk, input [15:0] s, input [7:0] i, input [15:0] a, input [{n-1}:0] w, output logic [15:0] y, output logic [{n-1}:0] v); always_ff @(posedge clk) " + " else ".join(f"if (s == {k*3} && i < {k+1}) begin y <= w[i + {k} +: 16]; v[i] <= a[{k%16}]; end" for k in range(n)) + " endmodule"),
    "two processes with a guard in each branch": (24, lambda n: f"module t(input clk, input [7:0] i, input [1:0] a, output logic [199:0] v); always_ff @(posedge clk) " + " else ".join(f"if (i >= {k} && i < {k+2} && a != {k%4}) v[i] <= a[{k%2}];" for k in range(n)) + " always_ff @(posedge clk) " + " else ".join(f"if (i >= {100+k} && i < {102+k} && a != {k%4}) v[i] <= a[{k%2}];" for k in range(n)) + " endmodule"),
    "a guard with a sum in each branch": (50, lambda n: f"module t(input clk, input [4:0] i, input [15:0] a, output logic [31:0] v); always_ff @(posedge clk) " + " else ".join(f"if (i * {k%13+1} + {k} == a[4:0]) v[i + {k%5}] <= a[{k%16}];" for k in range(n)) + " endmodule"),
    "lanes with a guard": (64, lambda n: f"module t(input clk, input [15:0] a, input [9:0] i, output logic [{n-1}:0] y); genvar g; generate for (g = 0; g < {n//8}; g++) begin always_ff @(posedge clk) if (i >= 8*g && i < 8*g+8 && a[g%16]) y[i] <= a[1]; end endgenerate endmodule"),
    "ports with a default": (50, lambda n: "module s(input clk, input logic e = 1'b1, input [7:0] a, output logic [7:0] q); always_ff @(posedge clk) if (e) q <= a; endmodule\n"+f"module t(input clk, input [7:0] a, output logic [{8*n-1}:0] y); logic [{n-1}:0] r; genvar i; generate for (i = 0; i < {n}; i++) begin : G logic v; always_ff @(posedge clk) v <= a[i%8]; s u(clk, v, a, y[8*i +: 8]); end endgenerate endmodule"),
    "an enum with many values": (100, lambda n: f"module t(input clk, input [15:0] a, output logic [15:0] y); typedef enum logic [15:0] {{" + ", ".join(f"S{k} = 4'd3 * {k}" for k in range(n)) + "} e; e s; always_ff @(posedge clk) case (s) " + " ".join(f"S{k}: s <= a[0] ? S{(k+1)%n} : S{(k*5+2)%n};" for k in range(n)) + " default: s <= S0; endcase assign y = s; endmodule"),
    "fields of a table in a package": (50, lambda n: "package p; "+f"localparam logic [{n*8-1}:0] T = {{{', '.join(f'8{chr(39)}d{k*7%256}' for k in range(n))}}}; endpackage\nmodule t(input clk, input [15:0] a, output logic [{n*8-1}:0] y); always_comb begin " + " ".join(f"y[{k*8} +: 8] = a[7:0] ^ p::T[{k*8} +: 8];" for k in range(n)) + " end endmodule"),
    "a `generate if` for each bit of a table": (128, lambda n: f"module t #(parameter [{n-1}:0] M = {n}'h5a5a5a5a5a5a5a5a)(input clk, input [63:0] a, output logic [{n-1}:0] o); for (genvar i = 0; i < {n}; i++) begin : x localparam K = i + 1; if (i < {n - 1} && M[K]) assign o[i] = a[i%64]; else if (i == 0 || !M[i]) assign o[i] = ~a[i%64]; else assign o[i] = 0; end endmodule\n"),
    "a matrix in one module": (512, lambda n: f"module t(input clk, rst, input [{n//16-1}:0] g, input [15:0] r, output [{n//16-1}:0] w); logic [{n//16-1}:0][15:0] o; for (genvar i = 0; i < {n//16}; i++) begin : R for (genvar j = 0; j < 16; j++) begin : C always_ff @(posedge clk) if (rst) o[i][j] <= (i < j); else if (g[i]) o[i][j] <= 0; else if (r[j]) o[i][j] <= 1; end assign w[i] = ~|(r & ~o[i]); end endmodule\n"),
    "parameters made one from the other, with a digit ?": (16, lambda n: "module t(input clk, input [15:0] a, output logic [15:0] o); localparam logic [2:0] ANY = 3'b1??; localparam logic [15:0] C0 = 16'h1234; " + " ".join(f"localparam logic [15:0] C{k+1} = C{k}[0] ? (C{k} >> 1) ^ 16'hA001 : C{k} >> 1;" for k in range(n)) + f" if (C{n}[0]) assign o = a; else always_comb casez (a[2:0]) ANY: o = a; default: o = ~a; endcase endmodule\n"),
    "parameters made one from the other, with a bit that is not there": (16, lambda n: "module t(input clk, input [15:0] a, output logic [15:0] o); localparam logic [16:1] M = 0; localparam logic [15:0] C0 = {15'd3, M[0]}; " + " ".join(f"localparam logic [15:0] C{k+1} = C{k} ^ (C{k} >> 1);" for k in range(n)) + f" if (C{n} == 0) assign o = a; else assign o = ~a; endmodule\n"),
    "a function called in each copy": (32, lambda n: f"module t(input clk, input [63:0] a, output logic [{n-1}:0] o); localparam int L [{n}] = '{{{', '.join(str(i * 7 % 13) for i in range(n))}}}; function automatic int f(int m); f = 0; for (int j = 0; j < m; j++) f += L[j]; endfunction for (genvar i = 0; i < {n}; i++) begin : x localparam int B = f(i); assign o[i] = a[B%64] ^ B[0]; end endmodule\n"),
    "sum written one bit at a time in a latch": (64, lambda n: f"module t(input clk, input [{n-1}:0] a, b, output reg [{n-1}:0] y); reg c; always @* if (!clk) begin c = 0; for (int i = 0; i < {n}; i++) begin y[i] = a[i] ^ b[i] ^ c; c = (a[i] & b[i]) | (c & (a[i] | b[i])); end end endmodule\n"),
    "full `case` with a sum written one bit at a time": (64, lambda n: f"module t(input clk, input [1:0] op, input [{n-1}:0] a, b, output reg [{n-1}:0] y); reg c; always_comb begin c = op[0]; case (op) 0, 1: for (int i = 0; i < {n}; i++) begin y[i] = a[i] ^ b[i] ^ op[0] ^ c; c = (a[i] & (b[i] ^ op[0])) | (c & (a[i] | (b[i] ^ op[0]))); end 2: y = a & b; 3: y = a | b; endcase end endmodule\n"),
    "full `case` that writes one bit after the other and reads it": (64, lambda n: f"module t(input clk, input [1:0] op, input [{n-1}:0] a, b, output reg [{n-1}:0] y); always_comb begin " + J(f"case (op) 0: y[{i}] = a[{i}]; 1: y[{i}] = b[{i}]; 2: y[{i}] = a[{i}] & b[{i}]; 3: y[{i}] = {'y[%d]' % (i - 1) if i else 'a[0]'}; endcase" for i in range(n)) + " if (y[0]) y[1] = b[1]; end endmodule\n"),
    "full `case` in a loop, each bit from the one before": (128, lambda n: f"module t(input clk, input [1:0] op, input [{n-1}:0] a, output logic [{n-1}:0] y); always_comb begin y[0] = a[0]; for (int i = 1; i < {n}; i++) case (op) 0: y[i] = y[i-1]; 1: y[i] = a[i]; 2: y[i] = y[i-1] ^ a[i]; 3: y[i] = ~a[i]; endcase end endmodule\n"),
    "the same in a register": (128, lambda n: f"module t(input clk, input [1:0] op, input [{n-1}:0] a, output logic [{n-1}:0] y); always @(posedge clk) for (int i = 0; i < {n}; i++) begin case (op) 0: y[i] = a[i]; 1: y[i] = !a[i]; 2: y[i] = i ? y[i-1] ^ a[i] : a[0]; 3: y[i] = 1; endcase end endmodule\n"),
    # n elements, the side of the matrix is the root of n: what the units of an AI chip are made of
    "a table loaded and read a row at a time": (1024, lambda n: f"module t(input clk, we, input [6:0] wa, ra, input [{side(n)-1}:0][7:0] d, output logic [{side(n)-1}:0][7:0] q); logic [7:0] b [{side(n)}][{side(n)}]; always_ff @(posedge clk) begin if (we) for (int j = 0; j < {side(n)}; j++) b[wa][j] <= d[j]; for (int j = 0; j < {side(n)}; j++) q[j] <= b[ra][j]; end endmodule"),
    "a table loaded a row and read a column at a time": (1024, lambda n: f"module t(input clk, we, input [6:0] wa, ra, input [{side(n)-1}:0][7:0] d, output logic [{side(n)-1}:0][7:0] q); logic [7:0] b [{side(n)}][{side(n)}]; always_ff @(posedge clk) begin if (we) for (int j = 0; j < {side(n)}; j++) b[wa][j] <= d[j]; for (int j = 0; j < {side(n)}; j++) q[j] <= b[j][ra]; end endmodule"),
    "a sorting network in one block": (1024, lambda n: f"module t(input clk, input [{side(n)-1}:0][15:0] d, output logic [{side(n)-1}:0][15:0] q); logic [15:0] s [{side(n)+1}][{side(n)}]; always_comb begin for (int i = 0; i < {side(n)}; i++) s[0][i] = d[i]; for (int l = 0; l < {side(n)}; l++) begin s[l+1] = s[l]; for (int i = l%2; i+1 < {side(n)}; i += 2) if (s[l][i] > s[l][i+1]) begin s[l+1][i] = s[l][i+1]; s[l+1][i+1] = s[l][i]; end end end always_ff @(posedge clk) for (int i = 0; i < {side(n)}; i++) q[i] <= s[{side(n)}][i]; endmodule"),
    "the requests of a crossbar, written one bit at a time": (4096, lambda n: f"module t(input clk, input [{side(n)-1}:0] v, input [{side(n)-1}:0][6:0] s, input [{side(n)-1}:0][15:0] d, output logic [{side(n)-1}:0][15:0] q); logic [{side(n)-1}:0][{side(n)-1}:0] rq; always_comb for (int o = 0; o < {side(n)}; o++) for (int i = 0; i < {side(n)}; i++) rq[o][i] = v[i] && s[i] == o; for (genvar o = 0; o < {side(n)}; o++) begin : a logic [15:0] x; always_comb begin x = 0; for (int i = 0; i < {side(n)}; i++) x |= {{16{{rq[o][i]}}}} & d[i]; end always_ff @(posedge clk) q[o] <= x; end endmodule"),
    "a register file written a bit at a time": (2048, lambda n: f"module t(input clk, input [63:0] d, input [7:0] be, input [9:0] a, output logic [63:0] q); logic [63:0] m [{n//64}]; always_ff @(posedge clk) begin for (int w = 0; w < {n//64}; w++) for (int b = 0; b < 64; b++) if (a == w && be[b/8]) m[w][b] <= d[b]; q <= m[a]; end endmodule"),
    "a systolic array with a gated clock in every cell": (64, lambda n: "module p(input clk, rst_n, v, input signed [7:0] a, w, input signed [31:0] s, output logic signed [7:0] ao, output logic signed [31:0] so); logic l; always_latch if (!clk) l = v; wire c = clk & l; always_ff @(posedge c or negedge rst_n) if (!rst_n) begin ao <= 0; so <= 0; end else begin ao <= a; so <= s + a * w; end endmodule\n" + f"module t(input clk, rst_n, input [{side(n)-1}:0] v, input signed [{side(n)-1}:0][7:0] a, w, output logic signed [{side(n)-1}:0][31:0] y); logic signed [7:0] h [{side(n)}][{side(n)+1}]; logic signed [31:0] s [{side(n)+1}][{side(n)}]; for (genvar i = 0; i < {side(n)}; i++) begin : r assign h[i][0] = a[i]; assign s[0][i] = 0; assign y[i] = s[{side(n)}][i]; for (genvar j = 0; j < {side(n)}; j++) begin : k p u(clk, rst_n, v[i], h[i][j], w[j], s[i][j], h[i][j+1], s[i+1][j]); end end endmodule"),
    "a grid of accumulators in one loop, with the `if` of the reset inside": (1024, lambda n: f"module t(input clk, rst, en, input [{side(n)-1}:0][7:0] a, w, input [7:0] r, c, output logic signed [31:0] y); logic signed [31:0] s [{side(n)}][{side(n)}]; logic signed [7:0] h [{side(n)}][{side(n)}]; logic signed [7:0] v [{side(n)}][{side(n)}]; "
        f"always_ff @(posedge clk) for (int i = 0; i < {side(n)}; i++) for (int j = 0; j < {side(n)}; j++) if (rst) begin s[i][j] <= 0; h[i][j] <= 0; v[i][j] <= 0; end else if (en) begin h[i][j] <= j == 0 ? a[i] : h[i][j-1]; v[i][j] <= i == 0 ? w[j] : v[i-1][j]; s[i][j] <= s[i][j] + h[i][j] * v[i][j]; end assign y = s[r][c]; endmodule\n"),
    "a grid of accumulators in packed vectors, with the `if` of the reset inside of the loop": (256, lambda n: f"module t(input clk, rst, en, input [{side(n)-1}:0][7:0] a, input [7:0] r, c, output logic signed [31:0] y); logic [{side(n)-1}:0][{side(n)-1}:0][31:0] s; logic [{side(n)-1}:0][{side(n)-1}:0][7:0] h; always_ff @(posedge clk) for (int i = 0; i < {side(n)}; i++) for (int j = 0; j < {side(n)}; j++) if (rst) begin s[i][j] <= 0; h[i][j] <= 0; end else if (en) begin h[i][j] <= j == 0 ? a[i] : h[i][j == 0 ? 0 : j-1]; s[i][j] <= s[i][j] + 32'(h[i][j]); end assign y = s[r][c]; endmodule"),
    "a grid of cells in a packed structure, written a field at a time": (1024, lambda n: f"module t(input clk, rst, en, input [{side(n)-1}:0][7:0] a, input [7:0] r, c, output logic [31:0] y); typedef struct packed {{logic v; logic [7:0] h; logic [31:0] s;}} pe_t; pe_t [{side(n)-1}:0][{side(n)-1}:0] p; always_ff @(posedge clk) for (int i = 0; i < {side(n)}; i++) for (int j = 0; j < {side(n)}; j++) if (rst) begin p[i][j].v <= 0; p[i][j].h <= 0; p[i][j].s <= 0; end else if (en) begin p[i][j].v <= 1; p[i][j].h <= j == 0 ? a[i] : p[i][j == 0 ? 0 : j-1].h; p[i][j].s <= p[i][j].s + 32'(p[i][j].h); end assign y = p[r][c].s; endmodule"),
    "the next state of a grid in packed vectors, where each cell reads again what it has just written": (1024, lambda n: f"module t(input clk, rst, clr, en, input [{side(n)-1}:0][7:0] a, w, input [7:0] r, c, output logic [31:0] y, output logic [15:0] k); logic [{side(n)-1}:0][{side(n)-1}:0][31:0] q, d; logic [{side(n)-1}:0][{side(n)-1}:0][15:0] nq, nd; always_comb begin d = q; nd = nq; for (int i = 0; i < {side(n)}; i++) for (int j = 0; j < {side(n)}; j++) begin if (clr) begin d[i][j] = '0; nd[i][j] = '0; end if (en) begin d[i][j] = d[i][j] + a[i] * w[j]; nd[i][j] = nd[i][j] + 16'd1; end end end always_ff @(posedge clk) if (rst) begin q <= '0; nq <= '0; end else begin q <= d; nq <= nd; end assign y = q[r][c]; assign k = nq[r][c]; endmodule"),
    "the same without a first value for the whole of it": (1024, lambda n: f"module t(input clk, clr, en, input [{side(n)-1}:0][7:0] a, w, input [7:0] r, c, output logic [31:0] y); logic [{side(n)-1}:0][{side(n)-1}:0][31:0] q, d; always_comb for (int i = 0; i < {side(n)}; i++) for (int j = 0; j < {side(n)}; j++) begin d[i][j] = clr ? '0 : q[i][j]; if (en) d[i][j] = d[i][j] + a[i] * w[j]; end always_ff @(posedge clk) q <= d; assign y = q[r][c]; endmodule"),
    "a table of structures written a field at a time in the two branches of an `if`": (256, lambda n: f"module t(input clk, clr, al, input [15:0] ap, dp, input [7:0] tag, output logic [7:0] y); typedef struct packed {{logic v; logic [7:0] tag; logic [2:0] cnt;}} e_t; e_t q [{n}], d [{n}]; always_comb begin for (int i = 0; i < {n}; i++) if (al && ap == i) begin d[i].v = 1; d[i].tag = tag; d[i].cnt = 3; end else begin d[i].v = q[i].v; d[i].tag = q[i].tag; d[i].cnt = q[i].cnt; end if (clr) d[dp].v = 0; end always_ff @(posedge clk) q <= d; assign y = q[dp].tag; endmodule"),
    "a vector written one bit at a time, from the last one, with a condition for each bit": (1024, lambda n: f"module t(input clk, rst, input [{n-1}:0] d, e, output logic [{n-1}:0] q); always_ff @(posedge clk) for (int i = {n-1}; i >= 0; i--) if (rst) q[i] <= 0; else if (e[i]) q[i] <= d[i]; endmodule"),
    "a vector in logic written twice for each bit, the second time with a condition": (1024, lambda n: f"module t(input [{n-1}:0] d, e, output logic [{n-1}:0] q); always_comb begin q = '0; for (int i = 0; i < {n}; i++) begin q[i] = d[i]; if (e[i]) q[i] = ~d[i]; end end endmodule"),
    "a packed table written in a loop where its number is the address": (1024, lambda n: f"module t(input clk, rst, en, input [15:0] wa, ra, input [31:0] d, output logic [31:0] q); logic [{n-1}:0][31:0] m; always_ff @(posedge clk) for (int i = 0; i < {n}; i++) if (rst) m[i] <= 0; else if (en && wa == i) m[i] <= d; assign q = m[ra]; endmodule"),
    "a table with the address looked at inside the loop": (1024, lambda n: f"module t(input clk, rst, we, input [15:0] wa, ra, input [7:0] d, output logic [7:0] q); logic [7:0] m [{n}]; always_ff @(posedge clk) for (int i = 0; i < {n}; i++) if (rst) m[i] <= 0; else if (we && wa == i) m[i] <= d; assign q = m[ra]; endmodule\n"),
    "lanes that move in stages, each stage a wide row of an array": (32, lambda n: f"module t(input clk, input [{n-1}:0][7:0] d, output logic [{n-1}:0][7:0] q); localparam S = $clog2({n}); logic [{n-1}:0][7:0] st [S+1]; logic [{n-1}:0][S:0] mv [S+1]; logic [S:0] z; always_comb begin z = 0; for (int s = 0; s <= S; s++) begin st[s] = 0; mv[s] = 0; end for (int i = 0; i < {n}; i++) if (d[i] != 0) begin st[0][i] = d[i]; mv[0][i] = z; end else z = z + 1'b1; for (int s = 0; s < S; s++) for (int i = 0; i < {n}; i++) if (i >= (1 << s) && mv[s][i][s]) begin st[s+1][i-(1<<s)] |= st[s][i]; mv[s+1][i-(1<<s)] |= mv[s][i]; end else begin st[s+1][i] |= st[s][i]; mv[s+1][i] |= mv[s][i]; end end always_ff @(posedge clk) q <= st[S]; endmodule\n"),
    "a grid of cells kept as an array of wide rows, gone through by columns": (1024, lambda n: f"module t(input clk, rst_n, clr, input [7:0] last, input [{side(n)-1}:0][7:0] a, w, input [7:0] r, output logic [{side(n)-1}:0][23:0] q); logic [{side(n)-1}:0][23:0] s [{side(n)}], sn [{side(n)}]; always_comb begin sn = s; for (int j = 0; j < {side(n)}; j++) for (int i = 0; i < {side(n)}; i++) begin if (j > last) continue; sn[i][j] = sn[i][j] + a[i] * w[j]; if (clr) sn[i][j] = 0; end end always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int i = 0; i < {side(n)}; i++) s[i] <= 0; else s <= sn; assign q = s[r % {side(n)}]; endmodule\n"),
    "a table written as a `case` in a function, read by eight lanes": (512, lambda n: f"module t(input clk, input [7:0][11:0] a, output logic [7:0][15:0] y); function automatic logic [15:0] f(input logic [11:0] x); case (x)\n" + "\n".join(f"{k}: f = 16'h{k * 40503 % 65521:x};" for k in range(n)) + f" default: f = 0; endcase endfunction always_ff @(posedge clk) for (int i = 0; i < 8; i++) y[i] <= f(a[i]); endmodule\n"),
    "registers with a name each, written in a `case`": (128, lambda n: f"module t(input clk, rst_n, we, input [15:0] ad, input [31:0] d, output logic [31:0] q); logic [31:0] " + ", ".join(f"r{k}" for k in range(n)) + "; always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin " + " ".join(f"r{k} <= 0;" for k in range(n)) + " end else if (we) case (ad) " + " ".join(f"{k}: r{k} <= d;" for k in range(n)) + " default: ; endcase always_comb case (ad) " + " ".join(f"{k}: q = r{k};" for k in range(n)) + " default: q = 0; endcase endmodule\n"),
    "a score board: a small machine for each element, in one loop": (512, lambda n: f"module t(input clk, rst, input [15:0] b, r, input act, pre, output logic ok); logic [1:0] s [{n//16}][16]; logic [3:0] k [{n//16}][16]; always_ff @(posedge clk) for (int i = 0; i < {n//16}; i++) for (int j = 0; j < 16; j++) if (rst) begin s[i][j] <= 0; k[i][j] <= 0; end else begin "
        "if (k[i][j] != 0) k[i][j] <= k[i][j] - 1; case (s[i][j]) 0: if (act && b == i && r == j) begin s[i][j] <= 1; k[i][j] <= 5; end 1: if (pre && k[i][j] == 0) begin s[i][j] <= 2; k[i][j] <= 3; end 2: if (k[i][j] == 0) s[i][j] <= 0; default: s[i][j] <= 0; endcase end assign ok = s[b][r] == 0; endmodule\n"),
    "allocator, two rounds of arbiters": (128, lambda n: (lambda k: f"""module t(input clk, rst_n, input [{k-1}:0][{k-1}:0] rq, input [{k-1}:0][7:0] d, output logic [{k-1}:0][7:0] q, output logic [{k-1}:0] v); // the choices of a round, that are read while they are written
logic [{k-1}:0][7:0] gp, ap; logic [{k-1}:0] g [{k}], a [{k}];
always_comb begin for (int o = 0; o < {k}; o++) begin g[o] = '0; for (int j = 0; j < {k}; j++) if (!(|g[o]) && rq[(gp[o] + j) % {k}][o]) g[o][(gp[o] + j) % {k}] = 1; end
 for (int i = 0; i < {k}; i++) begin a[i] = '0; for (int j = 0; j < {k}; j++) if (!(|a[i]) && g[(ap[i] + j) % {k}][i]) a[i][(ap[i] + j) % {k}] = 1; end end
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin gp <= '0; ap <= '0; q <= '0; v <= '0; end
 else begin v <= '0; for (int i = 0; i < {k}; i++) for (int o = 0; o < {k}; o++) if (a[i][o]) begin v[o] <= 1; q[o] <= d[i]; gp[o] <= (i + 1) % {k}; ap[i] <= (o + 1) % {k}; end end
endmodule
""")(side(n))),
    "allocator, grants in arrays of bits": (128, lambda n: (lambda k: f"""module t(input clk, rst_n, input [{k-1}:0][{k-1}:0] rq, input [{k-1}:0][7:0] d, output logic [{k-1}:0][7:0] q, output logic [{k-1}:0] v); // one write for each bit, at a place that changes
logic [7:0] gp [{k}], ap [{k}]; logic g [{k}][{k}], a [{k}][{k}], gd [{k}], ad [{k}];
always_comb begin for (int o = 0; o < {k}; o++) begin gd[o] = 1'b0; ad[o] = 1'b0; for (int i = 0; i < {k}; i++) begin g[o][i] = 1'b0; a[o][i] = 1'b0; end end
 for (int o = 0; o < {k}; o++) for (int j = 0; j < {k}; j++) if (!gd[o] && rq[(gp[o] + j) % {k}][o]) begin g[o][(gp[o] + j) % {k}] = 1'b1; gd[o] = 1'b1; end
 for (int i = 0; i < {k}; i++) for (int j = 0; j < {k}; j++) if (!ad[i] && g[(ap[i] + j) % {k}][i]) begin a[i][(ap[i] + j) % {k}] = 1'b1; ad[i] = 1'b1; end end
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin for (int i = 0; i < {k}; i++) begin gp[i] <= '0; ap[i] <= '0; end q <= '0; v <= '0; end
 else begin v <= '0; for (int i = 0; i < {k}; i++) for (int o = 0; o < {k}; o++) if (a[i][o]) begin v[o] <= 1; q[o] <= d[i]; gp[o] <= (i + 1) % {k}; ap[i] <= (o + 1) % {k}; end end
endmodule
""")(side(n))),
    "first free place, an array of bits": (128, lambda n: (lambda k: f"""module t(input clk, input [{k-1}:0] v, input [{k-1}:0][7:0] pref, output logic [{k-1}:0] ok, output logic [{k-1}:0][7:0] slot);
logic taken [{k}];
always_comb begin for (int i = 0; i < {k}; i++) taken[i] = 1'b0; ok = '0; slot = '0;
 for (int i = 0; i < {k}; i++) if (v[i]) for (int j = 0; j < {k}; j++) begin automatic logic [7:0] s = (pref[i] + j) % {k}; if (!taken[s]) begin taken[s] = 1'b1; ok[i] = 1'b1; slot[i] = s; break; end end end
endmodule
""")(side(n))),
    "allocator, two rounds in arrays of bits": (64, lambda n: (lambda k: f"""module t(input clk, rst, input [{k-1}:0][{k-1}:0] rq, output logic [{k-1}:0][{k-1}:0] g);
logic [7:0] gp [{k}], ap [{k}]; logic mi [{k}], mo [{k}], gr [{k}][{k}]; logic [{k-1}:0][{k-1}:0] acc;
always_comb begin for (int i = 0; i < {k}; i++) begin mi[i] = 0; mo[i] = 0; end acc = '0;
 for (int it = 0; it < 2; it++) begin for (int o = 0; o < {k}; o++) for (int i = 0; i < {k}; i++) gr[o][i] = 0;
  for (int o = 0; o < {k}; o++) if (!mo[o]) for (int j = 0; j < {k}; j++) begin automatic int i = (gp[o] + j) % {k}; if (rq[i][o] && !mi[i]) begin gr[o][i] = 1; break; end end
  for (int i = 0; i < {k}; i++) if (!mi[i]) for (int j = 0; j < {k}; j++) begin automatic int o = (ap[i] + j) % {k}; if (gr[o][i]) begin acc[i][o] = 1; mi[i] = 1; mo[o] = 1; break; end end end end
always_ff @(posedge clk) begin g <= acc; for (int i = 0; i < {k}; i++) if (rst) begin gp[i] <= 0; ap[i] <= 0; end else for (int o = 0; o < {k}; o++) if (acc[i][o]) begin ap[i] <= (o + 1) % {k}; gp[o] <= (i + 1) % {k}; end end
endmodule
""")(side(n))),
    "an arbiter with arrays of bits written with = in a clocked process": (8192, lambda n: (lambda k: f"""module t(input clk, rst, input [{k-1}:0][{k-1}:0] rq, input [{k-1}:0][31:0] d, output logic [{k-1}:0][{k-1}:0] g, output logic [{k-1}:0][31:0] q);
  logic [{(k-1).bit_length()-1}:0] ptr [{k}]; logic busy [{k}]; logic gr [{k}][{k}];
  always_ff @(posedge clk) begin for (int i = 0; i < {k}; i++) begin busy[i] = 0; for (int o = 0; o < {k}; o++) gr[o][i] = 0; end
    for (int o = 0; o < {k}; o++) for (int j = 0; j < {k}; j++) begin automatic logic [{(k-1).bit_length()-1}:0] i; i = ptr[o] + {(k-1).bit_length()}'(j); if (rq[i][o] && !busy[i]) begin gr[o][i] = 1; busy[i] = 1; q[o] <= d[i]; ptr[o] <= rst ? 0 : i + 1; break; end end
    for (int o = 0; o < {k}; o++) for (int i = 0; i < {k}; i++) g[o][i] <= gr[o][i]; end
endmodule
""")(round(n ** (1 / 3)))),   # the work is that of the cube of the side
    "accumulators written with = in a clocked process, that reads a row of them": (1024, lambda n: (lambda k: f"""module t(input clk, rst, clr, en, input [{k-1}:0][7:0] a, b, input [{k.bit_length()-2}:0] r, output logic [{k-1}:0][23:0] q); logic [23:0] acc [{k}][{k}];
  always_ff @(posedge clk) begin for (int i = 0; i < {k}; i++) for (int j = 0; j < {k}; j++) begin if (clr) acc[i][j] = 0; if (en) acc[i][j] = acc[i][j] + a[i] * b[j]; if (rst) acc[i][j] = 0; end
    for (int j = 0; j < {k}; j++) q[j] <= acc[r][j]; end
endmodule
""")(side(n))),
    "a table written with `case`, in each of many copies of a module": (100, lambda n: "module box(input logic [7:0] a, output logic [7:0] y); always_comb case (a) " + " ".join(f"8'd{k}: y = 8'd{k * 167 + 91 & 255};" for k in range(256)) + f" endcase endmodule\nmodule t(input clk, input [{n-1}:0][7:0] d, output logic [{n-1}:0][7:0] q); for (genvar i = 0; i < {n}; i++) begin : g logic [7:0] y; box u(d[i] ^ q[i], y); always_ff @(posedge clk) q[i] <= y; end endmodule\n"),
    "a systolic array, one process for each cell": (256, lambda n: (lambda k: f"""module t #(parameter R = {k}, C = {k}) (input logic clk, rst_n, input logic [R-1:0] ren, input logic clr, drain, input logic signed [7:0] a [R], b [C], output logic signed [31:0] o [C]);
  logic signed [7:0] ah [R][C+1], bv [R+1][C]; logic signed [31:0] acc [R+1][C]; logic cl [R][C+1], dr [R][C+1];
  for (genvar r = 0; r < R; r++) begin : gr
    assign ah[r][0] = a[r], cl[r][0] = clr, dr[r][0] = drain;
    for (genvar c = 0; c < C; c++) begin : gc
      logic signed [15:0] m; assign m = ah[r][c] * bv[r][c];
      always_ff @(posedge clk or negedge rst_n)
        if (!rst_n) begin ah[r][c+1] <= '0; bv[r+1][c] <= '0; acc[r+1][c] <= '0; cl[r][c+1] <= 0; dr[r][c+1] <= 0; end
        else if (ren[r]) begin ah[r][c+1] <= ah[r][c]; bv[r+1][c] <= bv[r][c]; cl[r][c+1] <= cl[r][c]; dr[r][c+1] <= dr[r][c];
          if (dr[r][c]) acc[r+1][c] <= acc[r][c]; else acc[r+1][c] <= (cl[r][c] ? 32'sd0 : acc[r+1][c]) + 32'(m); end
    end
  end
  for (genvar c = 0; c < C; c++) begin : gb assign bv[0][c] = b[c], acc[0][c] = '0, o[c] = acc[R][c]; end
endmodule
""")(side(n))),
    "a sorting network, each comparator with its pair in an array of its own": (16, lambda n: """module t #(parameter N=SIZE, W=16) (input clk, input [N-1:0][W-1:0] d, output logic [N-1:0][W-1:0] q);
 localparam L = $clog2(N), S = L*(L+1)/2; logic [W-1:0] st [S+1][N];
 for (genvar i=0;i<N;i++) assign st[0][i] = d[i];
 for (genvar p=0;p<L;p++) for (genvar k=0;k<=p;k++) begin : T localparam P = 1<<p, K = P>>k, I = p*(p+1)/2+k;
  for (genvar i=0;i<N;i++) begin : C
   localparam bit LOW = (i >= K%P) && (((i-(K%P))/K)%2==0) && (i+K<N) && (i/(2*P)==(i+K)/(2*P)); localparam bit HIGH = (i >= K) && (i-K >= K%P) && (((i-K-(K%P))/K)%2==0) && ((i-K)/(2*P)==i/(2*P));
   if (LOW) begin : X logic [W-1:0] o [2]; always_comb begin o[0] = st[I][i]; o[1] = st[I][i+K]; if (st[I][i] > st[I][i+K]) begin o[0] = st[I][i+K]; o[1] = st[I][i]; end end assign st[I+1][i] = o[0]; assign st[I+1][i+K] = o[1]; end
   else if (!HIGH) assign st[I+1][i] = st[I][i]; end end
 always_ff @(posedge clk) for (int i=0;i<N;i++) q[i] <= st[S][i]; endmodule
""".replace("SIZE", str(n))),
    "cells of logic, each one with its scores in an array of its own": (64, lambda n: """module t #(parameter N=SIZE, W=10) (input clk, input [N-1:0][1:0] a, b, output logic [W-1:0] q);
 logic [W-1:0] h [N+1][N+1]; logic [W-1:0] e [N+1][N+1], f [N+1][N+1];
 for (genvar i=0;i<=N;i++) begin assign h[i][0] = 0; assign e[i][0] = 0; assign f[i][0] = 0; if (i > 0) begin assign h[0][i] = 0; assign e[0][i] = 0; assign f[0][i] = 0; end end
 for (genvar r=1;r<=N;r++) for (genvar c=1;c<=N;c++) begin : C logic [W-1:0] s [3];
  always_comb begin
   s[0] = a[r-1] == b[c-1] ? h[r-1][c-1] + 2 : h[r-1][c-1] > 1 ? h[r-1][c-1] - 1 : 0;
   s[1] = h[r][c-1] > 3 ? h[r][c-1] - 3 : 0; if (e[r][c-1] > s[1] + 1) s[1] = e[r][c-1] - 1;
   s[2] = h[r-1][c] > 3 ? h[r-1][c] - 3 : 0; if (f[r-1][c] > s[2] + 1) s[2] = f[r-1][c] - 1;
   if (s[1] > s[0]) s[0] = s[1]; if (s[2] > s[0]) s[0] = s[2]; end
  assign h[r][c] = s[0]; assign e[r][c] = s[1]; assign f[r][c] = s[2]; end
 always_ff @(posedge clk) q <= h[N][N]; endmodule
""".replace("SIZE", str(side(n)))),
    "a rotator written in one stage for each bit of its shift": (64, lambda n: """module t #(parameter N = SIZE, L = $clog2(N))(input clk, input [N-1:0][7:0] d, input [L-1:0] sh, output logic [N-1:0][7:0] o);
  logic [L:0][N-1:0][7:0] t; assign t[0] = d;
  for (genvar i = 0; i < L; i++) for (genvar j = 0; j < N; j++) begin : g assign t[i+1][j] = sh[i] ? t[i][(j + (1 << i)) % N] : t[i][j]; end
  always_ff @(posedge clk) o <= t[L];
endmodule
""".replace("SIZE", str(n))),
}


def late(*_): raise TimeoutError("more than 300 seconds")


def one(kind, n, sized=None):
    folder = tempfile.mkdtemp(prefix="scale_"); path = os.path.join(folder, "t.sv")
    if sized:   # Verilator itself, with the usual options, may need more than ten minutes, or 13 GB, for two loops with a `break`: it is stopped, and nothing is said of that size
        signal.signal(signal.SIGXCPU, late); resource.setrlimit(resource.RLIMIT_CPU, (300, 600)); resource.setrlimit(resource.RLIMIT_AS, (6 << 30, 6 << 30))
    try:
        with open(path, "w") as h: h.write(sized(kind, n) if sized else FAMILIES[kind][1](n))
        os.mkdir(folder + "/v"); tree.verilator([path], "t", folder + "/v"); t = tree.load(folder + "/v", ([path], "t", ())); t.doubts(); read = resource.getrusage(resource.RUSAGE_SELF).ru_maxrss >> 10   # the trees of Verilator, that may be large by themselves
        start = time.process_time(); _, net = netlist.translate(t, check.periods(netlist.clocks_of(t)[0])[0], None, False, True); middle = time.process_time(); net.remarks()
        return middle - start, time.process_time() - middle, resource.getrusage(resource.RUSAGE_SELF).ru_maxrss >> 10, read
    except (tree.Stop, tree.NoReference, RecursionError, MemoryError, TimeoutError) as e: return f"{type(e).__name__}: {e}"[:160]
    finally: shutil.rmtree(folder, ignore_errors=True)


def grids(a, made):
    """grids written in many ways (gen_grid.py), or processes with loops (gen_loops.py), each one at three sizes: twice the side is four times the cells"""
    first, count, side_, jobs = *map(int, a[:3]), int(a[3]) if len(a) > 3 else 2; slow = 0
    with ProcessPoolExecutor(jobs, max_tasks_per_child=1) as pool:
        work = {k: [pool.submit(one, k, side_ << s, made.sized) for s in range(3)] for k in range(first, first + count)}
        for k, tries in work.items():
            found = [f.result() for f in tries]; bad = []; most = CELLS * (made.cost(k) / 4 if made is gen_loops else 1); text = "; ".join(x if isinstance(x, str) else f"{x[0]:.1f} s and {x[1]:.1f} s, {x[2]} MB" for x in found)
            if any(isinstance(x, str) and x.startswith("NoReference") for x in found): what = "none"   # not even Verilator
            elif any(isinstance(x, str) for x in found): bad = ["stop"] if not all(isinstance(x, str) for x in found) or not all(x.startswith("Stop") for x in found) else []; what = "STOP"   # all the sizes alike: a form that is refused, as fuzz.py says
            else:
                bad = [what for j, what in enumerate(("translation", "notes")) if found[2][j] > (2 * LEAST if made is gen_loops else LEAST) and found[2][j] > most * found[1][j]] + ["memory"] * (found[2][2] > MOST / 2 and found[2][2] > 1.2 * found[2][3] and found[2][2] - 40 > most * (found[1][2] - 40)); what = "SLOW" if bad else "ok  "   # 40 MB: Python itself
            slow += bool(bad); print(what, k, *bad, "|", text, flush=True)
    print("COUNT grids |", count, "ways to write one, too slow or stopped:", slow)
    return bool(slow)


def main(a):
    if a and a[0] in ("grid", "loops"): return grids(a[1:], gen_grid if a[0] == "grid" else gen_loops)
    part, parts = map(int, a.pop(0).split("/")) if a and "/" in a[0] else (0, 1)
    grow = {k: "gates */" in f[1](1) for k, f in FAMILIES.items()}   # n signals behind 20 n gates: twice of both is four times the work, not more
    jobs = int(a[0]) if a else 2; names = (a[1:] or list(FAMILIES))[part::parts]; slow = 0
    with ProcessPoolExecutor(jobs, max_tasks_per_child=1) as pool:   # each circuit in a process of its own, to know its memory
        work = {k: [(n, pool.submit(one, k, n)) for n in (FAMILIES[k][0] << s for s in range(3))] for k in names}
        for k, tries in work.items():
            found = [(n, f.result()) for n, f in tries]
            if any(isinstance(x, str) for _, x in found): print("STOP", k, [x for _, x in found if isinstance(x, str)][0], flush=True); slow += 1; continue
            bad = [what for j, what in enumerate(("translation", "notes")) if found[2][1][j] > LEAST and found[2][1][j] > (BOTH if grow[k] else LIMIT) * found[1][1][j]] + ["memory"] * (found[2][1][2] > MOST and found[2][1][2] > MORE * found[1][1][2]); slow += bool(bad)
            print("SLOW" if bad else "ok  ", k, *bad, "|", "; ".join(f"{n}: {x[0]:.1f} s and {x[1]:.1f} s, {x[2]} MB" for n, x in found), flush=True)
    print("COUNT scale |", len(names), "families, too slow or stopped:", slow)
    return bool(slow)


if __name__ == "__main__": sys.exit(main(sys.argv[1:]))
