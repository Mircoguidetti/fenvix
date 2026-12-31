//C t02 clk=2
package pk; typedef struct packed { logic signed [7:0] a; logic v, l; } ab_t; typedef struct packed { logic signed [31:0] s; logic v; } ps_t; endpackage
module pe2 import pk::*; (input clk, rst_n, input ab_t a, input logic signed [7:0] b, input ps_t p, input lw, output ab_t ao, output logic signed [7:0] bo, output ps_t po);
  logic signed [7:0] w [2]; logic s; logic signed [15:0] m; logic mv, ml; ps_t pq;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin s <= 0; mv <= 0; ml <= 0; ao <= '0; po.v <= 0; pq.v <= 0; end else begin ao <= a; mv <= a.v; ml <= a.l; if (a.v & a.l) s <= ~s; po.v <= pq.v & mv; pq.v <= p.v; end
  always_ff @(posedge clk) begin if (lw) w[~s] <= b; bo <= lw ? b : w[s]; if (a.v) m <= a.a * w[s]; pq.s <= p.s; if (mv) po.s <= pq.s + 32'(m); end
endmodule
module t02 import pk::*; #(parameter N = 32)(input clk, rst_n, input ab_t [N-1:0] a, input logic signed [N-1:0][7:0] b, input [N-1:0] lw, output ps_t [N-1:0] o);
  ab_t h [N][N+1]; logic signed [7:0] v [N+1][N]; ps_t p [N+1][N];
  for (genvar i = 0; i < N; i++) begin : r assign h[i][0] = a[i], v[0][i] = b[i], p[0][i] = '{s: '0, v: 1'b1}, o[i] = p[N][i]; for (genvar j = 0; j < N; j++) begin : c pe2 u(clk, rst_n, h[i][j], v[i][j], p[i][j], lw[i], h[i][j+1], v[i+1][j], p[i+1][j]); end end
endmodule
