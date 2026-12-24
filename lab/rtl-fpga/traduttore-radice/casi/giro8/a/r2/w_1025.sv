module w_1025(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg [7:0] q0, output reg [31:0] q1, output reg [7:0] q2, output reg signed [63:0] q3);
  always @(posedge clk) q0 <= (((b < f[49:24]) + d[52:24]) * ((!40'had035e541e) / (70'sh3a5edb022a0cb784cd * d)));
  always @(posedge clk) q1 <= f;
  always @(posedge clk) q2 <= ((c ~^ (|(i))) && ((b && a) + (i[4:3] | h)));
  always @(posedge clk) q3 <= (((i ^ c) + (a % $signed(i))) - ((^i[0:0]) + (b % f)));
endmodule
