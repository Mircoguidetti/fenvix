module fa4(input clk, input a, input [2:0] i, input [7:0] d, input signed [7:0] e, output reg [15:0] q);
function [7:0] f(input [2:0] k, input [7:0] v); begin k = k + 1; f = v[k]; k = k * 2; f = f + v[k]; end endfunction always @(posedge clk) q <= f(i, d);
endmodule
