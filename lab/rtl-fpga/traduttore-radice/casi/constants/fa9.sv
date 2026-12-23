module fa9(input clk, input a, input [2:0] i, input [7:0] d, input signed [7:0] e, output reg [15:0] q);
function [15:0] f(input [2:0] k, input [7:0] v); f = v[{k, 1'b0}] + v[k ? k - 1 : k]; endfunction assign w = f(i, d); wire [15:0] w; always @(posedge clk) q <= w;
endmodule
