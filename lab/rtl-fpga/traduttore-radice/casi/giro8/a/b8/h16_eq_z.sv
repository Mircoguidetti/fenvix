module h16_eq_z(input clk, input [1:0] a, output reg q); always @(posedge clk) q <= (a == 2'bzz); endmodule
