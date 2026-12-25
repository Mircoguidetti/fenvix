module t(input clk, input [2:0] s, input x, output signed [31:0] q, r, output signed [63:0] q6, r6, output signed [7:0] q8);
  logic signed [31:0] a, b; logic signed [63:0] c, d; logic signed [7:0] e, f;
  always_comb begin a = {s[0], 31'(s[2:1])}; b = {32{x}}; c = {s[0], 63'(s[2:1])}; d = {64{x}}; e = {s[0], 7'(s[2:1])}; f = {8{x}}; if (!x) begin b = 3; d = 5; f = 2; end end
  assign q = a / b; assign r = a % b; assign q6 = c / d; assign r6 = c % d; assign q8 = e / f;
endmodule
