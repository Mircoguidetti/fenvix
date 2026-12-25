module t_wj(input clk, input [7:0] a, output [31:0] y); logic [31:0] n = 0; always_ff @(posedge clk) n <= n; assign y = 32'd100 / n + 3; endmodule
