"""init: values at time 0. Tables (localparam arrays, one or two dimensions), values in the declarations, 1-3 `initial` that read each other's registers, tables and arrays, with loops, functions, if, case,
slices, whole arrays, <= ; the clocked part writes little, so what the `initial` have left stays in sight; a table can also be a parameter of the module below"""
import random


def module(name, r):
    W = r.choice([1, 4, 8, 13, 16, 32, 33, 64, 70]); N = r.choice([2, 3, 4, 5, 8]); lits = lambda w: f"{w}'h{r.getrandbits(w):x}"; out = []; T = []
    for k in range(r.randint(1, 3)):
        if r.random() < .3: out.append(f" localparam logic [{W-1}:0] T{k} [0:1][0:{N-1}] = '{{" + ", ".join("'{" + (", ".join(lits(W) for _ in range(N)) if r.random() < .7 else f"0: {lits(W)}, default: {lits(W)}") + "}" for _ in range(2)) + "};"); T.append((f"T{k}", 2))
        else: out.append(f" localparam logic [{W-1}:0] T{k} [{r.choice([f'0:{N-1}', f'{N-1}:0', str(N)])}] = '{{" + ", ".join(lits(W) for _ in range(N)) + "};"); T.append((f"T{k}", 1))
    P = r.random() < .5
    if P: T.append(("P", 1))
    A = [f"m{i}" for i in range(r.randint(1, 3))]; R = [f"r{i}" for i in range(3)]
    def whole(): t = [n for n, d in T if d == 1]; return r.choice(t) if t and r.random() < .7 else "'{" + ", ".join(lits(W) for _ in range(N)) + "}"
    for a in A: out.append(f" logic [{W-1}:0] {a} [{r.choice([f'0:{N-1}', str(N)])}]" + (f" = {whole()}" if r.random() < .35 else "") + ";")
    for x in R: out.append(f" logic [{W-1}:0] {x}" + (f" = {r.choice([lits(W), None]) or r.choice([f'{n}[{r.randrange(N)}]' if d == 1 else f'{n}[1][{r.randrange(N)}]' for n, d in T])}" if r.random() < .6 else "") + ";")
    out.append(" int i, j;")
    out.append(f" function automatic logic [{W-1}:0] f(input logic [{W-1}:0] a, input int k); logic [{W-1}:0] t; t = a; for (int q = 0; q < k; q++) t = (t << 1) ^ {{t[{W-1}], {r.choice([n + '[q % ' + str(N) + ']' if d == 1 else n + '[q % 2][q % ' + str(N) + ']' for n, d in T])}}}; return t; endfunction")
    def pos(v): return r.choice([str(r.randrange(N))] + ([v, v, f"{N-1}-{v}", f"({v}+{r.randrange(N)})%{N}"] if v else []))
    def e(v, d=0):
        k = r.random()
        if k < .3: n, dd = r.choice(T); return f"{n}[{pos(v)}]" if dd == 1 else f"{n}[{r.choice(['0', '1', (v or '1') + '%2'])}][{pos(v)}]"
        if k < .45: return f"{r.choice(A)}[{pos(v)}]"
        if k < .58: return r.choice(R)
        if k < .66: return lits(W)
        if k < .74 and v: return f"{W}'({v}*{r.randint(1, 50)}+{r.randint(0, 9)})"
        if k < .82: return f"f({e(v, d + 1) if d < 2 else lits(W)}, {r.choice(['2', '3', v or '1'])})"
        if d > 1: return lits(W)
        return f"({e(v, d + 1)} {r.choice('+-^&|')} {e(v, d + 1)})"
    def st(v, d=0):
        k = r.random()
        if k < .28: return f"{r.choice(A)}[{pos(v)}] = {e(v)};"
        if k < .5: x = r.choice(R); return f"{x} = {e(v)};"
        if k < .56 and W > 3: a = r.randrange(W - 2); return f"{r.choice([r.choice(R), r.choice(A) + '[' + pos(v) + ']'])}[{a} +: 2] = {e(v)};"
        if k < .62: return f"{r.choice(A)} = {whole()};"
        if k < .67 and len(A) > 1: a, b = r.sample(A, 2); return f"{a} = {b};"
        if d > 1: return f"{r.choice(R)} = {e(v)};"
        if k < .76: return f"if ({r.choice([e(v) + ' > ' + lits(W), r.choice(R) + '[0]', (v or '1') + ' == 1'])}) begin {st(v, d + 1)} end else {st(v, d + 1)}"
        w = "ij"[d]
        if v == w or v and d == 0: return f"{r.choice(R)} = {e(v)};"
        if k < .9: return f"for ({w}=0; {w}<{N}; {w}={w}+1) begin " + " ".join(st(w, d + 1) for _ in range(r.randint(1, 2))) + " end"
        if k < .95: return f"begin {w} = 0; while ({w} < {N}) begin {st(w, d + 1)} {w} = {w} + 1; end end"
        return f"foreach ({r.choice(A)}[q]) {r.choice(A)}[q] = {e('q', 1)};"
    late = r.random() < .2
    for b in range(r.randint(1, 3)):
        out.append(" initial begin " + "\n  ".join(st(None) for _ in range(r.randint(1, 4))) + " end")
    if late: out.append(f" logic [{W-1}:0] l0; initial l0 <= {lits(W)};"); R2 = R + ["l0"]
    else: R2 = R
    ck = [f"if (we[{k}]) {a}[ad % {N}] <= di;" for k, a in enumerate(A) if r.random() < .6] + [f"if (we[{3+k}]) {x} <= {r.choice(['di', x + ' + di', e('ad%' + str(N))]) if r.random() < .9 else 'di'};" for k, x in enumerate(R) if r.random() < .6]
    out.append(" always_ff @(posedge clk) if (go) begin " + " ".join(ck) + " end")
    O = [f"output [{W-1}:0] o{k}" for k in range(len(A))] + [f"output [{W-1}:0] p{k}" for k in range(len(R2))] + [f"output [{W-1}:0] q{k}" for k in range(len(T))]
    out += [f" assign o{k} = {a}[ad % {N}];" for k, a in enumerate(A)] + [f" assign p{k} = {x};" for k, x in enumerate(R2)] + [f" assign q{k} = {n}[ad % {N}];" if d == 1 else f" assign q{k} = {n}[we[0]][ad % {N}];" for k, (n, d) in enumerate(T)]
    par = f" #(parameter logic [{W-1}:0] P [{N}] = '{{" + ", ".join("0" for _ in range(N)) + "})" if P else ""
    ports = f"(input clk, input go, input [5:0] we, input [3:0] ad, input [{W-1}:0] di, {', '.join(O)});"; sub = name + "_s" if P else name
    s = f"module {sub}{par} {ports}\n" + "\n".join(out) + "\nendmodule\n"
    if P: s += f"module {name} {ports} {sub} #(.P('{{" + ", ".join(lits(W) for _ in range(N)) + f"}})) u (.*); endmodule\n"
    return s
