// p7 guard truncated
module t(input clk, input [7:0] i, input [99:0] f, output q); assign q = i[6:0] < 100 && f[i]; endmodule
