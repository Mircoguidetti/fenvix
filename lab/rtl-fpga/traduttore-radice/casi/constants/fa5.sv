module fa5(input clk, input a, input [2:0] i, input [7:0] d, input signed [7:0] e, output reg [15:0] q);
function [7:0] g(input [3:0] k, input [7:0] v); g = v[k]; endfunction function [7:0] f(input [2:0] k, input [7:0] v); f = g(k + 2, v) ^ v[k]; endfunction always @(posedge clk) q <= f(i, d);
endmodule
