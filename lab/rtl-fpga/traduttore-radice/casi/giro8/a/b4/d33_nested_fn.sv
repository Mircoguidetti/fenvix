module d33_nested_fn(input clk, input [7:0] a, output reg [7:0] q); function [3:0] g(input [3:0] x); g = {x[0], x[3:1]}; endfunction function [7:0] f(input [7:0] x); f = {g(x[3:0]), g(g(x[7:4]))}; endfunction always @(posedge clk) q <= f(f(a) + 1);
endmodule
