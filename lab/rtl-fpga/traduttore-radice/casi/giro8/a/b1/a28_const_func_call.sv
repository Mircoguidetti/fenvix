module a28_const_func_call(input clk, input [7:0] d, output reg [7:0] q);
function [7:0] f(input [7:0] x); reg [7:0] t; integer i; begin for (i = 0; i < 3; i = i + 1) t = t + x; f = t; end endfunction
always @(posedge clk) q <= d + f(8'd3);
endmodule
