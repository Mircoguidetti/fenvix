package n; localparam P=5,V=2,D=4; typedef struct packed {logic [1:0] t; logic vc; logic [2:0] x,y; logic [63:0] d;} f_t; endpackage
module rt import n::*; #(parameter int X=0,Y=0)(input clk, rst_n, input logic [P-1:0] iv, input f_t [P-1:0] id, output logic [P-1:0][V-1:0] cr_o, output logic [P-1:0] ov, output f_t [P-1:0] od, input logic [P-1:0][V-1:0] cr_i);
 f_t buf_ [P][V][D]; logic [P-1:0][V-1:0][1:0] wp, rp; logic [P-1:0][V-1:0][2:0] cnt, cred; logic [P-1:0][V-1:0] hv, act; logic [P-1:0][V-1:0][2:0] rt_, rr; f_t hd [P][V];
 logic [P-1:0][P-1:0][V-1:0] rq, gr; logic [P-1:0][3:0] ptr; logic [P-1:0][V-1:0] pop;
 function automatic logic [2:0] xy(input f_t f); if (f.x>X) return 1; if (f.x<X) return 2; if (f.y>Y) return 3; if (f.y<Y) return 4; return 0; endfunction
 for (genvar p=0;p<P;p++) for (genvar v=0;v<V;v++) begin : q assign hd[p][v]=buf_[p][v][rp[p][v]]; assign hv[p][v]=cnt[p][v]!=0; assign rr[p][v] = hd[p][v].t[0] ? xy(hd[p][v]) : rt_[p][v];
  always_ff @(posedge clk) if (iv[p] && id[p].vc==v) buf_[p][v][wp[p][v]]<=id[p];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wp[p][v]<=0; rp[p][v]<=0; cnt[p][v]<=0; cred[p][v]<=D; rt_[p][v]<=0; cr_o[p][v]<=0; end else begin automatic logic pu = iv[p] && id[p].vc==v; if (pu) wp[p][v]<=wp[p][v]+1; if (pop[p][v]) begin rp[p][v]<=rp[p][v]+1; if (hd[p][v].t[0]) rt_[p][v]<=rr[p][v]; end cnt[p][v]<=cnt[p][v]+pu-pop[p][v]; cr_o[p][v]<=pop[p][v]; cred[p][v]<=cred[p][v]+cr_i[p][v]-(ov[p]&&od[p].vc==v); end end
 always_comb begin gr='0; pop='0; ov='0; od='0; rq='0; for (int o=0;o<P;o++) begin for (int i=0;i<P;i++) for (int v=0;v<V;v++) rq[o][i][v] = hv[i][v] && rr[i][v]==o && cred[o][v]!=0;
  for (int k=0;k<P*V;k++) begin automatic int j=(int'(ptr[o])+k)%(P*V); if (!ov[o] && rq[o][j/V][j%V] && pop[j/V]=='0) begin ov[o]=1; gr[o][j/V][j%V]=1; od[o]=hd[j/V][j%V]; pop[j/V][j%V]=1; end end end end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) ptr<='0; else for (int o=0;o<P;o++) for (int i=0;i<P*V;i++) if (gr[o][i/V][i%V]) ptr[o]<= i==P*V-1?0:4'(i+1);
endmodule
module t import n::*; #(parameter W=2,H=2)(input clk, rst_n, input [H-1:0][W-1:0] iv, input f_t [H-1:0][W-1:0] id, output logic [H-1:0][W-1:0] ov, output f_t [H-1:0][W-1:0] od, output logic [H-1:0][W-1:0][V-1:0] ic, input [H-1:0][W-1:0][V-1:0] oc);
 logic [P-1:0] v [H][W], z [H][W]; f_t [P-1:0] d [H][W], e [H][W]; logic [P-1:0][V-1:0] c [H][W], b [H][W];
 for (genvar y=0;y<H;y++) for (genvar x=0;x<W;x++) begin : g rt #(x,y) u(clk,rst_n,v[y][x],d[y][x],c[y][x],z[y][x],e[y][x],b[y][x]);
  assign v[y][x][0]=iv[y][x], d[y][x][0]=id[y][x], ic[y][x]=c[y][x][0], ov[y][x]=z[y][x][0], od[y][x]=e[y][x][0], b[y][x][0]=oc[y][x];
  if (x<W-1) assign v[y][x][1]=z[y][x+1][2], d[y][x][1]=e[y][x+1][2], b[y][x][1]=c[y][x+1][2]; else assign v[y][x][1]=0, d[y][x][1]='0, b[y][x][1]='0;
  if (x>0) assign v[y][x][2]=z[y][x-1][1], d[y][x][2]=e[y][x-1][1], b[y][x][2]=c[y][x-1][1]; else assign v[y][x][2]=0, d[y][x][2]='0, b[y][x][2]='0;
  if (y<H-1) assign v[y][x][3]=z[y+1][x][4], d[y][x][3]=e[y+1][x][4], b[y][x][3]=c[y+1][x][4]; else assign v[y][x][3]=0, d[y][x][3]='0, b[y][x][3]='0;
  if (y>0) assign v[y][x][4]=z[y-1][x][3], d[y][x][4]=e[y-1][x][3], b[y][x][4]=c[y-1][x][3]; else assign v[y][x][4]=0, d[y][x][4]='0, b[y][x][4]='0; end
endmodule
