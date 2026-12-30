module rob #(N=32, A=4, T=7) (input clk, rst_n, flush, input [1:0] av, input [1:0][T-1:0] at, input [A-1:0] wv, input [A-1:0][$clog2(N)-1:0] wi, input [A-1:0] wx, output logic [1:0] cv, output logic [1:0][T-1:0] ct, output logic cx, output logic full, output logic [1:0][$clog2(N)-1:0] ai);
 typedef struct packed {logic v, done, exc; logic [T-1:0] tag;} ent_t; ent_t q [N], d [N]; logic [$clog2(N)-1:0] h, t, hd, td; logic [$clog2(N):0] n, nd;
 always_comb begin d = q; hd = h; td = t; nd = n; cv = '0; ct = 'x; cx = 0; full = n > N-2; ai = {t + 1'b1, t};
  for (int a = 0; a < A; a++) if (wv[a] && q[wi[a]].v) begin d[wi[a]].done = 1; d[wi[a]].exc = wx[a]; end
  for (int c = 0; c < 2; c++) begin if (!(q[hd].v && q[hd].done)) break; if (q[hd].exc) begin cx = 1; break; end cv[c] = 1; ct[c] = q[hd].tag; d[hd] = '0; hd++; nd--; end
  if (!full) for (int k = 0; k < 2; k++) if (av[k]) begin d[td] = '{v: 1, done: 0, exc: 0, tag: at[k]}; td++; nd++; end
  if (flush || cx) begin foreach (d[i]) d[i].v = 0; hd = 0; td = 0; nd = 0; end end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin foreach (q[i]) q[i] <= '0; {h, t, n} <= '0; end else begin q <= d; h <= hd; t <= td; n <= nd; end
endmodule
