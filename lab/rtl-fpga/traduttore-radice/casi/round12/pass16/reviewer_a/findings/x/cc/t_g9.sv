module t_g9(input clk, input [7:0] a, output reg [7:0] o); function [7:0] f(input [7:0] x); reg [7:0] c; begin if (x[0]) c = x; f = c; end endfunction always @(posedge clk) o <= f(a); endmodule
