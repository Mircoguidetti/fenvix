//C clk=2
module v_sf1(input clk, input [7:0] d, output [7:0] y, output reg [7:0] q); function [7:0] f(input [7:0] x); reg [7:0] t; begin if (x[0]) t = x; f = t ^ 8'h0f; end endfunction assign y = f(d); always @(posedge clk) q <= f(d + 1); endmodule
