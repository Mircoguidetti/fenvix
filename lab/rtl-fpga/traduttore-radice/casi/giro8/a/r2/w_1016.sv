module w_1016(input clk, input [0:0] a, input signed [6:0] b, input signed [32:0] c, input [63:0] d, input signed [64:0] e, input [99:0] f, input signed [129:0] g, input signed [31:0] h, input [4:0] i, output reg signed [31:0] q0, output reg [31:0] q1, output reg signed [63:0] q2, output reg [139:0] q3);
  always @(posedge clk) q0 <= (((f[95:69] ^ $signed(b)) * (i ? a : 70'h2374486ed71f2a24b9)) * (($signed(f) % i) >>> 6));
  always @(posedge clk) q1 <= (((d - f) || 90'(d[61:61])) ^ ((c & h) + h));
  always @(posedge clk) q2 <= (((d[49:35] % f) ? (70'sh1329fe8520bccea1d4 + a) : (i ^ g[77:47])) - (~&((c & $signed(g)))));
  always @(posedge clk) q3 <= (a == ((h | f) * 8'(40'hd2027e8187)));
endmodule
