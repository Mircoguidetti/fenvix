//C clk=2
module g_few_19(input clk, input clk2, input rst, input [7:0] c, input [1:0] a, input [1:0] b, input [2:0] s, input [2:0] t, input [7:0] d, input [7:0] e, output logic [7:0] q, output logic [7:0] y, output logic [1:0] z);
  logic [7:0] m [0:3];
  always_comb begin for (int i = 0; i < 4; i++) begin m[i][0 * 2 +: 2] = '1; m[i][3 * 2 +: 2] = '1; end
    if (c[1] & ~c[2]) begin m[a][(0) * 2 + 1 -: 2] = m[b][(0) * 2 + 1 -: 2] + 1'b1; end else begin m[a][(0) * 2 + 1 -: 2] = d[4 +: 2] ^ d[s % 4 * 2 +: 2]; end
    if (c[1] & ~c[2]) m[0][(0) * 2 + 1 -: 2] = m[a][3 * 2 +: 2] ^ e[2 +: 2];
    if (c[4]) begin if (c[3] | t[0]) m[0][(0) * 2 + 1 -: 2] = ~e[6 +: 2]; end else begin m[0][(0) * 2 + 1 -: 2] = ~d[6 +: 2]; end end
  always_comb begin for (int i = 0; i < 4; i++) begin m[i][1 * 2 +: 2] = e[2 +: 2]; end
    if (s[2]) m[a][(1) * 2 + 1 -: 2] = m[a][1 * 2 +: 2] + 1'b1;
    if (c[4]) begin if (s < t) m[2][(1) * 2 + 1 -: 2] = 2'(c); end else begin m[a][1 * 2 +: 2] = m[b][(2) * 2 + 1 -: 2]; end
    if (s[2]) for (int i = 0; i < 4; i++) if (i == a) m[i][(1) * 2 + 1 -: 2] = ~e[2 +: 2];
    if (c[3] | t[0]) m[a][(1) * 2 + 1 -: 2] = m[b][1 * 2 +: 2] ^ m[b][1 * 2 +: 2]; end
  always_comb begin for (int i = 0; i < 4; i++) begin m[i][2 * 2 +: 2] = e[4 +: 2]; end
    if (a != b) begin if (s < t) for (int i = 0; i < 4; i++) if (i < a) m[i][(2) * 2 + 1 -: 2] = m[a ^ b][2 * 2 +: 2]; end else begin m[1][(2) * 2 + 1 -: 2] = d[s % 4 * 2 +: 2] + 1'b1; end
    if (c[4]) m[a][2 * 2 +: 2] = 2'(c);
    if (c[1] & ~c[2]) m[a][2 * 2 +: 2] = d[s % 4 * 2 +: 2];
    if (c[0]) m[a][(2) * 2 + 1 -: 2] = m[a ^ b][(2) * 2 + 1 -: 2]; end
  assign y = m[a] ^ 0;
  always_ff @(posedge clk) q <= m[a] + m[0];
  assign z = m[b][s[1:0] * 2 +: 2];
endmodule
