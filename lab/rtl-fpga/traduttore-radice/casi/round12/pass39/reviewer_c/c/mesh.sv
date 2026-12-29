// 3x3 mesh routers XY, credit based, using unpacked arrays of ports, unconnected edges tied
package mp; parameter X=3,Y=3; typedef struct packed {logic [1:0] x; logic [1:0] y; logic [11:0] d;} fl_t; endpackage
module rt import mp::*; #(parameter int MX=0,MY=0)(input clk,rst, input fl_t i [5], input iv [5], output logic ic [5], output fl_t o [5], output logic ov [5], input oc [5]);
 fl_t b [5][2]; logic [1:0] n [5]; logic w [5], r [5]; logic [2:0] rt [5]; logic [2:0] pr; logic [1:0] cr [5]; logic [4:0] pop; logic [4:0][4:0] g;
 for (genvar p=0;p<5;p++) begin wire fl_t h=b[p][r[p]]; assign rt[p]= h.x>MX?3'd1: h.x<MX?3'd2: h.y>MY?3'd3: h.y<MY?3'd4:3'd0;
  always_ff @(posedge clk) begin ic[p]<=pop[p]&~rst; if (rst) begin n[p]<=0; w[p]<=0; r[p]<=0; end else begin if (iv[p]) begin b[p][w[p]]<=i[p]; w[p]<=~w[p]; end if (pop[p]) r[p]<=~r[p]; n[p]<=n[p]+iv[p]-pop[p]; end end end
 always_comb begin g='0; pop='0; for (int q=0;q<5;q++) begin automatic logic f=0; for (int k=0;k<5;k++) begin automatic int p=(k+pr)%5; if (!f && n[p]!=0 && rt[p]==q && cr[q]!=0) begin f=1; g[q][p]=1; pop[p]=1; end end end end
 always_ff @(posedge clk) begin if (rst) pr<=0; else pr<= pr==4?0:pr+1;
  for (int q=0;q<5;q++) begin ov[q]<=|g[q]&~rst; for (int p=0;p<5;p++) if (g[q][p]) o[q]<=b[p][r[p]]; if (rst) cr[q]<=2; else cr[q]<=cr[q]-(|g[q])+oc[q]; end end
endmodule
module mesh import mp::*;(input clk,rst, input fl_t [X*Y-1:0] in, input [X*Y-1:0] iv, output logic [X*Y-1:0] ic, output fl_t [X*Y-1:0] o, output logic [X*Y-1:0] ov);
 fl_t li [X][Y][5], lo [X][Y][5]; logic vi [X][Y][5], vo [X][Y][5], ci [X][Y][5], co [X][Y][5];
 for (genvar x=0;x<X;x++) for (genvar y=0;y<Y;y++) begin : n
  rt #(x,y) r(clk,rst,li[x][y],vi[x][y],co[x][y],lo[x][y],vo[x][y],ci[x][y]);
  assign li[x][y][0]=in[x*Y+y]; assign vi[x][y][0]=iv[x*Y+y]; assign ic[x*Y+y]=co[x][y][0]; assign o[x*Y+y]=lo[x][y][0]; assign ov[x*Y+y]=vo[x][y][0]; assign ci[x][y][0]=vo[x][y][0];
  if (x<X-1) begin assign li[x][y][1]=lo[x+1][y][2]; assign vi[x][y][1]=vo[x+1][y][2]; assign ci[x][y][1]=co[x+1][y][2]; end else begin assign li[x][y][1]='0; assign vi[x][y][1]=0; assign ci[x][y][1]=0; end
  if (x>0) begin assign li[x][y][2]=lo[x-1][y][1]; assign vi[x][y][2]=vo[x-1][y][1]; assign ci[x][y][2]=co[x-1][y][1]; end else begin assign li[x][y][2]='0; assign vi[x][y][2]=0; assign ci[x][y][2]=0; end
  if (y<Y-1) begin assign li[x][y][3]=lo[x][y+1][4]; assign vi[x][y][3]=vo[x][y+1][4]; assign ci[x][y][3]=co[x][y+1][4]; end else begin assign li[x][y][3]='0; assign vi[x][y][3]=0; assign ci[x][y][3]=0; end
  if (y>0) begin assign li[x][y][4]=lo[x][y-1][3]; assign vi[x][y][4]=vo[x][y-1][3]; assign ci[x][y][4]=co[x][y-1][3]; end else begin assign li[x][y][4]='0; assign vi[x][y][4]=0; assign ci[x][y][4]=0; end
 end
endmodule
