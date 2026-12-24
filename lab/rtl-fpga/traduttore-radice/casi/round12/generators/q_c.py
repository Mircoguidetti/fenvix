"""processes that stand at the same place of the source (generate loops, instances of one module) and write with = or <= the elements of one array or vector, read by others on the same edge"""
def make(name, r):
    C=r.choice; N=C([2,3,4]); arr=C(["logic [3:0] %s [%d];","logic [%d:0][3:0] %s;"]); isu="[%d];" in arr
    d=lambda v: (f"logic [3:0] {v} [{N}];" if isu else f"logic [{N-1}:0][3:0] {v};")
    vs=["p","q","s"]; idx=lambda: C(["g","(g+1)%%%d"%N,"(g+%d)%%%d"%(N-1,N),"0","%d"%(N-1),"a"])
    sc=["x","y"]
    def rd(g=True):
        z=C(vs+sc+["d"]); 
        if z in vs: i=idx() if g else C(["0","%d"%(N-1),"a"]); return f"{z}[{i}]"
        return z if z!="d" else C(["d","d+4'(g)"]) if g else "d"
    def ex(g=True): return C([lambda:rd(g),lambda:f"({rd(g)} ^ {rd(g)})",lambda:f"({rd(g)} + {rd(g)})",lambda:f"(e ? {rd(g)} : {rd(g)})"])()
    edge=lambda: C(["posedge clk"]*5+["negedge clk","posedge clk or posedge rst"])
    out=[]; ops={v:C(["=","=","<="]) for v in vs+sc}
    kind={v:C(["ff","ff","ff","comb"]) for v in vs}; 
    if all(k=="comb" for k in kind.values()): kind["p"]="ff"
    for v in vs:
        E=edge()
        if kind[v]=="comb":
            src=C([u for u in vs if kind[u]=="ff"]); out.append(C([f"for (genvar g=0;g<{N};g++) begin: g{v} assign {v}[g] = {src}[{idx()}] ^ {C(['d','x','4\'(g)'])}; end",f"for (genvar g=0;g<{N};g++) always_comb {v}[g] = {src}[{idx()}] + {C(['d','y','4\'(g)'])};"])); continue
        w=r.random(); o=ops[v]; body=f"{v}[g] {o} {ex()};"
        if C([0,0,1]): body=f"if ({C(['e','d[g%4]','rst'])}) {body}"
        if "rst" in E: body=f"if (rst) {v}[g] {o} 4'(g); else {v}[g] {o} {ex()};"
        if w<.6: out.append(f"for (genvar g=0;g<{N};g++) begin: g{v} always @({E}) begin {body} end end")
        elif w<.8: out.append(f"for (genvar g=0;g<{N};g++) begin: g{v} logic [3:0] t; always @({E}) begin t = {ex()}; {v}[g] {o} t; end end")
        else: out.append(f"for (genvar g=0;g<{N};g++) {name}_c #(g) u{v}(.clk(clk),.d({ex()}),.e(e),.q({v}[g]));")
    for v in sc: out.append(f"always @({edge().replace(' or posedge rst','')}) {v} {ops[v]} {ex(False)};")
    r.shuffle(out); op=C(["=","<="]); body="\n  ".join(out)
    cat="{"+",".join(f"p[{i}],q[{i}],s[{i}]" for i in range(N))+",x,y}"
    return f"""//C clk=2 rst
module {name}_c #(parameter K=0)(input clk, e, input [3:0] d, output logic [3:0] q); always @(posedge clk) if (e) q {op} d + 4'(K); endmodule
module {name}(input clk, rst, e, input [1:0] a, input [3:0] d, output [{12*N+7}:0] o);
  {d('p')} {d('q')} {d('s')} logic [3:0] x, y;
  {body}
  assign o = {cat};
endmodule
"""
