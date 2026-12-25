module sd_shr(input clk, input [3:0] a, output [15:0] y); wire [15:0] x; assign x[15:12] = a; assign x[11:0] = 12'(x >> 4) + 12'h1; assign y = x; endmodule
