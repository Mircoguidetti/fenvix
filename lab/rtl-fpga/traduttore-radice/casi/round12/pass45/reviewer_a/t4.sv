module t4 #(parameter N = 4, P = 4)(input clk, rst_n, input [P-1:0] iv, wv, input [P-1:0][7:0] tag, wt, s1, s2, input fl, output logic [P-1:0] ov, output logic [P-1:0][7:0] ot);
 typedef struct packed {logic v, r1, r2; logic [7:0] t, a, b; logic [63:0] age;} e_t; e_t q [N], n [N]; logic [7:0] tl;
 always_comb begin n = q; ov = '0; ot = '0;
  for (int i = 0; i < N; i++) for (int p = 0; p < P; p++) if (wv[p]) begin if (n[i].a == wt[p]) n[i].r1 = 1; if (n[i].b == wt[p]) n[i].r2 = 1; end
  for (int p = 0; p < P; p++) for (int i = 0; i < N; i++) if (!ov[p] && n[i].v && n[i].r1 && n[i].r2) begin ov[p] = 1; ot[p] = n[i].t; n[i].v = 0; end
  for (int p = 0; p < P; p++) if (iv[p]) for (int i = 0; i < N; i++) if (!n[i].v) begin n[i] = '{v: 1, r1: 0, r2: s2[p] == 0, t: tag[p], a: s1[p], b: s2[p], age: '0}; break; end
  if (fl) for (int i = 0; i < N; i++) n[i].v = 0; end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) q <= '{default:'0}; else q <= n;
endmodule
