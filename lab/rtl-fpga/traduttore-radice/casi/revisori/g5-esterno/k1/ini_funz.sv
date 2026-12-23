module q(input clk, input rst, input en, input a, input [2:0] i, input [3:0] d, output [3:0] y);
 reg [3:0] r;
 function [3:0] f(input [3:0] x); f = x*3; endfunction initial r = f(3); always @(posedge clk) if (en) r <= d;
 assign y = r;
endmodule
