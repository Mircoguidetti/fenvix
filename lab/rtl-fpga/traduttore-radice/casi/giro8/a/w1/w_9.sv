module w_9(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg [31:0] q0, output reg [0:0] q1, output reg signed [7:0] q2, output reg signed [31:0] q3);
  always @(posedge clk) q0 <= ((a ^ (7 | $signed(d))) | ((&g) + (e - $signed(g))));
  always @(posedge clk) q1 <= (((i + f[99:94]) ~^ b) <<< a);
  always @(posedge clk) q2 <= (((d + g) >> f) ? (c ? (c ? $unsigned(i) : b) : (g[111:60] & 7)) : ((~^$unsigned(i)) == 8'(b)));
  always @(posedge clk) q3 <= (((c << a) - {b, b}) ? ((a ~^ d) & (i[3:3] * c[23:21])) : (($signed(f) < a) >= b));
endmodule
