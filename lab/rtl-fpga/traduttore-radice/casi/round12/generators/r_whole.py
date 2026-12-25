"""arrays used as a whole (read, written, given to `inside`) next to the same thing one element at a time, in loops that Verilator leaves as loops; copies of a `generate` that are not alike; divisions by a 0, or of the smallest
number by -1, with constants; a start signal made of many wires"""


def make(name, r):
    n = r.choice([2, 3, 4]); w = r.choice([4, 8, 32]); L = [f" logic [{w-1}:0] m [{n}], q [{n}], v [{n}]; logic [{w-1}:0] c, y0, y1; logic signed [{w-1}:0] y2 [3]; logic [7:0] y3; logic [15:0] y4;"]; pick = lambda: f"[{r.randrange(n)}]"   # noqa: E731
    new = lambda: "'{" + ", ".join(r.choice(["d", "b", "d + i", "c", f"m{pick()}", f"q{pick()}", "b ^ i"]) for _ in range(n)) + "}"   # noqa: E731
    body = []
    for _ in range(r.randint(2, 5)):
        body.append(r.choice([lambda: "q = m;", lambda: f"m <= {new()};", lambda: f"m <= q;", lambda: f"c = c + q{pick()};", lambda: f"c = c ^ m{pick()};", lambda: f"m{pick()} <= {r.choice(['d', 'c', 'b + i'])};", lambda: f"q{pick()} = {r.choice(['b', 'c', 'd'])};", lambda: f"q = {new()};", lambda: "if (d inside {m}) c = c + 1;"])())
    rounds = r.choice(["k", "k", str(r.choice([3, 40, 100]))])
    L.append(f" always_ff @(posedge clk) begin c = 0; for (int i = 0; i < {rounds}; i++) begin {' '.join(body)} end y0 <= c; end assign y1 = m{pick()} ^ m{pick()};")
    order = [f"v = '{{{', '.join(r.choice(['d', 'b', 'd & b']) for _ in range(n))}}};", f"v{pick()} = b;"]; L.append(f" always_comb begin {' '.join(order)} y3 = 8'(v{pick()}) + {{7'd0, d inside {{v}}}}; end")
    val = lambda: r.choice(["-1", "0", "1", f"{w}'sd{1 << w - 1}", "x", "5"]) if w == 32 else r.choice(["-1", "0", "1", "x", "3"])   # noqa: E731
    L.append(f" wire signed [{w-1}:0] x = d; wire signed [{w-1}:0] one = {val()}; for (genvar g = 0; g < 3; g++) begin : gg wire signed [{w-1}:0] a, e; if (g == {r.randrange(3)}) begin assign a = {val()}; assign e = {val()}; end else begin assign a = {val()}; assign e = {r.choice([val(), 'one'])}; end assign y2[g] = a {r.choice('//%')} e + {r.choice(['0', '3', 'one'])}; end")
    k = r.randint(2, 12); L.append(f" logic [{k-1}:0] ok = '1; always_ff @(posedge clk) ok <= {{{k}{{1'b1}}}} & {{d[0], {k-1}'(b)}} | {k}'(k); " + " ".join(f"wire g{i} = {r.choice([f'ok[{i}]', f'^ok | ok[{i}]', f'|(ok & {k}' + chr(39) + f'd{r.randrange(1 << k)}) ^ ok[{i}]'])};" for i in range(k)) + f" wire start = {' & '.join(r.choice(['', '~']) + f'g{i}' for i in range(k))}; always_ff @({r.choice(['posedge', 'negedge'])} start) y4 <= y4 + 1;")
    if r.random() < .3: L.append(" wire tie = 1; wire inv = ~tie; logic [3:0] z; initial z = inv ? 5 : 1; always_ff @(posedge clk) z <= z + 4'(b);")
    return f"module {name}(input clk, input [{w-1}:0] d, b, input [6:0] k, output [{w-1}:0] o0, o1, output signed [{w-1}:0] o2 [3], output [7:0] o3, output [15:0] o4);\n" + "\n".join(L) + "\n assign o0 = y0; assign o1 = y1; assign o2 = y2; assign o3 = y3; assign o4 = y4;\nendmodule\n"
