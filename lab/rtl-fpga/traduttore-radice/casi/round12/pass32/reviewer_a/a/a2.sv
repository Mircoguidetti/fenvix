// a2 function in both
module t(input clk, input [3:0] a, input [3:0] b, output reg [3:0] o, q); function [3:0] f(input [3:0] v); f = v + 1; endfunction initial begin o = 7; q = f(2); end always @(a) o = f(a) ^ b; endmodule
