module sd_shl(input clk, input [3:0] a, output [15:0] y); wire [15:0] x; assign x[3:0] = a; assign x[15:4] = 12'(x) ^ 12'h111; assign y = x; endmodule
