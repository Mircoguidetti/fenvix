"""combinational processes over a vector, an array and a struct, written in pieces, some paths leave pieces alone, read as pieces or whole; 2 processes may share a variable"""
import random
def make(n, r):
    W=8; arr=r.random()<.55
    decl=["logic [1:0] t [0:2];" if arr else "logic [5:0] t;", "logic [5:0] u;", "logic [5:0] v;", "logic q [0:1];"]
    def T(k): return f"t[{k}]" if arr else f"t[{2*k}+:2]"
    def Tb(k,b): return f"t[{k}][{b}]" if arr else f"t[{2*k+b}]"
    inp=lambda: r.choice(["a[1:0]","a[3:2]","b[1:0]","b[3:2]","~a[1:0]"])
    def rd(own):
        c=[inp(), inp()]
        if own: c+=[T(r.randrange(3)), f"{{{Tb(r.randrange(3),0)},{Tb(r.randrange(3),1)}}}", "u[1:0]","u[3:2]"]
        return r.choice(c)
    def cond(own): return r.choice(["s[0]","s[1]","s[2]","s[0]&s[1]"]+([Tb(r.randrange(3),r.randrange(2)),"u[0]", "t[2:0]!=0" if not arr else "t[0]!=0"] if own else []))
    def stmt(own,d,parts):
        k=r.random()
        if k<.42: return f"{T(r.choice(parts))} = {rd(own)};"
        if k<.5: return f"{Tb(r.choice(parts),r.randrange(2))} = {r.choice('ab')}[{r.randrange(4)}];"
        if k<.62: return f"u[{r.choice([0,2,4])}+:2] = {rd(own)};" if own==1 else f"{T(r.choice(parts))} = {rd(own)};"
        if k<.68 and own==1: return r.choice(["u = {t[2],t[1],t[0]};" if arr else "u = t;","v = u;","v = u ^ {3{a[1:0]}};"])
        if k<.74 and own==1: return f"q[{r.randrange(2)}] = {cond(own)};"
        if d<2:
            a=" ".join(stmt(own,d+1,parts) for _ in range(r.randint(1,2))); b=" ".join(stmt(own,d+1,parts) for _ in range(r.randint(0,2)))
            if r.random()<.25: return f"case (s[1:0]) 2'd0: begin {a} end 2'd1: begin {b} end default: begin {stmt(own,d+1,parts) if r.random()<.5 else ''} end endcase"
            return f"if ({cond(own)}) begin {a} end"+(f" else begin {b} end" if b else "")
        return f"{T(r.choice(parts))} = {rd(own)};"
    two=r.random()<.3; p1=[0,1,2] if not two else r.choice([[0,1],[0,2],[1]])
    ls=[]
    if r.random()<.5: ls.append("u = 0;")
    if r.random()<.4: ls.append("v = 0;")
    if r.random()<.5: ls.append(" ".join(f"{T(k)} = {inp()};" for k in p1))
    ls+=[stmt(1,0,p1) for _ in range(r.randint(2,5))]
    if r.random()<.3: ls.append(f"{T(r.choice(p1))} = {inp()};")
    out=["always @* begin "+" ".join(ls)+" end"]
    if two:
        p2=[k for k in range(3) if k not in p1]; out.append("always @* begin "+" ".join(stmt(0,0,p2) for _ in range(r.randint(1,3)))+" end")
    return f"module {n}(input clk, input [3:0] a, b, input [2:0] s, output [19:0] o);\n  {' '.join(decl)}\n  "+"\n  ".join(out)+f"\n  assign o = {{q[1],q[0],v,u,{'t[2],t[1],t[0]' if arr else 't'}}};\nendmodule\n"
