module t(input clk, input signed [2:0] n, input [1:0] r, input [15:0] v, output y); wire [-1:2][3:0] w; assign w = v; assign y = w[n][r]; endmodule
