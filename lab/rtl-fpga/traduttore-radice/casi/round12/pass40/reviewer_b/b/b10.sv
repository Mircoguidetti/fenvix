// ring noc router with struct arrays, vc buffers
package np; parameter VC=2,D=4; typedef struct packed {logic [1:0] dst; logic vc; logic hd,tl; logic [7:0] pl;} fl_t; typedef struct packed {logic v; fl_t f;} lk_t; endpackage
module vcb import np::*; (input clk, rst_n, input lk_t i, output logic [VC-1:0] cr, output fl_t [VC-1:0] h, output logic [VC-1:0] ne, input [VC-1:0] pop);
 fl_t q [VC][D]; logic [VC-1:0][$clog2(D):0] w,r;
 always_comb foreach (ne[k]) begin ne[k]=w[k]!=r[k]; h[k]=q[k][r[k][$clog2(D)-1:0]]; end
 always_ff @(posedge clk or negedge rst_n) if(!rst_n) begin w<='0; r<='0; cr<='0; end else begin cr<=pop; if (i.v) begin q[i.f.vc][w[i.f.vc][$clog2(D)-1:0]]<=i.f; w[i.f.vc]<=w[i.f.vc]+1'b1; end for (int k=0;k<VC;k++) if (pop[k]) r[k]<=r[k]+1'b1; end
endmodule
module b10 import np::*; #(parameter logic [1:0] ID=2)(input clk, rst_n, input lk_t [1:0] in, output lk_t [1:0] out, output logic [1:0][VC-1:0] cr, input [1:0][VC-1:0] cri);
 fl_t [1:0][VC-1:0] h; logic [1:0][VC-1:0] ne, pop; logic [1:0][VC-1:0][2:0] cd; logic [1:0] pri;
 for (genvar p=0;p<2;p++) vcb u(.clk,.rst_n,.i(in[p]),.cr(cr[p]),.h(h[p]),.ne(ne[p]),.pop(pop[p]));
 lk_t [1:0] nx; always_comb begin pop='0; nx='0; for (int o=0;o<2;o++) begin for (int j=0;j<4;j++) begin automatic logic [1:0] s = 2'(j)+{pri[o],1'b0}; if (!nx[o].v && ne[s[1]][s[0]] && cd[o][s[0]]!=0 && ((h[s[1]][s[0]].dst==ID) == (o==0)) && !pop[s[1]][s[0]]) begin nx[o].v=1; nx[o].f=h[s[1]][s[0]]; pop[s[1]][s[0]]=1; end end end end
 always_ff @(posedge clk or negedge rst_n) if(!rst_n) begin out<='0; pri<='0; for(int o=0;o<2;o++) for(int k=0;k<VC;k++) cd[o][k]<=3'(D); end else begin out<=nx; for (int o=0;o<2;o++) begin if (nx[o].v) pri[o]<=~pri[o]; for(int k=0;k<VC;k++) cd[o][k]<=cd[o][k]+3'(cri[o][k])-3'(nx[o].v&&nx[o].f.vc==k); end end
endmodule
