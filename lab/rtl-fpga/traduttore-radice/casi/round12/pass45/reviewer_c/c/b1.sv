// top b1_noc
// top b1_ring
// top b1_vc
package b1_p; localparam int XW=2,YW=2; typedef enum logic [2:0] {L,N,S,E,W} dir_e;
 typedef struct packed {logic [XW-1:0] x; logic [YW-1:0] y;} co_t; typedef struct packed {logic head,tail; co_t dst; logic [9:0] pl;} fl_t;
 function automatic dir_e route(input co_t me, input co_t d); if (d.x>me.x) return E; if (d.x<me.x) return W; if (d.y>me.y) return N; return d.y<me.y ? S : L; endfunction
endpackage
module b1_noc import b1_p::*; #(parameter co_t ME='{x:1,y:2})(input logic clk,rst_n, input fl_t [4:0] fi, input logic [4:0] vi, output logic [4:0] ri, output fl_t [4:0] fo, output logic [4:0] vo, input logic [4:0] ro);
 fl_t q [5][2]; logic [1:0] n [5]; dir_e [4:0] rt, hold; logic [4:0][4:0] rq,gn; logic [4:0][2:0] ptr; logic [4:0] lock; dir_e [4:0] own; logic [4:0] pop;
 for (genvar p=0;p<5;p++) begin : in
  assign ri[p]=n[p]<2; assign rt[p]=q[p][0].head ? route(ME,q[p][0].dst) : hold[p];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin n[p]<=0; q[p]<='{2{'0}}; hold[p]<=L; end else begin
   if (n[p]!=0 && q[p][0].head) hold[p]<=rt[p];
   unique case ({vi[p]&ri[p],pop[p]}) 2'b10: begin q[p][n[p][0]]<=fi[p]; n[p]<=n[p]+1; end 2'b01: begin q[p][0]<=q[p][1]; n[p]<=n[p]-1; end 2'b11: begin q[p][0]<= n[p]==1 ? fi[p] : q[p][1]; if (n[p]==2) q[p][1]<=fi[p]; end default: ; endcase end
 end
 always_comb begin rq='0; for (int i=0;i<5;i++) if (n[i]!=0) rq[rt[i]][i]=1; end
 always_comb begin gn='0; pop='0; vo='0; fo='0;
  for (int o=0;o<5;o++) begin
   if (lock[o]) gn[o][own[o]]=rq[o][own[o]]; else for (int k=0;k<5;k++) begin int j; j=int'(ptr[o])+k; if (j>=5) j-=5; if (rq[o][j] && q[j][0].head) begin gn[o][j]=1; break; end end
   for (int i=0;i<5;i++) if (gn[o][i]) begin fo[o]=q[i][0]; vo[o]=1; if (ro[o]) pop[i]=1; end end end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin lock<='0; ptr<='0; own<='{default:L}; end else for (int o=0;o<5;o++) if (vo[o]&&ro[o]) begin lock[o]<=!fo[o].tail; for (int i=0;i<5;i++) if (gn[o][i]) begin own[o]<=dir_e'(i); if (fo[o].tail) ptr[o]<= i==4 ? 0 : 3'(i+1); end end
endmodule
module b1_ring #(parameter N=4,W=9)(input logic clk,rst, input logic [N-1:0] iv, input logic [N-1:0][W-1:0] id, input logic [N-1:0][$clog2(N)-1:0] dst, output logic [N-1:0] ir,ov, output logic [N-1:0][W-1:0] od);
 typedef struct packed {logic v; logic [$clog2(N)-1:0] t; logic [W-1:0] d;} s_t; s_t [N-1:0] r; s_t [N-1:0] nx;
 always_comb for (int i=0;i<N;i++) begin automatic s_t up = r[(i+N-1)%N]; ov[i]=up.v && up.t==i; od[i]=up.d; ir[i]=!up.v||ov[i]; nx[i]= ir[i] ? '{v:iv[i],t:dst[i],d:id[i]} : up; end
 always_ff @(posedge clk) if (rst) foreach (r[i]) r[i].v<=0; else r<=nx;
endmodule
module b1_vc #(parameter VC=4,CR=3)(input logic clk,rst_n, input logic [VC-1:0] rq, input logic [VC-1:0] cri, output logic [VC-1:0] gr, output logic [VC-1:0][$clog2(CR+1)-1:0] cr, output logic err);
 logic [VC-1:0] ok, msk, mr; assign ok = rq & {(cr[3]!=0),(cr[2]!=0),(cr[1]!=0),(cr[0]!=0)}; assign mr=ok&msk;
 assign gr = |mr ? mr & (~mr+1'b1) : ok & (~ok+1'b1);
 always_ff @(posedge clk or negedge rst_n) if (~rst_n) begin cr<={VC{2'(CR)}}; msk<='1; err<=0; end else begin
  if (|gr) msk <= ~(gr | (gr-1'b1)); for (int v=0;v<VC;v++) case ({gr[v],cri[v]}) 2'b10: cr[v]<=cr[v]-1; 2'b01: if (cr[v]==CR) err<=1; else cr[v]<=cr[v]+1; endcase end
endmodule
