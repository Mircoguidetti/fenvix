// b12 overlap: assigns with a value inside a function static
module t(input clk, input [3:0] a, output [3:0] q); function [3:0] f(input [3:0] x); reg [3:0] k; begin k = x + 1; f = k; end endfunction assign q = f(a); endmodule
