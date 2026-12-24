module w_1035(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg [96:0] q0, output reg signed [0:0] q1, output reg [96:0] q2, output reg signed [31:0] q3);
  always @(posedge clk) q0 <= {b, i};
  always @(posedge clk) q1 <= $signed(i);
  always @(posedge clk) q2 <= (&(((a << 40) || ($signed(c) - c))));
  always @(posedge clk) q3 <= 70'h74a35e6d75b225a40;
endmodule
