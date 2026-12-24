module w_1037(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg signed [139:0] q0, output reg [31:0] q1, output reg [31:0] q2, output reg signed [139:0] q3);
  always @(posedge clk) q0 <= (f ^ (~(($unsigned(f) ^ i[4:3]))));
  always @(posedge clk) q1 <= ({c, b} + ((a ? g : 70'sh269a03690230b836d1) > (3'h3 ? $signed(c) : i)));
  always @(posedge clk) q2 <= (~&((($unsigned(b) - $signed(b)) % b)));
  always @(posedge clk) q3 <= (((d <<< {a,i}) | e[57:51]) + (&$unsigned(h)));
endmodule
