module fa6(input clk, input a, input [2:0] i, input [7:0] d, input signed [7:0] e, output reg [15:0] q);
function [7:0] f(input [7:0] d, input [2:0] i); f = d[i] + d[i >> 1]; endfunction always @(posedge clk) q <= f(e, d[7:5]);
endmodule
