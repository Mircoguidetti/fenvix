//C clk=2
module g_few2_2(input clk, input clk2, input rst, input [7:0] c, input [1:0] a, input [1:0] b, input [2:0] s, input [2:0] t, input [127:0] d, input [127:0] e, output logic [127:0] q, output logic [127:0] y, output logic [31:0] z);
  logic [127:0] m [4];
  always_comb begin for (int i = 0; i < 4; i++) begin m[i][0 * 32 +: 32] = 0; m[i][2 * 32 +: 32] = '1; end
    if (a != b) m[a][(2 - 2 * 32'(s[1])) * 32 +: 32] = d[96 +: 32] ^ d[96 +: 32];
    if (s[2]) for (int i = 0; i < 4; i++) if (i == a) m[i][0 * 32 +: 32] = m[1][((2 * 32'(s[0]) + 0)) * 32 + 31 -: 32];
    if (a != b) m[a][((2 - 2 * 32'(t[1]))) * 32 + 31 -: 32] = d[96 +: 32] + 1'b1;
    if (c[1] & ~c[2]) begin if (s < t) m[a][0 * 32 +: 32] = 32'(c); end else begin m[b][((2 * 32'(t[0]) + 0)) * 32 + 31 -: 32] = m[a ^ b][(2 * 32'(t[0]) + 0) * 32 +: 32] ^ m[a ^ b][(2 * 32'(t[0]) + 0) * 32 +: 32]; end end
  always_comb begin for (int i = 0; i < 4; i++) begin m[i][1 * 32 +: 32] = '1; m[i][3 * 32 +: 32] = 0; end
    if (c[4]) begin m[1][(2 * (s % 2) + 1) * 32 +: 32] = m[a][(s[2] ? 3 : 3) * 32 +: 32]; end else begin m[a][(2 * 32'(s[0]) + 1) * 32 +: 32] = ~m[1][((t[1] ? 3 : 3)) * 32 + 31 -: 32]; end end
  assign y = m[a] ^ 0;
  always_ff @(posedge clk) q <= m[b];
  assign z = m[b][t % 4 * 32 +: 32];
endmodule
