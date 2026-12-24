module w_5(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg [63:0] q0, output reg signed [31:0] q1, output reg [64:0] q2, output reg [96:0] q3);
  always @(posedge clk) q0 <= (((h % g) ? a : ($signed(i) ? a : i)) && ((b[4:2] * a) % (40'hd58e90f9fc % $signed(i))));
  always @(posedge clk) q1 <= (((c - $unsigned(i)) + (a - $signed(g))) >> a);
  always @(posedge clk) q2 <= (((~|c) | 8'(e)) * (8'(e) & (~|g)));
  always @(posedge clk) q3 <= (((e ^ a) | ($signed(c) || h)) ^ ((-1 && c) >>> i));
endmodule
