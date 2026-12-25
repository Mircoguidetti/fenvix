module st_fn_comb(input clk, input [7:0] a, b, output logic [7:0] y); function [7:0] f(input [7:0] x); f = x ^ b; endfunction always_comb y = f(a); endmodule
