//C clk=2
module w_f2(input clk, input [3:0] d, input [3:0] e, output reg [3:0] z, output reg [3:0] y); function [3:0] f(input [3:0] x); if (x > 7) f = x - 1; endfunction always @(posedge clk) z <= f(d ^ 1); always @(posedge clk) y <= f(e); endmodule
