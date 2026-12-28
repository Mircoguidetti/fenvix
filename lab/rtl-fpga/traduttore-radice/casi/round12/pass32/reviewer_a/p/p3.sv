// p3 guard on a different index
module t(input clk, input [6:0] i, j, input [99:0] f, output q); assign q = i < 100 && f[j]; endmodule
