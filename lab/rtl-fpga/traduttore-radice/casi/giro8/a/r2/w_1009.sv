module w_1009(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg signed [139:0] q0, output reg signed [63:0] q1, output reg signed [32:0] q2, output reg [7:0] q3);
  always @(posedge clk) q0 <= (((a ? i[1:1] : c[28:27]) * (e ~^ e)) * ((b[1:1] >= $signed(h)) ^ (a - 70'sh2296b7a4cbbf37cc38)));
  always @(posedge clk) q1 <= (((a < g[115:98]) ? (|(1)) : (g * $unsigned(c))) / ((h[20:12] / 40'h3791e612be) ^ (~a)));
  always @(posedge clk) q2 <= 90'(((b * 70'h1843060c3a54c2dae2) & (b & b)));
  always @(posedge clk) q3 <= ({c, f[70:3]} | (g & (b[3:3] * i)));
endmodule
