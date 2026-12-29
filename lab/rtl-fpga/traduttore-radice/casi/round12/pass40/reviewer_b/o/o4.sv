// bank arbiter: 4 masters 4 banks, structs in unpacked arrays through module ports, atomic add
package bp; typedef struct packed {logic v; logic we; logic amo; logic [5:0] a; logic [15:0] d;} rq_t; typedef struct packed {logic v; logic [15:0] d;} rs_t; endpackage
module bank import bp::*; (input clk, input rq_t q, output rs_t s); logic [15:0] m [16]; logic v2; logic [3:0] a2; logic [15:0] d2; rs_t r; always_ff @(posedge clk) begin r.v<=q.v&~q.we; r.d<=m[q.a[5:2]]; v2<=q.v&q.amo&~q.we; a2<=q.a[5:2]; d2<=q.d; if (v2) m[a2]<=r.d+d2; if (q.v&q.we) m[q.a[5:2]]<=q.d; end assign s=r; endmodule
module o4 import bp::*; (input clk, rst_n, input rq_t [3:0] rq, output logic [3:0] g, output rs_t [3:0] rs); rq_t bq [4]; rs_t bs [4]; logic [1:0] p [4]; logic [1:0] w [4], wq [4]; logic [3:0] wv;
 always_comb begin g='0; for (int b=0;b<4;b++) begin bq[b]='0; w[b]=0; wv[b]=0; for (int i=3;i>=0;i--) begin automatic logic [1:0] k=p[b]+2'(i); if (rq[k].v && rq[k].a[1:0]==b) begin bq[b]=rq[k]; w[b]=k; wv[b]=1; end end if (wv[b]) g[w[b]]=1; end rs='0; for (int b=0;b<4;b++) if (bs[b].v) rs[wq[b]]=bs[b]; end
 for (genvar b=0;b<4;b++) begin bank u(.clk,.q(bq[b]),.s(bs[b])); always_ff @(posedge clk or negedge rst_n) if(!rst_n) begin p[b]<=0; wq[b]<=0; end else begin wq[b]<=w[b]; if (wv[b]) p[b]<=w[b]+1; end end
endmodule
