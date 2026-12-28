// q4 guard good on the whole
module t(input clk, input [7:0] i, input [99:0] f, output q); assign q = i < 100 ? f[i] : 1'b0; endmodule
