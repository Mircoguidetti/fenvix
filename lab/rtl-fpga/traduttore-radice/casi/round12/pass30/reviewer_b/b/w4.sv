// t - clk=2
module t(input clk, input [1:0] c, input [3:0][11:0] m, output [1:0] k); assign k=m[c][11:10]; endmodule
