module t_wi(input clk, input [7:0] a, output [31:0] y); logic [31:0] n; initial n = 0; assign y = 32'd100 / n + 3; endmodule
