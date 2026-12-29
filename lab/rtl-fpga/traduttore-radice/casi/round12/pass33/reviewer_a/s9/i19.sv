module t(input clk, input [3:0] a, b, input s, output [3:0] y); tri [3:0] w; assign w = s ? a : 'z; assign w = !s ? b : 'z; assign y = w; endmodule
