module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
function [3:0] f(input x); f = b + x; endfunction assign w = f(en);
endmodule
