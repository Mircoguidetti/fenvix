module sd_sra(input clk, input signed [3:0] a, output signed [15:0] y); wire signed [15:0] x; assign x[15:12] = a; assign x[11:0] = 12'(x >>> 4); assign y = x; endmodule
