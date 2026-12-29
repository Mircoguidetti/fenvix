module iq #(parameter int D=48, NW=4, NI=3, PW=7) (input logic clk, rst_n, flush, input logic [NW-1:0] dv, input logic [NW-1:0][2:0][PW-1:0] ds, input logic [NW-1:0][2:0] dr, input logic [NW-1:0][31:0] dop, input logic [NI-1:0] wv, input logic [NI-1:0][PW-1:0] wt, output logic [NI-1:0] iv, output logic [NI-1:0][31:0] iop, output logic full);
 typedef struct packed {logic v; logic [2:0] r; logic [2:0][PW-1:0] s; logic [31:0] op;} e_t; e_t [D-1:0] q, n; logic [D-1:0][D-1:0] age, age_n; logic [D-1:0] rdy, fr; logic [NW-1:0][D-1:0] al; logic [NI-1:0][D-1:0] sel;
 always_comb begin for (int i=0;i<D;i++) begin rdy[i] = q[i].v & (&q[i].r); fr[i] = ~q[i].v; end
  begin logic [D-1:0] f; f = fr; al='0; for (int w=0;w<NW;w++) if (dv[w]) begin for (int i=0;i<D;i++) if (f[i]) begin al[w][i]=1; f[i]=0; break; end end end
  begin logic [D-1:0] rq; rq = rdy; for (int p=0;p<NI;p++) begin for (int i=0;i<D;i++) sel[p][i] = rq[i] & ~|(rq & age[i]); rq &= ~sel[p]; end end
  for (int p=0;p<NI;p++) begin iv[p] = |sel[p]; iop[p]='0; for (int i=0;i<D;i++) iop[p] |= {32{sel[p][i]}} & q[i].op; end
  n = q; age_n = age; for (int i=0;i<D;i++) begin for (int s=0;s<3;s++) for (int p=0;p<NI;p++) if (wv[p] && wt[p]==q[i].s[s]) n[i].r[s]=1; for (int p=0;p<NI;p++) if (sel[p][i]) begin n[i].v=0; for (int k=0;k<D;k++) age_n[k][i]=0; end
   for (int w=0;w<NW;w++) if (al[w][i]) begin n[i]='{v:1'b1,r:dr[w],s:ds[w],op:dop[w]}; age_n[i] = ~fr; for (int x=0;x<w;x++) age_n[i] |= al[x]; end end full = $countones(fr) < NW; end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin q<='0; age<='0; end else if (flush) begin for (int i=0;i<D;i++) q[i].v<=0; age<='0; end else begin q<=n; age<=age_n; end endmodule
