// q1 unguarded, wider index
module t(input clk, input [7:0] i, input [99:0] f, output q); assign q = f[i]; endmodule
