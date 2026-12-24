module w_8(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg [0:0] q0, output reg signed [64:0] q1, output reg [64:0] q2, output reg [96:0] q3);
  always @(posedge clk) q0 <= b;
  always @(posedge clk) q1 <= $unsigned(d);
  always @(posedge clk) q2 <= ((b & (i[3:2] | 7)) == ((70'shbe7254acdde569bc5 && f) >> f));
  always @(posedge clk) q3 <= (((f[81:45] ^ a) % (f >= c)) / ((e ^ f) - (a ? 1 : f)));
endmodule
