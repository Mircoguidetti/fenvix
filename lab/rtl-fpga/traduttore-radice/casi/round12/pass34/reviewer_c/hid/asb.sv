module t(input clk, input [3:0] a, b, output [3:0] w);
function [3:0] f(input x); f = {3'b0,x} + a[1:0]; endfunction assign w = f(a[3]);
endmodule
