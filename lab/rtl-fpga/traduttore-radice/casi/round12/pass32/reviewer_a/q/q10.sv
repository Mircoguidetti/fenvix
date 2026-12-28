// q10 power of two vector, wide index, wrong guard
module t(input clk, input [7:0] i, input [63:0] f, output q); assign q = i[5:0] != 0 && f[i]; endmodule
