module hi(input clk, input signed [7:0] a, output y, z, u); assign y = a inside {16'd240, 3}; assign z = (a == 16'd240) || (a == 3); assign u = a inside {16'd240}; endmodule
