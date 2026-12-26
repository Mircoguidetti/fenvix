"""pieces at a fixed place, partly or all outside of the vector, beside things that never change, in every place and in copies"""
def make(name, r):
    W = r.choice([4, 6, 8, 8, 12, 33, 40, 65]); N = r.choice([1, 1, 2, 3]); w = lambda: r.choice([1, 2, 3, 4, 7, min(W, 9)])
    def at(): return r.choice([W, W - 1, W + 1, W + 5, W - 2, 0, 1, max(0, W - 4)])
    def piece(v): b = w(); k = at(); return r.choice([f"{v}[{k} +: {b}]", f"{v}[{k + b - 1}:{k}]", f"{v}[{k}]", f"{v}[S +: {b}]", f"{v}[S + {r.randrange(3)}]", f"{v}[{k} +: {b}]"])
    src = lambda: r.choice(["C", "C", "st", "tied", "p", "q", "a", "Q"])
    def leaf(): return r.choice([piece(src()), piece(src()), piece(src()), "tied", "st", "a", "b[1:0]", "q", "c", f"{r.randrange(8)}", "p", "b[0]", "C"])
    def ex(d=2):
        if not d or r.random() < .2: return leaf()
        a, b = ex(d - 1), ex(d - 1); k = r.randrange(21)
        return [f"({a} + {b})", f"({a} - {b})", f"({a} & {b})", f"({a} | {b})", f"({a} ^ {b})", f"({a} == {b})", f"({a} != {b})", f"({a} < {b})", f"({a} ? {b} : {ex(d-1)})", f"({a} >= {b})", f"(~{a})", f"(-{a})", f"(|{a})", f"(^{a})", f"(&{a})", f"({a} * {b})", f"({a} << {b})", f"({a} >> {b})", f"(!{a})", f"({a} && {b})", f"({a} || {b})"][k]
    O = r.choice([1, 4, 8, 16, 40, 70])
    fn = f"function automatic logic [{O-1}:0] f(input logic [{W-1}:0] p, input logic [2:0] b); logic [{W-1}:0] q; q = p ^ st; f = {ex().replace('a', 'b')}; endfunction\n".replace("busombtic", "automatic")
    def use():
        k = r.randrange(9)
        if k == 0: return f"assign y[OO] = {ex()};"
        if k == 1: return f"always_comb begin y[OO] = {ex()}; if ({ex(1)}) y[OO] = {ex(1)}; end"
        if k == 2: return f"always_ff @(posedge clk) y[OO] <= {ex()};"
        if k == 3: return f"always_ff @(posedge clk) if ({ex()}) y[OO] <= {ex()}; else y[OO] <= {ex(1)};"
        if k == 4: return f"always_latch if (c) y[OO] = {ex()};"
        if k == 5: return f"assign y[OO] = f({r.choice(['a', 'st', 'C', 'q'])}, b);"
        if k == 6: return f"always_comb case ({ex(1)}) 0: y[OO] = {ex(1)}; 1: y[OO] = {ex(1)}; default: y[OO] = {ex(1)}; endcase"
        if k == 7: return f"always @(posedge clk) begin t = {ex()}; y[OO] <= t ^ {ex(1)}; end logic [{O-1}:0] t;"
        return f"for (genvar g = 0; g < {O}; g++) assign y[OO1 + g] = {piece('C')} ^ st[g % {W}] ^ {r.choice(['b[g%3]', 'C[g]', 'C[g + 1]', 'st[g + ' + str(max(0, W-2)) + ']', 'a[g]'])};"
    M = r.choice([2, 3]); us = "\n ".join((f"logic [{O-1}:0] y{k}; " + use().replace("y[OO1 + g]", f"y{k}[g]").replace("y[OO]", f"y{k}").replace("begin t =", f"begin t{k} =").replace("<= t ^", f"<= t{k} ^").replace("] t;", f"] t{k};")) for k in range(M)) + f"\n assign y = {{{', '.join(f'y{k}' for k in range(M))}}};"
    tie = r.choice([f"wire [{W-1}:0] tied = {W}'d{r.randrange(1 << min(W, 20))};", f"wire [{W-1}:0] tied = C;", f"wire [{W-1}:0] tied = C ^ S;", f"logic [{W-1}:0] tied; always_comb tied = '0;"]); st = r.choice([f"logic [{W-1}:0] st = {W}'d{r.randrange(1 << min(W, 20))};", f"logic [{W-1}:0] st; initial st = '1;", f"wire [{W-1}:0] st = '0;", f"logic [{W-1}:0] st; initial st = C;", f"logic [{W-1}:0] st = 0; always_ff @(posedge clk) st <= st & {W}'d0;"])
    body = f"localparam logic [{W-1}:0] Q = {r.choice(['~C', 'C + 1', 'C >> 1', chr(39) + '1'])}; {tie} {st} logic [{W-1}:0] q; always_ff @(posedge clk) q <= {r.choice(['a', 'q', 'q ^ b', 'q'])};\n {fn} {us}\n"
    ports = f"input clk, c, input [{W-1}:0] a, p, input [2:0] b, output logic [{O*M-1}:0] y"; C = lambda: f"{W}'h{r.choice([0, (1 << W) - 1, r.getrandbits(W), r.getrandbits(W)]):x}"
    s = f"module s{name} #(parameter logic [{W-1}:0] C = {C()}, parameter int S = {at()})({ports});\n {body}endmodule\n"
    return "//C clk=2\n" + s + f"module {name}(input clk, c, input [{W-1}:0] a, input [2:0] b, output [{O*M*N-1}:0] y);\n" + "\n".join(f" s{name} #({C()}, {at()}) u{k}(clk, c, {r.choice(['a', 'a', chr(39) + '0'])}, {r.choice(['a', C(), C(), chr(39) + '1'])}, b, y[{O*M*k} +: {O*M}]);" for k in range(N)) + "\nendmodule\n"
