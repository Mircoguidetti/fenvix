// d15 a part by an initial
module s(input clk, input [3:0] a, output reg [3:0] q); always @(posedge clk) q <= a; endmodule
module t(input clk, input [3:0] a, output [3:0] y); logic [3:0] w; initial w[2] = 1'b1; s u(.clk(clk), .a(a), .q(w)); assign y = w; endmodule
