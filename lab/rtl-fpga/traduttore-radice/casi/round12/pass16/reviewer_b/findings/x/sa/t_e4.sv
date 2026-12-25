module t_e4(input clk, input [3:0] a, b, output reg [3:0] y); function [3:0] f(input [3:0] x); f = x + b; endfunction wire g = f(a) > 7; always @(posedge g) y <= y + 1; endmodule
