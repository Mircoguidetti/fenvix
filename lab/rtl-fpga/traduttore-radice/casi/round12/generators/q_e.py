"""write ports made with a generate loop (all the processes at one place of the source), the same element at the same time; and lanes, resets, other writers"""
def make(name, r):
    C=r.choice; P=C([2,3,4,8]); D=C([4,8,8,16]); A={4:2,8:3,16:4}[D]; lane=C([0,0,1]); pk=C([0,0,0,1])
    dec=f"logic [{D-1}:0][7:0] m;" if pk else f"logic [7:0] m [{D}];"
    body={0:"m[a[g]] <= d[g];",1:"m[a[g]][4*(g%2)+:4] <= d[g][3:0];"}[lane]
    if C([0,0,1]) and not lane: body=C(["begin m[a[g]] <= d[g]; m[a[g]^1] <= m[a[g]]; end","m[a[g]] <= m[a[g]] + d[g];","if (d[g][0]) m[a[g]] <= d[g]; else m[g] <= 8'(g);"])
    rst=C([0,0,1]); 
    b=[f"for (genvar g=0;g<{P};g++) begin: w always @(posedge clk{' or posedge rst' if rst==1 and C([0,1]) else ''}) {'if (rst) m[g] <= 8\'(g); else ' if rst else ''}if (we[g]) {body} end"]
    if C([0,1]): b.append(f"always @(posedge clk) if (we[0]) m[a[{P-1}]] <= {C(['8\'h77','q','d[0]'])};")
    if C([0,1]): b.append(f"always @(posedge clk) if (e) m[{C(['0','a[0]','q[1:0]'])}] <= d[1];")
    r.shuffle(b); nl="\n  "
    rd=f"for (genvar g=0;g<2;g++) begin: rr always_ff @(posedge clk) rq[g] <= m[a[g]]; end"
    return f"""//C clk=2 rst
module {name}(input clk, rst, e, input [{P-1}:0] we, input [{P-1}:0][{A-1}:0] a, input [{P-1}:0][7:0] d, output logic [7:0] q, output logic [1:0][7:0] rq);
  {dec}
  {nl.join(b)}
  always @(posedge clk) q <= m[a[1]];
  {rd}
endmodule
"""
