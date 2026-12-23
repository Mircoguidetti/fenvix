module fa3(input clk, input a, input [2:0] i, input [7:0] d, input signed [7:0] e, output reg [15:0] q);
function [7:0] f(input [2:0] k, input [2:0] j, input [0:7] v); f = {v[j], v[k], v[k +: 3], v[j -: 2]}; endfunction always @(posedge clk) q <= f(d, i, e);
endmodule
