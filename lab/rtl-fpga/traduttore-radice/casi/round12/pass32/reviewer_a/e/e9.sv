// e9 cond with nested cond
module t(input clk, input [7:0] i, input [99:0] f, input a, output y); assign y = (a ? (i < 100) : 1'b1) & f[i]; endmodule
