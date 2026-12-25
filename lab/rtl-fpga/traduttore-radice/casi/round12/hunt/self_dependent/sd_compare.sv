module sd_compare(input clk, input [3:0] a, b, output [7:0] y); wire [7:0] x; assign x = {x[5:4] < 2'd2, x[3:0] == b, x[4] ^ x[3], x[3:0] > b, a}; assign y = x; endmodule
