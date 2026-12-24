module w_10(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg [139:0] q0, output reg signed [64:0] q1, output reg [7:0] q2, output reg [139:0] q3);
  always @(posedge clk) q0 <= ((40'(a) <= (3'h7 <<< h)) ~^ i);
  always @(posedge clk) q1 <= ((^i) / (($signed(c) >> b) & (b >= $unsigned(h))));
  always @(posedge clk) q2 <= g;
  always @(posedge clk) q3 <= (^$signed(g));
endmodule
