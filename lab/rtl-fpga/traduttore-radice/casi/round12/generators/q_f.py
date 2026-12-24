"""two or three processes that call the same task (their statements are at the same place of the source), on edges of clocks that are not all the same; and readers of what the task writes"""
def make(name, r):
    C=r.choice; E=lambda: C(["posedge clk","posedge clk","posedge dv","posedge clk2","negedge clk"])
    s=lambda: C(["d","x","y","n","p[0]","p[1]","m","~d"]); op=C(["=","=","<="]); op2=C(["=","<="])
    ex=lambda: C([lambda:s(),lambda:f"({s()} ^ {s()})",lambda:f"({s()} + {s()})"])()
    k=C([2,2,3]); same=C([0,0,1])
    b=[f"always @({E()}) {'if (e) ' if C([0,1]) else ''}put({i if not same or i<1 else C([0,1])}, {ex()});" for i in range(k)]
    b+= [f"always @({E()}) x {op2} {ex()};",f"always @({E()}) y {C(['=','<='])} {ex()};",f"always @({E()}) n <= {ex()};",f"assign m = {C(['p[0]','p[1]','x'])} + 4'd1;"]
    r.shuffle(b); b="\n  ".join(b)
    return f"""//C clk={C(['2','4'])},clk2={C(['2','4','6@1'])}
module {name}(input clk, clk2, e, input [3:0] d, output [23:0] o);
  logic [3:0] p [3]; logic [3:0] x, y, n; wire [3:0] m; logic dv=0; always @(posedge clk) dv <= ~dv;
  task automatic put(input logic [1:0] i, input logic [3:0] v); p[i] {op} v; endtask
  {b}
  assign o = {{p[0],p[1],p[2],x,y,n}};
endmodule
"""
