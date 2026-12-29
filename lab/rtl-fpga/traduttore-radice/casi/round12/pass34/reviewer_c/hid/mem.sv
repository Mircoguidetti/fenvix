module t(input clk, input [3:0] a, b, output [3:0] w);
reg [3:0] m [0:3]; always @(posedge clk) m[b[1:0]] <= a; function [3:0] f(input x); f = {3'b0,x} + m[1]; endfunction assign w = f(m[0][0]);
endmodule
