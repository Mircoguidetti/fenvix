module sd_add_whole(input clk, input [3:0] a, output [11:0] y); wire [11:0] x; assign x = {x[7:0], 4'b0} + {8'b0, a}; assign y = x; endmodule
