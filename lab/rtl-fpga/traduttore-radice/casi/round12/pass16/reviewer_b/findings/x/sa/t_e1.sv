module t_e1(input clk, input [3:0] a, b, output reg [3:0] y); reg [3:0] t = 2; function [3:0] f(input [3:0] x); f = x + b; endfunction always @(posedge clk) y <= f(a); endmodule
