module w_23(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg [32:0] q0, output reg [96:0] q1, output reg signed [139:0] q2, output reg [7:0] q3);
  always @(posedge clk) q0 <= (((a && b) & a) + ((-3 + a) == (b ? $signed(e) : d)));
  always @(posedge clk) q1 <= ((~h) ? ((40'h6b74874a1d - f[33:19]) / (h * d)) : ((e & d[59:52]) ? (h && e) : (!(a))));
  always @(posedge clk) q2 <= (({d[9:2], i} + (b[4:2] ? h : a)) ? ((~^(a)) | (a % -3)) : ({3{c}} >>> {a,i}));
  always @(posedge clk) q3 <= (((h + a) & a) % (90'(a) <<< h));
endmodule
