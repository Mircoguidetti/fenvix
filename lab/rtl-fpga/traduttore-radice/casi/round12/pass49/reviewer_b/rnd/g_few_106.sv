//C clk=2
module g_few_106(input clk, input clk2, input rst, input [7:0] c, input [1:0] a, input [1:0] b, input [2:0] s, input [2:0] t, input [11:0] d, input [11:0] e, output logic [11:0] q, output logic [11:0] y, output logic [1:0] z);
  logic [11:0] m [3];
  always_ff @(posedge clk) begin m[a][(t[1] ? 2 : 4) * 2 +: 2] <= d[2 +: 2] ^ m[a][((2 * 32'(s[0]) + 0)) * 2 + 1 -: 2];
    if (c[4]) m[a][(4 - 2 * 32'(s[1])) * 2 +: 2] <= m[a][3 * 2 +: 2]; end
  always_ff @(posedge clk) begin if (c[0]) m[a][(1) * 2 + 1 -: 2] <= ~m[a][((2 * (s % 3) + 1)) * 2 + 1 -: 2];
    if (c[4]) m[a][(s == 0 ? 1 : s == 5 ? 3 : 5) * 2 +: 2] <= m[a][4 * 2 +: 2];
    if (c[1] & ~c[2]) for (int i = 0; i < 3; i++) if (i == a) m[i][3 * 2 +: 2] <= 2'(c) ^ m[2][(5) * 2 + 1 -: 2]; end
  assign y = m[a] ^ m[b];
  always_ff @(posedge clk) q <= m[b];
  assign z = m[b][t % 6 * 2 +: 2];
endmodule
