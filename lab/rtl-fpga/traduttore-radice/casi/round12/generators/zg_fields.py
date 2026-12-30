"""unpacked arrays written a field, or a piece, at a time in logic; then changed at moving addresses; functions with arrays and early returns"""
import random
def make(name, r):
    N = r.choice([2,3,4,5,6]); W = r.choice([4,6,8]); st = r.random() < .6; ff = r.random() < .25; fn = r.random() < .45; inc = r.random() < .12
    ty = f"typedef struct packed {{logic a; logic [{W-3}:0] b; logic c;}} e_t; " if st else f"typedef logic [{W-1}:0] e_t; "
    A = 3 if N > 4 else 2 if N > 2 else 1
    def parts(x, deep=True):
        if st: return [(f"{x}.a",1),(f"{x}.b",W-2),(f"{x}.c",1)]
        k = r.randint(1, W-1); return [(f"{x}[{W-1}:{k}]", W-k), (f"{x}[{k-1}:0]", k)]
    def rnd(w): return f"{r.choice(['d','f'])}[{r.randrange(16)} +: {w}]"
    def fill(v, loop):
        k = r.random(); src = r.choice([f"m[{loop}]", f"m[({loop}+1)%{N}]"])
        if k < .2: return f"{v}[{loop}] = {src};"
        ps = parts(f"{v}[{loop}]"); r.shuffle(ps); drop = inc and r.random() < .3 and len(ps) > 1
        if drop: ps.pop()
        out = []
        for p, w in ps:
            z = rnd(w) if r.random() < .5 else src + p[p.index("]")+1:]
            q = r.random()
            if q < .2: out.append(f"if ({cond(loop)}) {p} = {z}; else {p} = {rnd(w)};")
            elif inc and q < .35: out.append(f"if ({cond(loop)}) {p} = {z};")
            else: out.append(f"{p} = {z};")
        return " ".join(out)
    def cond(loop=None): return r.choice(["en", "s[0]", "f[1]", "p == q", "p[0]"] + ([f"{loop} == p", f"f[{loop}]"] if loop else []))
    def var(v, loop=None):
        a = r.choice(["p", "q", "s"] + ([loop] if loop else [])); b = r.choice(["p", "q", "s", str(r.randrange(N))])
        if r.random() < .5: return f"{v}[{a}] = {v}[{b}] + {rnd(W)};"
        (x, w), (y, w2) = r.choice(parts(f"{v}[{a}]")), r.choice(parts(f"{v}[{b}]")); return f"{x} = {y} ^ {rnd(w)};"
    def use(v, n):
        out = []
        for _ in range(n):
            s = var(v)
            if r.random() < .6: s = f"if ({cond()}) begin {s} end" + (f" else begin {var(v)} end" if r.random() < .4 else "")
            elif r.random() < .3: s = f"for (int j = 0; j < {N}; j++) if ({cond('j')}) {var(v,'j')}"
            out.append(s)
        return " ".join(out)
    each = lambda: f"for (int i = 0; i < {N}; i++) begin {fill('n','i')} end "   # noqa: E731
    first = f"if ({cond()}) {each()}else {each()}" if (k := r.random()) < .3 else f"for (int i = 0; i < {N}; i++) if ({cond('i')}) begin {fill('n','i')} end else begin {fill('n','i')} end " if k < .6 else each()
    body = first + use("n", r.randint(1, 3)); f = ""
    if fn:
        early = r.choice([f"if (f[2]) begin if (d[0]) return {rnd(W)}; end else if (f[3]) return t[q];", f"if (f[2]) return t[p];", f"case (q) 0: return t[0]; 1: if (en) return t[p]; default: ; endcase", f"for (int i = 0; i < {N}; i++) if (t[i] == d[7:0]) return t[(i+1)%{N}];"])
        f = f"function automatic logic [{W-1}:0] g(input logic [{A-1}:0] p, q, s, input logic [23:0] d, f, input logic en); e_t t [{N}]; for (int i = 0; i < {N}; i++) begin {fill('t','i').replace('m[', 'e_t(d[').replace(']', ']') if False else 't[i] = d[i +: ' + str(W) + '];'} end {early} {use('t', r.randint(1,3))} return t[s]; endfunction\n"
        body += f" z = '0; if ({cond()}) z = g(p, q, s, d, f, en);"
    regs = f"always_ff @(posedge clk) for (int i = 0; i < {N}; i++) m[i] <= n[i];"
    return f"//C clk=2\nmodule {name}(input clk, en, input [{A-1}:0] p, q, s, input [23:0] d, f, output logic [{N*W-1}:0] y, output logic [{W-1}:0] z, w);\n{ty}\n e_t m [{N}], n [{N}];\n{f}{regs}\nalways_comb begin {body} {'' if fn else 'z = 0;'} end\nfor (genvar i = 0; i < {N}; i++) assign y[i*{W} +: {W}] = n[i];\nassign w = m[s]; endmodule\n"
