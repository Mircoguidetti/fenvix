"""processes of few input bits, that Verilator turns into tables: the values of the table come from its own constants, those of the other models from the C++"""

def make(name, r):
    def leaf(w):
        x = r.choice(("i", "j", "{i, j}", "k", "i + j", "~j", "i[1:0]", "{i, 4'd0}", "4'd%d" % r.randrange(16), "{j, k}")); s = r.choice(("$signed", "$signed", "$unsigned"))
        return r.choice((f"{w}'({s}({x}))", f"{s}({{{x}, {w - 4 if x in ('i', 'j', 'k', '~j') else 0}'d0}})" if x in ("i", "j", "k", "~j") else f"{w}'({s}({x}))"))
    def ex(w, d):
        k = r.randrange(13) if d else 99; a = lambda: ex(w, d - 1)   # noqa: E731
        if k < 3: return f"({a()} {r.choice(('/', '%', '/'))} {a()})"
        if k == 3: return f"({a()} ** {w}'({r.choice(('$signed', '$unsigned'))}({r.choice(('i', 'j', 'k'))})))"
        if k == 4: return f"({a()} {r.choice(('>>>', '>>', '<<'))} {r.choice(('i', 'j', 'k', '{i, k}'))})"
        if k == 5: return f"({a()} {r.choice(('+', '-', '*', '^', '&', '|'))} {a()})"
        if k == 6: return f"({r.choice(('i < j', 'i[0]', 'k == 3', '$signed(i) < $signed(j)'))} ? {a()} : {a()})"
        if k == 7: return f"{w}'({r.choice(('$clog2', '$countones', '$onehot'))}({a()}))"
        if k == 8: return f"{w}'({a()} {r.choice(('<', '>=', '=='))} {a()})"
        if k == 9: return f"(-{a()})"
        if k == 10: return f"{w}'(~{a()})"
        return leaf(w)
    L = [f"module {name}(input clk, input signed [3:0] i, input [3:0] j, input signed [2:0] k, output logic [15:0] y0, y1, y2);"]
    for n in range(3):
        w = r.choice((8, 16, 31, 32, 32, 32, 33, 40, 64, 64, 65, 96)); c = r.random() < .5; op = "=" if c else "<="
        e = lambda: f"y{n} {op} 16'({ex(w, r.randint(1, 3))}{r.choice(('', f' >>> {max(w - 16, 0)}', f' >> {max(w - 9, 1)}'))});"   # noqa: E731, B023
        L.append(f" {'always_comb' if c else 'always_ff @(posedge clk)'} case ({r.choice(('i[1:0]', 'j[1:0]', 'k[1:0]'))})\n  0: if (j > 2) {e()} else {e()}\n  1: if (j[0]) y{n} {op} {{i, j, i, j}} ^ 16'h3c; else y{n} {op} {{j, i, 8'd9}};\n  2: {e()}\n  default: if (j[1] ^ i[3]) y{n} {op} {{8'd3, i, ~j}} | 16'h11; else y{n} {op} {{~j, i}} & 16'hd7;\n endcase")
    return "\n".join(L) + "\nendmodule\n"
