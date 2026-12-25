module t_wk(input clk, input [7:0] a, output [31:0] y); function [31:0] f(input [31:0] x, d); f = x / d + 3; endfunction assign y = f(100, 0) + f(a, 0); endmodule
