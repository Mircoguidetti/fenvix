// issue queue: wake up, age order by shifting, select 2
module iq #(parameter N=SIZE, T=6)(input logic clk, rst_n, input logic [1:0] ev, input logic [1:0][T-1:0] es1, es2, ed, input logic [1:0] er1, er2, input logic [3:0] wv, input logic [3:0][T-1:0] wt, output logic [1:0] iv, output logic [1:0][T-1:0] id, output logic [$clog2(N):0] cnt);
  typedef struct packed { logic v, r1, r2; logic [T-1:0] s1, s2, d; } u_t; u_t [N-1:0] q, w, n; logic [N-1:0] rdy, kill; logic [$clog2(N):0] c;
  always_comb begin w = q; for (int i = 0; i < N; i++) for (int k = 0; k < 4; k++) begin if (wv[k] && wt[k] == q[i].s1) w[i].r1 = 1; if (wv[k] && wt[k] == q[i].s2) w[i].r2 = 1; end end
  always_comb begin int f; f = 0; iv = 0; id = 0; kill = 0; for (int i = 0; i < N; i++) begin rdy[i] = w[i].v & w[i].r1 & w[i].r2; if (rdy[i] && f < 2) begin iv[f] = 1; id[f] = w[i].d; kill[i] = 1; f++; end end end
  always_comb begin n = '0; c = 0; for (int i = 0; i < N; i++) if (w[i].v && !kill[i]) begin n[c] = w[i]; c++; end
    for (int k = 0; k < 2; k++) if (ev[k] && c < N) begin n[c] = '{v: 1, r1: er1[k], r2: er2[k], s1: es1[k], s2: es2[k], d: ed[k]}; c++; end end
  always_ff @(posedge clk, negedge rst_n) if (!rst_n) begin q <= '0; cnt <= '0; end else begin q <= n; cnt <= c; end
endmodule
