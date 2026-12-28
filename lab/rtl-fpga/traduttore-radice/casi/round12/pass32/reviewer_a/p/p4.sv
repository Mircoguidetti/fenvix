// p4 guard with an off by one
module t(input clk, input [6:0] i, input [99:0] f, output q); assign q = i <= 100 && f[i]; endmodule
