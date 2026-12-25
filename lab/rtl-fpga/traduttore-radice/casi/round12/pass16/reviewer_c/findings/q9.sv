module q9(input clk, input en, input signed [31:0] a, input signed [31:0] b, output logic signed [31:0] o, p);
 wire signed [63:0] n = -1; wire signed [63:0] m = 64'sh8000000000000000; wire signed [63:0] r = m / n; assign o = r[63:32];
endmodule
