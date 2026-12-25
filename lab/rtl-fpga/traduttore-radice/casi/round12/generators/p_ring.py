"""Latches whose enable is made in the same process as something that reads them: the processes go around, the values do not. The usual Verilator cuts the process in parts and there is no loop left, with -O0
it stays in one piece. The enable may be written more than once, pass through another wire or another process, and close more than one latch; clocked processes look at what comes out"""


def make(name, r):
    n = r.choice((1, 4, 8, 8, 33)); bit = lambda: r.choice(("e", "f", "a[0]", "d[0]", "s", "(e & f)", "(e ^ f)", "!e", "1'b0", "1'b1"))   # noqa: E731
    data = lambda: r.choice(("a", "d", "(a ^ d)", "(a + d)", "k"))   # noqa: E731
    latches = range(r.choice((1, 1, 2, 3))); body, after = [f"y = {data()};"], []
    for k in latches: body.append(f"en{k} = {bit()};")
    for _ in range(r.choice((1, 2, 3))):
        k = r.choice(latches); read = f"y = {r.choice((f'l{k}', f'l{k} + 1', f'y ^ l{k}'))};"; close = f"en{r.choice(latches)} = {bit()};"
        body.append(r.choice((read, f"if ({bit()}) begin {read} {close} end", f"if ({bit()}) {close} else {read}", f"case ({{e, f}}) 0: {read} 1: {close} default: begin {close} {read} end endcase")))
    if r.random() < .3: r.shuffle(body)
    star = r.choice(("always @*", "always_comb", "always_comb"))
    for k in latches:
        open_ = r.choice((f"en{k}", f"en{k}", f"!en{k}", f"en{k} & {bit()}", f"w{k}")); after.append(f"wire w{k} = en{k} {r.choice('&|^')} {bit()}; always_latch if ({open_}) l{k} = {data() if k == 0 or r.random() < .6 else f'l{k-1}'};")
    if r.random() < .5: after.append(f"always_ff @(posedge clk) begin k <= {r.choice(('y', 'l0', 'k + a'))}; s <= {bit()}; end")
    else: after.append("always_ff @(posedge clk) begin k <= k + d; s <= a[0]; end")
    outs = [f"l{k}" for k in latches]; ports = "".join(f", output [{n-1}:0] o{x}" for x in outs)
    return (f"module {name}(input clk, e, f, input [{n-1}:0] a, d, output logic [{n-1}:0] y{ports});\n logic [{n-1}:0] {', '.join(outs)}, k; logic {', '.join(f'en{k}' for k in latches)}, s;\n"
            f" {star} begin {' '.join(body)} end\n {chr(10).join(after)}\n {' '.join(f'assign o{x} = {x};' for x in outs)}\nendmodule\n")
