package h1p; typedef enum logic [1:0] {IDLE,RD,SEND,DONE} st_e; typedef struct packed {logic [15:0] a; logic [7:0] l; logic e;} desc_t; endpackage
interface axis #(parameter W=32)(input logic clk); logic v, r; logic [W-1:0] d; logic [W/8-1:0] k; logic l; modport m(output v,d,k,l, input r); modport s(input v,d,k,l, output r); endinterface
module skid #(parameter W=32)(input clk, rst_n, axis.s i, axis.m o);
 logic f; logic [W-1:0] bd; logic [W/8-1:0] bk; logic bl; assign i.r = !f;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin f<=0; o.v<=0; o.d<='0; o.k<='0; o.l<=0; end else begin
  if (o.r || !o.v) begin if (f) begin {o.d,o.k,o.l} <= {bd,bk,bl}; o.v<=1; f<=0; end else begin {o.d,o.k,o.l} <= {i.d,i.k,i.l}; o.v<=i.v; end end
  else if (i.v && !f) begin {bd,bk,bl} <= {i.d,i.k,i.l}; f<=1; end end
endmodule
module dma import h1p::*; #(parameter N=4)(input clk, rst_n, input cfg_we, input [3:0] ca, input [31:0] cd, axis.m o, output logic [31:0] rd, output st_e st);
 desc_t [N-1:0] q; logic [$clog2(N)-1:0] p; logic [7:0] c; logic [31:0] mem [64]; logic [31:0] rq;
 initial for (int i=0;i<64;i++) mem[i] = i*32'h01010101;
 always_ff @(posedge clk) begin rq <= mem[q[p].a[5:0]+c[5:0]]; if (cfg_we && ca[3]) for (int b=0;b<4;b++) if (ca[b%3]) mem[cd[29:24]][8*b+:8] <= cd[8*b+:8]; end
 always_ff @(posedge clk or negedge rst_n) if(!rst_n) begin q<='0; p<=0; c<=0; st<=IDLE; end else begin
  if (cfg_we && !ca[3]) unique case (ca[2]) 0: q[ca[1:0]].a <= cd[15:0]; 1: {q[ca[1:0]].l, q[ca[1:0]].e} <= {cd[7:0], cd[31]}; endcase
  unique case (st) IDLE: if (q[p].e && q[p].l!=0) begin st<=RD; c<=0; end else p<=p+1;
   RD: st<=SEND; SEND: if (o.v && o.r) begin if (c+1==q[p].l) begin st<=DONE; q[p].e<=0; end else begin c<=c+1; st<=RD; end end
   DONE: begin p<=p+1; st<=IDLE; end endcase end
 assign o.v = st==SEND; assign o.d = rq; assign o.k = '1 >> (4'(c[1:0])); assign o.l = c+1==q[p].l; assign rd = {st, q[ca[1:0]]};
endmodule
module h1(input clk, rst_n, cfg_we, input [3:0] ca, input [31:0] cd, input r, output v, output [31:0] d, output [3:0] k, output l, output [31:0] rd, output [1:0] st);
 axis a(clk), b(clk); h1p::st_e s; dma u(.clk,.rst_n,.cfg_we,.ca,.cd,.o(a),.rd,.st(s)); skid x(.clk,.rst_n,.i(a),.o(b)); assign st=s; assign {v,d,k,l}={b.v,b.d,b.k,b.l}; assign b.r=r; endmodule
