module w_32(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg [7:0] q0, output reg signed [32:0] q1, output reg signed [64:0] q2, output reg signed [7:0] q3);
  always @(posedge clk) q0 <= (((b <= c) % (c ^ d)) + ((40'shd3ce43c84f >> h) < (g * i)));
  always @(posedge clk) q1 <= $signed(f);
  always @(posedge clk) q2 <= f;
  always @(posedge clk) q3 <= e[18:16];
endmodule
