module div_signed_wide(input clk, input signed [69:0] a, input signed [9:0] b, input k, output signed [69:0] q, r);
  wire signed [69:0] m = k ? {1'b1, 69'b0} : a; wire signed [69:0] n = b == 0 ? 70'sd1 : (k ? -70'sd1 : 70'(b));
  assign q = m / n; assign r = m % n;
endmodule
