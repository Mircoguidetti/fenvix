module a06_func_ret_static_twice(input clk, input s, input r, input [7:0] d, input [7:0] e, output reg [7:0] q);
function [7:0] f(input s, input [7:0] x); if (s) f = x; endfunction
always @(posedge clk) q <= f(s, d) + f(r, e);
endmodule
