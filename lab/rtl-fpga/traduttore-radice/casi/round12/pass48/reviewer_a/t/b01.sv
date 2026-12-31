// issue queue: 32 entries, wake up from 4 buses, oldest first with an age matrix
module t #(N=32, T=7, B=4)(input logic clk, rst, input logic iv, input logic [T-1:0] s0, s1, d, input logic r0, r1, input logic [B-1:0] wv, input logic [B-1:0][T-1:0] wt, output logic full, output logic ov, output logic [T-1:0] od, input logic rdy);
  typedef struct packed {logic v; logic [T-1:0] s0, s1, d; logic r0, r1;} e_t; e_t q [N]; e_t n [N]; logic [N-1:0] age [N]; logic [N-1:0] rq, gr; logic [4:0] fr; logic hf;
  always_comb begin hf = 0; fr = 0; for (int i = N-1; i >= 0; i--) if (!q[i].v) begin fr = 5'(i); hf = 1; end full = ~hf; end
  always_comb for (int i = 0; i < N; i++) begin rq[i] = q[i].v & q[i].r0 & q[i].r1; end
  always_comb for (int i = 0; i < N; i++) gr[i] = rq[i] & ~|(age[i] & rq);
  always_comb begin ov = |rq; od = 0; for (int i = 0; i < N; i++) if (gr[i]) od |= q[i].d; end
  always_comb begin n = q; if (iv & hf) begin n[fr] = '{v: 1, s0: s0, s1: s1, d: d, r0: r0, r1: r1}; end
    for (int i = 0; i < N; i++) begin if (gr[i] & rdy) n[i].v = 0; for (int b = 0; b < B; b++) begin if (wv[b] && wt[b] == n[i].s0) n[i].r0 = 1; if (wv[b] && wt[b] == n[i].s1) n[i].r1 = 1; end end end
  always_ff @(posedge clk) if (rst) begin for (int i = 0; i < N; i++) begin q[i] <= '0; age[i] <= '0; end end else begin q <= n; if (iv & hf) begin for (int j = 0; j < N; j++) begin age[fr][j] <= q[j].v; age[j][fr] <= 0; end end end
endmodule
