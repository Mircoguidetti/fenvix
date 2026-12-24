module w_18(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg [63:0] q0, output reg [139:0] q1, output reg signed [0:0] q2, output reg signed [31:0] q3);
  always @(posedge clk) q0 <= (((b + b) + (a < $signed(d))) | ((&(g)) ^ (b ~^ h)));
  always @(posedge clk) q1 <= (((i + 8'h17) ^ (70'sh3183b4e8dab3a9ef6d + d)) >>> f);
  always @(posedge clk) q2 <= ($signed(d) >>> i);
  always @(posedge clk) q3 <= $signed(b);
endmodule
