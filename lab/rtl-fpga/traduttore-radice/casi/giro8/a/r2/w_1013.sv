module w_1013(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg [31:0] q0, output reg signed [31:0] q1, output reg signed [7:0] q2, output reg signed [32:0] q3);
  always @(posedge clk) q0 <= (~$signed(e));
  always @(posedge clk) q1 <= (((&i) <<< {a,i}) >>> f);
  always @(posedge clk) q2 <= 8'((($unsigned(d) + g[97:93]) - (a * b)));
  always @(posedge clk) q3 <= (($unsigned(c) < a) / ((b | i) || (7 * $unsigned(f))));
endmodule
