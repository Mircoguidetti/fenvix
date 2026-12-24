"""generatore mio G7: liste di eventi composte: iff con reset, due clock nella stessa lista, edge/posedge/negedge di un bit di un vettore, iff su segnali fatti dentro (registri, latch, fili, memorie), = e <= nel
processo, eventi scritti da un modulo dentro l'altro. Un solo scrittore per variabile."""
import random
def module(name, r):
    two = r.random() < .5; L, outs = [], []; n = [0]; ck = ["clk"] * 3 + (["clk2"] * 2 if two else []); mods = []
    bits = ["en", "sel", "d[0]", "d[3]", "e[1]"]; words = ["d", "e"]; late = []
    def nm(p): n[0] += 1; return f"{p}{n[0]}"
    B = lambda: (r.choice(["", "", "~"]) + r.choice(bits)) if r.random() < .75 else f"({r.choice(bits)} {r.choice('&|^')} {r.choice(bits)})"
    V = lambda: r.choice(words) if r.random() < .5 else f"({r.choice(words)} {r.choice('+^&-|')} {r.choice(words)})" if r.random() < .8 else f"({B()} ? {r.choice(words)} : {r.choice(words)})"
    def sig():
        k = r.random()
        if k < .75: return r.choice(ck)
        return r.choice(bits)
    def one():
        e = r.choice(["posedge"] * 5 + ["negedge", "negedge", "edge"]); return f"{e} {sig()}" + (f" iff {B()}" if r.random() < .4 else "")
    def ev():
        k = r.random(); x = one()
        if k < .3: return x, None
        if k < .6: s = r.choice(["rst_n", "rst_n", "rst_n"] + [b for b in bits if b[0] in "fr"]); return x + f" or negedge {s}", f"!{s}"
        if k < .7: s = r.choice(["sel", "d[3]"]); return x + f", posedge {s}", s
        if k < .85: return x + " or " + one(), None
        if k < .93: return x + f" or {one()} or negedge rst_n", "!rst_n"
        return x + f" or {r.choice(['d', 'e', 'en'])}", None
    def add(q, w): outs.append((q, w)); (bits if w == 1 else words).append(q)
    for _ in range(r.randint(3, 8)):
        k = r.random()
        if k < .45:
            q = nm("q"); e, rs = ev(); how = "=" if r.random() < .15 else "<="; b = f"{q} {how} {V()};" if r.random() < .5 else f"{q} {how} {q} {r.choice('+^-')} {V()};"
            if r.random() < .4: b = f"if ({B()}) {b}" + (f" else {q}[1:0] {how} {V()};" if r.random() < .4 else "")
            L.append(f" reg [3:0] {q}{r.choice(['', ' = 0', ' = 9'])}; always @({e}) " + (f"if ({rs}) {q} {how} {r.choice(['0', '4\'d11', V()] if r.random() < .3 else ['0', '4\'d6'])}; else " if rs else "") + b); add(q, 4)
        elif k < .65:
            f = nm("f"); e, rs = ev(); how = "=" if r.random() < .2 else "<="; L.append(f" reg {f}{r.choice(['', ' = 0', ' = 1'])}; always @({e}) " + (f"if ({rs}) {f} {how} {r.randrange(2)}; else " if rs else "") + f"{f} {how} {r.choice(['~' + f, B(), B()])};"); add(f, 1)
        elif k < .75: w = nm("w"); L.append(f" wire {w} = {B()} {r.choice('&|^')} {B()};"); add(w, 1)
        elif k < .82: w = nm("g"); L.append(f" wire {w} = {r.choice(ck)} {r.choice(['&', '|', '&'])} {B()};"); add(w, 1); ck.append(w) if r.random() < .5 else None
        elif k < .9: l = nm("l"); L.append(f" reg {l}; always @* if ({r.choice(['clk', '!clk', '!clk', B()])}) {l} = {B()};"); add(l, 1)
        elif k < .95: m = nm("m"); q = nm("x"); L.append(f" reg [3:0] {m} [0:3]; always @({one()}) if ({B()}) {m}[{r.choice(words)}[1:0]] <= {V()}; wire [3:0] {q} = {m}[{r.choice(words)}[1:0]];"); add(q, 4)
        else:
            u = nm("u"); L.append(f" wire {u}; U{u} i_{u}({r.choice(ck)}, {B()}, {B()}, {u});"); mods.append(f"module U{u}(input c, input x, input y, output reg z);{' /*verilator no_inline_module*/' if r.random() < .5 else ''} reg t; always @(posedge c iff x) t <= ~t; always @(posedge t or negedge y) if (!y) z <= 0; else z <= ~z; endmodule"); add(u, 1)
    per = "clk=2" + ("," + r.choice(["clk2=2", "clk2=4", "clk2=6@1", "clk2=6@2", "clk2=10@3", "clk2=4@1"]) if two else ""); tot = sum(w for _, w in outs); r.shuffle(L) if False else None
    return f"//C {per}\n" + "\n".join(mods) + f"\nmodule {name}(input clk{', input clk2' if two else ''}, input rst_n, input en, input sel, input [3:0] d, input [3:0] e, output [{tot - 1}:0] o);\n" + "\n".join(L) + f"\n assign o = {{{', '.join(x for x, _ in outs)}}};\nendmodule\n"
