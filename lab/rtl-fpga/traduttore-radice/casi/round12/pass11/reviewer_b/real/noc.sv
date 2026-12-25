// top=mesh clocks=clk=2
package noc_p; typedef struct packed {logic v; logic [1:0] x, y; logic [15:0] p;} flit_t; endpackage
module fifo import noc_p::*; #(parameter type T=logic, parameter int D=4)(input clk, rst, input T d, input push, pop, output T q, output logic e, f); T m[D]; logic [$clog2(D):0] w, r; assign e=w==r, f=(w[$clog2(D)-1:0]==r[$clog2(D)-1:0]) && w[$left(w)]!=r[$left(r)]; assign q=e?'0:m[r[$clog2(D)-1:0]];
 always_ff @(posedge clk) if (rst) begin w<=0; r<=0; end else begin if (push&~f) begin m[w[$clog2(D)-1:0]]<=d; w<=w+1; end if (pop&~e) r<=r+1; end endmodule
module router import noc_p::*; #(parameter int X=0,Y=0)(input clk, rst, input flit_t [4:0] i, output logic [4:0] rdy, output flit_t [4:0] o, input [4:0] ordy);
 flit_t [4:0] q; logic [4:0] e,f,pop; logic [4:0][4:0] rq, gn; logic [4:0][2:0] ptr;
 for (genvar k=0;k<5;k++) begin : in fifo #(.T(flit_t)) u(clk,rst,i[k],i[k].v,pop[k],q[k],e[k],f[k]); assign rdy[k]=~f[k];
  always_comb begin rq[k]='0; if (!e[k]) unique if (q[k].x>X) rq[k][1]=1; else if (q[k].x<X) rq[k][2]=1; else if (q[k].y>Y) rq[k][3]=1; else if (q[k].y<Y) rq[k][4]=1; else rq[k][0]=1; end end
 for (genvar p=0;p<5;p++) begin : out always_comb begin gn[p]='0; for (int s=4;s>=0;s--) begin int j; j=int'(ptr[p])+s; if (j>=5) j-=5; if (rq[j][p]) gn[p]=5'(1<<j); end if (!ordy[p]) gn[p]='0; end
  always_comb begin o[p]='0; for (int j=0;j<5;j++) if (gn[p][j]) o[p]|=q[j]; end
  always_ff @(posedge clk) if (rst) ptr[p]<='0; else for (int j=0;j<5;j++) if (gn[p][j]) ptr[p]<= j==4?0:3'(j+1); end
 always_comb for (int j=0;j<5;j++) begin pop[j]=0; for (int p=0;p<5;p++) pop[j]|=gn[p][j]; end
endmodule
module mesh import noc_p::*; #(parameter int M=2)(input clk, rst, input flit_t [M*M-1:0] i, output [M*M-1:0] r, output flit_t [M*M-1:0] o, input [M*M-1:0] ordy);
 flit_t [4:0] in[M][M], ou[M][M]; logic [4:0] ir[M][M], or_[M][M];
 for (genvar x=0;x<M;x++) for (genvar y=0;y<M;y++) begin : n router #(x,y) u(clk,rst,in[x][y],ir[x][y],ou[x][y],or_[x][y]); assign in[x][y][0]=i[x*M+y]; assign r[x*M+y]=ir[x][y][0]; assign o[x*M+y]=ou[x][y][0]; assign or_[x][y][0]=ordy[x*M+y];
  if (x+1<M) begin assign in[x+1][y][2]=ou[x][y][1]; assign or_[x][y][1]=ir[x+1][y][2]; assign in[x][y][1]=ou[x+1][y][2]; assign or_[x+1][y][2]=ir[x][y][1]; end else begin assign in[x][y][1]='0; assign or_[x][y][1]=1; end if (x==0) begin assign in[x][y][2]='0; assign or_[x][y][2]=1; end
  if (y+1<M) begin assign in[x][y+1][4]=ou[x][y][3]; assign or_[x][y][3]=ir[x][y+1][4]; assign in[x][y][3]=ou[x][y+1][4]; assign or_[x][y+1][4]=ir[x][y][3]; end else begin assign in[x][y][3]='0; assign or_[x][y][3]=1; end if (y==0) begin assign in[x][y][4]='0; assign or_[x][y][4]=1; end end
endmodule
