module w_1029(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg [7:0] q0, output reg signed [32:0] q1, output reg [139:0] q2, output reg signed [32:0] q3);
  always @(posedge clk) q0 <= (((|e) + {3{a}}) % {c, f[70:3]});
  always @(posedge clk) q1 <= ((a + ($signed(h) + a)) ~^ ((i ^ a) || (g + i)));
  always @(posedge clk) q2 <= (((f ? $signed(e) : b) < (i | $signed(b))) * ((d & $signed(h)) + (d || d)));
  always @(posedge clk) q3 <= (((d[39:34] - a) + ($signed(b) >= e)) + 8'((a + $unsigned(d))));
endmodule
