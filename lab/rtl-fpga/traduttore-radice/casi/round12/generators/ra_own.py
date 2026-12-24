"""vectors shared by processes that each own some bits; loops with the start value far from the loop; pieces read at constant, loop and changing positions"""
SPLIT=False
def make(n, r):
    out=[]; W=16; cut=r.choice([4,8,8,12]); own=[(0,cut),(cut,W-cut)]; decl=["logic [15:0] t, u;","logic [7:0] g, h;","integer mi;"]; names=["t","u"]
    seqv=r.random()<.35   # u is made of registers
    def inp(): return r.choice(["a","b","{b,a}","c[3:0]","e","~a","a+b","16'(a)*b","c"])
    def idx(k,lv):
        if lv and r.random()<.7: return r.choice([lv,f"({lv}+{r.randrange(1,k)})%{k}",f"({k-1}-{lv})"]) if k<=16 else lv
        return str(r.randrange(k)) if r.random()<.6 else f"c[{(k-1).bit_length()-1}:0]"
    def rd(lv,mine=None):
        v=r.choice(names+["t"]); k=r.random()
        if k<.25: return v
        if k<.45: x=r.randrange(W); return f"{v}[{r.randrange(x,W)}:{x}]"
        if k<.7: return f"{v}[{idx(W,lv)}]"
        if k<.8 : return f"{v}[{r.choice(['c[1:0]*4','4*'+(lv+'%4' if lv else '2'),'c[2:0]'])} +: 4]"
        return f"(^{v}[{own[0][1]-1}:0])" if r.random()<.5 else f"(|{v}[15:{cut}])"
    def ex(lv,d=0):
        k=r.random()
        if k<.4 or d>1: return inp()
        if k<.75: return rd(lv)
        return f"({ex(lv,d+1)} {r.choice('^&|+-')} {ex(lv,d+1)})"
    def cond(lv): return r.choice(["e","c[0]","c[2:1]==a[1:0]",f"^({ex(lv)})","a[3]"]+([f"a[{lv}%8]",f"b[{lv}%8]"] if lv else []))
    def process(p):
        seq=p[0]; v,(lo,sz)=p[1],p[2]; op="<=" if seq else "="
        def wr(lv):
            k=r.random()
            if k<.25: return f"{v}[{lo+sz-1}:{lo}] {op} {ex(lv)};"
            if k<.6 and lv: return f"{v}[{lo}+({lv}+{r.randrange(3)})%{sz}] {op} {ex(lv)};"
            if k<.8 or not seq and sz<16: x=r.randrange(sz); y=r.randrange(x,sz); return f"{v}[{lo+y}:{lo+x}] {op} {ex(lv)};"
            return f"{v}[{lo}+c[{(sz-1).bit_length()-2 if sz&(sz-1) else sz.bit_length()-2}:0]] {op} {ex(lv)};"
        def st(d,lv):
            k=r.random()
            if d>2 or k<.5: return wr(lv)
            if k<.65: return f"if ({cond(lv)}) begin {body(d+1,lv)} end"+(f" else begin {body(d+1,lv)} end" if r.random()<.5 else "")
            if k<.72 and lv is None: return f"case (c[1:0]) 0: {wr(lv)} 1,2: begin {body(d+1,lv)} end default: {wr(lv)} endcase"
            if lv: return wr(lv)
            i=f"i{p[3]}{len(out)}{r.randrange(1000)}"; m=r.choice([2,4,8,sz,sz]); f=r.random()
            if f<.5: return f"for (int {i} = 0; {i} < {m}; {i}++) begin {body(d+1,i)} end"
            decls.append(f"integer {i};")
            if f<.65: return f"for ({i} = {m-1}; {i} >= 0; {i} = {i} - 1) begin {body(d+1,i)} end"
            mid=r.choice(["",f"{wr(None)}",f"g{p[3]} = a ^ b;"])
            if "g" in mid and mid.startswith("g"): decls.append(f"logic [7:0] g{p[3]};")
            if f<.85: return f"{i} = 0; {mid} while ({i} < {m}) begin {body(d+1,i)} {i} = {i} + 1; end"
            return f"{i} = 0; {mid} repeat ({m}) begin {body(d+1,i)} {i} = {i} + 1; end"
        def body(d,lv): return " ".join(st(d,lv) for _ in range(r.randint(1,3)))
        decls=[]
        start="" if seq or r.random()<.15 else f"{v}[{lo+sz-1}:{lo}] = {inp()}; "
        b=start+body(0,None)
        if SPLIT and not seq:
            import re
            x=f"{v}_{p[3]}"; b=re.sub(rf"\b{v}\[", x+"[", b); b=re.sub(rf"\b{v}\b(?!_)", x, b); foreign="".join(f"{x}[{h}:{l}] = {v}[{h}:{l}]; " for l,h in ((0,lo-1),(lo+sz,15)) if h>=l)
            splits.append(f"  logic [15:0] {x}; assign {v}[{lo+sz-1}:{lo}] = {x}[{lo+sz-1}:{lo}];"); b=foreign+b
        return f"  {'always_ff @(posedge clk)' if seq else r.choice(['always_comb','always @*'])} begin : P{p[3]}\n    {' '.join(dict.fromkeys(decls))}\n    {b}\n  end"
    ps=[]; k=0; splits=[]
    for v,s in (("t",False),("u",seqv or r.random()<.6)):
        for o in own if r.random()<.7 else [(0,16)]: ps.append((s,v,o,k)); k+=1
    r.shuffle(ps)
    text="\n".join(process(p) for p in ps)
    return f"module {n}(input clk, e, input [7:0] a, b, input [3:0] c, output logic [15:0] t, u, output [7:0] y);\n{chr(10).join(splits)}\n{text}\n  assign y = t[{cut}:{cut-3}] ^ u[11:4];\nendmodule\n"
