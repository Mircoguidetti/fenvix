"""named blocks inside blocks, loops, disable/continue/break at several levels, over an array and a vector"""
import random
def body(r, depth, labels, seq, loops, ids, ix):
    out=[]
    op = "<=" if seq else "="
    for _ in range(r.randint(1,3)):
        k=r.random()
        idx=lambda: r.choice(["0","1","2","s0",ix] if ix else ["0","1","2","s0"])
        val=lambda: r.choice(["a","b","c","8'd0","8'hff","a^b"])
        cond=lambda: r.choice(["x","y","z","w"])+f"[{r.choice([0,1,2]+([ix] if ix else []))}]"
        if k<.35: out.append(f"t[{idx()}] {op} {val()};")
        elif k<.45: l=r.choice([0,4]); out.append(f"t[{idx()}][{l}+:4] {op} {r.choice('abc')}[3:0];")
        elif k<.5: out.append(f"v[{r.choice([0,4])}+:4] {op} {r.choice('abc')}[7:4];")
        elif k<.8 and depth<4:
            a=body(r,depth+1,labels,seq,loops,ids,ix); b=body(r,depth+1,labels,seq,loops,ids,ix) if r.random()<.6 else []
            if labels and r.random()<.45: a.append(r.choice(labels))
            if b and labels and r.random()<.25: b.append(r.choice(labels))
            out.append(f"if ({cond()}) begin {' '.join(a)} end"+(f" else begin {' '.join(b)} end" if b else ""))
        elif k<.92 and depth<4:
            ids[0]+=1; n=f"B{ids[0]}"
            out.append(f"begin : {n} {' '.join(body(r,depth+1,labels+[f'disable {n};'],seq,loops,ids,ix))} end")
        elif depth<3 and not ix:
            ls=[l for l in labels if l.startswith('disable')]+["break;","continue;"]
            out.append(f"for (int i=0;i<3;i++) begin {' '.join(body(r,depth+1,ls,seq,1,ids,'i'))} end")
        if not out: out.append(f"t[0] {op} a;")
    return out
def make(n, r):
    seq=r.random()<.7
    b=" ".join(body(r,0,["disable P;"],seq,0,[0],None))
    dflt="" if seq else "t[0]=0; t[1]=a; t[2]=b; v=0; "
    head="always_ff @(posedge clk)" if seq else "always_comb"
    return f"module {n}(input clk, input [2:0] x,y,z,w, input [1:0] s0, input [7:0] a,b,c, output logic [7:0] t [0:2], output logic [7:0] v);\n{head} begin : P {dflt}{b} end\nendmodule\n"
