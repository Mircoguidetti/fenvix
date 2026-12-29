"""small arrays, records and memories written by many processes, with values at the start, resets in a loop, blocking writes read again, two clocks"""
def make(name, r):
    two = r.random() < .5; N = r.choice([3, 4, 4, 8]); W = r.choice([4, 8, 33, 70]); lo = r.choice([0, 0, 0, 1]); D = f"[{lo}:{N-1+lo}]" if r.random() < .7 else f"[{N-1+lo}:{lo}]"
    ck = "clk=2" if not two else r.choice(["clk=2,ck2=6@1", "clk=2,ck2=2", "clk=4,ck2=6", "clk=2,ck2=10@3"]); ib = 3 if N + lo > 4 else 2; ok = lambda i: f"({i} >= {lo} && {i} < {N + lo})" if lo or N not in (4, 8) else "1"
    t = [f"//C {ck}{' rst' if 0 else ''}", f"module {name}(input clk, {'input ck2, ' if two else ''}input rst, input [{ib-1}:0] i, j, input [{W-1}:0] d, input e, f, output reg [{W-1}:0] q, output [{W-1}:0] y, output reg [{W-1}:0] s);"]
    t.append(f"  reg [{W-1}:0] m {D}; reg [{W-1}:0] n {D}; reg [{W-1}:0] acc;")
    if r.random() < .4: t.append(f"  initial begin for (int k = {lo}; k < {N+lo}; k++) m[k] = k * {r.choice([3, 5, 17])}; acc = {r.choice(['m[%d]' % lo, '1', '0'])}; end")
    if r.random() < .3: t.append(f"  initial for (int k = {lo}; k < {N+lo}; k++) n[k] = {r.choice(['~0', 'k', '0'])};")
    idx = lambda: r.choice(["i", "j", str(r.randrange(N) + lo)]); v = lambda a="m": r.choice(["d", "acc", "q", f"{a}[{r.randrange(N)+lo}]", f"{a}[{r.randrange(N)+lo}] + d", "d ^ acc", f"{{d[{W//2-1}:0], acc[{W-1}:{W//2}]}}", f"(e ? d : acc)", "~d"])
    def wr(a, eq):
        i = idx(); g = "" if i not in "ij" or ok(i) == "1" else f"if ({ok(i)}) "; k = r.random()
        if k < .55: return f"{g}{a}[{i}] {eq} {v(a if eq == '<=' else 'm')};"
        if k < .75: return f"{g}{a}[{i}][{r.randrange(W-1)}+:2] {eq} d[1:0];"
        if k < .85: return f"{g}{a}[{i}][{r.randrange(W)}] {eq} f;"
        return f"for (int k = {lo+1}; k < {N+lo}; k++) {a}[k] {eq} {a}[k-1]{r.choice(['', ' ^ d', ' + 1'])};"
    e = lambda c: r.choice([c, c, f"{c}"]); c0, c1 = "clk", "ck2" if two else "clk"; edge = lambda c: f"{r.choice(['posedge','posedge','negedge'])} {c}"
    for a in "mn":
        eq = r.choice(["<=", "<=", "="]); body = " ".join((f"if ({r.choice(['e','f','d[0]','acc[1]','!e'])}) " if r.random() < .5 else "") + wr(a, eq) for _ in range(r.randrange(1, 4))); c = r.choice([c0, c1]); k = r.random()
        if eq == "=" and r.random() < .6: body += f" acc {r.choice(['=','<='])} {a}[{r.randrange(N)+lo}] + acc;"; acc = True
        else: acc = False
        if k < .3: t.append(f"  always @({edge(c)} or posedge rst) if (rst) for (int k = {lo}; k < {N+lo}; k++) {a}[k] {eq} {r.choice(['0','k','~k'])}; else begin {body} end")
        elif k < .5: t.append(f"  always @({edge(c)}) if (rst) begin for (int k = {lo}; k < {N+lo}; k++) {a}[k] {eq} {r.choice(['0','k'])}; end else begin {body} end")
        else: t.append(f"  always @({edge(c)}) begin {body} end")
        if acc: a0 = True
        t[-1] += ""
    t.append(f"  always @({edge(r.choice([c0, c1]))}) begin q <= {r.choice(['m[%d]' % lo, 'n[%d] ^ m[%d]' % (lo, lo + 1), 'q + m[%d]' % (N - 1 + lo)])}; if ({ok('i')}) s <= {r.choice(['m[i]', 'n[i]', 'm[i] - n[i]'])}; else s <= 0; end")
    if not any(" acc " in x.split("begin", 1)[-1] and ("acc =" in x or "acc <=" in x) and "always" in x for x in t): t.append(f"  always @({edge(c0)}) acc <= acc + d;")
    t.append(f"  assign y = {ok('j')} ? {r.choice(['m[j]', 'n[j]', 'm[j] & n[j]', 'n[j] + acc'])} : acc; endmodule\n"); return "\n".join(t)
