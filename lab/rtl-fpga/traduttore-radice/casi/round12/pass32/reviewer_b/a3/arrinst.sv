module dff1(input c,d,output reg q=0); always @(posedge c) q<=d; endmodule
module arrinst(input clk, input [3:0] d, input s, output [3:0] q, output [1:0] r); dff1 u[3:0](.c(clk),.d(d),.q(q)); dff1 v[1:0](clk,{s,r[1]},r); endmodule
