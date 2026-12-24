//C -
module c_divs(input signed [31:0] a, input signed [31:0] b, input signed [15:0] c, input signed [63:0] e, input signed [63:0] f, output signed [31:0] q, output signed [31:0] r, output signed [15:0] s, output signed [63:0] t, output signed [79:0] w, output [79:0] x);
 assign q = a / b; assign r = a % b; assign s = c / $signed(16'hffff); assign t = e / f; assign w = $signed({e, c}) / $signed({f[40:0], c}); assign x = {e, c} % {f[20:0], a}; endmodule
