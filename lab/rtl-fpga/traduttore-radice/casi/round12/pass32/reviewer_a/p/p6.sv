// p6 guard signed ok
module t(input clk, input signed [7:0] i, input [99:0] f, output q); assign q = i >= 0 && i < 100 && f[i]; endmodule
