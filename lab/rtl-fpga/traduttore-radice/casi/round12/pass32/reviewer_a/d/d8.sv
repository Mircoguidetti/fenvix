// d8 a parameter as value
module s(input clk, input [3:0] a, output reg [3:0] q); always @(posedge clk) q <= a; endmodule
module t #(parameter V = 5) (input clk, input [3:0] a, output [3:0] y); logic [3:0] w = V; s u(.clk(clk), .a(a), .q(w)); assign y = w; endmodule
