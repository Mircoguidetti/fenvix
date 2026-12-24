module h15_eqwild_z(input clk, input [1:0] a, output reg [3:0] q); always @(posedge clk) q <= (a == 2'bz0) + (a != 2'bx1) + 1; endmodule
