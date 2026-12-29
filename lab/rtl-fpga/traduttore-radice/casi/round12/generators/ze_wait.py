"""vectors and tables written piece by piece at constant places, in loops up and down, with writes at places that move and reads in between; the same with registers."""


def make(name, r):
    R, C, W = r.choice([2, 3, 3, 4]), r.choice([2, 3, 4, 4]), r.choice([1, 2, 3, 4, 8, 12]); N = R * C * W
    rb, cb = max(1, (R - 1).bit_length()), max(1, (C - 1).bit_length())
    L = [f"typedef struct packed {{logic v; logic [{W-1}:0] d;}} s_{name};", f"module {name}(input logic clk, rst_n, input logic [{rb-1}:0] ra, rb, input logic [{cb-1}:0] ca, cb, input logic [{W-1}:0] d, e, input logic [{N-1}:0] w, input logic [{C-1}:0] m, input logic s, z, output logic [{N-1}:0] o, output logic [{max(N,1)-1}:0] p, output logic [{W+7}:0] x);",
         f"localparam int R={R}, C={C}, W={W};"]
    def tables(q):
        k = {}
        for j in range(r.randint(1, 3)):
            v = f"{q}{j}"; kind = r.choice(["pack", "pack", "un", "un", "mix", "flat", "strc", "asc"]); k[v] = kind
            L.append({"pack": f"logic [R-1:0][C-1:0][W-1:0] {v};", "un": f"logic [W-1:0] {v} [R][C];", "mix": f"logic [C-1:0][W-1:0] {v} [R];", "flat": f"logic [R*C*W-1:0] {v};", "strc": f"s_{name} {v} [R][C];", "asc": f"logic [0:R-1][0:C-1][W-1:0] {v};"}[kind])
        return k
    comb, regs = tables("t"), tables("q"); nloop = [0]
    row = lambda i: r.choice([f"{i}", f"{i}", f"R-1-{i}", f"({i}+1)%R", "ra", "rb", f"{r.randrange(R)}", f"(ra+{i})%R"])   # noqa: E731
    col = lambda j: r.choice([f"{j}", f"{j}", f"C-1-{j}", f"({j}+1)%C", "ca", "cb", f"{r.randrange(C)}", f"(ca+{j})%C", f"({j}^1)%C"])   # noqa: E731

    def el(kinds, v, i, j, part=False):
        k = kinds[v]; a, b = row(i), col(j)
        if k == "flat": x = f"{v}[(({a})*C+({b}))*W +: W]"; return x
        x = f"{v}[{a}][{b}]" + (".d" if k == "strc" else "")
        if part and W > 1 and r.random() < .3: x += r.choice([f"[{r.randrange(W)}]", f"[{W-1}:{W//2}]"])
        return x

    def value(ks, i, j, depth=1):
        c = r.random()
        if c < .4 or not depth: return r.choice(["d", "e", f"W'({i}+{j}*3)", *[el(ks, r.choice([*ks]), i, j) for _ in range(5)]])
        if c < .8: return f"({value(ks, i, j, depth-1)} {r.choice(['+', '^', '&', '|', '-'])} {value(ks, i, j, depth-1)})"
        return f"({cond(ks, i, j)} ? {value(ks, i, j, depth-1)} : {value(ks, i, j, depth-1)})"

    def cond(ks, i, j): return r.choice(["s", "z", f"m[{col(j)}]", f"ra == {rb}'({i})", f"{el(ks, r.choice([*ks]), i, j)} > {r.choice(['d', 'e'])}", f"m[{r.randrange(C)}]", f"{j} < ca", f"^{el(ks, r.choice([*ks]), i, j)}"])

    def stmts(ks, to, eq, i, j, depth, n):
        out = []
        for _ in range(n):
            c = r.random() * (.55 if i[0] == 'i' and j[0] == 'j' and i[1:].isdigit() else 1); v = r.choice([*to])
            if c < .30 or depth <= 0 or nloop[0] > 5: out.append(f"{el(to, v, i, j, True)} {eq} {value(ks, i, j)};")
            elif c < .40 and eq == "=": a, b = el(to, v, i, j), el(to, v, i, j); out.append(f"if ({a} {r.choice(['>', '<'])} {b}) begin tmp = {a}; {a} = {b}; {b} = tmp; end")
            elif c < .55: out.append(f"if ({cond(ks, i, j)}) begin {' '.join(stmts(ks, to, eq, i, j, depth-1, r.randint(1, 2)))} end" + (f" else begin {' '.join(stmts(ks, to, eq, i, j, depth-1, 1))} end" if r.random() < .5 else ""))
            else:
                q = nloop[0]; nloop[0] += 1; iv, jv = f"i{q}", f"j{q}"; up1, up2 = r.random() < .6, r.random() < .6
                f1 = f"for (int {iv}=0;{iv}<R;{iv}++)" if up1 else f"for (int {iv}=R-1;{iv}>=0;{iv}--)"; f2 = f"for (int {jv}=0;{jv}<C;{jv}++)" if up2 else f"for (int {jv}=C-1;{jv}>=0;{jv}--)"
                body = " ".join(stmts(ks, to, eq, iv, jv, depth-1, r.randint(1, 2)))
                shape = r.random()
                if shape < .5: out.append(f"{f1} {f2} begin {body} end")
                elif shape < .7: out.append(f"{f2} {f1} begin {body} end")
                elif shape < .85: out.append(f"{f1} begin {body.replace(jv, str(r.randrange(C)))} end")
                else: out.append(f"{f2} begin {body.replace(iv, str(r.randrange(R)))} end")
        return out
    start = lambda ks, eq: [f"{v} {eq} " + ({"pack": "w", "flat": "w", "asc": "w"}.get(k, "'{default:'0}") if r.random() < .6 else "'{default:'0}" if k in ("un", "mix", "strc") else "'0") + ";" for v, k in ks.items()]   # noqa: E731
    al = {**comb, **regs}
    L += [f"logic [{W-1}:0] tmp;", "always_comb begin tmp = '0;", *start(comb, "="), *stmts(al, comb, "=", str(r.randrange(R)) , str(r.randrange(C)), 2, r.randint(2, 4)), "end"]
    if r.random() < .6: L += [f"always_ff @(posedge clk{r.choice(['', ' or negedge rst_n'])})"] if False else [r.choice(["always_ff @(posedge clk) if (!rst_n)", "always_ff @(posedge clk or negedge rst_n) if (!rst_n)"]), "begin", *[f"{v} <= " + ("'{default:'0}" if k in ("un", "mix", "strc") else "'0") + ";" for v, k in regs.items()], "end else begin", *stmts(al, regs, "<=", str(r.randrange(R)), str(r.randrange(C)), 2, r.randint(2, 4)), "end"]
    else:   # registers written with = through a copy
        L += ["always_ff @(posedge clk) begin"]
        reg = [*regs][0]; k = regs[reg]; L.append({"pack": "automatic logic [R-1:0][C-1:0][W-1:0] h = ", "flat": "automatic logic [R*C*W-1:0] h = ", "asc": "automatic logic [0:R-1][0:C-1][W-1:0] h = "}.get(k, "automatic logic [R-1:0][C-1:0][W-1:0] h = ") + (reg if k in ("pack", "flat", "asc") else "w") + ";")
        kh = k if k in ("pack", "flat", "asc") else "pack"; L.append(f"automatic logic [{W-1}:0] tmp;"); L += stmts({**al, "h": kh}, {"h": kh}, "=", str(r.randrange(R)), str(r.randrange(C)), 2, r.randint(2, 3))
        if k in ("pack", "flat", "asc"): L.append(f"{reg} <= h;")
        else: L += stmts({**al, "h": kh}, {reg: k}, "<=", str(r.randrange(R)), str(r.randrange(C)), 1, 2)
        for v in [*regs][1:]: L += stmts({**al, "h": kh}, {v: regs[v]}, "<=", str(r.randrange(R)), str(r.randrange(C)), 1, 2)
        L.append("end")

    def show(kinds, port):
        v = r.choice([*kinds]); k = kinds[v]
        if k in ("pack", "flat", "asc"): L.append(f"assign {port} = {v};")
        else: L.append(f"for (genvar a=0;a<R;a++) for (genvar b=0;b<C;b++) assign {port}[(a*C+b)*W +: W] = {v}[a][b]{'.d' if k == 'strc' else ''};")
    show(comb, "o"); show(regs, "p"); L += [f"assign x = {el(al, r.choice([*al]), 0, 0)} + {el(al, r.choice([*al]), 0, 0)};", "endmodule"]
    return "//C clk=2\n" + "\n".join(L) + "\n"
