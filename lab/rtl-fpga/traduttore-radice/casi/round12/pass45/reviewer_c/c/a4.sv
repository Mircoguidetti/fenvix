// top a4_spm
// top a4_dma
// top a4_be
// scratchpad with banks and round robin, dma with descriptors, byte enable + parity
interface a4_if #(parameter AW=8, DW=32); logic req,we,gnt,rv; logic [AW-1:0] a; logic [DW-1:0] wd,rd; logic [DW/8-1:0] be;
 modport m(output req,we,a,wd,be, input gnt,rv,rd); modport s(input req,we,a,wd,be, output gnt,rv,rd); endinterface
module a4_bank #(parameter AW=6,DW=32)(input logic clk,en,we, input logic [AW-1:0] a, input logic [DW-1:0] d, input logic [DW/8-1:0] be, output logic [DW-1:0] q);
 (* ram_style="block" *) logic [DW/8-1:0][7:0] mem [0:(1<<AW)-1];
 always_ff @(posedge clk) if (en) begin if (we) for (int i=0;i<DW/8;i++) if (be[i]) mem[a][i]<=d[8*i+:8]; q<=mem[a]; end
endmodule
module a4_xb #(parameter M=3,B=4)(input logic clk,rst_n, a4_if.s p [M]);
 logic [M-1:0] rq,we; logic [M-1:0][7:0] ad; logic [M-1:0][31:0] wd; logic [M-1:0][3:0] be; logic [B-1:0][M-1:0] g; logic [B-1:0][31:0] q; logic [B-1:0][1:0] rr; logic [M-1:0][1:0] sel; logic [M-1:0] v;
 for (genvar i=0;i<M;i++) begin : pt assign rq[i]=p[i].req, we[i]=p[i].we, ad[i]=p[i].a, wd[i]=p[i].wd, be[i]=p[i].be, p[i].rd=q[sel[i]], p[i].rv=v[i];
  always_comb begin p[i].gnt=0; for (int b=0;b<B;b++) p[i].gnt |= g[b][i]; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) v[i]<=0; else begin v[i]<=p[i].gnt & ~we[i]; sel[i]<=ad[i][1:0]; end end
 for (genvar b=0;b<B;b++) begin : bk
  logic [1:0] w; logic [M-1:0] r;
  always_comb begin for (int i=0;i<M;i++) r[i]=rq[i] && ad[i][1:0]==b; g[b]='0; w='0; for (int k=M-1;k>=0;k--) begin automatic int j=(int'(rr[b])+k)%M; if (r[j]) begin g[b]='0; g[b][j]=1; w=2'(j); end end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) rr[b]<=0; else if (|r) rr[b]<= w==M-1 ? 0 : w+1;
  a4_bank #(.AW(6)) u(.clk,.en(|g[b]),.we(we[w]),.a(ad[w][7:2]),.d(wd[w]),.be(be[w]),.q(q[b]));
 end
endmodule
module a4_spm(input logic clk,rst_n, input logic [2:0] req,we, input logic [2:0][7:0] a, input logic [2:0][31:0] wd, input logic [2:0][3:0] be, output logic [2:0] gnt,rv, output logic [2:0][31:0] rd);
 a4_if #(.AW(8),.DW(32)) i [3] ();
 for (genvar k=0;k<3;k++) begin assign i[k].req=req[k], i[k].we=we[k], i[k].a=a[k], i[k].wd=wd[k], i[k].be=be[k], gnt[k]=i[k].gnt, rv[k]=i[k].rv, rd[k]=i[k].rd; end
 a4_xb x(.clk,.rst_n,.p(i));
endmodule
module a4_dma(input logic clk,rst_n, input logic dv, input logic [95:0] desc, output logic dr, output logic arv, input logic arr, output logic [31:0] ara, output logic [7:0] arl, output logic done, output logic [15:0] err);
 typedef struct packed {logic [31:0] src; logic [31:0] dst; union packed {logic [31:0] raw; struct packed {logic irq; logic [6:0] rs; logic [23:0] len;} f;} u;} d_t;
 typedef enum {IDLE,CALC,REQ,FIN} st_e; st_e s,n; d_t d; logic [23:0] left; logic [31:0] ad; logic [12:0] to4k; logic [23:0] chunk;
 assign to4k=13'h1000-{1'b0,ad[11:0]}; always_comb begin chunk=24'd256; if (chunk>left) chunk=left; if (chunk>to4k) chunk=24'(to4k); end
 always_comb begin n=s; dr=0; done=0; case (s) IDLE: begin dr=1; if (dv) n=CALC; end CALC: n = left==0 ? FIN : REQ; REQ: if (arr) n=CALC; FIN: begin done=d.u.f.irq; n=IDLE; end default: n=IDLE; endcase end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin s<=IDLE; d<='0; left<='0; ad<='0; err<='0; end else begin s<=n;
  if (dr&dv) begin d<=desc; left<=24'(desc[11:0]); ad<=desc[95:64]; if (desc[30:24]!=0) err<=err+1; end
  if (arv&arr) begin left<=left-chunk; ad<=ad+32'(chunk); end end
 assign arv=s==REQ, ara=ad, arl=8'((chunk+3)/4-1);
endmodule
module a4_be #(parameter W=64)(input logic clk, input logic we, input logic [4:0] wa,ra, input logic [W-1:0] d, input logic [W/8-1:0] be, output logic [W-1:0] q, output logic perr);
 logic [W/8-1:0][8:0] m [32]; logic [W/8-1:0][8:0] r;
 always_ff @(posedge clk) begin for (int i=0;i<W/8;i++) if (we&be[i]) m[wa][i] <= {^d[i*8+:8],d[i*8+:8]}; r <= m[ra]; if (we && wa==ra) foreach (be[i]) if (be[i]) r[i] <= {^d[i*8+:8],d[i*8+:8]}; end
 always_comb begin perr=0; for (int i=0;i<W/8;i++) begin q[i*8+:8]=r[i][7:0]; perr|=^r[i]; end end
endmodule
