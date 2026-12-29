module sy(input [3:0] i, output [3:0] o); assign o = i; endmodule
module t(input clk, input [3:0] a, b, output [3:0] w);
function [3:0] f(input x); f = {3'b0,x} + a[1:0]; endfunction sy u(f(a[3]), w);
endmodule
