module d09_fn_modifies_input(input clk, input [7:0] a, output reg [7:0] q); function [7:0] f(input [7:0] x); begin x = x ^ 8'h5; f = x + 1; x = f; end endfunction always @(posedge clk) q <= f(a) - a;
endmodule
