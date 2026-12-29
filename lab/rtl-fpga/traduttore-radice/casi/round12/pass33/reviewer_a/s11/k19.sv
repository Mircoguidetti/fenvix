module t(input clk, input signed [3:0] a, b, output signed [7:0] y, output [7:0] z); assign y = a ** b; assign z = 2 ** b; endmodule
