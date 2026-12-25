module sd_signed_mix(input clk, input signed [3:0] a, output [15:0] y); wire signed [15:0] x; assign x = {(8'(x[7:4]) >>> 2) + 8'sd1, x[3:0] <<< 1, a}; assign y = x; endmodule
