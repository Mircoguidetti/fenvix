"""Bits that are not all inside of a vector, read at a number, at a wire that never changes or at a place that moves; the vector is a wire, a register or a constant, cut from something wider or not, and what is read is used in arithmetic that Verilator may work out by itself."""


def module(name, r):
    lines = ["//C clk=2", f"module {name}(input clk, input z, input signed [2:0] c, input [7:0] a, input [70:0] w, output logic [63:0] o, p, output logic [95:0] q);"]; made = {}
    wires = {"n0": r.randint(0, 7), "n1": r.randint(0, 7), "n2": r.choice([0, 0, 1, 7])}
    lines += [f"wire {r.choice(['', 'signed '])}[2:0] {n} = 3'd{x};" for n, x in wires.items()]
    source = lambda: r.choice(["31'(c)", "a", "w", "{a, c}", "$signed(a)", "a + c", "w >> c", f"{r.choice([8, 65, 90])}'d{r.getrandbits(8)}", "-c", "{3{c}}", "~w", "a << 3", *made])   # noqa: E731
    for k in range(r.randint(2, 4)):
        size, low = r.choice([1, 3, 5, 7, 8, 8, 16, 31, 32, 33, 64, 65, 70]), r.choice([0, 0, 0, 2]); up = r.random() < .2; edge = f"[{low}:{low + size - 1}]" if up else f"[{low + size - 1}:{low}]"; sign = r.choice(["", "", "signed "]); kind = r.random()
        if kind < .5: lines.append(f"wire {sign}{edge} v{k}; assign v{k} = {source()};")
        elif kind < .65: lines.append(f"localparam logic {sign}{edge} v{k} = {size}'h{r.getrandbits(size):x};")
        elif kind < .85: lines.append(f"logic {sign}{edge} v{k}; always_ff @(posedge clk) v{k} <= {source()};")
        else: lines.append(f"logic {sign}{edge} v{k}; always_comb if (z) v{k} = {source()}; else v{k} = {source()};")
        made[f"v{k}"] = size, low, up

    def read():
        v = r.choice([*made]); size, low, up = made[v]; n = r.choice([1, 2, 3, 5, 8, 33, size]); near = r.choice([low + size - 1, low + size - n // 2 - 1, low - 1 + n // 2, low + size, low]); moving = r.choice(["c", "a[2:0]", "n0", "n1", "(n0 + n1)", "n2 * 8", f"({near} + n2)", f"({near} - n0)", f"(c + {near})"])
        if r.random() < .25: return f"{v}[{r.choice([str(near), moving])}]"
        if r.random() < .3: a, b = near, near + n - 1; return f"{v}[{a}:{b}]" if up else f"{v}[{b}:{a}]"
        return f"{v}[{r.choice([str(near), str(near), moving])} {r.choice(['+:', '-:'])} {n}]"

    def whole(depth):
        x = read() if r.random() < .75 else r.choice(["a", "c", "n0", "5", "0", *made]); y = whole(depth - 1) if depth else read(); k = r.random()
        if k < .3: return x
        if k < .65: return f"({x} {r.choice(['+', '-', '*', '&', '|', '^', '/', '%'])} {y})"
        if k < .75: return f"({x} {r.choice(['==', '!=', '<', '>='])} {y})"
        if k < .85: return f"{{{x}, {y}}}"
        if k < .95: return f"({r.choice(['z', 'z', read()])} ? {x} : {y})"
        return f"{r.choice(['!', '~', '|', '-', '$signed'])}({x})"
    return "\n".join([*lines, f"assign o = {whole(2)};", f"always_ff @(posedge clk) p <= {whole(2)};", f"always_comb if ({whole(1)}) q = {whole(1)}; else q = {whole(0)};", "endmodule"]) + "\n"
