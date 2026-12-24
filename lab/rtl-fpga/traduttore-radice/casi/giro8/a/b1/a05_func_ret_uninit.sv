module a05_func_ret_uninit(input clk, input s, input [7:0] d, input [7:0] e, output reg [7:0] q);
function [7:0] f(input s, input [7:0] x); if (s) f = x; endfunction
always @(posedge clk) q <= f(s, d) + e;
endmodule
