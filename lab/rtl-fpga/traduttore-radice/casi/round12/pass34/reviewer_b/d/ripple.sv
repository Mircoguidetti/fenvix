module tff(input c, r, output reg q); always @(negedge c or posedge r) if (r) q <= 0; else q <= ~q; endmodule
module t(input clk, r, input [2:0] d, output [3:0] q, output reg [2:0] x, output reg [5:0] tot); tff f0(clk,r,q[0]), f1(q[0],r,q[1]), f2(q[1],r,q[2]), f3(q[2],r,q[3]); always @(posedge q[2]) x <= d; always @(posedge clk) tot <= tot + q + x; endmodule
