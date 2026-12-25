module t_wg(input clk, input [7:0] a, output [7:0] y, z); wire signed [7:0] s = -128; assign y = -s; assign z = s / 8'sd1 - (s * s >> 7); endmodule
