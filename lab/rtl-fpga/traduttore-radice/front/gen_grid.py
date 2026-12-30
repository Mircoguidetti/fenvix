"""Grids of cells, as in the array of an AI chip, written in many ways: how the cells are kept (packed vectors, structures, arrays, one flat vector, two banks), which process writes them (one with loops,
logic for the next state, one for each cell or row), how they are gone through, and what a cell does. The same choices can be made at any size N: scale.py measures them at three sizes, fuzz.py judges them small."""

import random

STORES = ("packed", "struct", "array", "flat", "bank", "fieldbank", "rows", "up", "arraystruct", "bankin")


class Grid:
    def __init__(self, r, n):
        self.r, self.n = r, n; pick = r.choice
        self.w, self.a = pick((4, 8)), pick((12, 16, 20)); self.width = {"x": self.w, "y": self.w, "s": self.a, "v": 1}
        self.store = pick(STORES); self.apart = {k: pick(("packed", "array", "flat", "rows")) for k in "xysv"}; self.mixed = r.random() < .3   # mixed: each field is kept in its own way
        self.style = pick(("ff", "ff", "next", "next", "cells", "lines")); self.bank = pick(("b", "~b", "!b", "row[0]")); self.back = pick(("b", "~b"))
        if self.style in ("cells", "lines") and self.how("x") == "flat" and r.random() < .5: self.style = "ff"

    def how(self, k): return self.apart[k] if self.mixed else self.store

    def at(self, k, i, j, tail="", bank=None):
        """a field of the cell in line i and column j; tail: "n" for its next value"""
        w, how, b = self.width[k], self.how(k), bank or self.back
        if how in ("struct", "arraystruct"): return f"p{tail}[{i}][{j}].{k}"
        if how == "fieldbank": return f"p{tail}[{i}][{j}].{k}" + (f"[{b}]" if k == "x" else "")
        if how == "flat": return f"{k}{tail}[(({i})*N+({j}))*{w} +: {w}]"
        if how == "bank": return f"{k}{tail}" + (f"[{b}]" if k in "xs" else "") + f"[{i}][{j}]"
        if how == "bankin": return f"{k}{tail}[{i}]" + (f"[{b}]" if k in "xs" else "") + f"[{j}]"
        return f"{k}{tail}[{i}][{j}]"

    def declared(self):
        out, told = [], set()
        for k, w in self.width.items():
            how = self.how(k); two = "[1:0]" if k in "xs" else ""
            if how in ("struct", "arraystruct", "fieldbank"):
                if "p" in told: continue
                told.add("p"); fields = " ".join(f"logic {'[1:0]' if how == 'fieldbank' and f == 'x' else ''}[{q - 1}:0] {f};" for f, q in self.width.items())
                out.append(f"typedef struct packed {{{fields}}} pe_t; " + ("pe_t p [N][N], pn [N][N];" if how == "arraystruct" else "pe_t [N-1:0][N-1:0] p, pn;")); continue
            for name in (k, k + "n"):
                out.append({"packed": f"logic [N-1:0][N-1:0][{w - 1}:0] {name};", "up": f"logic [0:N-1][0:N-1][{w - 1}:0] {name};", "array": f"logic [{w - 1}:0] {name} [N][N];", "rows": f"logic [N-1:0][{w - 1}:0] {name} [N];",
                            "flat": f"logic [N*N*{w}-1:0] {name};", "bank": f"logic {two}[N-1:0][N-1:0][{w - 1}:0] {name};", "bankin": f"logic [N-1:0]{two}[N-1:0][{w - 1}:0] {name};"}[how])
        return out

    def names(self):
        return sorted({"p" if self.how(k) in ("struct", "arraystruct", "fieldbank") else k for k in self.width})

    def cell(self, i, j, tail, eq):
        """what a cell does: the choices do not depend on the size"""
        r, pick, at = self.r, self.r.choice, self.at; put = lambda k, e, b=None: f"{at(k, i, j, tail, b)} {eq} {e};"   # noqa: E731
        old = lambda k, ii=i, jj=j: at(k, ii, jj, "n" if tail and (ii, jj) == (i, j) and r.random() < .3 else "")   # noqa: E731   the next value, or the one of now
        x, y, s, v = old("x"), old("y"), old("s"), old("v"); a = self.a; loop = self.style not in ("cells",)
        out = []
        if loop and r.random() < .3: out.append(pick((f"if (!en[{i}]) continue;", f"if (hold[{j}]) continue;", f"if ({j} > col) continue;", f"if ({j} > col) break;", f"if (hold[{j}]) break;")))
        many = [
            lambda: f"if (ld && row == {i}) {put('x', f'wd[{j}]', self.bank)}", lambda: f"if (ld) {put('x', f'wd[{j}]', self.bank)}", lambda: f"if (ld && row == {i} && col == {j}) {put('x', 'wd[0]')}",
            lambda: put("y", f"{j} == 0 ? di[{i}] : {at('y', i, f'({j}+N-1)%N')}"), lambda: f"if (en[{i}]) {put('y', f'{i} == 0 ? di[{j}] : ' + at('y', f'({i}+N-1)%N', j))}",
            lambda: put("s", f"{s} + {a}'({x} * {y})"), lambda: f"if (en[{i}]) {put('s', f'mac({s}, {x}, {y})')}", lambda: f"if ({v}) {put('s', f'sat({s}, {x}, {y})')}", lambda: put("s", f"clr ? '0 : mac({s}, {x}, {y})"),
            lambda: f"if (clr) {put('s', chr(39) + '0')} else if (en[{i}] && !hold[{j}]) {put('s', f'{s} + {a}' + chr(39) + f'({x})')}", lambda: f"if ({y} != 0) {put('s', f'{s} - {a}' + chr(39) + f'({y})')}",
            lambda: put("v", f"en[{i}] ^ hold[{j}]"), lambda: f"if ({v} && {x}[0]) {put('v', '0')} else {put('v', f'{j} == 0 ? en[{i}] : ' + at('v', i, f'({j}+N-1)%N'))}",
            lambda: f"case (op) 0: {put('s', x)} 1: {put('s', f'{s} + 1')} 2: if ({v}) {put('y', x)} default: {put('v', f'~{v}')} endcase", lambda: f"if ({s}[{a - 1}]) begin {put('s', chr(39) + '0')} {put('v', '1')} end",
            lambda: put("s", f"{i} == 0 ? {a}'(di[{j}]) : {at('s', f'({i}+N-1)%N', j)} + {a}'({x})"),
        ]
        out += [f() for f in r.sample(many, r.choice((2, 3, 3, 4)))]
        if r.random() < .25: out = [f"if (!rst) begin {put('s', chr(39) + '0')} {put('v', '0')} end else begin {' '.join(out)} end"]
        return " ".join(out)

    def loops(self, body):
        """the loops of a process over all the cells"""
        kind = self.r.choice(("ij", "ij", "ij", "ji", "k", "down"))
        if kind == "k": return f"for (int k = 0; k < N*N; k++) begin {body('(k/N)', '(k%N)')} end"
        i, j = "for (int i = 0; i < N; i++)", "for (int j = 0; j < N; j++)"
        if kind == "down": i = "for (int i = N-1; i >= 0; i--)"
        return f"{j} {i} begin {body('i', 'j')} end" if kind == "ji" else f"{i} {j} begin {body('i', 'j')} end"

    def text(self, name):
        r, pick, n, w, a = self.r, self.r.choice, self.n, self.w, self.a; bits = max((n - 1).bit_length(), 1); out = []
        out += [f"module {name}(input clk, rst, ld, clr, b, input [1:0] op, input [{bits - 1}:0] row, col, input [{n - 1}:0] en, hold, input [{n - 1}:0][{w - 1}:0] wd, di, output logic [{a - 1}:0] o0, output logic [{w - 1}:0] o1, output logic [{n - 1}:0][{a - 1}:0] o2, output logic [{n - 1}:0] o3);",
                f"localparam N = {n};", *self.declared(),
                f"function automatic logic [{a - 1}:0] mac(input logic [{a - 1}:0] s, input logic [{w - 1}:0] x, y); " + pick((f"mac = s + {a}'(x * y);", f"return s + {a}'(x) * {a}'(y);", f"logic [{a - 1}:0] m; m = {a}'(x) * {a}'(y); mac = s + m;")) + " endfunction",
                f"function automatic logic [{a - 1}:0] sat(input logic [{a - 1}:0] s, input logic [{w - 1}:0] x, y); " + pick((f"logic [{a}:0] m; m = {{1'b0, s}} + {a + 1}'(x) * {a + 1}'(y); if (m[{a}]) sat = '1; else sat = m[{a - 1}:0];", f"logic [{a}:0] m; m = {{1'b0, s}} + {a + 1}'(x); return m[{a}] ? '1 : m[{a - 1}:0];")) + " endfunction"]
        if self.style == "next":
            star = pick(("always_comb", "always @*")); first = " ".join(f"{k}n = {k};" for k in self.names()); body = self.loops(lambda i, j: self.cell(i, j, "n", "="))
            out += [f"{star} begin {first} {body} end", "always_ff @(posedge clk) begin " + " ".join(f"{k} <= {k}n;" for k in self.names()) + " end"]
        else:
            whole = self.r.random() < .3 and self.style == "ff"; other = f"if (ld && clr) {self.at('x', 'row', 'col', '', self.bank)} <= wd[0];" if whole and n & n - 1 == 0 else ""
            if self.style == "ff": out.append(f"always_ff @(posedge clk) begin {self.loops(lambda i, j: self.cell(i, j, '', '<='))} {other} end")
            elif self.style == "lines": out.append(f"for (genvar i = 0; i < N; i++) begin : gi always_ff @(posedge clk) for (int j = 0; j < N; j++) begin {self.cell('i', 'j', '', '<=')} end end")
            else: out.append(f"for (genvar i = 0; i < N; i++) begin : gi for (genvar j = 0; j < N; j++) begin : gj always_ff @(posedge clk) begin {self.cell('i', 'j', '', '<=')} end end end")
        out.append(f"assign o0 = {self.at('s', 'row', 'col')};" if n & n - 1 == 0 else f"assign o0 = row < N && col < N ? {self.at('s', 'row', 'col')} : '0;")
        out.append(f"always_comb begin o1 = '0; for (int i = 0; i < N; i++) o1 ^= {self.at('x', 'i', '(N-1)')} ^ {self.at('y', 'i', '(N-1)')}; end")
        out.append(f"for (genvar j = 0; j < N; j++) begin : go assign o2[j] = {self.at('s', '(N-1)', 'j')}; assign o3[j] = {self.at('v', '(N-1)', 'j')}; end"); return "\n".join(out) + "\nendmodule\n"


def module(name, r, n=None): return Grid(r, n or r.choice((2, 3, 4, 4, 5))).text(name)


def sized(seed, n): return module("t", random.Random(f"grid{seed}"), n)
