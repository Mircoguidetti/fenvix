"""ripple counters, dividers and gated clocks made with a generate loop: every process at the same place of the source, some of them start others"""
def make(name, r):
    C=r.choice; N=C([2,3,4]); op=C(["=","<=","<="]); rst=C([0,1,1,2]); arr=C([0,1])
    q=lambda i: f"q[{i}]"
    dec=f"logic q [{N}];" if arr else f"logic [{N-1}:0] q;"
    inv=C(["","~"]); src=C(["clk","clk & en","~clk","clk2"])
    ck=f"wire [{N-1}:0] ck; assign ck[0] = {src}; for (genvar g=1;g<{N};g++) assign ck[g] = {inv}q[g-1]{C(['',' & e',' ^ s','',''])};"
    ed=C(["posedge","posedge","negedge"]); tog=C(["~q[g]","~q[g]","q[g] ^ d[g]","d[g]","q[(g+1)%%%d] ^ 1'b1"%N,"~q[g] & d[g]"])
    body={0:f"q[g] {op} {tog};",1:f"if (rst) q[g] {op} 0; else q[g] {op} {tog};",2:f"if (rst) q[g] {op} 0; else if (d[g]) q[g] {op} {tog};"}[rst]
    sens=f"{ed} ck[g]"+(" or posedge rst" if rst and C([1,1,0]) else "")
    b=[f"for (genvar g=0;g<{N};g++) begin: r always @({sens}) begin {body} end end",
       f"for (genvar g=0;g<{N};g++) begin: f always @(posedge {C(['ck[g]','clk','q[g]'])}) h[g] {C(['<=','<=','='])} {C(['d','h[g]+1','h[(g+1)%%%d]^d'%N,'{h[g][2:0],q[g]}'])}; end",
       f"always @({C(['posedge clk','negedge clk','posedge clk2'])}) z <= {{z[2:0],{q(N-1)}}} ^ {C(['h[0]','d','h[%d]'%(N-1)])};","always_latch if (!clk) en = e;"]
    r.shuffle(b); b="\n  ".join(b)
    cat=",".join(f"q[{i}],h[{i}]" for i in range(N))
    return f"""//C clk=2,clk2={C(['2','4','6@1'])} rst
module {name}(input clk, clk2, rst, e, s, input [3:0] d, output [{5*N+3}:0] o);
  {dec} logic [3:0] h [{N}]; logic [3:0] z; logic en;
  {ck}
  {b}
  assign o = {{{cat},z}};
endmodule
"""
