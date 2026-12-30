module g4 #(parameter N = 64, P = 4)(input clk, rst_n, input [P-1:0] av, input [P-1:0][5:0] at, input [P-1:0][31:0] ad, input [P-1:0] wv, input [P-1:0][5:0] wt, input [P-1:0][31:0] wd, input [5:0] hd, output logic [31:0] q, output logic r, full);
 typedef struct packed {logic busy, r1, r2; logic [5:0] t1, t2; logic [31:0] v1, v2;} e_t; e_t rs [N];
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int i = 0; i < N; i++) rs[i] <= '0; else begin
  for (int i = 0; i < N; i++) for (int p = 0; p < P; p++) if (rs[i].busy && wv[p]) begin if (!rs[i].r1 && rs[i].t1 == wt[p]) begin rs[i].r1 <= 1; rs[i].v1 <= wd[p]; end if (!rs[i].r2 && rs[i].t2 == wt[p]) begin rs[i].r2 <= 1; rs[i].v2 <= wd[p]; end end
  for (int p = 0; p < P; p++) if (av[p]) rs[at[p]] <= '{busy: 1, r1: 0, r2: ad[p][0], t1: ad[p][5:0], t2: ad[p][11:6], v1: 0, v2: ad[p]}; if (rs[hd].r1 & rs[hd].r2) rs[hd].busy <= 0; end
 assign q = rs[hd].v1 + rs[hd].v2; assign r = rs[hd].busy & rs[hd].r1; always_comb begin full = 1; for (int i = 0; i < N; i++) if (!rs[i].busy) full = 0; end
endmodule
