// t - clk=2
module t(input clk, input [1:0] r, input [1:0] c, input [3:0][3:0][7:0] m, output [3:0] k); assign k=m[r][c][7:4]; endmodule
