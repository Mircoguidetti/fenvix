module sd_rep(input clk, input [1:0] a, output [15:0] y); wire [15:0] x; assign x = {{6{x[1:0]}}, x[1:0] ^ 2'b10, a}; assign y = x; endmodule
