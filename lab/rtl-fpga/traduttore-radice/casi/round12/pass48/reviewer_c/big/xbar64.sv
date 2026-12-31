// a crossbar with separate arbiter modules, as written in many accelerators: requests with structs, round robin pointer, response routed back
package x_pkg; typedef struct packed { logic we; logic [9:0] addr; logic [7:0] be; logic [63:0] data; } rq_t; endpackage
module rra #(parameter N = 8, L = $clog2(N)) (input logic clk, rst_n, input logic [N-1:0] r, input logic en, output logic [N-1:0] g, output logic [L-1:0] ix, output logic v);
  logic [L-1:0] p; logic [2*N-1:0] dr, dg; assign dr = {r, r}; assign dg = dr & ~(dr - {{N{1'b0}}, N'(1) << p}); assign g = dg[N-1:0] | dg[2*N-1:N]; assign v = |r;
  always_comb begin ix = '0; for (int i = 0; i < N; i++) ix |= {L{g[i]}} & L'(i); end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) p <= '0; else if (en && v) p <= ix == L'(N-1) ? '0 : ix + L'(1);
endmodule
module bank import x_pkg::*; (input logic clk, input logic v, input rq_t q, output logic [63:0] rd); logic [7:0][7:0] m [128]; logic [9:0] a; assign a = q.addr;
  always_ff @(posedge clk) if (v) if (q.we) for (int i = 0; i < 8; i++) begin if (q.be[i]) m[a[9:3]][i] <= q.data[8*i+:8]; end else rd <= m[a[9:3]]; endmodule
module t import x_pkg::*; #(parameter M = 64, S = 64, LM = $clog2(M), LS = $clog2(S)) (input logic clk, rst_n, input logic [M-1:0] v, input logic [M-1:0][LS-1:0] dst, input rq_t [M-1:0] rq, output logic [M-1:0] rdy, output logic [M-1:0] rv, output logic [M-1:0][63:0] rd);
  logic [S-1:0][M-1:0] req, gnt; logic [LM-1:0] ix [S]; logic [S-1:0] sv; rq_t sq [S]; logic [63:0] srd [S]; logic [LS-1:0] back [M];
  always_comb for (int s = 0; s < S; s++) for (int m = 0; m < M; m++) req[s][m] = v[m] && dst[m] == LS'(s);
  for (genvar s = 0; s < S; s++) begin : g rra #(M) a (.clk, .rst_n, .r(req[s]), .en(1'b1), .g(gnt[s]), .ix(ix[s]), .v(sv[s])); assign sq[s] = rq[ix[s]]; bank b (.clk, .v(sv[s]), .q(sq[s]), .rd(srd[s])); end
  always_comb begin rdy = '0; for (int s = 0; s < S; s++) rdy |= gnt[s]; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) rv <= '0; else for (int m = 0; m < M; m++) rv[m] <= rdy[m] & ~rq[m].we;
  always_ff @(posedge clk) for (int m = 0; m < M; m++) if (v[m]) back[m] <= dst[m];
  always_comb for (int m = 0; m < M; m++) rd[m] = srd[back[m]];
endmodule
