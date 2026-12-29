module t(input clk, input signed [3:0] n, input [1:0] r, input [31:0] v, output y); wire [1:2][7:-8] w; assign w = v; assign y = w[r][n]; endmodule
