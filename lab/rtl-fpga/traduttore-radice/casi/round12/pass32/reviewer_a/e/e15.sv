// e15 array [1:3]
module t(input clk, input [1:0] i, input [7:0] f [1:3], output [7:0] y); assign y = f[i]; endmodule
