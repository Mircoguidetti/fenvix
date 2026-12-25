module t(input clk, input [7:0] d, output logic [7:0] q); function [7:0] f(input [7:0] x); static int c = 0; c = c + 1; f = x + c[7:0]; endfunction always_ff @(posedge clk) q <= f(d); endmodule
