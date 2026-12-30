module bk #(B=16, P=16, A=6, W=32) (input clk, rst, input [P-1:0] v, wr, input [P-1:0][A+3:0] ad, input [P-1:0][W-1:0] wd, output logic [P-1:0] rdy, rv, output logic [P-1:0][W-1:0] rd); // banked scratchpad, hash of the bank
 logic [W-1:0] m [B][1<<A]; logic [P-1:0][3:0] bn; logic [B-1:0][P-1:0] rq, gn; logic [B-1:0][3:0] rr; logic [B-1:0][W-1:0] q; logic [P-1:0][3:0] b1; logic [B-1:0] en, we; logic [B-1:0][A-1:0] a; logic [B-1:0][W-1:0] di;
 always_comb begin for (int p=0;p<P;p++) bn[p] = ad[p][3:0] ^ ad[p][7:4]; rq = '0; for (int p=0;p<P;p++) rq[bn[p]][p] = v[p]; rdy = '0;
  for (int b=0;b<B;b++) begin gn[b] = '0; for (int k=0;k<P;k++) begin automatic logic [3:0] i = rr[b] + k; if (rq[b][i]) begin gn[b][i] = 1; break; end end en[b] = |rq[b]; we[b] = |(gn[b] & wr); a[b] = '0; di[b] = '0; for (int p=0;p<P;p++) if (gn[b][p]) begin a[b] |= ad[p][A+3:4]; di[b] |= wd[p]; rdy[p] = 1; end end end
 for (genvar b=0;b<B;b++) always_ff @(posedge clk) begin if (en[b]) begin if (we[b]) m[b][a[b]] <= di[b]; else q[b] <= m[b][a[b]]; end if (rst) rr[b] <= 0; else if (en[b]) rr[b] <= rr[b] + 1; end
 always_ff @(posedge clk) begin b1 <= bn; rv <= rdy & ~wr; end always_comb for (int p=0;p<P;p++) rd[p] = q[b1[p]];
endmodule
