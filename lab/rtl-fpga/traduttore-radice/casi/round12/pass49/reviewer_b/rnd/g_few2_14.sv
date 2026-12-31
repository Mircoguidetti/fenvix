//C clk=2
module g_few2_14(input clk, input clk2, input rst, input [7:0] c, input [2:0] a, input [2:0] b, input [2:0] s, input [2:0] t, input [31:0] d, input [31:0] e, output logic [31:0] q, output logic [31:0] y, output logic [3:0] z);
  logic [31:0] m [0:4];
  always_latch begin if (!clk) m[b][0 * 4 +: 4] = e[8 +: 4] ^ d[s % 8 * 4 +: 4];
    if (!clk & c[0]) m[a][((2 * 32'(s[0]) + 0)) * 4 + 3 -: 4] = d[s % 8 * 4 +: 4] + 1'b1;
    if (!clk) m[a][(t[0] ? 4 : 2) * 4 +: 4] = d[s % 8 * 4 +: 4] + 1'b1;
    if (!clk & c[0]) m[4][((t[0] ? 4 : 0)) * 4 + 3 -: 4] = 4'(c) + 1'b1; end
  always_latch begin if (!clk & c[5]) m[b][(2 * (t % 4) + 1) * 4 +: 4] = d[s % 8 * 4 +: 4] + 1'b1;
    if (!clk & c[5]) m[a][(2 * 32'(s[0]) + 0) * 4 +: 4] = d[4 +: 4] + 1'b1; end
  assign y = m[a] ^ m[b];
  always_ff @(posedge clk) q <= m[b];
  assign z = m[b][(s[1:0]) * 4 + 3 -: 4];
endmodule
