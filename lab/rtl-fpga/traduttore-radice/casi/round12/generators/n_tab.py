"""combinational tables: a small array (or packed vector) filled on every path of an if/case, then changed and read with an index that moves; ordinary code without latches"""
import random
def make(r,top):
    ck={"clk":(2,0)}; W=r.choice([4,8,12]); D=r.choice([2,3,4,4,8]); aw=max(1,(D-1).bit_length()); L=[]; outs=[]
    for q in range(r.choice([1,1,2])):
        t=f"t{q}"; o=f"o{q}"; outs.append(o); un=r.random()<.8; L.append(f"logic [{W-1}:0] {t} [0:{D-1}];" if un else f"logic [{D-1}:0][{W-1}:0] {t};")
        def fill():
            k=r.randrange(5); e=r.choice(["d + i","e >> i","d ^ e","i","~d","{W{s[i%4]}}".replace("W",str(W))]) 
            if k==0: return f"for (int i=0;i<{D};i++) {t}[i] = {e};"
            if k==1: return f"for (int i=0;i<{D};i++) {t}[{D-1}-i] = {e};"
            if k==2: return " ".join(f"{t}[{i}] = {r.choice(['d','e','d+e','4'])};" for i in r.sample(range(D),D))
            if k==3 and un: return f"{t} = '{{default: {r.choice(['d','0','e'])}}};"
            return f"for (int i=0;i<{D};i++) begin {t}[i][{W//2-1}:0] = {e}; {t}[i][{W-1}:{W//2}] = {r.choice(['d','s'])}; end"
        k=r.randrange(5)
        b=[f"{fill()}",f"if (s[0]) begin {fill()} end else begin {fill()} end",f"case (s[1:0]) 0: begin {fill()} end 1: begin {fill()} end 2: begin {fill()} end default: begin {fill()} end endcase",f"if (s[0]) begin if (s[1]) begin {fill()} end else begin {fill()} end end else begin {fill()} end",f"for (int i=0;i<{D};i++) if (s[0]) {t}[i] = d + i; else {t}[{D-1}-i] = e ^ i;"][k]
        c=" ".join(r.choice([f"if (s[2]) {t}[0] = {t}[{D-1}];",f"{t}[a] = d;",f"if (s[3]) {t}[a] = {t}[b] + 1;",f"for (int i=1;i<{D};i++) {t}[i] = {t}[i] + {t}[i-1];",f"for (int i=0;i<{D};i++) if ({t}[i] == e) begin {t}[i] = 0; break; end"]) for _ in range(r.choice([0,0,1,2])))
        f=r.choice([f"{o} = {t}[a];",f"{o} = {t}[a] ^ {t}[b];",f"{o} = {t}[0]; for (int i=1;i<{D};i++) if ({t}[i] < {o}) {o} = {t}[i];",f"{o} = {t}[{D-1}] + {t}[0];"])
        L.append(f"always_comb begin {b} {c} {f} end")
    return f"module {top}(input clk, input [3:0] s, input [{aw-1}:0] a, b, input [{W-1}:0] d, e, "+", ".join(f"output logic [{W-1}:0] {o}" for o in outs)+");\n  "+"\n  ".join(L)+"\nendmodule\n",ck
