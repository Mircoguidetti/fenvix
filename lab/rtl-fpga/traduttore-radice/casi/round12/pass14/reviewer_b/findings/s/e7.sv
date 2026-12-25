module t_e7(input clk, input [7:0] a, b, output reg [7:0] y, output [7:0] w); //CLK clk=2
reg [7:0] m; always @(posedge clk) m <= b; function [7:0] f(input [7:0] x); f = x + m; endfunction assign w = f(a) | f(8'd1); always @(posedge clk) y <= w; endmodule
