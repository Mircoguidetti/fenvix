"""many small independent expressions over wires that Verilator puts back in their place: narrow comparisons, inversions, negations, shifts, casts, concatenations"""
import random
def module(name,r):
    ins=[(f"a{k}",w) for k,w in enumerate(r.sample([1,2,3,7,8,9,15,16,17,31,32,33,40,63,64,65],6))]+[("i",2),("s",1),("n",5)]
    port=", ".join(f"input [{w-1}:0] {n}" for n,w in ins); body=""; outs=[]
    cur=[]
    def leaf(maxw=99):
        n,w=r.choice(cur if cur and r.random()<.55 else ins)
        if w>4 and r.random()<.3: k=r.choice([1,2,w//2]); lo=r.randrange(w-k+1); return f"{n}[{lo+k-1}:{lo}]"
        if w>4 and r.random()<.12: return f"{n}[{'i' if r.random()<.5 else 'i+1'}]"
        return n
    def e(d):
        if d<=0: return leaf() if r.random()<.85 else r.choice(["1'b1","3","8'hff","16'h8000","32'd1","-1","5'd31"])
        c=r.random(); x=lambda: e(d-1)
        if c<.14: return f"({x()} {r.choice(['<','>','==','!=','<=','>='])} {x()})"
        if c<.27: return f"(~{x()})"
        if c<.33: return f"(-{x()})"
        if c<.50: return f"({x()} >> {r.choice(['i','n','s','1','3','a0[1:0]','(i+1)'])})"
        if c<.56: return f"({x()} << {r.choice(['i','n','s','1','3','7'])})"
        if c<.68: return f"({x()} {r.choice(['&','|','^','~^'])} {x()})"
        if c<.76: return f"({x()} {r.choice(['+','-','*'])} {x()})"
        if c<.83: return f"({r.choice(['s','i[0]',x()])} ? {x()} : {x()})"
        if c<.88: return f"{{{sz(d-1)}, {sz(d-1)}}}"
        if c<.91: return f"{{{r.choice([2,3,8])}{{{sz(d-1)}}}}}"
        if c<.94: return f"$signed({sz(d-1)})"
        if c<.96: return f"({x()} {r.choice(['>>>','/','%'])} {r.choice(['i','2','4'])})"
        return f"{r.choice(['!','|','&','^','$countones'])}({sz(d-1)})"
    def sz(d): return leaf() if r.random()<.5 else f"{r.choice([1,2,4,8,12,16,32,33,40])}'({e(d)})"
    for k in range(14):
        cur=[]
        for j in range(r.randint(1,3)):
            w=r.choice([1,1,2,4,8,8,12,16,16,20,32,32,33,48,64]); n=f"w{k}_{j}"; t=f"wire {'signed ' if r.random()<.15 else ''}[{w-1}:0] {n}"; body+=f" {t} = {e(2)};\n"; cur.append((n,w))
        w=r.choice([1,4,8,16,32,32,33,40,64,64,70]); q=r.random(); outs.append((f"y{k}",w))
        if q<.6: body+=f" assign y{k} = {e(3)};\n"
        elif q<.8: body+=f" always_ff @(posedge clk) y{k} <= {e(3)};\n"
        elif q<.9: body+=f" always_comb begin y{k} = {e(1)}; if ({e(2)}) y{k} = {e(2)}; end\n"
        else: body+=f" always_comb case ({sz(2)}) {r.randrange(4)}: y{k} = {e(2)}; {r.randrange(4,9)}: y{k} = {e(1)}; default: y{k} = {e(1)}; endcase\n"
    return f"module {name}(input clk, {port}, {', '.join(f'output logic [{w-1}:0] {n}' for n,w in outs)});\n{body}endmodule\n"
