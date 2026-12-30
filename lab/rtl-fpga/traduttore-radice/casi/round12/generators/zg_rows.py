"""vectors of vectors written in pieces, in two variables that read each other"""
import random
def make(name, r):
    R=[r.choice([.35,.4,.5,.7])]
    n=r.choice([4,6,8]); w=r.choice([1,2,3,4,8]); W=n*w
    comb_ff=r.choice(["ff","ff","ffr","comb"])
    vs=["s","t"]; lines=[]; loops=[0]
    def idx(lv):
        c=r.random()
        if lv and c<.55:
            v=r.choice(lv); return r.choice([v, v, f"({v}+1)%{n}", f"({n-1}-{v})"])
        if c<.9: return str(r.randrange(n))
        return "p"
    def rd(lv, vv):
        v=r.choice(vv); k=r.random()
        if k<.6: return f"{v}[{idx(lv)}]"
        if k<.7: return f"{w}'({v} >> {r.randrange(W)})"
        if k<.8 and w>1: return f"{{{v}[{idx(lv)}][0], {v}[{idx(lv)}][{w-1}:1]}}"
        return f"{w}'(^{v})"
    def ex(lv, vv, d=0):
        k=r.random()
        if k<.35: return f"d[{idx(lv)}]"
        if k<R[0]: return rd(lv,vv)
        if k<.8: return f"{w}'({r.randrange(1<<w)})"
        if d<2: return f"({ex(lv,vv,d+1)} {r.choice('+^&|-')} {ex(lv,vv,d+1)})"
        return f"d[{idx(lv)}]"
    def cond(lv, vv):
        k=r.random()
        if k<.3: return f"e[{idx(lv)}]"
        if k<.45: return f"c[{r.randrange(4)}]"
        if k<.6: return f"{ex(lv,vv,1)} > {ex(lv,vv,1)}"
        if k<.7 and lv: return f"{r.choice(lv)} {r.choice(['<','>','==','!='])} {r.randrange(n)}"
        if k<.8: return f"c[1:0] == {r.randrange(4)}"
        if k<.9: return f"!{'e'}[{idx(lv)}]"
        return f"({cond(lv,vv)} {r.choice(['&&','||'])} c[{r.randrange(4)}])"
    def stm(lv, op, vv, depth, ind, inloop):
        k=r.random(); sp=" "*ind
        if k<.45 or depth>2:
            v=r.choice(vs if op=="<=" or True else vs); q=r.random()
            if q<.7: return [f"{sp}{v}[{idx(lv)}] {op} {ex(lv,vv)};"]
            if q<.8 and w>1: h=r.randrange(1,w); return [f"{sp}{v}[{idx(lv)}][{h}:{r.randrange(h+1)}] {op} {ex(lv,vv)};"]
            if q<.9: m=r.randrange(1,min(W,12)+1); a=r.randrange(W-m+1); return [f"{sp}{'f' if v=='s' else 'h'}[{a}+:{m}] {op} {m}'({ex(lv,vv)});"] if False else [f"{sp}{v}[{r.randrange(n-1)}+:2] {op} {{{ex(lv,vv)}, {ex(lv,vv)}}};"]
            if q<.95: return [f"{sp}{v} {op} {r.choice(['0','d',r.choice(vv), '{'+','.join(f'd[{r.randrange(n)}]' for _ in range(n))+'}'])};"]
            return [f"{sp}{v}[{idx(lv)}] {op} {ex(lv,vv)};"]
        if k<.7:
            o=[f"{sp}if ({cond(lv,vv)}) begin"]+blk(lv,op,vv,depth+1,ind+1,inloop)+[f"{sp}end"]
            if r.random()<.6: o+=[f"{sp}else begin"]+blk(lv,op,vv,depth+1,ind+1,inloop)+[f"{sp}end"]
            return o
        if k<.78:
            o=[f"{sp}case (c[1:0])"]
            for a in range(r.randrange(1,4)): o+=[f"{sp}{a}: begin"]+blk(lv,op,vv,depth+1,ind+1,inloop)+[f"{sp}end"]
            return o+[f"{sp}default: begin"]+blk(lv,op,vv,depth+1,ind+1,inloop)+[f"{sp}end",f"{sp}endcase"]
        if k<.92 and len(lv)<2 and loops[0]<4:
            loops[0]+=1; v=f"i{loops[0]}"; hd=r.choice([f"int {v}=0;{v}<{n};{v}++",f"int {v}={n-1};{v}>=0;{v}--",f"int {v}=1;{v}<{n};{v}+=2"])
            return [f"{sp}for ({hd}) begin"]+blk([*lv,v],op,vv,depth+1,ind+1,True)+[f"{sp}end"]
        if inloop and k<.96: return [f"{sp}if ({cond(lv,vv)}) {r.choice(['break','continue'])};"]
        return [f"{sp}{r.choice(vs)}[{idx(lv)}] {op} {ex(lv,vv)};"]
    def blk(lv,op,vv,depth,ind,inloop): return [x for _ in range(r.randrange(1,4)) for x in stm(lv,op,vv,depth,ind,inloop)]
    pw=(n-1).bit_length(); T=f"logic [{n-1}:0][{w-1}:0]"
    head=f"module {name}(input logic clk, rst, input {T} d, input logic [{n-1}:0] e, input logic [3:0] c, input logic [{pw-1 if n!=6 else 1}:0] p, output {T} ys, yt);\n {T} s, t;"
    if comb_ff=="comb":
        body=["always_comb begin"," s = d; t = '0;"]+[x for _ in range(r.randrange(2,6)) for x in stm([],"=",["s","t","d"],0,1,False)]+["end"]
    elif comb_ff=="ff":
        op=r.choice(["<=","="]); b=[x for _ in range(r.randrange(2,6)) for x in stm([],op,["s","t","d"],0,1,False)]
        body=["always_ff @(posedge clk) begin"]+b+["end"]
    else:
        b=[x for _ in range(r.randrange(2,6)) for x in stm([],"<=",["s","t","d"],0,2,False)]
        body=["always_ff @(posedge clk)"," if (rst) begin s <= 0; t <= '1; end else begin"]+b+[" end"]
    return "//C clk=2\n" + head+"\n "+"\n ".join(body)+"\n assign ys = s; assign yt = t;\nendmodule\n"
