module sd_mul_whole(input clk, input [3:0] a, output [11:0] y); wire [11:0] x; assign x = {x[7:0], a} * 12'd3; assign y = x; endmodule
