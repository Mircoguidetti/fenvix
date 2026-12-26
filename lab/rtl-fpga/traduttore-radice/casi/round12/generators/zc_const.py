"""constant conditions, worked out before the circuit is there or not, with digits x, pieces out of the vector, parameters from every place"""
def make(name, r):
    W = r.choice([1, 2, 4, 5, 8]); sg = r.choice(["", "", "signed "]); lo = r.choice([0, 0, 1, 3]); rng = f"[{W-1+lo}:{lo}]" if r.random() < .8 else f"[{lo}:{W-1+lo}]"
    def num(w, x=.35):
        if r.random() < x: return f"{w}'b" + "".join(r.choice("01xz01x?"[:7]) for _ in range(w))
        return r.choice([f"{w}'d{r.randrange(1 << w)}", f"{w}'h{r.randrange(1 << w):x}", "'x" if r.random() < .15 else "'1", "'0", f"{w}'sb" + "".join(r.choice("01") for _ in range(w))])
    P = [("P", num(W)), ("Q", num(W)), ("R", num(W))]; decl = lambda kind: " ".join(f"{kind} logic {sg}{rng} {n} = {v};" for n, v in P)
    def leaf(w=None): return r.choice(["P", "Q", "R", f"P[{r.randrange(-1, W + 5) if r.random() < .5 else lo + r.randrange(W)}]".replace("[-", "[lo-").replace("lo-1", "0"), f"Q[I]", "I", str(r.randrange(8)), num(r.choice([1, 2, W])).replace("'x", "1'bx").replace("'1", "1'b1").replace("'0", "1'b0") ])
    def ex(d=2):
        if d == 0 or r.random() < .2: return leaf()
        k = r.randrange(20); a, b = ex(d - 1), ex(d - 1)
        return [f"({a} == {b})", f"({a} != {b})", f"({a} === {b})", f"({a} !== {b})", f"({a} && {b})", f"({a} || {b})", f"(!{a})", f"(~{a})", f"({a} & {b})", f"({a} | {b})", f"({a} ^ {b})", f"({a} < {b})", f"({a} >= {b})", f"({a} ? {b} : {ex(d-1)})", f"(&{a})", f"(|{a})", f"(^{a})", f"({a} + {b})", f"({{{a.strip('()') if a[0] != '(' and a not in ('I',) and not a.isdigit() else '1' + chr(39) + 'b1'}, 1'b0}} == {b})", f"({a} >> {r.randrange(3)})"][k]
    place = r.choice(["local", "param", "inst", "inst2", "package", "import", "iface", "class", "gen", "fun", "nest"]); n = 4; pre = ""; w = r.random() < .5
    def branches(out="y"):
        s = ""
        for k in range(n):
            e = ex(); kk = r.randrange(5)
            if kk < 3: s += f"if ({e}) assign {out}[{k}] = d[0]; else assign {out}[{k}] = d[1];\n"
            elif kk == 3: s += f"assign {out}[{k}] = {e} ? d[0] : d[1];\n"
            else: s += f"localparam logic L{k} = {e} ? 1 : 0; assign {out}[{k}] = L{k} ? d[0] : d[1];\n"
        return s
    head = f"module {name}(input clk, input [3:0] d, output [{2*n-1}:0] y, output reg [{n-1}:0] q);\n"; I = r.randrange(0, 10)
    seq = lambda: f"always_ff @(posedge clk) if ({ex()}) q <= d; else q <= ~d;\n"
    if place == "local": return "//C clk=2\n" + head + f"localparam int I = {I}; {decl('localparam')}\nwire [{n-1}:0] o; assign y = o;\n{branches('o')}{seq()}endmodule\n"
    if place in ("package", "import"):
        ref = "" if place == "import" else f"p{name}::"; body = f"wire [{n-1}:0] o; assign y = o;\n{branches('o')}{seq()}"
        if ref: import re; body = re.sub(r"\b([PQRI])\b(?!')", ref + r"\1", body)
        return "//C clk=2\n" + f"package p{name}; localparam int I = {I}; {decl('parameter')} endpackage\npackage pz{name}; localparam int I = {I+1}; {' '.join(f'parameter logic {sg}{rng} {n_} = {num(W)};' for n_, _ in P)} endpackage\n" + head + (f"import p{name}::*;\n" if not ref else "") + body + "endmodule\n"
    if place in ("param", "inst", "inst2", "iface", "nest"):
        kw = "interface" if place == "iface" else "module"; giv = lambda: f"#(.I({r.randrange(9)}), .P({num(W)}), .Q({num(W)}))" if place != "param" else ""
        s = f"{kw} s{name} #(parameter int I = {I}, " + ", ".join(f"parameter logic {sg}{rng} {n_} = {v}" for n_, v in P) + f")(input clk, input [3:0] d, output [{n-1}:0] o, output reg [{n-1}:0] q);\n{branches('o')}{seq()}end{kw}\n"
        if place == "nest": s += f"module m{name} #(parameter logic {rng} A = 0)(input clk, input [3:0] d, output [{n-1}:0] o, output reg [{n-1}:0] q); s{name} #(.P(A), .I(A[{lo}])) u(clk, d, o, q); endmodule\n"
        top = f"m{name} #({num(W)}) a(clk, d, y[{n-1}:0], q); m{name} #({num(W)}) b(clk, d, y[{2*n-1}:{n}], );" if place == "nest" else f"s{name} {giv()} a(clk, d, y[{n-1}:0], q);" + (f" s{name} {giv()} b(clk, d, y[{2*n-1}:{n}], );" if place != "param" else "")
        return "//C clk=2\n" + s + head + top + "\nendmodule\n"
    if place == "class": return "//C clk=2\n" + f"class k{name} #(parameter int I = {I}, parameter logic {sg}{rng} P = {P[0][1]}, Q = {P[1][1]}, R = {P[2][1]}); static function automatic logic [3:0] f(logic [3:0] d); return {{{ex()} ? d[0] : d[1], {ex()} ? d[1] : d[2], {ex()} ? d[2] : d[3], {ex()} ? d[3] : d[0]}}; endfunction endclass\n" + head + f"assign y = {{k{name}#({r.randrange(9)}, {num(W)})::f(d), k{name}#()::f(d)}}; always_ff @(posedge clk) q <= k{name}#(1)::f(d);\nendmodule\n"
    if place == "gen": return "//C clk=2\n" + head + f"for (genvar I = 0; I < 2; I++) begin : G {decl('localparam')}\n{branches('y').replace('y[', 'y[4*I + ')} end\nlocalparam int I = {I}; {decl('localparam')}\n{seq()}endmodule\n".replace("for (genvar I = 0; I < 2; I++)", "for (genvar I = 0; I < 2; I++)")
    return "//C clk=2\n" + head + f"localparam int I = {I}; {decl('localparam')}\nfunction automatic logic [3:0] f(input logic [3:0] d, input logic {rng} P); return {{{ex()} ? d[0] : d[1], {ex()} ? d[1] : d[2], {ex()} ? d[2] : d[3], {ex()} ? d[3] : d[0]}}; endfunction\nlocalparam logic [3:0] K = f(4'd5, {num(W)}); assign y = {{K, f(d, {num(W)})}}; always_ff @(posedge clk) q <= f(d, Q);\nendmodule\n"
