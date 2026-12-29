module t(input clk, input signed [7:0] a, b, output signed [7:0] y, z, output [7:0] w); assign y = a % 8'sd7; assign z = -a / 4; assign w = a / 8'd5; endmodule
