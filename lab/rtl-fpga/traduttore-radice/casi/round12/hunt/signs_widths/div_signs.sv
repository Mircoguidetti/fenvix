module div_signs(input clk, input signed [7:0] a, b, input [7:0] c, input signed [39:0] d, e, input signed [79:0] f, g, output signed [7:0] q1, r1, output [7:0] q2, output signed [15:0] q3, r3, output signed [39:0] q4, r4, output signed [79:0] q5, r5);
  assign q1 = b == 0 ? 0 : a / b; assign r1 = b == 0 ? 0 : a % b;
  assign q2 = c == 0 ? 0 : a / c;
  assign q3 = b == 0 ? 0 : a / b; assign r3 = b == 0 ? 0 : a % b;
  assign q4 = e == 0 ? 0 : d / e; assign r4 = e == 0 ? 0 : d % e;
  assign q5 = g == 0 ? 0 : f / g; assign r5 = g == 0 ? 0 : f % g;
endmodule
