"""generate loops whose processes start on different edges (posedge ck[g], one bit of a vector of clocks) and write one array with =; readers elsewhere, that also write something the loop reads, so that the order is forced"""
def make(name, r):
    C=r.choice; N=C([2,2,3]); cks=[C(["clk","~clk","clk2","clk","dv"]) for _ in range(N)]
    E=lambda: C(["posedge clk","posedge clk","negedge clk","posedge clk2","posedge dv"])
    s=lambda: C(["d","x","y","z","w","p[0]","p[1]",f"p[{N-1}]","n"]); ex=lambda: C([lambda:s(),lambda:f"({s()} ^ {s()})",lambda:f"({s()} + {s()})",lambda:f"(e ? {s()} : {s()})"])()
    gx=lambda: C([lambda:f"d + 4'(g)",lambda:f"{s()} ^ 4'(g)",lambda:f"p[g] + {C(['d','x','1'])}",lambda:f"(e ? {s()} : p[g])"])()
    isu=C([1,1,0]); dec=f"logic [3:0] p [{N}];" if isu else f"logic [{N-1}:0][3:0] p;"
    b=[f"for (genvar g=0;g<{N};g++) begin: gp always @(posedge ck[g]) p[g] {C(['=','=','=','<='])} {gx()}; end",
       f"always @({E()}) x {C(['=','<='])} {ex()};",f"always @({E()}) y {C(['=','<='])} {ex()};",f"assign z = {C(['p[0]','p[1]','x','p[0]^p[1]'])} + {C(['1','x'])};",f"assign w = {C(['p[1]','x','y'])};",f"always @({E()}) n <= {ex()};"]
    r.shuffle(b); b="\n  ".join(b)
    return f"""//C clk={C(['2','4'])},clk2={C(['2','4','6@1'])}
module {name}(input clk, clk2, e, input [3:0] d, output [{4*N+11}:0] o);
  {dec} logic [3:0] x, y, z, w, n; logic dv=0; always @(posedge clk) dv {C(['<=','<=','='])} ~dv; wire [{N-1}:0] ck = {{{','.join(cks[::-1])}}};
  {b}
  assign o = {{{','.join(f'p[{i}]' for i in range(N))},x,y,n}};
endmodule
"""
