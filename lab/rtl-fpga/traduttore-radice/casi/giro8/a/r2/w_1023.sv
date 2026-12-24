module w_1023(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg signed [7:0] q0, output reg signed [139:0] q1, output reg signed [139:0] q2, output reg signed [63:0] q3);
  always @(posedge clk) q0 <= f;
  always @(posedge clk) q1 <= (((c ? h : d[57:45]) ^ 40'(b)) - 40'sh7c726d28fc);
  always @(posedge clk) q2 <= (((a >> 6) & (e + b[3:2])) / ((a ~^ f) % ($signed(f) + d[44:39])));
  always @(posedge clk) q3 <= (((f <<< 40) ? (h || g) : (c * $unsigned(f))) + ((f & $unsigned(g)) / (f >= i)));
endmodule
