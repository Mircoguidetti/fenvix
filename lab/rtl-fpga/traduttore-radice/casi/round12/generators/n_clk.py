"""clock trees: gates (latch or not), muxes, dividers with <= and =, ripples, inverted and masked clocks, reset synchronizers, internal resets, latches between domains, data that crosses, clocks inside vectors and arrays, memories on derived clocks"""
import random
def make(r,top):
    ck={"clk":(2,0)}; nc=r.choice([1,1,1,2,2,3])
    if nc>1: ck["clk2"]=r.choice([(2,0),(4,0),(6,1),(10,3),(6,2)])
    if nc>2: ck["clk3"]=r.choice([(4,1),(6,0),(14,3)])
    W=r.choice([1,2,4,8]); R=f"[{W-1}:0]"; L=[]; outs=[]; n=[0]; w=["a","b"]; bit=["en","s","a[0]"]; cl=[(c,None) for c in ck]; rs=["rst_n"]
    def nm(p): n[0]+=1; return f"{p}{n[0]}"
    def ex(d=0):
        x=r.choice(w); k=r.randrange(8)
        return x if k<3 or d>1 else [f"({x} + {ex(d+1)})",f"({x} ^ {ex(d+1)})",f"({r.choice(bit)} ? {ex(d+1)} : {ex(d+1)})",f"(~{x})",f"({x} + 1'b1)"][k-3]
    def b1(): x=r.choice(w); return r.choice([r.choice(bit),r.choice(bit),f"({x} == b)",f"!{r.choice(bit)}",f"{x}[0]",f"({r.choice(bit)} & {r.choice(bit)})"])
    def clk(): return r.choice(cl)[0]
    def edge(c=None): return f"{r.choice(['posedge']*3+['negedge'])} {c or clk()}"
    def ff(q,e,c=None):
        k=r.randrange(5); z=r.choice(rs); v=r.randrange(1<<min(W,3))
        if k==0: return f"always_ff @({edge(c)}) {q} <= {e};"
        if k==1: return f"always_ff @({edge(c)} or negedge {z}) if (!{z}) {q} <= {v}; else {q} <= {e};"
        if k==2: return f"always_ff @({edge(c)}) if (!{z}) {q} <= {v}; else if ({b1()}) {q} <= {e};"
        if k==3: return f"always_ff @({edge(c)}) if ({b1()}) {q} <= {e};"
        return f"always_ff @({edge(c)} or negedge {z}) if (!{z}) {q} <= {v}; else if ({b1()}) {q} <= {e};"
    def mk():
        k=r.randrange(12); g=nm("c"); c=clk()
        if k<2: L.append(f"logic {g}, {g}l; always_latch if (!{c}) {g}l = {b1()}; assign {g} = {c} & {g}l;")
        elif k==2: L.append(f"logic {g} = 0; always_ff @(posedge {c}) {g} <= ~{g};")
        elif k==3: L.append(f"logic {g}; always_ff @(posedge {c} or negedge rst_n) if (!rst_n) {g} <= 0; else {g} <= ~{g};")
        elif k==4: L.append(f"logic [2:0] {g}x; logic {g}; always_ff @(posedge {c} or negedge rst_n) if (!rst_n) {g}x <= 0; else {g}x <= {g}x == 4 ? 0 : {g}x + 1; assign {g} = {g}x[{r.randrange(3)}];")
        elif k==5: L.append(f"wire {g} = ~{c};")
        elif k==6: d=clk(); L.append(f"wire {g} = {r.choice(bit)} ? {c} : {d};")
        elif k==7: L.append(f"logic {g}; always @(posedge {c}) {g} = {r.choice([f'~{g}',b1()])};")
        elif k==8: L.append(f"logic {g}; logic {g}n; always_ff @(negedge {c}) {g}n <= {b1()}; assign {g} = {c} & {g}n;")
        elif k==9: L.append(f"logic [1:0] {g}v, {g}e; always_latch if (!{c}) {g}e = {{{b1()},{b1()}}}; assign {g}v = {{2{{{c}}}}} & {g}e; wire {g} = {g}v[0]; wire {g}w = {g}v[1];"); cl.append((g+"w",c))
        elif k==10: L.append(f"wire {g} = {c} | ~{r.choice(bit)};")
        else: L.append(f"wire {g} = {c} ^ {r.choice(['1\'b0','1\'b1','s'])};")
        cl.append((g,c))
    def rst():
        z=nm("r"); c=clk(); k=r.randrange(4)
        if k==0: L.append(f"logic [1:0] {z}s; always_ff @(posedge {c} or negedge rst_n) if (!rst_n) {z}s <= 0; else {z}s <= {{{z}s[0],1'b1}}; wire {z} = {z}s[1];")
        elif k==1: L.append(f"logic {z}; always_ff @(posedge {c}) {z} <= rst_n;")
        elif k==2: L.append(f"wire {z} = rst_n & ~{r.choice(bit)};")
        else: L.append(f"logic {z}; always_ff @(posedge {c} or negedge rst_n) if (!rst_n) {z} <= 0; else {z} <= {b1()} | {z};")
        rs.append(z)
    def dat():
        q=nm("q"); k=r.randrange(9)
        if k<4: L.append(f"logic {R} {q}; {ff(q,ex()+r.choice(['',' ^ '+q,' + '+q]))}")
        elif k==4: L.append(f"logic {R} {q}; always_latch if ({r.choice([clk(),'!'+clk(),b1()])}) {q} = {ex()};")
        elif k==5: L.append(f"logic {R} {q}m [0:3]; always_ff @({edge()}) if ({b1()}) {q}m[{{s,{r.choice(w)}[0]}}] <= {ex()}; wire {R} {q} = {q}m[{{{r.choice(w)}[0],en}}];")
        elif k==6: L.append(f"logic {R} {q}; logic {R} {q}t; always @({edge()}) begin {q}t = {ex()}; if ({b1()}) {q}t = {q}t + 1; {q} <= {q}t; end")
        elif k==7: L.append(f"logic {R} {q}, {q}a; {ff(q+'a',ex())} {ff(q,q+'a')}")
        else: L.append(f"logic {R} {q}; always_comb begin {q} = {ex()}; if ({b1()}) {q} = {ex()}; end")
        w.append(q); outs.append(q)
        if r.random()<.3: bit.append(q+"[0]")
    for _ in range(r.randint(1,3)): mk()
    for _ in range(r.randint(0,2)): rst()
    for _ in range(r.randint(2,6)):
        r.choice([dat,dat,dat,dat,mk])()
    if not outs: dat()
    return f"module {top}({', '.join('input '+c for c in ck)}, input rst_n, s, en, input {R} a, b, "+", ".join(f"output {R} o{q}" for q in outs)+");\n  "+"\n  ".join(L)+"\n  "+" ".join(f"assign o{q} = {q};" for q in outs)+"\nendmodule\n",ck
