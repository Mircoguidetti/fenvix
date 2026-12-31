//C clk=2
module g_few2_4(input clk, input clk2, input rst, input [7:0] c, input [1:0] a, input [1:0] b, input [2:0] s, input [2:0] t, input [7:0] d, input [7:0] e, output logic [7:0] q, output logic [7:0] y, output logic [3:0] z);
  logic [7:0] m [4];
  always_comb begin for (int i = 0; i < 4; i++) begin m[i][0 * 4 +: 4] = e[0 +: 4]; end
    if (a != b) begin if (s[2]) m[a][0 * 4 +: 4] = m[a][(1) * 4 + 3 -: 4]; end else begin m[a][(0) * 4 + 3 -: 4] = m[a][(0) * 4 + 3 -: 4] + 1'b1; end
    if (c[1] & ~c[2]) m[b][(0) * 4 + 3 -: 4] = e[0 +: 4] + 1'b1;
    if (c[3] | t[0]) m[a][0 * 4 +: 4] = m[1][(1) * 4 + 3 -: 4] ^ m[1][(1) * 4 + 3 -: 4];
    m[a][0 * 4 +: 4] = ~m[a][(0) * 4 + 3 -: 4]; end
  always_comb begin for (int i = 0; i < 4; i++) begin m[i][1 * 4 +: 4] = '1; end
    if (s < t) begin if (s < t) for (int i = 0; i < 4; i++) if (i < a) m[i][(1) * 4 + 3 -: 4] = 4'(c) ^ e[4 +: 4]; end else begin m[1][(1) * 4 + 3 -: 4] = m[a][(0) * 4 + 3 -: 4] ^ m[a][(0) * 4 + 3 -: 4]; end
    if (s < t) m[a][(1) * 4 + 3 -: 4] = m[a][1 * 4 +: 4] ^ e[0 +: 4];
    if (c[4]) for (int i = 0; i < 4; i++) if (i < a) m[i][1 * 4 +: 4] = m[2][(1) * 4 + 3 -: 4];
    if (s < t) begin if (s[2]) m[a ^ b][(1) * 4 + 3 -: 4] = 4'(c); end else begin m[a][(1) * 4 + 3 -: 4] = m[a][0 * 4 +: 4] + 1'b1; end end
  always_comb begin for (int i = 0; i < 4; i++) begin  end
    if (c[4]) m[a][(2) * 4 + 3 -: 4] = ~d[s % 2 * 4 +: 4];
    if (s < t) begin if (s < t) for (int i = 0; i < 4; i++) if (1) m[i][(2) * 4 + 3 -: 4] = ~m[b][(2) * 4 + 3 -: 4]; end else begin m[a][(2) * 4 + 3 -: 4] = d[4 +: 4]; end
    if (s[2]) begin if (c[4]) m[a][2 * 4 +: 4] = d[s % 2 * 4 +: 4] + 1'b1; end else begin m[1][2 * 4 +: 4] = d[0 +: 4] + 1'b1; end
    if (c[1] & ~c[2]) begin if (c[0]) m[a][2 * 4 +: 4] = m[a][(2) * 4 + 3 -: 4] + 1'b1; end else begin m[a ^ b][(2) * 4 + 3 -: 4] = ~m[b][(1) * 4 + 3 -: 4]; end end
  assign y = m[a] ^ m[b];
  always_ff @(posedge clk) q <= y;
  assign z = m[b][(s[0]) * 4 + 3 -: 4];
endmodule
