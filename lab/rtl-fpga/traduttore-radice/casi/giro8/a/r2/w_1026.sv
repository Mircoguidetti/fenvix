module w_1026(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg [64:0] q0, output reg signed [0:0] q1, output reg signed [7:0] q2, output reg [32:0] q3);
  always @(posedge clk) q0 <= 40'(((g[120:27] < a) + (a != $signed(f))));
  always @(posedge clk) q1 <= {e, b};
  always @(posedge clk) q2 <= (e % ({a, g} + ($signed(d) ? e : h)));
  always @(posedge clk) q3 <= ((~d[51:13]) ~^ (b + (c - a)));
endmodule
