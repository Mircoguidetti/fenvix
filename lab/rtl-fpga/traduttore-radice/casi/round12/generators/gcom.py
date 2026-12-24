"""logica: vettori letti e scritti a pezzi da processi diversi, catene, temporanei di modulo riusati, latch con piu' if, funzioni non automatic e task, concatenazioni a sinistra, moduli figli; poi registri. Tutto nella stessa variabile larga quando si puo'"""
def module(name, r):
    W = r.choice([4, 6, 8, 12, 16, 20]); I = ["a", "b", "c"]
    L = []; T = [f"{x}" for x in I]     # segnali leggibili di W bit
    sub = r.random() < .5
    if sub:
        k = r.choice(["always_comb begin y[W-1:1] = p[W-2:0]; y[0] = ^p ^ s; end", "assign y = s ? p : {p[0], p[W-1:1]};", "genvar g; generate for (g = 0; g < W; g = g + 1) assign y[g] = p[g] ^ (g > 0 ? p[(g+W-1)%W] & s : s); endgenerate", "always @* if (s) y = p;", "reg [W-1:0] z; always @* begin z = p; if (s) z = z + 1; y = z ^ {W{s}}; end", "always @(p or s) case (s) 1: y = p; 0: y = -p; endcase"])
        L.append(f"module {name}_s #(parameter W = 4)(input [W-1:0] p, input s, output {'wire' if 'assign' in k else 'reg'} [W-1:0] y); {k} endmodule")
    H = len(L); body = []; decl = []; n = [0]
    def e(d=0, av=None):
        av = av or T; k = r.random()
        if d > 2 or k < .3: return r.choice(av)
        if k < .4: return f"{W}'d{r.randrange(1 << W)}"
        if k < .7: return f"({e(d+1, av)} {r.choice(['+', '-', '&', '|', '^'])} {e(d+1, av)})"
        if k < .76: return f"(~{e(d+1, av)})"
        if k < .84: x = r.choice(av); h = r.randrange(1, W); return f"{{{x}[{h-1}:0], {x}[{W-1}:{h}]}}"
        if k < .92: return f"({cond(av)} ? {e(d+1, av)} : {e(d+1, av)})"
        return f"({e(d+1, av)} {r.choice(['>>', '<<'])} s[{r.choice(['1:0', '2:1', '2:0'])}])"
    def cond(av=None):
        av = av or T; return r.choice([f"s[{r.randrange(4)}]", f"s[{r.randrange(4)}]", f"{r.choice(av)}[{r.randrange(W)}]", f"({r.choice(av)} {r.choice(['<', '==', '>='])} {r.choice(av)})", f"(|{r.choice(av)})", f"!s[{r.randrange(4)}]"])
    def new(p, kind="reg"): n[0] += 1; x = f"{p}{n[0]}"; decl.append(f"  {kind} [{W-1}:0] {x};"); return x
    def procedure(out, tmp, depth, lim):
        s = []
        for _ in range(r.randrange(2, lim)):
            k = r.random(); t = r.choice(out + tmp); av = T + tmp + (out if r.random() < .5 else [])
            if k < .3: s.append(f"{t} = {e(0, av)};")
            elif k < .42: lo = r.randrange(W); hi = r.randrange(lo, W); s.append(f"{t}[{hi}:{lo}] = {e(1, av)};")
            elif k < .5: s.append(f"{t}[s[{r.choice(['1:0', '0:0'])}]] = {cond(av)};")
            elif k < .75 and depth < 2: s.append(f"if ({cond(av)}) begin {procedure(out, tmp, depth+1, 4)} end" + (f" else begin {procedure(out, tmp, depth+1, 4)} end" if r.random() < .5 else ""))
            elif k < .85 and depth < 2: s.append(f"case (s[1:0]) 0: begin {procedure(out, tmp, depth+1, 3)} end 1, 3: begin {procedure(out, tmp, depth+1, 3)} end" + (f" default: begin {procedure(out, tmp, depth+1, 3)} end" if r.random() < .6 else "") + " endcase")
            elif k < .93 and depth < 2: s.append(f"for (i{n[0]} = 0; i{n[0]} < {r.choice([2, 3, W])}; i{n[0]} = i{n[0]} + 1) {t}[i{n[0]}] = {r.choice(av)}[(i{n[0]}+{r.randrange(W)})%{W}] ^ {cond(av)};")
            else: s.append(f"{{{t}[0], {r.choice(out + tmp)}[{W-1}:1]}} = {e(1, av)};")
        return " ".join(s)
    for _ in range(r.randrange(3, 7)):
        k = r.random()
        if k < .15: x = new("w", "wire"); h = r.randrange(1, W); body += [f"  assign {x}[{h-1}:0] = {e()};", f"  assign {x}[{W-1}:{h}] = {e(0, T + ([x] if r.random() < .0 else []))} >> {h};"]
        elif k < .25: x = new("w", "wire"); body.append(f"  assign {x}[0] = s[0]; genvar g{n[0]}; generate for (g{n[0]} = 1; g{n[0]} < {W}; g{n[0]} = g{n[0]} + 1) assign {x}[g{n[0]}] = {r.choice(T)}[g{n[0]}] {r.choice(['&', '|', '^'])} {x}[g{n[0]}-1]; endgenerate")
        elif k < .35 and sub: x = new("w", "wire"); body.append(f"  {name}_s #(.W({W})) u{n[0]}(.p({e(1)}), .s(s[{r.randrange(4)}]), .y({x}));")
        elif k < .5: x = new("r"); body.append(f"  always @(posedge clk) {'if (' + cond() + ') ' if r.random() < .5 else ''}{x} <= {e(0, T + [x])};")
        elif k < .6: x = new("l"); body.append(f"  always @* begin " + " ".join(f"if ({cond(I)}) {x} = {e(1)};" for _ in range(r.randrange(1, 4))) + " end")
        else:
            out = [new("q") for _ in range(r.randrange(1, 3))]; tmp = [new("t") for _ in range(r.randrange(0, 3))]; decl.append(f"  integer i{n[0]};")
            pre = " ".join(f"{x} = {e(1)};" for x in out + tmp if r.random() < .85); body.append(f"  always @* begin {pre} {procedure(out, tmp, 0, 6)} end"); x = out[-1]; T += out[:-1]
        T.append(x)
    r.shuffle(body); L.append(f"module {name}(input clk, input [{W-1}:0] a, input [{W-1}:0] b, input [{W-1}:0] c, input [3:0] s, output [{W-1}:0] o, output [{W*len(T)-1}:0] z);")
    return "\n".join(L + decl + body + [f"  assign o = {' ^ '.join(T)}; assign z = {{{', '.join(T)}}};", "endmodule"]) + "\n", "clk=2"
