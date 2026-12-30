"""Circuits whose instances, and the copies of a `generate for`, have a signal of a list of events tied to a number, or to something that never changes, or to an element of an array of ports: clocks, resets and levels."""


def module(name, r):
    n = r.choice((1, 2, 3)); still = r.random() < 0.7
    u, v = (r.choice(("a", "b", "r0", "r0", "l0", "clk", "ck[0]", "(dd == 32'd77)", "(dd[31:8] > dd[23:0])", "(d[0] == dd[7:0])", "(^dd)")) for _ in "uv")   # what is always the same may be made of inputs, of a register, of a latch or of a clock
    wires = " logic r0, l0; always_ff @(posedge clk) r0 <= a; always_latch if (en) l0 = b;" + (f" wire w0 = {u} & ~{u}, w1 = ~({v} & ~{v}), z = 0, o1 = 1;" if still else f" wire w0 = {u} & b, w1 = a | {v}, z = 0, o1 = 1;")
    tie = lambda: r.choice(("w0", "w1", "z", "o1", "1'b0", "1'b1", "a", "b", "ck[0]", f"rs[{n - 1}]", "en", "r0", "l0"))   # noqa: E731
    def events(kinds):
        return " or ".join(f"{r.choice(('', '', 'posedge ', 'negedge ')) if kinds else r.choice(('posedge ', 'negedge '))}{x}" for x in r.sample("xyc", r.choice((1, 2, 2, 3))))
    subs, uses = [], []
    for k in range(r.choice((1, 2, 3))):
        e = events(r.random() < 0.6); first = e.split(" or ")[0].split()[-1]
        body = r.choice(("q = 5;", f"if ({first}) q = 1; else q = d;", "q <= d;", f"if ({first}) q <= 3; else q <= q + d;", "q = c ? 9 : 5;", "q = {x, y, c, d[0]};"))
        subs.append(f"module {name}_s{k}(input x, y, c, input [7:0] d, output logic [7:0] q); always @({e}) {body} endmodule\n")
        if r.random() < 0.5: uses.append(f" for (genvar i = 0; i < {n}; i++) begin : g{k} {name}_s{k} u(.x({r.choice((tie(), 's[i]'))}), .y({tie()}), .c({r.choice(('ck[i]', 's[i]', 'clk'))}), .d(d[i]), .q(q{k}[i])); end")
        else: uses.append("".join(f" {name}_s{k} u{k}_{i}(.x({tie()}), .y({tie()}), .c({r.choice(('clk', tie()))}), .d(d[{i}]), .q(q{k}[{i}]));" for i in range(n)))
    if r.random() < 0.6:
        e = r.choice(("s[i] or posedge z", "posedge ck[i]", "posedge ck[i] or negedge rs[i]", "posedge clk or negedge rs[i]", "s[i]", "ck[i] or s[i]", "posedge ck[i] or posedge w0")); k = len(uses); uses.append(f" for (genvar i = 0; i < {n}; i++) begin : h always @({e}) q{k}[i] {r.choice(('=', '<='))} {'!rs[i] ? 8' + chr(39) + 'd7 : ' if 'rs' in e else ''}{r.choice(('5', 'd[i]', '{7' + chr(39) + 'd0, s[i]}'))}; end")
    outs = ", ".join(f"output logic [7:0] q{k} [{n}]" for k in range(len(uses)))
    return "".join(subs) + f"module {name}(input clk, a, b, en, input ck [{n}], rs [{n}], input [7:0] d [{n}], input [31:0] dd, {outs});\n{wires} wire [{n - 1}:0] s; assign s = {n}'({{r0, b, w0, a, w1}} >> {r.randrange(4)});\n" + "\n".join(uses) + "\nendmodule\n"
