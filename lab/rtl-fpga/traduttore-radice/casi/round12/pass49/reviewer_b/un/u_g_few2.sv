//C clk=2
module u_g_few2(input clk, input clk2, input rst, input [7:0] c, input [1:0] a, input [1:0] b, input [2:0] s, input [2:0] t, input [7:0] d, input [7:0] e, output logic [7:0] q, output logic [7:0] y, output logic [1:0] z);
  logic [7:0] m [3];
  always_comb begin for (int i = 0; i < 3; i++) begin m[i][0 * 2 +: 2] = '1; m[i][2 * 2 +: 2] = e[4 +: 2]; end
    m[b][(2 - 2 * 32'(s[1])) * 2 +: 2] = m[1][1 * 2 +: 2] + 1'b1;
    if (c[4]) begin if (a != b) m[a][(2 * (t % 2) + 0) * 2 +: 2] = ~m[a][(2) * 2 + 1 -: 2]; end else begin m[a][((t[2] ? 0 : 0)) * 2 + 1 -: 2] = m[1][0 * 2 +: 2]; end
    if (c[1] & ~c[2]) m[b][(2 * (s % 2) + 0) * 2 +: 2] = d[4 +: 2];
    if (c[4]) begin if (s[2]) m[a][(2 * 32'(t[0]) + 0) * 2 +: 2] = m[a][(s[0] ? 0 : 2) * 2 +: 2] + 1'b1; end else begin m[a][(2 - 2 * 32'(s[1])) * 2 +: 2] = e[0 +: 2]; end end
  always_comb begin for (int i = 0; i < 3; i++) begin m[i][1 * 2 +: 2] = 0; m[i][3 * 2 +: 2] = '1; end
    if (a != b) m[a][(t[2] ? 1 : 1) * 2 +: 2] = d[s % 4 * 2 +: 2];
    if (s[2]) begin if (c[3] | t[0]) m[a][(3 - 2 * 32'(t[1])) * 2 +: 2] = d[s % 4 * 2 +: 2]; end else begin m[1][((t[2] ? 1 : 1)) * 2 + 1 -: 2] = d[s % 4 * 2 +: 2] ^ d[s % 4 * 2 +: 2]; end
    if (a != b) m[2][(2 * (s % 2) + 1) * 2 +: 2] = m[a][(t[1] ? 3 : 3) * 2 +: 2];
    if (c[0]) begin if (s < t) for (int i = 0; i < 3; i++) if (i == a) m[i][(2 * 32'(s[0]) + 1) * 2 +: 2] = ~e[2 +: 2]; end else begin m[1][(2 * 32'(s[0]) + 1) * 2 +: 2] = m[a][2 * 2 +: 2] + 1'b1; end end
  assign y = m[a] ^ m[b];
  always_ff @(posedge clk) q <= m[a] + m[0];
  assign z = m[b][(t % 4) * 2 + 1 -: 2];
endmodule
