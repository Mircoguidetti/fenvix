"""Small circuits with the forms of the twelfth reading and of the extra hunt that no other generator writes: an `initial` that writes with = and then with <=, what is constant in a list of signals (a reset
that never comes, a clock tied to 0), a net or a register with a constant as one of its drivers, a wire read before the = that changes what it is made of, two edges of the same clock under two names with
`iff`, arithmetic of `int`, a part of a calculation that is also written somewhere else,
an `initial` that reads a wire that never changes, a register that an `initial` writes with <= and a loop with <=, a gated clock. Each block has its own variables, and may sit in a module inside another one"""


def make(name, r):
    n = r.choice((1, 3, 4, 8, 16, 31, 32, 33)); top, inner, outs = [], [], []
    const = lambda: f"{n}'d{r.randrange(1 << min(n, 8))}"   # noqa: E731
    data = lambda: r.choice(("a", "b", "(a + b)", "(a ^ b)", "(a - b)", const()))   # noqa: E731

    def start(k):
        first, then = r.choice(((1, 0), (0, 1), (1, 1), (0, 0))); gate = r.choice((f"e{k}", f"(e{k} & c)", f"(e{k} | c)", f"!e{k}", f"e{k}w"))
        use = r.choice((f"always_latch if ({gate}) q{k} = {data()};", f"always_comb q{k} = {gate} ? {data()} : {data()};", f"always_ff @(posedge {gate.strip('!') if gate[0] != '(' else f'e{k}'}) q{k} <= {data()};",
                        f"always @(e{k}) q{k} = {data()};", f"always_ff @(posedge clk) if ({gate}) q{k} <= {data()};"))
        body = r.choice((f"e{k} = {first}; e{k} <= {then};", f"e{k} = {first}; e{k} = {then};", f"e{k} <= {then};", f"e{k} = {first};"))
        return f"logic e{k}; wire e{k}w = e{k}; logic [{n-1}:0] q{k}; initial begin {body} end {use}"

    def still(k):
        off = r.choice(("wire i{0} = 0; wire s{0} = ~i{0};", "wire s{0} = 1;", "wire s{0} = 0;", "localparam E{0} = 0; wire s{0} = !E{0};", "logic s{0}; assign s{0} = 1'b1;", "logic s{0} = 1;")).format(k)
        edge = r.choice(("posedge", "negedge")); active = f"s{k}" if edge == "posedge" else f"!s{k}"
        return f"{off} logic [{n-1}:0] q{k}; " + r.choice((f"always_ff @(posedge clk or {edge} s{k}) if ({active}) q{k} <= {const()}; else q{k} <= {data()};", f"always @(s{k}) q{k} = {data()};",
                                                          f"always @(s{k} or a) q{k} = {data()};", f"always_ff @({edge} s{k}) q{k} <= {data()};", f"always_ff @(posedge clk) if (s{k}) q{k} <= {data()};"))

    def drivers(k):
        kind = r.choice(("wire", "wand", "wor", "logic", "logic")); m = r.randrange(n)
        if kind != "logic": return f"{kind} [{n-1}:0] q{k}; assign q{k}{r.choice(('', f'[{m}]'))} = {r.choice(('0', chr(39) + '1', const()))}; " + (f"assign q{k} = {data()};" if r.random() < .5 else f"assign q{k}[{n-1}:{m}] = {data()};")
        return f"logic [{n-1}:0] q{k}; " + r.choice((f"always_comb begin q{k} = {const()}; q{k}[{m}] = c; end", f"initial q{k} = {const()}; always_ff @(posedge clk) q{k}[{m}] <= c;", f"logic [{n-1}:0] w{k} = {const()}; assign q{k} = w{k} + a;"))

    def before(k):
        body = [f"q{k} = w{k};", f"x{k} = x{k} {r.choice('+-^')} {r.choice(('a', 'b'))};"]
        if r.random() < .4: body[0] = f"if (c) {body[0]}"
        if r.random() < .3: body.append(f"q{k} = q{k} ^ w{k};")
        if r.random() < .3: body[0] = body[0].replace(" = ", " <= ")
        return f"logic [{n-1}:0] x{k} = 0, q{k}; wire [{n-1}:0] w{k} = {r.choice((f'x{k} + 1', f'~x{k}', f'x{k} ^ a'))}; always @(posedge clk) begin {' '.join(body)} end"

    def twins(k):
        one, two = r.sample(("c", "a[0]", "b[0]", "!c"), 2); second = r.choice((f"posedge k{k} iff {two}", f"posedge k{k}", f"negedge k{k} iff {two}", f"posedge clk iff {two}"))
        return f"wire k{k} = {r.choice(('clk', 'clk', '~clk'))}; logic [{n-1}:0] q{k} = 0; always_ff @(posedge clk iff {one} or {second}) q{k} <= q{k} + {data()};"

    def whole(k):
        big = r.choice(("i{0} * j{0}", "i{0} + j{0}", "i{0} - j{0}", "i{0} * 32'sd65537", "-i{0}")).format(k); use = r.choice(("({0}) > 0", "({0}) >>> 3", "({0}) < i{1}", "({0}) / 3", "({0}) == 0", "64'({0})")).format(big, k)
        return f"int i{k}, j{k}; logic [{n-1}:0] q{k}; always_ff @(posedge clk) begin i{k} <= {{a, b}}; j{k} <= {{b, a, c}}; q{k} <= {n}'({use}); end"

    def shared(k):
        e = f"({data()} {r.choice('+-*')} {{w{k}, w{k}}})"; return f"logic [{n-1}:0] w{k}, x{k}, y{k}; wire [{n-1}:0] q{k} = x{k} ^ y{k}; always_ff @(posedge clk) begin w{k} <= {data()}; x{k} <= {e} >> {r.randrange(n + 2)}; y{k} <= {e} >> {r.randrange(2 * n)}; end"
    def soon(k):
        wire = r.choice(("wire v{0} = 1; wire w{0} = ~v{0};", "wire v{0} = 0; wire w{0} = !v{0};", "wire [1:0] v{0} = 2; wire w{0} = v{0}[1] ^ v{0}[0];", "wire w{0} = 1;")).format(k)
        begin = r.choice((f"q{k} = w{k} ? {const()} : {const()};", f"if (w{k}) q{k} = {const()};", f"q{k} <= {{{n}{{w{k}}}}};", f"for (int i = 0; i < {n}; i++) q{k}[i] = w{k} ^ (i > 1);"))
        return f"{wire} logic [{n-1}:0] q{k}; initial begin {begin} end always_ff @(posedge clk) q{k} <= q{k} {r.choice('+-^')} {data()};"

    def rounds(k):
        m = r.choice((4, 8, 40, 64)); write = r.choice((f"q{k}w[i] <= b[i % {n}];", f"q{k}w[i] <= i > 0 ? q{k}w[i-1] : c;", f"if (c) q{k}w[i] <= a[(i + 1) % {n}];"))
        return f"logic [{m-1}:0] q{k}w; logic [{n-1}:0] q{k}; initial q{k}w {r.choice(('<=', '<=', '='))} {r.randrange(8)}; always @(posedge clk) for (int i = 0; i < {m}; i++) {write} assign q{k} = {n}'(q{k}w >> {r.randrange(m)});"

    def gates(k):
        gate = r.choice((f"clk & e{k}", f"clk | e{k}", f"~(clk & e{k})"))
        return f"logic e{k}{r.choice(('', ' = 1'))}; always_latch if (!clk) e{k} = {r.choice(('c', 'a[0]', '!c'))}; wire g{k} = {gate}; logic [{n-1}:0] q{k}; always_ff @(posedge g{k}) q{k} <= {data()};"
    for k, what in enumerate(r.sample((soon, soon, rounds, gates, start, start, still, still, drivers, before, before, twins, whole, shared), r.choice((1, 1, 2, 3)))):
        text = what(k)
        if r.random() < .3: inner.append(f"module {name}_i{k}(input clk, c, input [{n-1}:0] a, b, output [{n-1}:0] o); {text} assign o = q{k}; endmodule"); text = f"wire [{n-1}:0] q{k}; {name}_i{k} i{k}(.clk(clk), .c(c), .a(a), .b(b), .o(q{k}));"
        top.append(" " + text); outs.append(f"q{k}")
    return "\n".join(inner + [f"module {name}(input clk, c, input [{n-1}:0] a, b, output [{n-1}:0] {', '.join('o' + x for x in outs)}, z);", *top, f" {' '.join(f'assign o{x} = {x};' for x in outs)} assign z = {outs[-1]} {r.choice('+^&')} a;", "endmodule"]) + "\n"
