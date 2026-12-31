//C d01 clk=2
// reorder buffer: N entries, 4 alloc, 4 writeback, 4 commit, flush by age
package rp; typedef struct packed { logic v, done, exc; logic [5:0] pd, old; logic [4:0] rd; logic [31:0] pc; } e_t; endpackage
module d01 import rp::*; #(parameter N = 128, L = $clog2(N), P = 4)(input clk, rst_n, input [P-1:0] av, input e_t [P-1:0] ae, input [P-1:0] wv, input [P-1:0][L-1:0] wi, input [P-1:0] wx, output logic rdy, output logic [P-1:0] cv, output e_t [P-1:0] ce, input fl, input [L-1:0] fi, output logic [L:0] n);
  e_t rob [N]; logic [L:0] h, t; logic [2:0] na, nc; logic stop;
  always_comb begin n = t - h; rdy = n <= N - P; cv = '0; stop = 0; nc = 0; for (int i = 0; i < P; i++) begin ce[i] = rob[L'(h + i)]; if (!stop && i < n && ce[i].v && ce[i].done) begin cv[i] = 1; nc++; if (ce[i].exc) stop = 1; end else stop = 1; end na = 0; for (int i = 0; i < P; i++) na += 3'(av[i]); end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin h <= 0; t <= 0; for (int i = 0; i < N; i++) rob[i] <= '0; end else begin
    automatic logic [L:0] p = t;
    h <= h + nc;
    for (int i = 0; i < P; i++) if (cv[i]) rob[L'(h + i)].v <= 0;
    if (rdy && !fl) begin for (int i = 0; i < P; i++) if (av[i]) begin rob[p[L-1:0]] <= ae[i]; rob[p[L-1:0]].v <= 1; rob[p[L-1:0]].done <= 0; p++; end t <= p; end
    for (int i = 0; i < P; i++) if (wv[i]) begin rob[wi[i]].done <= 1; rob[wi[i]].exc <= wx[i]; end
    if (fl) begin t <= h + (L+1)'(L'(fi - h[L-1:0])) + 1; for (int i = 0; i < N; i++) if (L'(i - h[L-1:0]) > L'(fi - h[L-1:0])) rob[i].v <= 0; end
  end
endmodule
