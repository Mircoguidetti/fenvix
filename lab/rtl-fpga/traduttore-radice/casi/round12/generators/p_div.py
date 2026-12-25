"""divisions whose two sides become the same thing for Verilator, or not: through wires that never change, ports, functions, registers with the same value, in modules used more than once with other
parameters, inside larger calculations, in small processes that become tables; and the smallest number divided by -1. The first half was written by a reviewer of the eleventh pass"""


def sides(r, w, v, others=()):
    """two ways to write something near v"""
    n = lambda: r.choice((v, v, f"({v} + zero)", f"({v} * one)", f"(on ? {v} : b)", f"({v} | Z)", f"({v} * O)", f"({v} ^ zero)", f"(off ? b : {v})", f"id({v})", f"({v} & {{{w}{{on}}}})", f"({v} >> zero)", f"{{{v}}}",   # noqa: E731
                          f"({v} - b + b)", f"(i[1] ? {v} : {v})", f"({v} | (b & zero))", "s", "r", "one", f"({v} + one)", *others))
    return n(), n()


def quotient(r, w, v, others=()):
    x, y = sides(r, w, v, others); op = r.choice("//////%"); e = f"{x} {op} {y}" if r.random() < .75 else f"$unsigned($signed({x}) {op} $signed({y}))"
    return r.choice((f"({e})", f"({e})", f"(({e}) + {w}'d1)", f"(b ^ ({e}))", f"{{({e}) == 1, {w - 1}'({e})}}"))


def make(name, r):
    w = r.choice((4, 8, 8, 16, 32)); names = ("a", "r", "p[i[0]]", f"(a & {w}'d1)", "al", "(a ^ b)", "s")
    head = [f" wire [{w-1}:0] zero = 0, one = 1; wire on = 1; wire off = 1'b0; localparam [{w-1}:0] Z = 0, O = 1; wire [{w-1}:0] al = a; logic [{w-1}:0] r, s; always_ff @(posedge clk) begin r <= a & {w}'d3; s <= a & {w}'d3; end",
            f" function automatic [{w-1}:0] id(input [{w-1}:0] x); return x; endfunction", f" function automatic [{w-1}:0] dv(input [{w-1}:0] x, y); return x / y; endfunction"]
    ports = f"input clk, input [{w-1}:0] a, b, input [1:0] i, input [1:0][{w-1}:0] p"
    unit = [f"module u_{name} #(parameter M = 0, S = 4, K = 1) ({ports}, output logic [{w-1}:0] y0, y1, output logic signed [31:0] y2);", *head, " wire signed [S-1:0] n = S'(a), d = S'(b);",
            f" always_comb y0 = {r.choice((quotient(r, w, r.choice(names), (f'(a ^ {w}{chr(39)}(M))', f'(b * {w}{chr(39)}(M) + a)')), f'a / {w}{chr(39)}(K)', f'a / (a ^ {w}{chr(39)}(M))'))};",
            f" always_ff @(posedge clk) y1 <= {quotient(r, w, r.choice(names), (f'(a ^ {w}{chr(39)}(M))',))};",
            " always_comb case (i) 0: y2 = $signed({n, {(32-S){1'b0}}}) / 32'(d); 1: y2 = 32'(n) * 32'(d) + 32'sd5; 2: y2 = (n > d) ? 32'(n) - 32'(d) : 32'(d) - 32'(n); default: y2 = 32'(n ^ d) | 32'h100; endcase", "endmodule"]
    top = [f"module {name}({ports}, output logic [{w-1}:0] y0, y1, y2, y3, output [{w-1}:0] z0, z1, z2, z3, output signed [31:0] x0, x1);", *head]
    for k in range(4):
        e = quotient(r, w, r.choice(names)) if r.random() < .8 else f"dv({r.choice(names)}, {r.choice(names)})"
        top.append(r.choice((f" assign y{k} = {e};", f" always_ff @(posedge clk) y{k} <= {e};", f" always_comb if (i[1]) y{k} = {e}; else y{k} = b;", f" wire [{w-1}:0] t{k} = {e}; always_ff @(posedge clk) y{k} <= t{k} + b;")))
    small = [s for s in (2, 3, 4) if s <= w]; pins = lambda s: r.choice((".a(a), .b(b)", ".a(a), .b(b)", ".a(b), .b(b)", f".a({quotient(r, w, 'a') if s == w else 'a'}), .b(b)", f".a(a), .b({w}'d2)"))   # noqa: E731
    sizes = [r.choice((*small, w)) for _ in range(2)]   # a division that depends on another one that Verilator changes, in a process that becomes a table: no model has our value then
    top += [f" u_{name} #(.M({r.choice((0, 0, 3))}), .S({sizes[k]}), .K({r.choice((1, 2, 3))})) v{k}(.clk, {pins(sizes[k])}, .i, .p, .y0(z{2 * k}), .y1(z{2 * k + 1}), .y2(x{k}));" for k in range(2)]
    return "\n".join([*unit, *top, "endmodule", ""])
