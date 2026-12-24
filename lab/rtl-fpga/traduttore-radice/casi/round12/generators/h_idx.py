"""random circuits: positions and comparisons made with arithmetic near the end of a vector (what Graph.highest decides), signed and unsigned, on vectors, arrays and packed arrays"""
def make(r,name):
    b=[]; d=[]; po=[]
    def e(k=0,sg=False):
        x=r.random()
        if k>2 or x<.35: return r.choice(("i","j","k","{1'b0,j}","{k,2'b0}","{i,3'd0}","u[1:0]","u","8'(i)","5'd3"))
        o=r.random()
        if o<.3: return f"({e(k+1)}*{r.choice((2,3,4,7,8,16))})"
        if o<.4: return f"({e(k+1)}%{r.choice((3,5,6,8,16))})"
        if o<.5: return f"({e(k+1)}/{r.choice((2,3,5))})"
        if o<.62: return f"({e(k+1)}+{e(k+1)})"
        if o<.7: return f"({e(k+1)}-{r.choice((1,2,'i'))})"
        if o<.78: return f"({e(k+1)}&{r.choice((3,7,12,24))})"
        if o<.86: return f"(s ? {e(k+1)} : {e(k+1)})"
        if o<.92: return f"({e(k+1)}{r.choice(('|','^'))}{e(k+1)})"
        return f"({e(k+1)}{r.choice(('<<','>>'))}{r.choice((1,2,'i'))})"
    W=r.choice((8,16,24,27,32,33,48,64,70))
    d.append(f"  logic [{W-1}:0] r, c, x; logic [7:0] m [{r.choice((3,4,6,8,12))}]; logic [{r.choice((2,3,5))}:0][3:0] p; logic signed [7:0] sj; assign sj = {{j,k,i}};")
    w=r.choice((1,1,2,4,8)); w2=r.choice((1,2,3,8))
    S=lambda lo,w: f"[{lo} +: {w}]" if w>1 else f"[{lo}]"   # noqa
    b.append(f"  always_ff @(posedge clk) begin r{S(e(),w)} <= d; if (s) r{S(e(),w2)} <= ~d; m[{e()}] <= d + r; end")
    b.append(f"  always_ff @(posedge clk) p[{e()}] <= d[3:0];")
    b.append(f"  always_comb begin c = r; c{S(e(),w2)} = d; {'c[%s] = s;'%e() if r.random()<.5 else ''} x = c >> {e()}; end")
    out=[f"r{S(e(),w)}","c","x",f"m[{e()}]",f"p[{e()}]"]
    for _ in range(4): out.append(f"{e()} {r.choice(('<','<=','>','>=','==','!='))} {r.choice((e(),str(r.choice((3,7,8,15,16,24,31,32,48,63,64)))))}")
    out.append(f"$signed({e()}) {r.choice(('<','<=','>','>='))} {r.choice(('sj','-1','$signed(k)','8'+chr(39)+'sd64'))}"); out.append(f"sj {r.choice(('<','>','>='))} $signed({{1'b0,{r.choice(('i','j','k'))}}})")
    for q,o in enumerate(out): po.append(f"output [{W-1}:0] o{q}"); b.append(f"  assign o{q} = {o};")
    return f"module {name}(input clk, input s, input [1:0] i, input [2:0] j, k, input [4:0] u, input [7:0] d, {', '.join(po)});\n"+"\n".join(d+b)+"\nendmodule\n","clk=2"
