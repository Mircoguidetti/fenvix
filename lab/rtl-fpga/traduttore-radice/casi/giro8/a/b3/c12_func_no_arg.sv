module c12_func_no_arg(input clk, input [3:0] a, input [3:0] b, output reg [3:0] q); function [3:0] f(input dummy); f = a ^ b; endfunction
reg [3:0] t; always @(*) t = f(0); always @(posedge clk) q <= t;
endmodule
