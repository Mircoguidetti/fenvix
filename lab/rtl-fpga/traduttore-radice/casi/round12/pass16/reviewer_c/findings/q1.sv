module q1(input clk, input en, input signed [31:0] a, input signed [31:0] b, output logic signed [31:0] o, p);
 wire signed [31:0] m = 32'sh80000000; wire signed [31:0] n = -1; assign o = m / n;
endmodule
