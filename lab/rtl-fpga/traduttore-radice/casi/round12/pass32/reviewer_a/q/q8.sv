// q8 function, direct
module t(input clk, input [6:0] i, input [99:0] f, output q); assign q = i < 100 ? f[7'(i + 7'd1)] : 1'b0; endmodule
