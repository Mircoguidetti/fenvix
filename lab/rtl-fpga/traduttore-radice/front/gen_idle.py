"""Random circuits with a clock that opens latches and starts, through them, processes that may never run: the translator may find out that it does not need that clock. The conditions after `iff` read the clocks and the latches too, and some wires read a clock that cannot change them."""


def module(name, r):
    periods = [(2, 0), (2, 0), (4, 0), (4, 1), (6, 1)]; c, e = r.choice(periods), r.choice(periods); ones = lambda: r.choice(["1", "0", "f", "!en", "en", "v0", "a[0]", "~v0"])   # noqa: E731
    lines = [f"//C clk={c[0]}@{c[1]},en={e[0]}@{e[1]}", f"module {name}(input clk, input en, input f, input [7:0] a, output logic [7:0] o, output [7:0] y);", f"logic v0{r.choice(['', ' = 0', ' = 1'])}; logic [7:0] q, n;"]
    lines.append(f"always_ff @({r.choice(['posedge', 'negedge'])} {r.choice(['clk', 'clk', 'en'])}) v0 <= {r.choice(['f', 'a[1]', '~v0', '1'])};")
    signals = ["clk", "en", "v0"]
    for k in range(r.randint(1, 3)):
        v, first = f"l{k}", r.choice(["", " = 0", " = 1", " = 1"]); opened = r.choice(["en", "en", "!en", "clk", "en & f", "en | clk", "en ^ clk", r.choice(signals)])
        lines += [f"logic {v}{first};", f"always_latch if ({opened}) {v} = {ones()};"]; signals.append(v)
        if r.random() < .5: lines.append(f"wire w{k} = {r.choice([f'~{v}', f'{v} & en', f'{v} | clk', f'{v} ^ v0', f'{v} & {r.choice(signals)}', f'f | ({r.choice(signals)} & f)', f'f ? f : {r.choice(signals)} & f', f'({v} & a[2]) | (~{v} & a[2])', f'f & ({v} | a[0] | ~a[0])'])};"); signals.append(f"w{k}")
    asks = lambda: r.choice(["", "", f" iff {r.choice(signals)}", f" iff ({r.choice(signals)} {r.choice('&|^')} {r.choice(['f', *signals])})", f" iff !{r.choice(signals)}"])   # noqa: E731
    lines.append(f"always_ff @({r.choice(['posedge', 'negedge'])} {r.choice(signals[2:])}{asks()}) o <= {r.choice(['o + 1', 'a', 'q', 'o + a'])};")
    lines.append(f"always_ff @({r.choice(['posedge', 'negedge'])} {r.choice(['clk', *signals])}{r.choice(['', '', f' or posedge {signals[-1]}'])}{asks()}) begin if ({r.choice(signals)}) q <= {r.choice(['a', 'q + 1', 'o', 'n'])}; n <= n + {r.choice(['1', 'q', 'a'])}; end")
    return "\n".join([*lines, f"assign y = {r.choice(['q', 'n', 'q ^ n', 'q + ' + r.choice(signals[2:])])};", "endmodule"]) + "\n"
