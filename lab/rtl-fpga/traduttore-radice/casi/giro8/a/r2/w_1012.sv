module w_1012(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg signed [0:0] q0, output reg [31:0] q1, output reg [64:0] q2, output reg signed [139:0] q3);
  always @(posedge clk) q0 <= (((h >>> i) > (b <<< 6)) - f);
  always @(posedge clk) q1 <= ((($signed(d) ~^ 70'sh25b6441d18bbfb64bc) + (d % b)) % ((f & a) + (7 * i[2:1])));
  always @(posedge clk) q2 <= i;
  always @(posedge clk) q3 <= -3;
endmodule
