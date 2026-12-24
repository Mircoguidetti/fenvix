module v_fnstatic(input clk, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, input [15:0] g, output reg [31:0] q, output reg [31:0] p);
function [7:0] f(input [7:0] x, input s); reg [7:0] t; begin if (s) t = x; f = t; end endfunction
always @(posedge clk) begin q <= f(d, a); p <= f(g[7:0], b); end
endmodule
