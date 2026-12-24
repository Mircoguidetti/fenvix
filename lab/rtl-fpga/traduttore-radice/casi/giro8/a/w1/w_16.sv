module w_16(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg signed [96:0] q0, output reg signed [139:0] q1, output reg signed [32:0] q2, output reg signed [96:0] q3);
  always @(posedge clk) q0 <= (((e % h) < 90'(a)) ^ (^c));
  always @(posedge clk) q1 <= {4{b}};
  always @(posedge clk) q2 <= (~|(((a == c) + g)));
  always @(posedge clk) q3 <= (({e, g} - (|(g))) ? 90'((h - $signed(c))) : ((a * i) & ($signed(b) % 70'h1c7475a00619b0845b)));
endmodule
