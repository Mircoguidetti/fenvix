module t_wp(input clk, input [7:0] a, output [7:0] y); wire [7:0] n = 0, m = 5; assign y = (m / n == 0) ? a : ~a; endmodule
