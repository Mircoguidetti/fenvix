module sfa(input clk, input [7:0] d, output reg [7:0] y); function [7:0] f(input [7:0] x); reg [7:0] t; begin if (x[0]) t = x; f = t ^ 8'h0f; end endfunction always @* y = f(d); endmodule
