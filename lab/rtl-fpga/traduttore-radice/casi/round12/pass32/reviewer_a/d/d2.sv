// d2 reg
module s(input clk, input [3:0] a, output reg [3:0] q); always @(posedge clk) q <= a; endmodule
module t(input clk, input [3:0] a, output [3:0] y, output reg z); reg [3:0] w; initial begin z = 1; w = 4'd2; end s u(.clk(clk), .a(a), .q(w)); assign y = w; endmodule
