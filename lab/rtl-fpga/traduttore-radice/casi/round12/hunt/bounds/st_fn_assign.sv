module st_fn_assign(input clk, input [7:0] a, b, output [7:0] y); function [7:0] f(input [7:0] x); f = x ^ b; endfunction assign y = f(a); endmodule
