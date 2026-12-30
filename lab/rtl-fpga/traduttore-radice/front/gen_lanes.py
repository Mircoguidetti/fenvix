"""Circuits that keep a table as an array of wide rows (`logic [N-1:0][W-1:0] s [M]`) and read and write its lanes in loops, under conditions that change at each round: the way compactors, sorters, shifters in stages and grids of cells are written."""


def module(name, r):
    n, w, m = r.choice((2, 3, 4)), r.choice((1, 2, 4)), r.choice((2, 3)); function = r.random() < 0.2; clocked = r.random() < 0.3 and not function
    ones = lambda k: (1 << k) - 1   # noqa: E731
    row = lambda: r.choice((f"{r.randrange(m)}", "k", f"(k + 1) % {m}", f"{m - 1} - k", "k", f"ra % {m}" if r.random() < 0.4 else "k"))   # noqa: E731
    lane = lambda: r.choice(("i", "i", f"(i + 1) % {n}", f"{n - 1} - i", f"{r.randrange(n)}", f"rb % {n}" if r.random() < 0.3 else "i", "p"))   # noqa: E731

    def element(t=None):
        t = t or r.choice("sst" if not function else "ss"); x = f"{t}[{row()}]"
        if r.random() < 0.12: return x, n * w
        x += f"[{lane()}]"
        if w > 1 and r.random() < 0.2: low = r.randrange(w); high = r.randrange(low, w); return f"{x}[{high}:{low}]", high - low + 1
        return x, w

    def value(size, deep=1):
        k = r.randrange(9 if deep else 5)
        if k < 1: return f"{size}'h{r.choice((0, ones(size), r.getrandbits(size))):x}"
        if k < 2: return f"{size}'(d >> {r.choice(('i', 'k', f'(i * {w})', '1'))})"
        if k < 5: x, _ = element(); return f"{size}'({x})"
        if k < 6: return f"({cond(deep - 1)} ? {value(size, deep - 1)} : {value(size, deep - 1)})"
        return f"({value(size, deep - 1)} {r.choice('+-^|&')} {value(size, deep - 1)})"

    def cond(deep=1):
        x, size = element(); return r.choice((f"en[i % 4]", f"en[k % 4]", f"i > {r.randrange(n)}", f"{x} != 0", f"{x} > {size}'({value(size, 0)})", f"i[0]", f"d[i] && {x} == {size}'d0", f"p < {n - 1}"))

    def statement(deep):
        k = r.randrange(10)
        if k < 5 or not deep:
            x, size = element("s" if r.random() < 0.7 or function else "t"); return f"{x} {r.choice(('=', '=', '=', '|=', '+=', '^='))} {value(size)};"
        if k < 7: return f"if ({cond()}) begin {body(deep - 1)} end" + (f" else begin {body(deep - 1)} end" if r.random() < 0.6 else "")
        if k < 8: return f"case (en[1:0]) 0: begin {body(deep - 1)} end {r.randrange(1, 4)}: begin {body(deep - 1)} end default: ; endcase"
        if k < 9: return f"if ({cond()}) {r.choice(('continue', 'continue', 'break'))};"
        return f"p = {r.choice((f'(p + 1) % {n}', 'i', '0'))};"

    def body(deep): return " ".join(statement(deep) for _ in range(r.randrange(1, 3)))
    begin = r.choice((f"for (int k = 0; k < {m}; k++) s[k] = '0;", "s = q;" if clocked or r.random() < 0.0 else f"for (int k = 0; k < {m}; k++) for (int i = 0; i < {n}; i++) s[k][i] = {w}'(d >> i);", f"for (int k = 0; k < {m}; k++) s[k] = {n * w}'(d * (k + 3));"))
    loops = " ".join(f"for (int {a} = 0; {a} < {x}; {a}++) for (int {b} = 0; {b} < {y}; {b}++) begin {body(r.choice((1, 1, 2)))} end" for a, x, b, y in (("k", m, "i", n) if r.random() < 0.6 else ("i", n, "k", m) for _ in range(r.randrange(1, 3))))
    head = f"module {name}(input clk, input [31:0] d, input [3:0] en, input [1:0] ra, input [2:0] rb, output logic [{n * w - 1}:0] o, output logic [{m * n * w - 1}:0] z);\n typedef logic [{n - 1}:0][{w - 1}:0] row; row s [{m}], t [{m}], q [{m}]; int p;\n"
    if function:
        return head + f" function automatic row f(input logic [31:0] d, input logic [3:0] en, input logic [1:0] ra, input logic [2:0] rb); row s [{m}]; int p; p = 0; {begin} {loops} return s[{r.randrange(m)}]; endfunction\n assign o = f(d, en, ra, rb); always_ff @(posedge clk) z <= {{{m}{{f(d ^ z[0], en, rb[1:0], rb)}}}};\nendmodule\n"
    out = " ".join(f"assign z[{k * n * w} +: {n * w}] = {'q' if clocked else 't'}[{k}];" for k in range(m))
    first = f"p = 0; t = q; {begin} {loops}"
    if clocked: return head + f" always_ff @(posedge clk) begin {first} q <= s; end\n assign o = q[ra % {m}]; {out}\nendmodule\n"
    return head + f" always_comb begin {first} end\n always_ff @(posedge clk) begin q <= s; o <= s[ra % {m}]; end\n {out}\nendmodule\n"
