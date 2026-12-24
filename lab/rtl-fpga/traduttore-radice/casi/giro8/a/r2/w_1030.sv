module w_1030(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg [7:0] q0, output reg signed [31:0] q1, output reg signed [64:0] q2, output reg [139:0] q3);
  always @(posedge clk) q0 <= g;
  always @(posedge clk) q1 <= (((c ? e : e) ^ (f / f)) * (^((f ? g : a))));
  always @(posedge clk) q2 <= (({d[9:2], b} - ($signed(i) / g[129:112])) ? {e, f[70:3]} : -3);
  always @(posedge clk) q3 <= (((c[26:23] - $unsigned(c)) | (e * b)) % 8'(g[116:59]));
endmodule
