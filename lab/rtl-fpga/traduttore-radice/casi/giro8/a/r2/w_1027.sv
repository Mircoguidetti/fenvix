module w_1027(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg signed [7:0] q0, output reg signed [7:0] q1, output reg signed [63:0] q2, output reg signed [0:0] q3);
  always @(posedge clk) q0 <= (((b[6:5] + i) ? (h % f) : (f[94:45] | d)) & (h[11:6] - {4{e}}));
  always @(posedge clk) q1 <= a;
  always @(posedge clk) q2 <= (({2{e}} * i[4:1]) ^ b);
  always @(posedge clk) q3 <= (((3'h3 | h) - (1 / f)) + ((d ~^ $unsigned(f)) ^ (a ? i : a)));
endmodule
