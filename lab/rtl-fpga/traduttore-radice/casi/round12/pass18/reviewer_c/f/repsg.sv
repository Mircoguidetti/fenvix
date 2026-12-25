module t(input clk, input signed [3:0] a, output [15:0] x, y, z); assign x = {2{a}}; assign y = {a}; assign z = {{4{a[3]}}, a} + a; endmodule
