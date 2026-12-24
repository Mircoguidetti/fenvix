module c11_func_global_read(input clk, input [3:0] a, input [3:0] b, output reg [3:0] q); function [3:0] f(input [3:0] x); f = x ^ b; endfunction
reg [3:0] t; always @(*) t = f(a); wire [3:0] u = f(4'd3); always @(posedge clk) q <= t + u;
endmodule
