module fa1(input clk, input a, input [2:0] i, input [7:0] d, input signed [7:0] e, output reg [15:0] q);
function [7:0] f(input [7:0] v, input [3:0] k); f = v[k - 1] + v[k]; endfunction always @(posedge clk) q <= f(d, i);
endmodule
