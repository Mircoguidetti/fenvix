"""Generatore del revisore 4: espressioni larghe (fino a 300 bit) e strette mescolate, con segno e senza, spostamenti con quantita' larghe, potenze, divisioni, flussi {<<{}}, funzioni di conto, inside, casi."""
import random
def module(name,r,n=5):
    P=[(f'i{k}',r.choice([1,5,8,17,31,32,33,63,64,65,90,95,96,97,128,130,200,256,300]),r.random()<.4) for k in range(5)]+[('s',r.choice([3,6,8,33,64,70]),r.random()<.2)]
    V=list(P); D=[]; B=[]
    def lf():
        k=r.random(); n,w,_=r.choice(V)
        if k<.12: w=r.choice([1,8,32,33,64,65,128]); return f"{w}'{r.choice(['','s'])}h{r.choice([0,1,(1<<w)-1,1<<w-1,r.getrandbits(w)]):x}"
        if k<.7 or w<3: return n
        if k<.8: lo=r.randrange(w); return f'{n}[{r.randrange(lo,w)}:{lo}]'
        z=r.randrange(1,min(w,70)+1)
        if k<.9: return f'{n}[{{s}} % {w-z+1} +: {z}]'
        return f'{n}[{{s}} % {w}]'
    def vr():
        n,w,_=r.choice(V); return n
    def ex(d):
        if d<=0: return lf()
        k=r.random()
        if k<.3: return f"({ex(d-1)} {r.choice('+-*&|^')} {ex(d-1)})"
        if k<.38: return f"({ex(d-1)} {r.choice('/%')} {ex(d-1)})"
        if k<.55: return f"({ex(d-1)} {r.choice(['<<','>>','>>>'])} {r.choice(['s',lf(),str(r.choice([1,31,32,33,63,64,65,100]))])})"
        if k<.66: return f"({ex(d-1)} {r.choice(['<','>','<=','>=','==','!='])} {ex(d-1)})"
        if k<.74: return f"({ex(d-1)} ? {ex(d-1)} : {ex(d-1)})"
        if k<.82: return f"({r.choice(['~','-','!','&','|','^'])}{ex(d-1)})"
        if k<.88: return f"{{{vr()}, {vr()}}}"
        if k<.90: return f"{{{r.randrange(1,4)}{{{vr()}}}}}"
        if k<.93: return f"$signed({ex(d-1)})"
        if k<.95: return f"$countones({vr()})"
        if k<.96: return f"$clog2({vr()})"
        if k<.97: return f"$onehot{r.choice(['','0'])}({vr()})"
        if k<.985: return f"({ex(d-1)} ** {r.choice(['i0[2:0]' if P[0][1]>2 else 's','2','3','s[2:0]'])})"
        return f"({ex(d-1)} inside {{{vr() if 0 else r.randrange(9)}, [{r.randrange(9)}:{r.randrange(9,99)}]}})"
    for k in range(n):
        w=r.choice([1,7,8,16,31,32,33,63,64,65,95,97,128,200,300]); sg=r.random()<.4; q=f'q{k}'; D.append(f"  logic {'signed ' if sg else ''}[{w-1}:0] {q};"); e=ex(3); j=r.random()
        z=r.randrange(1,min(w,40)+1); z2=r.randrange(1,min(w,40)+1)
        if j<.35: B.append(f'  assign {q} = {e};')
        elif j<.45: B.append(f'  assign {q} = {{<<{r.choice([1,3,4,8,16,33])}{{{vr()}}}}};' if 0 else f'  always_comb begin {q} = {e}; {q}[{{s}} % {w-z+1} +: {z}] = {ex(1)}; end')
        elif j<.8: B.append(f'  always @(posedge clk) {q} <= {e};')
        else: B.append(f'  always @(posedge clk) begin {q} <= {e}; if ({ex(1)}) {q}[{{s}} % {w-z+1} +: {z}] <= {ex(2)}; end')
        V.append((q,w,sg))
    qs=V[len(P):]
    return f"module {name}(input clk, {', '.join(f'input '+('signed ' if g else '')+f'[{w-1}:0] {a}' for a,w,g in P)}, {', '.join(f'output [{w-1}:0] o{a}' for a,w,_ in qs)});\n"+'\n'.join(D+B+[f'  assign o{a} = {a};' for a,_,_ in qs])+'\nendmodule\n'
