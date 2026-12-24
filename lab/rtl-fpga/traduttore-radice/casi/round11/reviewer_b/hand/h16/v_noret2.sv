//C clk=2
module v_noret2(input clk, input [3:0] d, output [3:0] y, output reg [3:0] z); function [3:0] f(input [3:0] x); if (x > 7) f = x - 1; endfunction assign y = f(d); always @(posedge clk) z <= f(d ^ 1); endmodule
