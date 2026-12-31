//C clk=2
module u_g_few8(input clk, input clk2, input rst, input [7:0] c, input [0:0] a, input [0:0] b, input [2:0] s, input [2:0] t, input [15:0] d, input [15:0] e, output logic [15:0] q, output logic [15:0] y, output logic [3:0] z);
  struct packed {logic [15:0] v; logic t;} m [2];
  always_ff @(posedge clk) begin if (c[4]) begin if (s < t) m[a].v[(2 - 2 * 32'(s[1])) * 4 +: 4] <= m[1].v[(0) * 4 + 3 -: 4] ^ m[0].v[(t[2] ? 2 : 2) * 4 +: 4]; end else begin m[a].v[((2 * (t % 2) + 0)) * 4 + 3 -: 4] <= m[b].v[(2 * 32'(s[0]) + 0) * 4 +: 4] + 1'b1; end
    if (c[6]) for (int i = 0; i < 2; i++) m[i].v[(2 * (s % 2) + 0) * 4 +: 4] <= '0; end
  always_ff @(posedge clk) begin if (c[0]) begin if (c[4]) m[a].v[(s[1] ? 3 : 3) * 4 +: 4] <= d[s % 4 * 4 +: 4]; end else begin m[b].v[((t[2] ? 3 : 3)) * 4 + 3 -: 4] <= m[a].v[((2 * 32'(s[0]) + 1)) * 4 + 3 -: 4]; end end
  always_ff @(posedge clk) m[a].t <= c[0];
  assign y = m[a].v ^ m[b].v;
  always_ff @(posedge clk) q <= m[a].v + m[0].v;
  assign z = m[b].v[(s[0]) * 4 + 3 -: 4];
endmodule
