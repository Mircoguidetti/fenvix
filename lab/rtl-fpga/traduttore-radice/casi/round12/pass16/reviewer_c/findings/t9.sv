module t9(input clk, input en, input signed [31:0] a, input signed [31:0] b, output logic signed [31:0] o, p);
 wire signed [31:0] w = a ^ b;
 wire bypass = 1; assign o = bypass ? w : w / b;
endmodule
