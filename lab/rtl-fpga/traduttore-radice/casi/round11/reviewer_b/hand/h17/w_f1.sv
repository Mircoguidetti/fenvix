//C clk=2
module w_f1(input clk, input [3:0] d, output reg [3:0] z); function [3:0] f(input [3:0] x); if (x > 7) f = x - 1; endfunction always @(posedge clk) z <= f(d ^ 1); endmodule
