module s9 #(parameter N=32, P=4)(input clk, rst_n, input [P-1:0] av, wv, input [P-1:0][5:0] ad, wt, src, input [P-1:0][4:0] idx, input [P-1:0] cp, output logic [N-1:0] rdy, output logic [P-1:0][5:0] o);
 typedef struct packed {logic v; logic [5:0] d, s1, s2; logic r1, r2; logic [31:0] pc;} e_t; e_t [N-1:0] q, n;
 always_comb begin n = q; for (int i=0;i<N;i++) for (int p=0;p<P;p++) begin if (wv[p] && n[i].v && n[i].s1 == wt[p]) n[i].r1 = 1; if (wv[p] && n[i].v && n[i].s2 == wt[p]) n[i].r2 = 1; end
  for (int p=0;p<P;p++) begin if (av[p]) begin n[idx[p]] = '{v:1, d:ad[p], s1:src[p], s2:ad[p]^6'(p), r1:0, r2:0, pc:32'(p)}; end if (cp[p]) n[idx[p]].v = 0; end end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) q <= 0; else q <= n;
 always_comb for (int i=0;i<N;i++) rdy[i] = q[i].v & q[i].r1 & q[i].r2; always_comb for (int p=0;p<P;p++) o[p] = q[idx[p]].d ^ q[idx[p]].pc[5:0];
endmodule
