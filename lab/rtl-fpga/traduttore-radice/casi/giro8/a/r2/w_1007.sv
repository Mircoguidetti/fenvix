module w_1007(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg [64:0] q0, output reg [139:0] q1, output reg [139:0] q2, output reg signed [139:0] q3);
  always @(posedge clk) q0 <= (((c[20:12] >= a) % ($unsigned(e) % h)) || ((c >> i) != (40'h21297af89 & h)));
  always @(posedge clk) q1 <= (((a / 32'd5) > (d >> f)) ^ d);
  always @(posedge clk) q2 <= ((f ? (1 ^ 3'sh4) : i) / $signed(h));
  always @(posedge clk) q3 <= 40'((b ^ (b >>> i)));
endmodule
