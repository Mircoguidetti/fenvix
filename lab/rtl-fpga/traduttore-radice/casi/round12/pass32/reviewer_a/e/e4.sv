// e4 bitwise or
module t(input clk, input [2:0] i, input [5:0] f, output y); assign y = (i >= 6) | f[i]; endmodule
