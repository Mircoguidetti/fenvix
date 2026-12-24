"""wide values (1-300 bits): part selects read and written at moving and constant places, signed arithmetic, shifts, concatenations on the left, registers written in pieces, casts, streams, replicated values"""
import random
def make(r,top):
    ck={"clk":(2,0)}; L=[]; outs=[]; n=[0]; V=[]
    ws=lambda: r.choice([1,2,7,8,16,31,32,33,48,63,64,65,66,95,96,97,127,128,129,160,192,255,256,300])
    ins=[(f"i{k}",ws(),r.random()<.4) for k in range(3)]; V+=ins
    def nm(p): n[0]+=1; return f"{p}{n[0]}"
    def cst(): q=ws(); return f"{q}'{r.choice(['h','sh'])}{r.choice([r.getrandbits(q),(1<<q)-1,1<<q-1,r.randrange(1<<min(q,4))]):x}"
    def pos(m): 
        "a moving place always <= m"
        if m<=0: return "0"
        b=0
        while (2<<b)-1<=m and b<7: b+=1
        return f"ix[{b-1}:0]" if b else "0"
    def rd(x):
        q,w,s=x; k=r.randrange(9)
        if k<4: return q
        if k==4: a=r.randrange(w); return f"{q}[{r.randrange(a,w)}:{a}]"
        if k==5: p=r.randint(1,min(w,40)); return f"{q}[{pos(w-p)} +: {p}]"
        if k==6: p=r.randint(1,min(w,40)); return f"{q}[({w-1} - {pos(w-p)}) -: {p}]"
        if k==7: return f"$signed({q})"
        return f"{q}[{pos(w-1)}]"
    def E(d):
        if d<=0: return rd(r.choice(V)) if r.random()<.85 else cst()
        k=r.randrange(24); e=lambda: E(d-1)
        if k<4: return f"({e()} {r.choice(['+','-','*'])} {e()})"
        if k<7: return f"({e()} {r.choice('&|^')} {e()})"
        if k<9: return f"({e()} {r.choice(['<<','>>','>>>'])} {r.choice(['ix','ix[4:0]',str(r.randrange(130)),'i0'])})"
        if k<11: return f"({e()} {r.choice(['<','<=','>','>=','==','!='])} {e()})"
        if k<13: return f"({e()} ? {e()} : {e()})"
        if k==13: return f"{{{e()}, {rd(r.choice(V))}}}"
        if k==14: return f"{{{r.randint(2,4)}{{{rd(r.choice(V))}}}}}"
        if k==15: return f"(~{e()})"
        if k==16: return f"(-{e()})"
        if k==17: return f"({r.choice('&|^')}{rd(r.choice(V))})"
        if k==18: return f"{ws()}'({e()})"
        if k==19: x=r.choice(V); return f"({{<<{r.choice(['',4,8,3])}{{{x[0]}}}}})"
        if k==20: return f"$countones({r.choice(V)[0]})"
        if k==21: return f"({e()} {r.choice('/%')} ({e()} | 1))"
        if k==22: return f"$signed({e()})"
        return f"(!{e()})"
    for _ in range(r.randint(1,4)):
        q,w,s=nm("q"),ws(),r.random()<.4; outs.append((q,w,s)); k=r.randrange(5)
        def part():
            j=r.randrange(5)
            if j==0: a=r.randrange(w); return f"{q}[{r.randrange(a,w)}:{a}]"
            if j==1: p=r.randint(1,min(w,40)); return f"{q}[{pos(w-p)} +: {p}]"
            if j==2: return f"{q}[{pos(w-1)}]"
            if j==3 and w>2: a=r.randrange(1,w); return f"{{{q}[{a-1}:0], {q}[{w-1}:{a}]}}"
            return q
        me=(q,w,s)
        if k==0: L.append(f"assign {q} = {E(3)};")
        elif k==1: st=" ".join(f"{r.choice(['','if ('+E(1)+') '])}{part()} = {E(2)};" for _ in range(r.randint(0,3))); L.append(f"always_comb begin {q} = {E(2)}; {st} end")
        elif k==2: V.append(me); L.append(f"always_ff @(posedge clk) begin "+" ".join(f"{r.choice(['','if ('+E(1)+') '])}{part()} <= {E(2)};" for _ in range(r.randint(1,3)))+" end")
        elif k==3: V.append(me); L.append(f"always_ff @(posedge clk or negedge rst_n) if (!rst_n) {q} <= {cst()}; else begin "+" ".join(f"{r.choice(['','if ('+E(1)+') '])}{part()} <= {E(2)};" for _ in range(r.randint(1,3)))+" end")
        else:
            if w>1: a=r.randrange(1,w); V.append(me); L.append(f"always_ff @(posedge clk) {q}[{a-1}:0] <= {E(2)}; always_ff @({r.choice(['posedge','negedge'])} clk) if ({E(1)}) {q}[{w-1}:{a}] <= {E(2)};")
            else: L.append(f"assign {q} = {E(2)};")
        if me not in V: V.append(me)
    sg=lambda s: "signed " if s else ""
    return f"module {top}(input clk, rst_n, input [6:0] ix, "+", ".join(f"input {sg(s)}[{w-1}:0] {q}" for q,w,s in ins)+", "+", ".join(f"output logic {sg(s)}[{w-1}:0] {q}" for q,w,s in outs)+");\n  "+"\n  ".join(L)+"\nendmodule\n",ck
