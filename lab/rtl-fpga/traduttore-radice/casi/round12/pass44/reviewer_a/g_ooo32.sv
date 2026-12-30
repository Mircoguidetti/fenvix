typedef struct packed {logic v, r1, r2; logic [5:0] t, s1, s2; logic [31:0] p;} ent_t;
module ooo(input clk, rst_n, input dv, input ent_t d, input wv, input [5:0] wt, output logic iv, output ent_t io, output logic full);
 ent_t [31:0] q, qn; always_comb begin qn=q; iv=0; io='0; full=1;
  for (int i=0;i<32;i++) begin if (wv && qn[i].s1==wt) qn[i].r1=1; if (wv && qn[i].s2==wt) qn[i].r2=1; end
  for (int i=0;i<32;i++) if (qn[i].v && qn[i].r1 && qn[i].r2 && !iv) begin iv=1; io=qn[i]; qn[i].v=0; end
  for (int i=0;i<31;i++) if (!qn[i].v) begin qn[i]=qn[i+1]; qn[i+1].v=0; end
  for (int i=0;i<32;i++) if (!qn[i].v) begin full=0; if (dv) begin qn[i]=d; qn[i].v=1; end break; end end
 always_ff @(posedge clk or negedge rst_n) if(!rst_n) q<='0; else q<=qn; endmodule
