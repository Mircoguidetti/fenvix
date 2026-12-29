module t(input clk, input signed a, b, input [2:0] n, output signed [3:0] y, z, output signed [7:0] w); assign y = a * b; assign z = a + b; assign w = a << n; endmodule
