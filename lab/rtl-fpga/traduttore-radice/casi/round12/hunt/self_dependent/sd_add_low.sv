module sd_add_low(input clk, input [3:0] a, b, output [11:0] y); wire [11:0] x; assign x[3:0] = a; assign x[7:4] = x[3:0] + b; assign x[11:8] = x[7:4] * x[3:0]; assign y = x; endmodule
