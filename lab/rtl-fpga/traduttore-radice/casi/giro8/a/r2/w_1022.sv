module w_1022(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg signed [64:0] q0, output reg signed [96:0] q1, output reg signed [64:0] q2, output reg [63:0] q3);
  always @(posedge clk) q0 <= (((3'sh4 ? 7 : $signed(f)) / (!($signed(d)))) + ((a && e) ? 3'sh6 : (a - i[2:0])));
  always @(posedge clk) q1 <= (((b | b) >= (32'd5 | i)) - ((|(a)) == {4{e}}));
  always @(posedge clk) q2 <= 40'((c[21:1] != (g | a)));
  always @(posedge clk) q3 <= {3{e}};
endmodule
