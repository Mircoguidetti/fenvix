module sd_wide_cond(input clk, input [2:0] s, input [79:0] a, output [79:0] y); wire [79:0] x; assign x = a ^ {x[78:0] & {79{s[0]}}, s[1]} ^ {1'b0, 79'b0}; assign y = x; endmodule
