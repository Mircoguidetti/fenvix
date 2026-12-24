module w_1034(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg signed [96:0] q0, output reg [63:0] q1, output reg signed [96:0] q2, output reg signed [31:0] q3);
  always @(posedge clk) q0 <= (((a < g) - (c & i)) | ((7 ^ d) ? (i | c) : (!(i))));
  always @(posedge clk) q1 <= (~&(((i >>> {a,i}) - (h[29:22] / e))));
  always @(posedge clk) q2 <= (((f * h) / (i + c)) + ((!(-3)) % (7 == d)));
  always @(posedge clk) q3 <= ((($signed(h) >> 40) - (3'h6 ~^ d)) & ((h ^ c) + a));
endmodule
