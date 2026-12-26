// t - clk=2
module t(input clk, input [3:0] i, input [3:0][7:0] m, output y); assign y=m[2][i]; endmodule
