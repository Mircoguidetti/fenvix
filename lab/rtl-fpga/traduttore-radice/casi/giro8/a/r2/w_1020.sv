module w_1020(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg signed [139:0] q0, output reg [31:0] q1, output reg [96:0] q2, output reg [139:0] q3);
  always @(posedge clk) q0 <= (((e[10:6] + 70'shcd6a982e182b367bc) + ($signed(d) ~^ 3'h7)) % e);
  always @(posedge clk) q1 <= ((|e) ? (-((d <<< h))) : a);
  always @(posedge clk) q2 <= ((c % (i ? 32'd5 : a)) >>> i);
  always @(posedge clk) q3 <= ((-b) >>> f);
endmodule
