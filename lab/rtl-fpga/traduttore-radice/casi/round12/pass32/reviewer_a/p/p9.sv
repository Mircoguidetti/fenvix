// p9 guard: or
module t(input clk, input [6:0] i, input [99:0] f, input a, output q); assign q = (i < 100 || a) && f[i]; endmodule
