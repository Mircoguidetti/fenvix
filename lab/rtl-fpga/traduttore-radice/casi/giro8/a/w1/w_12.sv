module w_12(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg [139:0] q0, output reg signed [0:0] q1, output reg signed [64:0] q2, output reg [0:0] q3);
  always @(posedge clk) q0 <= ($signed(h) | (($unsigned(e) % i) ~^ (8'hd | 8'sh27)));
  always @(posedge clk) q1 <= ((8'(70'sh39d1439a492c0452a0) / (^(b[6:4]))) >>> 6);
  always @(posedge clk) q2 <= (((b || a) + (h[26:16] ~^ h)) + h);
  always @(posedge clk) q3 <= (-(((a / $signed(g)) >>> 6)));
endmodule
