module w_39(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg [31:0] q0, output reg signed [31:0] q1, output reg signed [63:0] q2, output reg signed [139:0] q3);
  always @(posedge clk) q0 <= ((90'(c) == (i <= $unsigned(e))) / b);
  always @(posedge clk) q1 <= ({d[9:2], i} & ((e <<< a) / (d <<< {a,i})));
  always @(posedge clk) q2 <= (40'sh1421f7d2d6 <<< h);
  always @(posedge clk) q3 <= ((a ? (40'shff9d626016 / f) : ($signed(g) >= d)) >>> 40);
endmodule
