module sd_two_vectors(input clk, input [3:0] a, output [15:0] y); wire [7:0] p, q; assign p = {q[3:0] + 4'd1, a}; assign q = {p[7:4] ^ 4'h9, p[3:0] - 4'd2}; assign y = {p, q}; endmodule
