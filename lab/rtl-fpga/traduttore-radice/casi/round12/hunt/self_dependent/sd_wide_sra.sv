module sd_wide_sra(input clk, input signed [7:0] a, output signed [79:0] y); wire signed [79:0] x; assign x[79:72] = a; assign x[71:0] = 72'(x >>> 8); assign y = x; endmodule
