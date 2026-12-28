// e8 xor inside
module t(input clk, input [7:0] i, input [99:0] f, input a, output y); assign y = (i < 100) & (a ^ f[i]); endmodule
