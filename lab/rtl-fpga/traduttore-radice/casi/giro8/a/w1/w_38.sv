module w_38(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg [96:0] q0, output reg [0:0] q1, output reg [7:0] q2, output reg [96:0] q3);
  always @(posedge clk) q0 <= 90'(c[27:20]);
  always @(posedge clk) q1 <= {e, b};
  always @(posedge clk) q2 <= (((f ^ $unsigned(c)) & (c != d)) + ((i ? i : d) < (70'he3abd2c2c437069f9 * d)));
  always @(posedge clk) q3 <= (((h / f) ^ (70'sh149628a04d30a3e39b ? g : g)) ^ ({b, i} & (i - $signed(g))));
endmodule
