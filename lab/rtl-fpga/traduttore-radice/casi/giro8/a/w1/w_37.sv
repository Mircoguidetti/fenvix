module w_37(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg signed [32:0] q0, output reg signed [7:0] q1, output reg [63:0] q2, output reg signed [64:0] q3);
  always @(posedge clk) q0 <= (((32'd5 < i) & (b >= a)) % (($signed(g) + 8'hb0) % (32'd5 ? 70'h72bfb742aca84db4e : e)));
  always @(posedge clk) q1 <= 3'sh4;
  always @(posedge clk) q2 <= (40'hfcf2a8e251 & ((b[3:1] / c) || f));
  always @(posedge clk) q3 <= (((b[4:3] != d) ? (h << i) : $signed(b)) - (f - (a + $signed(g))));
endmodule
