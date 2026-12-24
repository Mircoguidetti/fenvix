module w_28(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg signed [139:0] q0, output reg signed [7:0] q1, output reg signed [0:0] q2, output reg [139:0] q3);
  always @(posedge clk) q0 <= ((i ^ (f[96:96] ^ e[6:0])) & (($signed(g) & $signed(i)) != (e * b)));
  always @(posedge clk) q1 <= ((($signed(d) - c) - (c >> a)) * ((3'sh7 / d) << {a,i}));
  always @(posedge clk) q2 <= (((-1 % a) >> h) & ((|i) ? 90'(a) : {d[9:2], b}));
  always @(posedge clk) q3 <= (((g | 8'hc4) - (a >>> h)) * ((e - g) + (70'h2cb613388d0522f713 | 8'sh35)));
endmodule
