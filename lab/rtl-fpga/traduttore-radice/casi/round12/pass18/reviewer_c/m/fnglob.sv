module t(input clk, input [3:0] a, b, output [3:0] y, output reg [3:0] z); function [3:0] f(input [3:0] k); f = k + b; endfunction assign y = f(a); always @(a) z = f(a); endmodule
