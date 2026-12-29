typedef struct packed {logic v; logic [3:0] dx,dy; logic [63:0] p;} fl_t;
module rtr #(X=0,Y=0)(input clk,rst,input fl_t [4:0] i,output logic [4:0] cr,output fl_t [4:0] o,input [4:0] ci);
 fl_t q[5][4]; logic [2:0] n[5]; logic [1:0] h[5],t[5]; logic [2:0] c[5]; fl_t hd[5]; logic [4:0][4:0] rq,gt; logic [2:0] pt[5]; logic [4:0] pop;
 always_comb begin for(int a=0;a<5;a++) begin hd[a]=q[a][h[a]]; rq[a]='0; if(n[a]!=0) begin if(hd[a].dx>X) rq[a][1]=1; else if(hd[a].dx<X) rq[a][2]=1; else if(hd[a].dy>Y) rq[a][3]=1; else if(hd[a].dy<Y) rq[a][4]=1; else rq[a][0]=1; end end
  gt='0; pop='0; for(int b=0;b<5;b++) if(c[b]!=0) begin for(int k=4;k>=0;k--) begin automatic int a=(k+pt[b])%5; if(rq[a][b]) begin gt[b]='0; gt[b][a]=1; end end pop|=gt[b]; end end
 always_ff @(posedge clk) if(rst) begin for(int a=0;a<5;a++) begin n[a]<=0; h[a]<=0; t[a]<=0; c[a]<=4; pt[a]<=0; o[a]<='0; end cr<=0; end else begin cr<=pop; for(int a=0;a<5;a++) begin if(i[a].v) begin q[a][t[a]]<=i[a]; t[a]<=t[a]+1; end if(pop[a]) h[a]<=h[a]+1; n[a]<=n[a]+i[a].v-pop[a]; o[a].v<=|gt[a]; for(int b=0;b<5;b++) if(gt[a][b]) begin o[a]<=hd[b]; pt[a]<=b==4?0:3'(b+1); end c[a]<=c[a]-(|gt[a])+ci[a]; end end
endmodule
module noc2 #(N=2)(input clk,rst,input fl_t [N*N-1:0] li,output [N*N-1:0] lc,output fl_t [N*N-1:0] lo,input [N*N-1:0] loc);
 fl_t [4:0] a[N][N],b[N][N]; logic [4:0] ca[N][N],cb[N][N];
 for(genvar y=0;y<N;y++) for(genvar x=0;x<N;x++) begin:r rtr #(x,y) u(clk,rst,a[y][x],ca[y][x],b[y][x],cb[y][x]); assign a[y][x][0]=li[y*N+x]; assign lc[y*N+x]=ca[y][x][0]; assign lo[y*N+x]=b[y][x][0]; assign cb[y][x][0]=loc[y*N+x];
  if(x<N-1) begin assign a[y][x][1]=b[y][x+1][2]; assign cb[y][x][1]=ca[y][x+1][2]; end else begin assign a[y][x][1]='0; assign cb[y][x][1]=0; end if(x>0) begin assign a[y][x][2]=b[y][x-1][1]; assign cb[y][x][2]=ca[y][x-1][1]; end else begin assign a[y][x][2]='0; assign cb[y][x][2]=0; end
  if(y<N-1) begin assign a[y][x][3]=b[y+1][x][4]; assign cb[y][x][3]=ca[y+1][x][4]; end else begin assign a[y][x][3]='0; assign cb[y][x][3]=0; end if(y>0) begin assign a[y][x][4]=b[y-1][x][3]; assign cb[y][x][4]=ca[y-1][x][3]; end else begin assign a[y][x][4]='0; assign cb[y][x][4]=0; end end
endmodule
