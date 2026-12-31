"""One process with loops over arrays, as an engineer writes an allocator, a scoreboard, an accumulator or a queue: rows of N places and squares of N by N, kept in many ways, written with = or <=, at fixed places
or at places that change, with `if`, `break`, a counter that moves in the loop, a search, a sum, a swap. The same choices can be made at any size N: scale.py measures them at three sizes, fuzz.py judges them small."""

import random

ROWS = ("[N-1:0][W-1:0] {}", "[W-1:0] {} [N]", "[N*W-1:0] {}")
SQUARES = ("[N-1:0][N-1:0][W-1:0] {}", "[W-1:0] {} [N][N]", "[N-1:0][W-1:0] {} [N]", "[N*N*W-1:0] {}")
STEPS = ("cells", "row", "search", "corner", "line", "read", "scatter", "gather", "sum", "shift", "pack", "swap", "grant", "most", "clear", "column", "route")


class Loops:
    def __init__(self, r):
        self.r = r; pick = r.choice; self.w = pick((4, 6, 8)); self.kept = {k: r.randrange(3) for k in "uv"} | {k: r.randrange(4) for k in "mn"}
        self.flags = pick(("[N-1:0] {}", "{} [N]")); self.now = pick(("=", "=", "<=")); self.steps = [pick(STEPS) for _ in range(pick((1, 2, 2, 3)))]; self.guard = pick(("", "", "if (en) ", "if (!rst) "))

    def row(self, k, i): return f"{k}[({i})*W +: W]" if self.kept[k] == 2 else f"{k}[{i}]"

    def cell(self, k, i, j): return f"{k}[(({i})*N+({j}))*W +: W]" if self.kept[k] == 3 else f"{k}[{i}][{j}]"

    def value(self, i, j="0"):
        return self.r.choice((f"a[{i}]", f"b[{i}]", f"a[{i}] + b[{j}]", f"a[{i}] ^ W'({j})", f"a[{i}] & b[{j}]", f"(hit[{i}] ? a[{i}] : b[{j}])"))

    def step(self, what):
        pick, row, cell, v, op = self.r.choice, self.row, self.cell, self.value, self.now; x, y = pick(("uv", "vu")); m = pick("mn"); at = pick(("p", "c", "L'(p + c)")); when = pick(("", "if (hit[i]) ", f"if ({row(x, 'i')} != 0) ", "if (clr) "))
        each = "for (int i = 0; i < N; i++) "; both = each + "for (int j = 0; j < N; j++) "
        if what == "cells": return f"{both}{when}{cell(m, 'i', 'j')} {op} {cell(m, 'i', pick(('j', 'j', '(j + 1) % N')))} + {v('i', 'j')};"
        if what == "row": return f"{each}{when}{row(x, 'i')} {op} {row(pick((x, y)), 'i')} {pick('+^&|')} {v('i')};"
        if what == "search": return f"{each}if (hit[i] && !busy[i]) begin busy[i] = 1; k = L'(i); {pick(('break;', ''))} end {row(x, 'k')} {op} {v('0')};"
        if what == "corner": return f"{cell(m, 'p', 'c')} {op} {v('0')};"
        if what == "line": return f"{each}{when}{cell(m, at, 'i')} {op} {v('i')};"
        if what == "column": return f"{each}{when}{cell(m, 'i', at)} {op} {v('i')};"
        if what == "read": return f"{each}{row(x, 'i')} {op} {cell(m, *pick(((at, 'i'), ('i', at))))};"
        if what == "scatter": return f"{each}{when}{row(x, 'L' + chr(39) + '(a[i])')} {op} {v('i')};"
        if what == "gather": return f"{each}{when}{row(x, 'i')} {op} {row(y, 'L' + chr(39) + '(b[i])')};"
        if what == "sum": return f"s = 0; {each}{when}s = s + 16'({row(x, 'i')}); {row(y, 'p')} {op} W'(s);"
        if what == "shift": return pick((f"for (int i = N - 1; i > 0; i--) {row(x, 'i')} {op} {row(x, 'i - 1')}; {row(x, '0')} {op} a[0];", f"for (int i = 0; i < N - 1; i++) {when}{row(x, 'i')} {op} {row(x, 'i + 1')}; {row(x, 'N - 1')} {op} b[0];"))
        if what == "pack": return f"k = 0; {each}if (hit[i]) begin {row(x, 'k')} {op} a[i]; k = k + 1; end"
        if what == "swap": return f"for (int i = {pick('01')}; i < N - 1; i += 2) if ({row(x, 'i')} > {row(x, 'i + 1')}) begin t = {row(x, 'i')}; {row(x, 'i')} {op} {row(x, 'i + 1')}; {row(x, 'i + 1')} {op} t; end"
        if what == "grant": return f"{both}begin k = L'(j){pick(('', ' + p'))}; if ({pick(('rq[i][k]', 'rq[k][i]', 'hit[k]'))} && !busy[k]) begin busy[k] = 1; {row(x, 'i')} {op} {pick(('a[k]', 'W' + chr(39) + '(k)'))}; break; end end"
        if what == "most": return f"t = 0; k = 0; {each}if ({row(x, 'i')} {pick(('>', '>='))} t) begin t = {row(x, 'i')}; k = L'(i); end {row(y, 'k')} {op} t;"
        if what == "route": return f"for (int s = 0; s < L; s++) for (int i = 0; i < N / 2; i++) begin if (hit[i]) {cell(m, 's + 1', '2 * i + 32' + chr(39) + '(a[i][s % W])')} {op} {cell(m, 's', 'i')}; {cell(m, 's + 1', '2 * i + 32' + chr(39) + '(!a[i][s % W])')} {op} {cell(m, 's', 'i + N / 2')}; end"   # the switches of a butterfly network
        return f"if (clr) {both}{cell(m, 'i', 'j')} {op} '0;"

    def text(self, name, n):
        used = "\n    ".join(self.guard + "begin " + self.step(s) + " end" for s in self.steps); flags = "logic " + self.flags.format("busy") + ";"; out = f"o[i] <= {self.row('u', 'i')} ^ {self.row('v', 'i')}"; at = self.r.choice((("p", "i"), ("i", "c"), ("i", "i"))); more = f"z[i] <= {self.cell('m', *at)} ^ {self.cell('n', *at)}"
        kept = " ".join("logic " + (ROWS if k in "uv" else SQUARES)[self.kept[k]].format(k) + ";" for k in "uvmn")
        return f"""module {name} #(parameter N = {n}, W = {self.w}, L = $clog2(N)) (input logic clk, rst, en, clr, input logic [N-1:0][W-1:0] a, b, input logic [N-1:0] hit, input logic [N-1:0][N-1:0] rq, input logic [L-1:0] p, c, output logic [N-1:0][W-1:0] o, z);
  {kept} {flags} logic [L-1:0] k; logic [W-1:0] t; logic [15:0] s;
  always_ff @(posedge clk) begin k = 0; t = 0; s = 0; for (int i = 0; i < N; i++) busy[i] = 0;
    {used}
    for (int i = 0; i < N; i++) begin {out}; {more}; end
  end
endmodule
"""


def module(name, r, n=None): return Loops(r).text(name, n or r.choice((4, 4, 8)))


def sized(seed, n): return module("t", random.Random(f"loops{seed}"), n)


def cost(seed):
    """how many times more work the circuit has for twice N"""
    return 8 if "grant" in Loops(random.Random(f"loops{seed}")).steps else 4.5   # 4.5: places that change are of more bits
