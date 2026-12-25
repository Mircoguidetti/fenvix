"""memories, queues and shift registers with elements of more than 64 bits: written with calculations that leave something past the width, whole, in pieces, through functions and tasks, and read by
operations that take the whole element (shifts, comparisons, sums, wider targets). Written after the eleventh pass: what is read from a memory is taken for clean, so nothing dirty may get in"""


def make(name, r):
    w = r.choice((65, 66, 70, 72, 81, 95, 97, 100, 127, 129, 135)); d = r.choice((2, 3, 4, 8, 16, 70)); x = max(1, (d - 1).bit_length())

    def small(): return r.choice(("(a[0] == b[1])", "(&a[5:0])", "a[3]", "(s > 3)", "(^b)", "(a < b)"))

    def wide(k=2):
        if not k: return r.choice(("a", "b", "q", "m[i]", "m[j]", f"{w}'(s)", f"{{{w}{{{small()}}}}}", f"{w}'({small()})", f"f({small()})"))
        e = lambda: wide(k - 1)   # noqa: E731
        return r.choice((f"(~{e()})", f"({e()} + {e()})", f"({e()} - {e()})", f"(-{e()})", f"({e()} << s)", f"({e()} >> s)", f"({e()} ^ {e()})", f"({small()} ? {e()} : {e()})", f"({e()} * {w}'(s))", f"({e()} & {e()})", f"($signed({e()}) >>> s)", f"({e()} | ~{e()})"))
    write = lambda t, op: r.choice((f"{t}[i] {op} {wide()};", f"{t}[i] {op} {wide(1)};", f"{t}[i][{w-1}:64] {op} {w-64}'({wide(1)} >> 60);", f"{t}[i][s[5:0] +: 7] {op} 7'(~s);", f"if ({small()}) {t}[i] {op} {wide()}; else {t}[j] {op} ~b;"))   # noqa: E731
    lines = [f" logic [{w-1}:0] m[{d}], t[{d}];", f" function automatic [{w-1}:0] f(input x); f = {{{w}{{x}}}}; if (s[0]) f = f + {w}'(x); endfunction"]
    lines.append(f" always_ff @(posedge clk) begin if (a[0]) begin {write('m', '<=')} end {r.choice(('', f'm[j] <= m[i];', f'for (int k = 1; k < {d}; k++) if (b[7]) m[k] <= ~m[k-1];'))} q <= {r.choice(('m[j]', wide(1), wide(2)))}; end")
    lines.append(f" always_comb begin for (int k = 0; k < {d}; k++) t[k] = m[k]; {write('t', '=')} end")
    for k in range(4):
        v = r.choice(("m[j]", "m[i]", "t[j]", "t[i]", "q", f"m[{r.randrange(d)}]"))
        lines.append(f" assign o{k} = {r.choice((f'({w + 40})({chr(39)}0)', f'{v} >> s', f'{v} > {wide(1)}', f'{v} == t[i]', f'{w + 40}{chr(39)}({v})', f'{v} + {v}', f'{{8{chr(39)}h5a, {v}}}', f'{v}[{w-1}:{w-9}]', f'$signed({v}) >>> s', f'^{v}', f'{v} ? a : b')).replace(f'({w + 40})({chr(39)}0)', f'{v} >> 60')};")
    outs = ", ".join(f"output [{w + 40 - 1}:0] o{k}" for k in range(4))
    return f"module {name}(input clk, input [{w-1}:0] a, b, input [7:0] s, input [{x-1}:0] i, j, output logic [{w-1}:0] q, {outs});\n" + "\n".join(lines) + "\nendmodule\n"
