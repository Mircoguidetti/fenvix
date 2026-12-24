module w_22(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg signed [139:0] q0, output reg [139:0] q1, output reg signed [0:0] q2, output reg signed [32:0] q3);
  always @(posedge clk) q0 <= (({2{c}} || {a, i}) < ((a && g[117:105]) ^ (b / c)));
  always @(posedge clk) q1 <= (~&(((e[58:1] ^ e) - (a | h))));
  always @(posedge clk) q2 <= (((c == a) >>> b) != (~&h));
  always @(posedge clk) q3 <= ((~&((b | $signed(i)))) - {d[9:2], f[70:3]});
endmodule
