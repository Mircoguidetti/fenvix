module div_signed_edges(input clk, input signed [7:0] a, b, input signed [39:0] c, d, output signed [7:0] q, r, output signed [39:0] s, t);
  assign q = b == 0 ? 0 : a / b; assign r = b == 0 ? 0 : a % b; assign s = d == 0 ? 0 : c / d; assign t = d == 0 ? 0 : c % d;
endmodule
