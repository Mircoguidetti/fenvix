module mul_pow2(input clk, input signed [15:0] a, input [69:0] w, output signed [31:0] q, output [69:0] r, s, t);
  wire signed [31:0] eight = 32'sd8; wire [69:0] big = 70'h10_0000_0000_0000_0000;
  assign q = a * eight; assign r = w * big; assign s = w / big; assign t = w % big;
endmodule
