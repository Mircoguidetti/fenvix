module dv2(input clk, input a, input [2:0] i, input [7:0] d, input signed [7:0] e, output reg [15:0] q);
function [7:0] f(input [7:0] x); f = x / (x | 8'd0); endfunction always @(posedge clk) q <= f(d) + f(e) + f(i);
endmodule
