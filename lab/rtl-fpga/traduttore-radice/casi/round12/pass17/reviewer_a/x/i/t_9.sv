module t_9(input clk, input [3:0] a, input [3:0] m [2][2], input b, output o); assign o = a inside {m[b]}; endmodule
