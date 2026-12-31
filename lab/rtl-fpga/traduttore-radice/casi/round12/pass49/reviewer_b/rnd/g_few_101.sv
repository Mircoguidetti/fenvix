//C clk=2
module g_few_101(input clk, input clk2, input rst, input [7:0] c, input [1:0] a, input [1:0] b, input [2:0] s, input [2:0] t, input [255:0] d, input [255:0] e, output logic [255:0] q, output logic [255:0] y, output logic [31:0] z);
  logic [255:0] m [4][2];
  always_ff @(posedge clk) begin if (c[4]) for (int i = 0; i < 4; i++) if (i == a) m[i][c[7]][(3) * 32 + 31 -: 32] <= e[64 +: 32];
    if (c[0]) m[a ^ b][1][((3 * 32'(s[0]) + 0)) * 32 + 31 -: 32] <= e[96 +: 32];
    if (c[6]) for (int i = 0; i < 4; i++) m[i][0][((3 * (t % 2) + 0)) * 32 + 31 -: 32] <= '0; end
  always_ff @(posedge clk) begin if (s[2]) begin if (s[2]) for (int i = 0; i < 4; i++) if (i != b) m[i][c[7]][((3 * (t % 2) + 1)) * 32 + 31 -: 32] <= ~m[a ^ b][1][(3 * 32'(s[0]) + 1) * 32 +: 32]; end else begin m[a][0][((t[0] ? 1 : 4)) * 32 + 31 -: 32] <= ~d[s % 8 * 32 +: 32]; end
    if (a != b) m[a][c[7]][(4 - 3 * 32'(s[1])) * 32 +: 32] <= m[b][0][2 * 32 +: 32] ^ e[128 +: 32];
    if (c[4]) m[a ^ b][0][((3 * 32'(t[0]) + 1)) * 32 + 31 -: 32] <= m[a][0][(4 - 3 * 32'(s[1])) * 32 +: 32] ^ d[32 +: 32];
    if (s < t) m[a][c[7]][((3 * 32'(t[0]) + 1)) * 32 + 31 -: 32] <= 32'(c) + 1'b1;
    if (c[6]) for (int i = 0; i < 4; i++) m[i][1][(s[2] ? 1 : 1) * 32 +: 32] <= '0; end
  always_ff @(posedge clk) begin if (c[4]) begin if (s[2]) m[a][0][((3 * 32'(t[0]) + 2)) * 32 + 31 -: 32] <= m[a ^ b][s[0]][(3) * 32 + 31 -: 32]; end else begin m[a][1][(s[2] ? 2 : 2) * 32 +: 32] <= d[s % 8 * 32 +: 32]; end
    if (s[2]) m[b][1][((s[1] ? 2 : 5)) * 32 + 31 -: 32] <= ~m[a][0][((t[1] ? 2 : 2)) * 32 + 31 -: 32];
    if (s[2]) m[b][c[7]][((3 * 32'(s[0]) + 2)) * 32 + 31 -: 32] <= d[128 +: 32] + 1'b1; end
  assign y = m[a][s[0]] ^ m[1][s[0]];
  always_ff @(posedge clk) q <= y;
  assign z = m[b][s[0]][s[1:0] * 32 +: 32];
endmodule
