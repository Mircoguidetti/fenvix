module sga(input clk, input [7:0] a, input [7:0] b, output reg [7:0] y, output reg [7:0] z); reg [7:0] d, e; always @(posedge clk) begin d <= a; e <= b; end
function [7:0] f(input [7:0] x); reg [7:0] t; begin if (x[0]) t = x; f = t ^ 8'h0f; end endfunction always @* begin y = f(d); z = f(e); end endmodule
