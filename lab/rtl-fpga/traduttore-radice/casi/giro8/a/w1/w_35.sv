module w_35(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg signed [32:0] q0, output reg signed [64:0] q1, output reg signed [139:0] q2, output reg signed [64:0] q3);
  always @(posedge clk) q0 <= (b & ((d || $unsigned(i)) / 90'(c)));
  always @(posedge clk) q1 <= (((i ^ h) ? (h >> f) : (e % g)) | (($unsigned(i) + $signed(b)) + {c, f[70:3]}));
  always @(posedge clk) q2 <= e;
  always @(posedge clk) q3 <= ({2{c}} * (90'(i) & h));
endmodule
