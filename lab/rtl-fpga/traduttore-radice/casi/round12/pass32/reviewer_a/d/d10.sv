// d10 function value
module s(input clk, input [3:0] a, output reg [3:0] q); always @(posedge clk) q <= a; endmodule
module t(input clk, input [3:0] a, output [3:0] y); function [3:0] f(input [3:0] x); f = x * 3; endfunction logic [3:0] w = f(3); s u(.clk(clk), .a(a), .q(w)); assign y = w; endmodule
