"""generatore mio G6: memorie e registri scritti da piu' processi con eventi diversi (posedge, negedge, reset nella lista, iff, clock fatto dentro, secondo clock), a pezzi, con cicli, array interi,
due dimensioni, elementi di struct; letture a filo, registrate, da latch. Niente = letti sullo stesso fronte (quelle sono corse vere)."""
import random
def module(name, r):
    two = r.random() < .4; W = r.choice([4, 6, 8, 9]); L, outs = [], []; n = [0]; evs = ["posedge clk"] * 4 + ["negedge clk"] + (["posedge clk2"] * 2 if two else [])
    bits = ["en", "sel", "d[0]", "e[1]", "a[2]"]; words = ["d", "e", "{a, e[W-1:3]}".replace("W-1", str(W - 1)) if W > 3 else "d"]
    def nm(p): n[0] += 1; return f"{p}{n[0]}"
    B = lambda: (r.choice(["", "", "~"]) + r.choice(bits)) if r.random() < .8 else f"({r.choice(bits)} {r.choice('&|^')} {r.choice(bits)})"
    V = lambda: r.choice(words) if r.random() < .6 else f"({r.choice(words)} {r.choice('+^&-')} {r.choice(words)})"
    iffs = r.random() < (.5 if r.random() < .5 else 0)
    def ev(rst=True):
        x = r.choice(evs)
        if iffs and r.random() < .4: return x + f" iff {B()}", False
        if rst and r.random() < .3: return x + " or negedge rst_n", True
        return x, False
    if r.random() < .5: g = nm("g"); L.append(f" reg {g}l; always @* if (!clk) {g}l = {B()}; wire {g} = clk & {g}l;"); evs += [f"posedge {g}"] * 2
    if r.random() < .4: g = nm("v"); L.append(f" reg {g} = 0; always @(posedge clk) {g} <= ~{g};"); evs += [f"posedge {g}"] * 2; bits.append(g); outs.append((g, 1))
    if r.random() < .3: g = nm("rx"); L.append(f" reg {g}; always @(posedge clk or negedge rst_n) if (!rst_n) {g} <= 0; else {g} <= 1;"); bits.append(g); outs.append((g, 1))
    def reg():
        q = nm("q"); L.append(f" reg [{W - 1}:0] {q};"); k = r.choice([1, 1, 2, 2, 3]); cut = r.random() < .5 and k > 1; h = W // 2
        for j in range(k):
            e, rs = ev(); part = f"[{h - 1}:0]" if cut and j == 0 else f"[{W - 1}:{h}]" if cut else r.choice(["", "", f"[{r.randrange(W)}]", f"[a[0] +: 2]"]) if k > 1 or r.random() < .2 else ""
            body = f"{q}{part} <= {V()};" if r.random() < .6 else f"{q}{part} <= {q}{part if part and '+' not in part else ''} + {V()};"
            if k > 1 and not cut or r.random() < .4: body = f"if ({B()}) {body}"
            L.append(f" always @({e}) " + (f"if (!rst_n) {q}{part} <= {r.choice([0, 1, 3, 5])}; else " if rs else "") + body)
        words.append(q); outs.append((q, W))
    def mem():
        m = nm("m"); D = r.choice([2, 3, 4, 4, 5, 8]); two_d = r.random() < .2; ab = max(1, (D - 1).bit_length()); ad = lambda: f"{r.choice(['a', 'b', 'd', 'e'])}[{ab - 1}:0]" if ab > 1 else r.choice(["a[0]", "b[1]", "en"])
        if D in (3, 5): ad0 = ad; ad = lambda: r.choice([f"({ad0()} % {D})", ad0(), str(r.randrange(D))])
        L.append(f" reg [{W - 1}:0] {m} [0:{D - 1}]{'[0:1]' if two_d else ''};"); sfx = (lambda: f"[{r.choice(bits)}]") if two_d else (lambda: ""); h = W // 2
        for _ in range(r.choice([1, 2, 2, 3])):
            e, rs = ev(r.random() < .5); x = r.random(); i = nm("i")
            if x < .4: body = f"if ({B()}) {m}[{ad()}]{sfx()} <= {V()};"
            elif x < .5: body = f"{m}[{ad()}]{sfx()} <= {V()};"
            elif x < .65: q = ad(); s = sfx(); body = f"begin if ({B()}) {m}[{q}]{s}[{h - 1}:0] <= {V()}; if ({B()}) {m}[{q}]{s}[{W - 1}:{h}] <= {V()}; end"
            elif x < .75: q = ad(); s = sfx(); body = f"for (int {i} = 0; {i} < {W // 2}; {i}++) if ({r.choice(['d', 'e'])}[{i}]) {m}[{q}]{s}[2*{i} +: 2] <= {V()} >> {i};"
            elif x < .85 and not two_d: body = f"for (int {i} = 0; {i} < {D}; {i}++) if ({r.choice(['d', 'e'])}[{i} % {W}]) {m}[{i}] <= {V()} + {i};"
            elif x < .93: body = f"begin if ({B()}) {m}[{ad()}]{sfx()} <= {V()}; if ({B()}) {m}[{ad()}]{sfx()} <= {V()}; end"
            else: body = f"if ({B()}) {m}[{ad()}]{sfx()}[a[0] +: 2] <= {V()};"
            z = f"begin for (int k = 0; k < {D}; k++) {m}[k]{'[0]' if two_d else ''} <= {r.choice(['0', 'k', 'k * 3 + 1'])}; {'for (int k = 0; k < ' + str(D) + '; k++) ' + m + '[k][1] <= 0;' if two_d else ''} end"
            L.append(f" always @({e}) " + (f"if (!rst_n) {z} else " if rs else "") + body)
        for _ in range(r.randint(1, 2)):
            q = nm("r"); k = r.random()
            if k < .4: L.append(f" wire [{W - 1}:0] {q} = {m}[{ad()}]{sfx()};")
            elif k < .85: L.append(f" reg [{W - 1}:0] {q}; always @({ev(False)[0]}) {q if True else ''} <= {m}[{ad()}]{sfx()};")
            else: L.append(f" reg [{W - 1}:0] {q}; always @* if (!clk) {q} = {m}[{ad()}]{sfx()};")
            words.append(q); outs.append((q, W))
    for k in r.choices([reg, mem], k=r.randint(1, 4)): k()
    if not outs: reg()
    per = "clk=2" + ("," + r.choice(["clk2=2", "clk2=4", "clk2=6@1", "clk2=6@2", "clk2=10@3", "clk2=4@1"]) if two else ""); tot = sum(w for _, w in outs)
    return f"//C {per}\nmodule {name}(input clk{', input clk2' if two else ''}, input rst_n, input en, input sel, input [2:0] a, input [2:0] b, input [{W - 1}:0] d, input [{W - 1}:0] e, output [{tot - 1}:0] o);\n" + "\n".join(L) + f"\n assign o = {{{', '.join(x for x, _ in outs)}}};\nendmodule\n"
