module t(input clk, input [3:0] a, b, c, input i, output [3:0] y); wire [7:0] n={a,c}; function [3:0] f(input [3:0] x); f = x ^ n[7:4]; endfunction assign y=f(n[3:0]); endmodule
