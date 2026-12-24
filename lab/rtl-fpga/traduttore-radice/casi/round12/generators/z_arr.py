"""combinational processes with whole array copies, arrays inside structs, functions that fill a vector in pieces"""
import random
def make(n, r):
    I=lambda: r.choice(["0","1","2","i"]); X=lambda: r.choice(["a","b","a^b","~a"]); A=lambda: r.choice("tuv")
    def E(): return r.choice([X(), f"{A()}[{I()}]", f"{{{A()}[{I()}][0],{A()}[{I()}][1]}}", "k", "{k[0],k[1]}"])
    C=lambda: r.choice(["s[0]","s[1]","s[2]","k[0]",f"{A()}[{I()}]==2'd1"])
    def S(d):
        k=r.random()
        if k<.4: return f"{A()}[{I()}] = {E()};"
        if k<.55: x,y=r.sample("tuv",2); return f"{x} = {y};"
        if k<.65: return f"k = {E()};"
        if k<.72: return f"k[{r.randrange(2)}] = {E()[0:0]}a[{r.randrange(2)}];"
        if k<.8: return f"{A()}[{I()}][{r.randrange(2)}] = b[{r.randrange(2)}];"
        if d<2: return f"if ({C()}) begin {S(d+1)} {S(d+1)} end"+(f" else begin {S(d+1)} end" if r.random()<.5 else "")
        return f"{A()}[{I()}] = {X()};"
    pre=[f"{x} = '{{{X()},{X()},{X()}}};" for x in "tuv" if r.random()<.75]+(["k = 0;"] if r.random()<.7 else [])
    r.shuffle(pre); body=pre+[S(0) for _ in range(r.randint(2,6))]
    if r.random()<.3: body.insert(r.randrange(len(body)), S(0))
    h=r.choice(["always @*","always_comb"])
    return f"module {n}(input clk, input [1:0] a, b, input [1:0] i, input [2:0] s, output [19:0] o);\n  logic [1:0] t [0:2], u [0:2], v [0:2]; logic [1:0] k;\n  {h} begin {' '.join(body)} end\n  assign o = {{k,v[2],v[1],v[0],u[2],u[1],u[0],t[2],t[1],t[0]}};\nendmodule\n"
