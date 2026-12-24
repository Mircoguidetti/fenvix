module w_4(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg signed [31:0] q0, output reg signed [64:0] q1, output reg signed [31:0] q2, output reg signed [96:0] q3);
  always @(posedge clk) q0 <= (g - ((h <<< f) == (h ? a : 3'sh4)));
  always @(posedge clk) q1 <= b;
  always @(posedge clk) q2 <= (d ~^ ((g > i) ~^ ($unsigned(h) ^ c)));
  always @(posedge clk) q3 <= (&c);
endmodule
