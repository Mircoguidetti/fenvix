//C clk=2
module g_few_3025(input clk, input clk2, input rst, input [7:0] c, input [0:0] a, input [0:0] b, input [2:0] s, input [2:0] t, input [15:0] d, input [15:0] e, output logic [15:0] q, output logic [15:0] y, output logic [1:0] z);
  logic [15:0] m [2];
  always_latch begin if (!clk & c[0]) m[0][((3 * 32'(s[0]) + 0)) * 2 + 1 -: 2] = e[14 +: 2] ^ 2'(c);
    if (!clk & c[5]) m[a][0 * 2 +: 2] = d[4 +: 2] + 1'b1;
    if (!clk) m[1][3 * 2 +: 2] = d[s % 8 * 2 +: 2]; end
  always_latch begin if (!clk & c[0]) for (int i = 0; i < 2; i++) if (i == a) m[i][((t[2] ? 4 : 1)) * 2 + 1 -: 2] = d[s % 8 * 2 +: 2];
    if (!clk & c[5]) m[b][(t[2] ? 4 : 1) * 2 +: 2] = d[0 +: 2] ^ e[2 +: 2]; end
  always_latch begin if (!clk & c[5]) m[b][(s[0] ? 5 : 5) * 2 +: 2] = d[s % 8 * 2 +: 2]; end
  assign y = m[a] ^ m[b];
  always_ff @(posedge clk) q <= m[b];
  assign z = m[b][(s[0]) * 2 + 1 -: 2];
endmodule
