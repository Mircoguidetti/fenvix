module t_wh(input clk, input [7:0] a, output [31:0] y, z, w); wire [15:0] n = 0; assign y = a / n; assign z = (a % n) + 1; assign w = 16'd7 / n | 16'd4; endmodule
