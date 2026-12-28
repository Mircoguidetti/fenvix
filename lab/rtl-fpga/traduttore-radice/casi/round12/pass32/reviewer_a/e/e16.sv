// e16 5 elements with a cond unrelated
module t(input clk, input [2:0] i, input a, input [7:0] f [0:4], output [7:0] y); assign y = a ? f[i] : 8'd3; endmodule
