"""Random circuits whose registers start from a table: a `case` whose items are as wide as what they are compared with, that Verilator turns into one long number or into an array, read by an `initial`, by a declaration, by
$past, by a wire that a process starts from. What the table holds is there from the very beginning, before anything has run."""


def table(name, r):
    """a function with a `case`, and the bits of its argument and of its result"""
    n, w = r.choice((2, 3, 4, 5, 6)), r.choice((1, 3, 7, 8, 13, 16, 33, 70)); kind = r.choice(("case", "case", "casez", "unique case")); items = []
    for k in r.sample(range(1 << n), r.choice((1 << n, (1 << n) - 1, max(3, 1 << n - 1)))):
        digits = f"{k:0{n}b}"
        if kind == "casez" and r.random() < .3: low = r.randrange(1, n); digits = digits[:n - low] + "?" * low
        items.append(f"{n}'b{digits}: {name} = {w}'h{r.getrandbits(w):x};")
    other = "" if kind == "unique case" and len(items) == 1 << n else f" default: {name} = {w}'h{r.getrandbits(w):x};"
    return f"  function {r.choice(('automatic ', 'automatic ', ''))}[{w - 1}:0] {name}(input [{n - 1}:0] x); {kind} (x) {' '.join(items)}{other} endcase endfunction", n, w


def module(name, r):
    lines, outs, body = [], [], []
    for k in range(r.choice((1, 2, 3))):
        text, n, w = table(f"f{k}", r); lines.append(text); f, words = f"f{k}", 1 << n; how = r.randrange(9); at = r.randrange(words); sign = r.choice(("<=", "<=", "="))
        outs.append(f"output logic [{w - 1}:0] o{k}"); other = f"{w}'h{r.getrandbits(w):x}"
        if how == 0: body.append(f"  logic [{w - 1}:0] m{k} [0:{words - 1}]; initial for (int i = 0; i < {words}; i++) m{k}[i] = {f}(i[{n - 1}:0]);\n  always_ff @(posedge clk) begin o{k} <= m{k}[a[{n - 1}:0]]; if (en) m{k}[b[{n - 1}:0]] <= {other}; end")
        elif how == 1: body.append(f"  logic [{w - 1}:0] s{k} = {f}({n}'d{at}); assign o{k} = s{k};\n  always_ff @(posedge clk) if (en) s{k} <= {f}(a[{n - 1}:0]);")
        elif how == 2: body.append(f"  always_ff @(posedge clk) o{k} <= $past({f}(a[{n - 1}:0]){r.choice(('', ', 2'))});")
        elif how == 3: body.append(f"  logic [{n - 1}:0] i{k} = {at}; wire [{w - 1}:0] y{k} = {f}(i{k}); logic [{w - 1}:0] s{k}; initial s{k} = {f}(i{k}) ^ {other};\n  always_ff @(posedge clk) begin i{k} <= a[{n - 1}:0]; s{k} <= y{k}; end\n  assign o{k} = s{k} + y{k};")
        elif how == 4: body.append(f"  logic [{n - 1}:0] i{k}; logic [{w - 1}:0] s{k}; initial begin i{k} = {at}; if ({f}(i{k}) > {other}) s{k} {sign} {f}(~i{k}); else s{k} {sign} {f}(i{k}) + 1; end\n  always_ff @(posedge clk) if (b[0]) s{k} <= {f}(a[{n - 1}:0]);\n  assign o{k} = s{k};")
        elif how == 5: body.append(f"  logic [{n - 1}:0] i{k} = {at}; always_ff @(posedge clk) i{k} <= i{k} + 1; wire t{k} = {f}(i{k})[0];\n  logic [{w - 1}:0] s{k} = {f}({n}'d{at}); always_ff @(posedge t{k}) s{k} <= {f}(a[{n - 1}:0]);\n  assign o{k} = s{k};".replace(f"{f}(i{k})[0]", f"1'({f}(i{k}))"))
        elif how == 6: body.append(f"  logic [{w - 1}:0] s{k}; initial begin s{k} = 0; for (int i = 0; i < {words}; i++) s{k} = s{k} * 3 + {f}(i[{n - 1}:0]); end\n  always_ff @(posedge clk) if (en) s{k} <= {f}(a[{n - 1}:0]) ^ s{k};\n  assign o{k} = s{k};")
        elif how == 7: body.append(f"  logic [{w - 1}:0] s{k}; initial begin automatic logic [{n - 1}:0] x = {at}; s{k} = {f}(x); s{k} = s{k} ^ {f}(s{k}[0] ? x : ~x); end\n  always_latch if (en) s{k} = {f}(a[{n - 1}:0]);\n  assign o{k} = s{k};")
        else: body.append(f"  logic [1:0][{w - 1}:0] s{k}; initial s{k} = '{{{f}({n}'d{at}), {f}({n}'d{words - 1 - at})}};\n  always_ff @(posedge clk or posedge en) if (en) s{k} <= {{{f}({n}'d{at}), {other}}}; else s{k} <= {{s{k}[0], {f}(a[{n - 1}:0])}};\n  assign o{k} = s{k}[1];")
    return "\n".join([f"module {name}(input clk, en, input [7:0] a, b, {', '.join(outs)});", *lines, *body, "endmodule"])
