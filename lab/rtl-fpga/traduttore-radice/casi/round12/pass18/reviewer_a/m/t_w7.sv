module t_w7(input clk, input [7:0] a, output [63:0] y, z); wire signed [63:0] b = 64'sh8000000000000000, c = -1; assign y = b % c; assign z = $signed(b) / c; endmodule
