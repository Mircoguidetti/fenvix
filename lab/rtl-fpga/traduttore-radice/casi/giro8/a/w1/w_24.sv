module w_24(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg [63:0] q0, output reg [32:0] q1, output reg signed [139:0] q2, output reg [63:0] q3);
  always @(posedge clk) q0 <= 1;
  always @(posedge clk) q1 <= (8'hc6 ^ $unsigned(i));
  always @(posedge clk) q2 <= (~&(((h + d) | (c >>> a))));
  always @(posedge clk) q3 <= (((a == a) && 90'(3'h2)) == (h - (h[20:11] % $signed(h))));
endmodule
