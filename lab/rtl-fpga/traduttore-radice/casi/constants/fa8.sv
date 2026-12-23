module fa8(input clk, input a, input [2:0] i, input [7:0] d, input signed [7:0] e, output reg [15:0] q);
function [15:0] f(input int k, input byte v); f = v[k] + (v >> k) + v[k % 5]; endfunction always @(posedge clk) q <= f(e, d);
endmodule
