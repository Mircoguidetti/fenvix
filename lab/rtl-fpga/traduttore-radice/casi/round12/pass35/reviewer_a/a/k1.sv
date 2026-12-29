module c #(parameter K=1)(input clk, input [8:1] d, input [3:0] s, output reg q); always @(posedge clk) q<=d[s+K]; endmodule
module t(input clk, input [8:1] d, input [3:0] s, output [1:0] q); c #(1) u(clk,d,s,q[0]); c #(3) v(clk,d,s,q[1]); endmodule
