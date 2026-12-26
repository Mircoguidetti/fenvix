// t - clk=2
module t(input clk, input [1:0] op, input [7:0] a, b, output [7:0] y); function [7:0] f(input [1:0] o, input [7:0] a, b); reg [7:0] t; begin case(o) 0: t=a+b; 1: t=a-b; 2: t=a; 3: t=b; endcase f=t[7]?8'h7f:t; end endfunction assign y=f(op,a,b); endmodule
