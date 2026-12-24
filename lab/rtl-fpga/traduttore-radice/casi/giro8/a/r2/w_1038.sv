module w_1038(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg [7:0] q0, output reg signed [7:0] q1, output reg [63:0] q2, output reg signed [96:0] q3);
  always @(posedge clk) q0 <= f[98:98];
  always @(posedge clk) q1 <= c;
  always @(posedge clk) q2 <= $signed(d);
  always @(posedge clk) q3 <= ($signed(d) != 70'sh1e311c208d838ac3d5);
endmodule
