module q64_4 #(parameter N=64, P=4, L=$clog2(N))(input clk, rst_n, input [P-1:0] av, wv, input [P-1:0][6:0] ad, wt, s1, s2, input [P-1:0][L-1:0] idx, input [P-1:0] cp, output logic [N-1:0] rdy, output logic [P-1:0][6:0] o);
 typedef struct packed {logic v; logic [6:0] d, s1, s2; logic r1, r2;} e_t; e_t q[N], n[N];
 always_comb begin n = q;
  for (int i=0;i<N;i++) for (int p=0;p<P;p++) if (n[i].v && wv[p]) begin if (n[i].s1 == wt[p]) n[i].r1 = 1; if (n[i].s2 == wt[p]) n[i].r2 = 1; end
  for (int p=0;p<P;p++) begin if (cp[p]) n[idx[p]].v = 0; if (av[p]) n[idx[p]] = '{v:1, d:ad[p], s1:s1[p], s2:s2[p], r1:0, r2:0}; end end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int i=0;i<N;i++) q[i] <= '0; else for (int i=0;i<N;i++) q[i] <= n[i];
 always_comb for (int i=0;i<N;i++) rdy[i] = q[i].v & q[i].r1 & q[i].r2; always_comb for (int p=0;p<P;p++) o[p] = q[idx[p]].d;
endmodule
