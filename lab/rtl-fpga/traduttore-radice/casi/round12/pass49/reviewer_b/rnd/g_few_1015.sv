//C clk=2
module g_few_1015(input clk, input clk2, input rst, input [7:0] c, input [1:0] a, input [1:0] b, input [2:0] s, input [2:0] t, input [7:0] d, input [7:0] e, output logic [7:0] q, output logic [7:0] y, output logic [3:0] z);
  struct packed {logic [7:0] v; logic t;} m [4];
  always_ff @(posedge clk) begin if (c[0]) m[b].v[(0) * 4 + 3 -: 4] <= d[4 +: 4] + 1'b1;
    if (s < t) m[a ^ b].v[(0) * 4 + 3 -: 4] <= 4'(c);
    if (c[1] & ~c[2]) m[a ^ b].v[(0) * 4 + 3 -: 4] <= d[s % 2 * 4 +: 4] ^ d[s % 2 * 4 +: 4];
    if (c[0]) m[3].v[0 * 4 +: 4] <= m[a].v[1 * 4 +: 4] ^ m[b].v[(0) * 4 + 3 -: 4]; end
  always_ff @(posedge clk) begin if (a != b) m[3].v[(1) * 4 + 3 -: 4] <= ~4'(c);
    if (s[2]) m[a].v[(1) * 4 + 3 -: 4] <= m[a].v[(1) * 4 + 3 -: 4] + 1'b1;
    if (s < t) for (int i = 0; i < 4; i++) if (i == a) m[i].v[(1) * 4 + 3 -: 4] <= d[4 +: 4];
    if (a != b) begin if (c[4]) m[b].v[1 * 4 +: 4] <= 4'(c) ^ e[4 +: 4]; end else begin m[1].v[(1) * 4 + 3 -: 4] <= 4'(c); end end
  always_ff @(posedge clk) m[a].t <= c[0];
  assign y = m[a].v ^ 0;
  always_ff @(posedge clk) q <= m[a].v + m[0].v;
  assign z = m[b].v[s[0] * 4 +: 4];
endmodule
