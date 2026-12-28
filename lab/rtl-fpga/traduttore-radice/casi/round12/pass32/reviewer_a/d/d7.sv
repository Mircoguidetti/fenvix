// d7 two copies, one with a 0
module s(input clk, input [3:0] a, output reg [3:0] q); always @(posedge clk) q <= a; endmodule
module m #(parameter V = 0) (input clk, input [3:0] a, output [3:0] q); logic [3:0] w = V; s u(.clk(clk), .a(a), .q(w)); assign q = w; endmodule
module t(input clk, input [3:0] a, output [3:0] y, z); m #(0) u(.clk(clk), .a(a), .q(y)); m #(3) v(.clk(clk), .a(a), .q(z)); endmodule
