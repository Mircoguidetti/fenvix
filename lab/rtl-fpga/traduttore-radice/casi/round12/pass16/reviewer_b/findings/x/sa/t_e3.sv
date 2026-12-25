module t_e3(input [3:0] a, b, output [3:0] y); wire [3:0] k = b; function [3:0] f(input [3:0] x); f = x + k; endfunction assign y = f(a) + k; endmodule
