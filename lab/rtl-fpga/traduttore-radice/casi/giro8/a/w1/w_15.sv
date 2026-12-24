module w_15(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg [63:0] q0, output reg [32:0] q1, output reg signed [63:0] q2, output reg [96:0] q3);
  always @(posedge clk) q0 <= (((b << f) + e) >>> 6);
  always @(posedge clk) q1 <= (((h[3:2] ^ e) + (a - i)) ? (!$unsigned(b)) : ((|(d[63:47])) ~^ {2{b}}));
  always @(posedge clk) q2 <= {d[9:2], f[70:3]};
  always @(posedge clk) q3 <= ((($signed(h) ? d : i) + (f ~^ $unsigned(e))) - 70'sh396933dd8baa003fff);
endmodule
