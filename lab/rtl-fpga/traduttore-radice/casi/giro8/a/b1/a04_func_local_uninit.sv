module a04_func_local_uninit(input clk, input s, input [7:0] d, input [7:0] e, output reg [7:0] q);
function [7:0] f(input s, input [7:0] x); reg [7:0] t; begin if (s) t = x; f = t; end endfunction
always @(posedge clk) q <= f(s, d) + e;
endmodule
