module div_pow2_signed(input clk, input signed [15:0] a, output signed [15:0] q, r, output [15:0] s, t);
  wire signed [15:0] eight = 16'sd8; wire [15:0] u = a; wire [15:0] v = 16'd16;
  assign q = a / eight; assign r = a % eight; assign s = u / v; assign t = u % v;
endmodule
