module w_1004(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg signed [0:0] q0, output reg [32:0] q1, output reg signed [0:0] q2, output reg signed [7:0] q3);
  always @(posedge clk) q0 <= (~&(((f == -3) % (a + c))));
  always @(posedge clk) q1 <= $signed(e);
  always @(posedge clk) q2 <= $unsigned(c);
  always @(posedge clk) q3 <= (((~|a) + (h % $unsigned(i))) ? a : (($signed(d) ~^ g) && (g % c)));
endmodule
