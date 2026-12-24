module uc3(input clk, input a, input [7:0] d, input signed [7:0] e, output reg [15:0] q);
function [15:0] f(input [7:0] x); reg [(('1 > 3) ? 7 : 3):0] t; begin t = x; f = t + 1; end endfunction always @(posedge clk) q <= f(d);
endmodule
