module w_30(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg [31:0] q0, output reg [32:0] q1, output reg signed [0:0] q2, output reg [0:0] q3);
  always @(posedge clk) q0 <= $signed(d);
  always @(posedge clk) q1 <= (((d * g) >>> 40) >>> b);
  always @(posedge clk) q2 <= ((^(c)) ? (($signed(c) ^ a) - (i[2:0] ~^ $unsigned(d))) : (h | (b <<< 6)));
  always @(posedge clk) q3 <= ((~^g) + ((3'sh2 ? a : e) | (e == a)));
endmodule
