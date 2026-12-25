module t_wm(input clk, input [7:0] a, output [31:0] y); wire signed [31:0] n = 0, m = 5; assign y = ~(m / n) ; endmodule
