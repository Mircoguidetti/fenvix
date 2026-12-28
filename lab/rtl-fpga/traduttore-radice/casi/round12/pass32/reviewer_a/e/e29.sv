// e29 wide one bit condition from a mask
module t(input clk, input [6:0] i, input [99:0] f, input a, output y); assign y = ~(i[6] & i[5]) & f[i]; endmodule
