module t_4(input clk, input signed [3:0] a, input signed [7:0] m [2], output o); assign o = a inside {m}; endmodule
