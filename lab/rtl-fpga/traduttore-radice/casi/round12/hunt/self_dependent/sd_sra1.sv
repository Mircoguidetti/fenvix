module sd_sra1(input clk, input signed a, output signed [15:0] y); wire signed [15:0] x; assign x[15] = a; assign x[14:0] = 15'(x >>> 1); assign y = x; endmodule
