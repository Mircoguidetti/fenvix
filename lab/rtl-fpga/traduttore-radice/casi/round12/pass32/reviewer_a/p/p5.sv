// p5 guard signed
module t(input clk, input signed [7:0] i, input [99:0] f, output q); assign q = i < 100 && f[i]; endmodule
