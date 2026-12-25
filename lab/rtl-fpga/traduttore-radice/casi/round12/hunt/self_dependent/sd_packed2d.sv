module sd_packed2d(input clk, input [7:0] a, output [31:0] y); wire [3:0][7:0] x; assign x = {x[2] + 8'd1, x[1] ^ x[0], x[0] >> 1, a}; assign y = x; endmodule
