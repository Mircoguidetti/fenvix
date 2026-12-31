//C clk=2
module g_few_103(input clk, input clk2, input rst, input [7:0] c, input [2:0] a, input [2:0] b, input [2:0] s, input [2:0] t, input [255:0] d, input [255:0] e, output logic [255:0] q, output logic [255:0] y, output logic [31:0] z);
  logic [255:0] m [8];
  always_ff @(posedge clk) begin if (s[2]) for (int i = 0; i < 8; i++) if (i < a) m[i][((s[2] ? 0 : 0)) * 32 + 31 -: 32] <= m[a ^ b][(3) * 32 + 31 -: 32]; end
  always_ff @(posedge clk) begin if (s < t) begin if (c[4]) m[a ^ b][(3 * 32'(t[0]) + 1) * 32 +: 32] <= m[a ^ b][(s[0] ? 4 : 1) * 32 +: 32]; end else begin m[a][(s[1] ? 4 : 1) * 32 +: 32] <= m[a][((3 * 32'(t[0]) + 1)) * 32 + 31 -: 32]; end
    if (c[0]) m[a][((s[0] ? 1 : 4)) * 32 + 31 -: 32] <= d[224 +: 32] + 1'b1;
    if (c[0]) m[a ^ b][(t[0] ? 1 : 4) * 32 +: 32] <= e[160 +: 32]; end
  always_ff @(posedge clk) begin if (c[1] & ~c[2]) m[a ^ b][(s[0] ? 2 : 2) * 32 +: 32] <= d[0 +: 32];
    if (c[4]) m[b][(5) * 32 + 31 -: 32] <= ~m[b][((3 * 32'(s[0]) + 2)) * 32 + 31 -: 32];
    if (c[1] & ~c[2]) begin if (s[2]) m[a][(t[0] ? 5 : 5) * 32 +: 32] <= m[a ^ b][(4) * 32 + 31 -: 32] ^ e[224 +: 32]; end else begin m[a][((5 - 3 * 32'(s[1]))) * 32 + 31 -: 32] <= m[5][6 * 32 +: 32] ^ e[160 +: 32]; end
    if (c[3] | t[0]) begin if (c[1] & ~c[2]) m[a ^ b][((3 * 32'(s[0]) + 2)) * 32 + 31 -: 32] <= e[64 +: 32] ^ e[64 +: 32]; end else begin m[b][((3 * (s % 2) + 2)) * 32 + 31 -: 32] <= m[a ^ b][(7) * 32 + 31 -: 32]; end end
  assign y = m[a] ^ m[b];
  always_ff @(posedge clk) q <= m[b];
  assign z = m[b][(s[0]) * 32 + 31 -: 32];
endmodule
