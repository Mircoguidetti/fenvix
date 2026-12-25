module t(input clk, f, input [2:0] p, input [7:0] a, d, output logic [7:0] o); function [7:0] g(input [7:0] x); g = x ^ d; endfunction assign o = g(a); endmodule
