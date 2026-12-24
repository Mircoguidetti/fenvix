"""first evaluation and lists of signals: declarations with a value, initial blocks (one or more), always @(list) with full, short, constant lists, always @(posedge of a wire), flags made by initial, tables, active resets, functions called in initial"""
import random
def make(r,top):
    ck={"clk":(2,0)}; two=r.random()<.25
    if two: ck["clk2"]=r.choice([(6,1),(4,0),(2,0)])
    W=r.choice([1,3,4,8]); L=[]; outs=[]; n=[0]; w=["a","b"]; bit=["s","en","rst_n"]; regs=[]
    R=f"[{W-1}:0]"
    def nm(p): n[0]+=1; return f"{p}{n[0]}"
    def c(): return f"{W}'d{r.randrange(1<<min(W,6))}"
    def ex(d=0):
        x=r.choice(w); k=r.randrange(9)
        return x if k<3 or d>1 else [f"({x} + {ex(d+1)})",f"({x} ^ {ex(d+1)})",f"({r.choice(bit)} ? {ex(d+1)} : {ex(d+1)})",f"(~{x})",c(),f"({x} & {ex(d+1)})"][k-3]
    def b1(): x=r.choice(w); return r.choice([r.choice(bit),r.choice(bit),f"{x}[0]",f"(^{x})",f"({x} == {c()})",f"!{r.choice(bit)}"])
    def new(o,isbit=False):
        outs.append(o); w.append(o)
    ce=lambda: r.choice(["posedge clk"]*3+["negedge clk"]+(["posedge clk2"]*2 if two else []))
    for _ in range(r.randint(2,6)):
        k=r.randrange(12); q=nm("q")
        dec=lambda: r.choice(["",f" = {c()}",f" = {c()}"])
        if k==0: L.append(f"reg {R} {q}{dec()}; always @({ce()}) {q} <= {ex()};")
        elif k==1: L.append(f"reg {R} {q}; initial {q} = {c()}; always @({ce()} or negedge rst_n) if (!rst_n) {q} <= {c()}; else if ({b1()}) {q} <= {ex()};")
        elif k==2: # list full / short / constant
            x,y=r.choice(w),r.choice(w); L.append(f"reg {R} {q}{r.choice(['','',f' = {c()}'])}; always @({r.choice([f'{x} or {y}',x,f'{x}, s','s','en or '+y])}) {r.choice(['',f'if (s) '])}{q} = {x} {r.choice('+^&')} {y};")
        elif k==3: g=nm("k"); v=r.randrange(2); L.append(r.choice([f"wire {g} = 1'b{v};",f"reg {g} = 1'b{v};",f"reg {g}; initial {g} = 1'b{v};",f"wire [1:0] {g} = 2'd{v};",f"wire {g}; assign {g} = 1'b{v} & 1'b1;"])+f" reg {R} {q}; always @({g}{r.choice(['','',' or a'])}) if ({g}) {q} = {ex()}; else {q} = {ex()};")
        elif k==4: g=nm("k"); L.append(f"wire {g} = {b1()}; reg {R} {q}{dec()}; always @({r.choice(['posedge','negedge'])} {g}{r.choice(['',' or '+ce(),' or negedge rst_n'])}) {r.choice(['','if (!rst_n) '+q+' <= '+c()+'; else '])}{q} <= {ex()};")
        elif k==5: g=nm("f"); L.append(f"reg {g}{r.choice([' = 0',' = 1',''])}; always @({ce()}) {g} <= ~{g}; reg {R} {q}{dec()}; always @({r.choice(['posedge','negedge'])} {g}) {q} <= {ex()};"); bit.append(g)
        elif k==6: m=nm("m"); L.append(f"reg {R} {m} [0:3]; integer {m}i; initial begin for ({m}i=0;{m}i<4;{m}i={m}i+1) {m}[{m}i] = {m}i*3+1; {m}[2] = {c()}; end "+r.choice(["",f"always @({ce()}) if (en) {m}[a[0]] <= {ex()};"])+f" wire {R} {q} = {m}[{{s,b[0]}}];")
        elif k==7: p=nm("p"); L.append(f"localparam logic {R} {p} [0:3] = '{{{c()},{c()},{c()},{c()}}}; reg {R} {q}; initial {q} = {p}[{r.randrange(4)}]; always @({ce()}) if ({b1()}) {q} <= {p}[{{a[0],s}}] ^ {q};")
        elif k==8: L.append(f"logic {R} {q}; always_latch if ({b1()}) {q} = {ex()};")
        elif k==9: g=nm("x"); L.append(f"reg {R} {g}{dec()}; wire {R} {q} = {g} ^ {ex()}; always @({ce()}) {g} <= {g} + 1;")
        elif k==10: g=nm("i"); L.append(f"reg {R} {g} = {c()}; reg {R} {q}; initial begin {q} = {g} + 1; if ({g}[0]) {q} = {q} ^ {c()}; end always @({ce()}) begin {g} <= {ex()}; {q} <= {q} + {g}; end")
        else: L.append(f"reg {R} {q}; always_comb begin {q} = {c()}; if ({b1()}) {q} = {ex()}; end")
        new(q)
        if r.random()<.2: g=nm("z"); L.append(f"wire {g} = {q}[0];"); bit.append(g)
    return f"module {top}(input clk, {'input clk2, ' if two else ''}input rst_n, s, en, input {R} a, b, "+", ".join(f"output {R} o{q}" for q in outs)+");\n  "+"\n  ".join(L)+"\n  "+" ".join(f"assign o{q} = {q};" for q in outs)+"\nendmodule\n",ck
