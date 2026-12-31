//C clk=2
module g_few_3011(input clk, input clk2, input rst, input [7:0] c, input [2:0] a, input [2:0] b, input [2:0] s, input [2:0] t, input [7:0] d, input [7:0] e, output logic [7:0] q, output logic [7:0] y, output logic [1:0] z);
  logic [7:0] m [8];
  always_comb begin for (int i = 0; i < 8; i++) begin m[i][0 * 2 +: 2] = 0; m[i][2 * 2 +: 2] = e[4 +: 2]; end
    if (s[2]) m[a ^ b][(2 * 32'(t[0]) + 0) * 2 +: 2] = m[a ^ b][(1) * 2 + 1 -: 2] ^ m[a ^ b][(1) * 2 + 1 -: 2];
    if (c[1] & ~c[2]) m[a][(2 - 2 * 32'(s[1])) * 2 +: 2] = 2'(c);
    if (a != b) m[a][((2 * 32'(t[0]) + 0)) * 2 + 1 -: 2] = ~m[a][(1) * 2 + 1 -: 2];
    if (c[4]) begin if (c[4]) m[0][(s[1] ? 0 : 0) * 2 +: 2] = d[s % 4 * 2 +: 2]; end else begin m[a][((t[0] ? 2 : 0)) * 2 + 1 -: 2] = m[a][((2 - 2 * 32'(t[1]))) * 2 + 1 -: 2] ^ m[a][(3) * 2 + 1 -: 2]; end end
  always_comb begin for (int i = 0; i < 8; i++) begin m[i][1 * 2 +: 2] = '1; m[i][3 * 2 +: 2] = e[6 +: 2]; end
    if (s[2]) m[a][(2 * 32'(s[0]) + 1) * 2 +: 2] = 2'(c) + 1'b1;
    if (c[0]) m[3][((2 * (t % 2) + 1)) * 2 + 1 -: 2] = m[a][(t[1] ? 3 : 1) * 2 +: 2] + 1'b1;
    if (s < t) m[a ^ b][(3 - 2 * 32'(s[1])) * 2 +: 2] = m[a ^ b][((2 * 32'(s[0]) + 1)) * 2 + 1 -: 2] + 1'b1;
    if (c[4]) m[b][(s[1] ? 3 : 3) * 2 +: 2] = 2'(c); end
  assign y = m[a] ^ m[1];
  always_ff @(posedge clk) q <= y;
  assign z = m[b][(s[1:0]) * 2 + 1 -: 2];
endmodule
