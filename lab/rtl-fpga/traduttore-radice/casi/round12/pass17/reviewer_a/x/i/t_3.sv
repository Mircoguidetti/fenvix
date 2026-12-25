module t_3(input clk, input signed [3:0] a, input [3:0] m [2], output o, p); assign o = a inside {m}; assign p = a inside {m, 4'd3, [4'd8:4'd10]}; endmodule
