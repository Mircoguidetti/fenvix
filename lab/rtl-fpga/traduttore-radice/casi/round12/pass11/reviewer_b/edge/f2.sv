// top=t clocks=clk=2
module fa(input a,b,ci, output s,co); assign {co,s}=a+b+ci; endmodule
module ff #(parameter W=1, RV=0)(input c, r, input [W-1:0] d, output reg [W-1:0] q); always @(posedge c or negedge r) if (!r) q<=RV; else q<=d; endmodule
module t(input clk, r, input [7:0] a,b, input ci, output [7:0] s, output co, output [7:0] q, output [15:0] w); wire [8:0] c; assign c[0]=ci; fa u[7:0](.a(a),.b(b),.ci(c[7:0]),.s(s),.co(c[8:1])); assign co=c[8]; ff #(.RV(1)) v[7:0](.c(clk),.r(r),.d(s^{q[6:0],q[7]}),.q(q)); ff #(8,8'h3c) z[1:0](clk,r,{w[7:0],s},w); endmodule
