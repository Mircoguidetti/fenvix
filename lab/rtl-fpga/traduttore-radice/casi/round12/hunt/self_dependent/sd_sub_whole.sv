module sd_sub_whole(input clk, input [3:0] a, output [11:0] y); wire [11:0] x; assign x = {x[7:0], a} - 12'h010; assign y = x; endmodule
