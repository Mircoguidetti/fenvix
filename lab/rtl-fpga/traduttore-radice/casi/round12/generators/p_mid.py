"""a process that writes a variable more than once and reads, in the middle, wires made of it; and parts of the fields of a struct at fixed places, in range or past the end, up to widths of more than 64 bits.
Written after the fourteenth run: the pass `dfg` of Verilator puts the logic of such a wire between the two writes, and its C++ gives all ones for a part that goes past the end"""


def make(name, r):
    n, f, g = r.choice((3, 5, 8, 17, 33, 40)), r.choice((2, 3, 4)), r.choice((3, 7, 9, 16, 33))
    names = ["a", "b", "c", "x", "q", "u", "v", "w"]

    def part():
        first = r.randrange(f + 3); last = first + r.choice((0, 1, 2, 5, 11)); return r.choice((f"{n}'(s.v[{last}:{first}])", f"(|s.v[{last}:{first}])", f"(a > s.v[{last}:{first}])", f"(^{{s.v[{min(last, f - 1)}:{min(first, f - 1)}], c}})", f"{n}'(s.v[{last}:{first}] >> {r.randrange(9)})"))

    def value(k=2, have=names):
        if not k: return r.choice(have) if r.random() < .8 else part()
        e = lambda: value(k - 1, have)   # noqa: E731
        return r.choice((f"({e()} + {e()})", f"({e()} ^ {e()})", f"({e()} <= {e()} ? {e()} : {e()})", f"({e()} - {e()})", f"({e()} >> 1)", f"(~{e()})", f"({e()} & {e()})"))
    base = ["a", "b", "c", "q"]; lines = [f" typedef struct packed {{ logic [{g-1}:0] h; logic [{f-1}:0][{g-1}:0] v; }} s_t; s_t s; logic [{n-1}:0] q, u, v, w, x, y; logic [{4*n-1}:0] d;"]
    lines.append(f" always_ff @(posedge clk) begin q <= {value(1, base + ['x'])}; s <= {{s, a, b}}; end")
    lines.append(f" assign u = {value(1, base + ['x'])}; assign v = {value(1, base + ['u'])}; always_comb w = {value(1, base + ['x', 'v'])};")
    body = ["d = 0;", f"x = {value(1, base)};"]
    for _ in range(r.randrange(2, 6)):
        body.append(r.choice((f"d[{r.randrange(4)}*{n} +: {n}] = {value(1)};", f"d[c[1:0]*{n} +: {n}] = {value(1)};", f"if (c[{r.randrange(min(n, 3))}]) d[{n-1}:0] = {value(1)};", f"y = {value(1)};", f"x = {value(1, base)};", f"for (int k = 0; k < 3; k++) d[k] = {r.choice('uvw')}[k];")))
    body.append(f"x = {value(1, base)};"); body.insert(1, "y = 0;"); lines.append(f" always_comb begin {' '.join(body)} end")
    lines.append(f" assign o = d; assign p = {{x, y, u, v}}; always_ff @(posedge clk) t <= {value(1)}; assign z = {part()};")
    return f"module {name}(input clk, input [{n-1}:0] a, b, c, output [{4*n-1}:0] o, p, output logic [{n-1}:0] t, output [{n-1}:0] z);\n" + "\n".join(lines) + "\nendmodule\n"
