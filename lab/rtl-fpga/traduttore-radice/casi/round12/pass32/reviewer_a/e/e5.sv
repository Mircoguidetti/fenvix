// e5 wide with &
module t(input clk, input [7:0] i, input [99:0] f, output y); assign y = (i < 100) & f[i]; endmodule
