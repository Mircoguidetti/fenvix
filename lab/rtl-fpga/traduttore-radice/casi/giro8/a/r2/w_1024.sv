module w_1024(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg signed [96:0] q0, output reg [139:0] q1, output reg [96:0] q2, output reg [31:0] q3);
  always @(posedge clk) q0 <= (~^((f ^ {2{c}})));
  always @(posedge clk) q1 <= (((i - $signed(f)) - (b + a)) & (d + (h < c[29:10])));
  always @(posedge clk) q2 <= $signed(d);
  always @(posedge clk) q3 <= ((($signed(c) + 7) ? ($unsigned(b) >>> {a,i}) : (a ? e : $signed(b))) | ((f[96:0] % f) / (c ~^ g)));
endmodule
