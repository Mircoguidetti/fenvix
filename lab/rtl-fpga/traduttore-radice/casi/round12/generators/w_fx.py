"""functions with side effects, outputs, locals that remember, jumps, recursion, called in every position of a statement: conditions, case, indexes on both sides, literals, ?:, &&, loops, arguments of others"""
def make(name, r):
    fs=[]; pure=[]; imp=[]
    body=[]
    def ex(vs,d=1):
        if d==0 or r.random()<.4: return r.choice(vs+[f"4'd{r.randrange(16)}"])
        return f"({ex(vs,d-1)} {r.choice('+-^&|')} {ex(vs,d-1)})" if r.random()<.8 else f"({r.choice(vs)} {r.choice(['<','==','>'])} {r.choice(vs)})"
    for k in range(r.randint(2,4)):
        kind=r.choice(["cnt","out","early","loop","rec","stat","arr","pure","mem"]); f=f"f{k}"; L="logic [3:0]"; o=ex(["x"],1)
        if kind=="cnt": v=r.choice(["s0","s1"]); fs.append(f"function automatic {L} {f}(input {L} x); {v} = {v} {r.choice('+^')} {o}; return {v} {r.choice('+^&')} x; endfunction"); imp.append((f,1))
        elif kind=="out": fs.append(f"function automatic {L} {f}(input {L} x, output {L} o); o = {o}; if (x[0]) o = x + 1; return x ^ 4'd{r.randrange(16)}; endfunction"); imp.append((f,2))
        elif kind=="early": fs.append(f"function automatic {L} {f}(input {L} x); if (x > 4'd{r.randrange(16)}) return {o}; {f} = x; if (x[{r.randrange(4)}]) return {f} - 1; {f}[0] = ~{f}[0]; endfunction"); pure.append(f)
        elif kind=="loop": fs.append(f"function automatic {L} {f}(input {L} x); {f} = {r.randrange(4)}; for (int i = 0; i < 4; i++) begin if (x[i]) {r.choice(['continue','break','return '+f])}; {f} += i + 1; end endfunction"); pure.append(f)
        elif kind=="rec": fs.append(f"function automatic {L} {f}(input {L} x); if (x < {r.randint(1,4)}) return x; return {f}(x - {r.randint(1,3)}) + {r.choice(['x','1','x[0]'])}; endfunction" if r.random()<.5 else f"function automatic {L} {f}(input {L} x); return {o}; endfunction"); pure.append(f)
        elif kind=="stat": fs.append(f"function static {L} {f}(input {L} x); {L} m = 4'd{r.randrange(16)}; {f} = m; m = {r.choice(['x','m + x','m ^ x'])}; endfunction"); imp.append((f,1))
        elif kind=="arr": fs.append(f"function automatic {L} {f}(input {L} x); {L} t [4]; for (int i=0;i<4;i++) t[i] = x + i; t[x[1:0]] = {o}; return t[x[3:2]]; endfunction"); pure.append(f)
        elif kind=="mem": fs.append(f"function automatic {L} {f}(input {L} x); m[x[1:0]] = {o}; return m[x[3:2]]; endfunction"); imp.append((f,1))
        else: fs.append(f"function automatic {L} {f}(input {L} x); return {o}; endfunction"); pure.append(f)
    ff=r.random()<.75
    def call(vs,d=1):
        if imp and (not pure or r.random()<.5):
            f,n=r.choice(imp); a=val(vs,d-1); return f"{f}({a})" if n==1 else f"{f}({a}, {r.choice(['t0','t1'])})"
        return f"{r.choice(pure)}({val(vs,d-1)})"
    def val(vs,d=1):
        c=r.random()
        if d<=0 or c<.35: return ex(vs)
        if c<.75: return call(vs,d)
        if c<.85: return f"({val(vs,d-1)} {r.choice('+^-&')} {call(vs,d)})"
        if c<.93: return f"({r.choice(vs)}[{r.randrange(4)}] ? {val(vs,d-1)} : {val(vs,d-1)})"
        return f"4'({val(vs,d-1)} {r.choice(['<','&&','||'])} {val(vs,d-1)})"
    vs=["a","b","t0","t1","s0"]+(["s1","m[a[1:0]]","y1"] if ff else [])
    q="<=" if ff else "="
    def st(d):
        k=r.randrange(12)
        if k==0: return f"{r.choice(['t0','t1','s0','s1'])} = {val(vs,2)};"
        if k==1: return f"if ({val(vs)}{r.choice(['',' > 4\x27d5','[0]' if False else ''])}) begin {st(d-1)} end else begin {st(d-1)} end" if d>0 else f"y0 {q} {val(vs)};"
        if k==2: return f"case ({val(vs)}{r.choice([''])} & 3) 0: {st(d-1)} 1: {st(d-1)} 2,3: {st(d-1)} endcase" if d>0 else f"y1 {q} {val(vs)};"
        if k==3: return f"w {q} '{{{val(vs)}, {val(vs)}}};"
        if k==4: return f"{{y0, y1}} {q} {{{val(vs)}, {val(vs)}}};"
        if k==5: return f"w[{val(vs)} & 1] {q} {val(vs)};"
        if k==6: return f"y0[{val(vs)} & 3] {q} {val(vs)};"
        if k==7: return f"for (int i = 0; i < {r.randint(2,3)}; i++) begin {'if ('+val(vs)+' == i) break; ' if r.random()<.4 else ''}{st(d-1)} end" if d>0 else f"y0 {q} {val(vs)};"
        if k==8: return f"p {q} '{{u: {val(vs)}, v: {val(vs)}}};"
        if k==9: return f"t0 += {val(vs)};"
        if k==10: return f"y1 {q} (t1++) + {val(['a','b','t0'])};"
        return f"{r.choice(['y0','y1'])} {q} {val(vs,2)};"
    pre="t0 = a; t1 = b; "+("" if ff else "s0 = 3; s1 = 1; y0 = 0; y1 = 0; p = 0; w[0] = 1; w[1] = 2; m[0]=0; m[1]=1; m[2]=2; m[3]=3; ")
    t=f"//C clk=2\nmodule {name}(input clk, input [3:0] a, b, output logic [3:0] y0, y1, output logic [3:0] o0, o1, o2, output logic [7:0] op);\n logic [3:0] t0, t1, s0, s1; logic [3:0] m [4]; logic [3:0] w [2]; typedef struct packed {{logic [3:0] u, v;}} s_t; s_t p;\n"
    t+="\n".join(" "+f for f in fs)+"\n "+("initial begin s0 = 0; s1 = 0; end\n always_ff @(posedge clk)" if ff else "always_comb")+" begin "+pre+"\n  "+"\n  ".join(st(2) for _ in range(r.randint(2,4)))+f"\n end\n assign o0 = w[0] ^ w[1]; assign o1 = s0 ^ s1; assign o2 = t0 ^ t1 ^ m[1]; assign op = p;\nendmodule\n"
    return t
