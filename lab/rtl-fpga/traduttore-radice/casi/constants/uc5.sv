module uc5(input clk, input a, input [7:0] d, input signed [7:0] e, output reg [15:0] q);
function [15:0] f(input [('1 == 8'hff ? 7 : 3):0] x); f = ~x; endfunction always @(posedge clk) q <= f(d);
endmodule
