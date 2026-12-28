// e17 5 elements with a cond related
module t(input clk, input [2:0] i, input a, input [7:0] f [0:4], output [7:0] y); assign y = i < 5 ? f[i] : 8'd3; endmodule
