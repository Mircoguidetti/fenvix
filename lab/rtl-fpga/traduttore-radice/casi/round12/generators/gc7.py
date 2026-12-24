"""functions that stay functions, side effects inside array literals, tables split among processes, = with <= : all in the same circuit"""
def make(name, r):
    A = ["a", "b", "{5'd0, i}", "{5'd0, j}", "8'(en)"]
    V = {"t": "comb", "u": "comb", "c": "ff", "d": "ff", "e": "ff"}
    hid = r.choice(["t", "c", "d", "a", "a", "a", "a", "u"])
    f = [f"  function automatic [7:0] fr(input [7:0] x, input [1:0] n); if (n != 0) fr = fr(x, n - 2'd1) + 8'd1; else fr = {hid} ^ x; endfunction",
         "  function automatic [7:0] inc(input [7:0] x); g = g + 1; inc = x; endfunction",
         "  function automatic [7:0] la(input [7:0] x, input [1:0] n); logic [7:0] w[2]; w[0] = x; w[1] = ~x; if (n != 0) la = la(w[x[0]], n - 2'd1); else la = w[x[1]]; endfunction",
         "  function automatic [7:0] pl(input [7:0] x); logic [7:0] w; w = x; if (x[0]) w = w + 3; if (x[7]) return w ^ 8'h11; pl = w; endfunction"]
    def ex(vs, k=2, call=True):
        q = r.random(); x = lambda: ex(vs, k - 1, call)
        if k <= 0 or q < .25: return r.choice(A + vs)
        if q < .55: return f"({x()} {r.choice(['+', '^', '&', '|', '-'])} {x()})"
        if q < .65: return f"({r.choice(['en', 'a[0]', 'b[3]'])} ? {x()} : {x()})"
        if q < .75 and call: return f"fr({x()}, 2'd{r.randrange(3)})"
        if q < .82 and call: return f"la({x()}, 2'd{r.randrange(3)})"
        if q < .9 and call: return f"pl({x()})"
        if q < .95: return f"{{4'd0, tab[{r.choice('ij')}][{r.randrange(2)}]}}"
        return f"({x()} >> {r.randrange(8)})"
    def body(own, vs, op, k, arr):
        out = []
        for _ in range(k):
            q = r.random(); v = r.choice(own); o = op if op != "mix" else r.choice(["=", "<="])
            if q < .45: s = f"{v} {o} {ex(vs)};"
            elif q < .55: h = r.randrange(5); s = f"{v}[{h} +: 4] {o} 4'({ex(vs)});"
            elif q < .7: s = f"if ({r.choice(['en', 'a[1]', 'b[0]', '(a > b)'])}) {v} {o} {ex(vs)};" + (f" else {v} {o} {ex(vs)};" if r.random() < .5 else "")
            elif q < .8 and arr: s = f"{arr} {'=' if op != '<=' else '<='} '{{{r.choice(['inc(%s)', 'g + %s', '%s'])  % ex(vs, 1)}, {r.choice(['inc(%s)', '%s']) % ex(vs, 1)}}};"
            elif q < .9: s = f"for (int k = 0; k < {r.randrange(2, 5)}; k++) {v} {o} {v if op != '<=' else r.choice(vs)} + 8'(k) + {ex(vs, 1)};"
            else: s = f"{v} {o} {v} ^ {ex(vs, 1)};"
            out.append("    " + s)
        return out
    L = [f"//C clk=2", f"module {name}(input clk, input en, input [7:0] a, b, input [2:0] i, j, output logic [7:0] o1, o2, o3, o4, output logic [63:0] o5);",
         "  logic [7:0] t, u, c, d, e, g, h; logic [7:0] m[2], n[2]; logic [7:0][1:0][3:0] tab;"] + f
    comb = ["c", "d", "e", "h"]
    first = [f"    t = {ex(comb)};", f"    g = {ex(comb, 1)};", "    m = '{a, b};"]; r.shuffle(first)
    pre = body(["t"], comb + (["t"] if r.random() < .5 else []), "=", r.randrange(2), None) if r.random() < .4 else []
    if r.random() < .3: pre.append(f"    u = {ex(comb, 1)};")
    L += ["  always_comb begin"] + pre + first + [f"    u = {ex(comb + ['t'])};"] + body(["t", "u"], comb + ["t", "g"], "=", r.randrange(4), "m") + ["  end"]
    if r.random() < .7: L += ["  always_ff @(posedge clk) begin"] + body(["c", "d"], comb + ["t", "u"], r.choice(["<=", "=", "mix"]), r.randrange(2, 5), None) + ["  end"]
    else: L += ["  always_ff @(posedge clk) c <= " + ex(comb + ["t"]) + ";", "  always_ff @(posedge clk) begin"] + body(["d"], comb + ["u"], r.choice(["=", "mix"]), 2, None) + ["  end"]
    L += ["  always_ff @(posedge clk) begin", f"    h = {ex(['c', 'e'], 1)};"] + [x for x in body(["e", "h"], ["c", "e", "h"], "=", 2, None)] + ["  end"]
    lo, hi = r.sample([0, 1], 2); o = r.choice(["=", "<="])
    L += [f"  always_ff @(posedge clk) {r.choice(['', 'if (en) '])}tab[{r.choice('ij')}][{lo}] {o} 4'({ex(['c', 'd'], 1, False)});",
          f"  always_ff @(posedge clk) {r.choice(['', 'if (a[2]) '])}tab[{r.choice('ij')}][{hi}] {o} 4'({ex(['c', 'e'], 1, False)});"]
    L += ["  assign o1 = t ^ m[0];", "  assign o2 = u + m[1];", "  assign o3 = c ^ d;", "  assign o4 = e ^ h ^ g;", "  assign o5 = tab;", "endmodule"]
    return "\n".join(L) + "\n"
