module qa(input clk, input en, input signed [31:0] a, input signed [31:0] b, output logic signed [31:0] o, p);
 wire signed [31:0] n = -1; wire signed [31:0] m = 32'sh80000000; assign o = m % n; assign p = (m / n) >>> 4;
endmodule
