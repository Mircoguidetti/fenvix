package rp; typedef enum logic [1:0] {HEAD,BODY,TAIL} ft; typedef struct packed {ft t; logic [3:0] x,y; logic [63:0] d;} flit; endpackage
module fifo import rp::*; #(parameter D=4)(input clk, rst, push, pop, input flit i, output flit o, output logic e, f); flit m [D]; logic [$clog2(D):0] w,r; assign e = w==r, f = w=={~r[$clog2(D)],r[$clog2(D)-1:0]}, o=m[r[$clog2(D)-1:0]];
 always_ff @(posedge clk) if (rst) {w,r}<='0; else begin if (push&~f) begin m[w[$clog2(D)-1:0]]<=i; w<=w+1; end if (pop&~e) r<=r+1; end endmodule
module t import rp::*; #(parameter P=5)(input clk, rst, input [3:0] X,Y, input [P-1:0] vi, input flit di [P], output logic [P-1:0] ri, output logic [P-1:0] vo, output flit do_ [P], input [P-1:0] ro);
 flit h [P]; logic [P-1:0] e,f,pop; logic [P-1:0][P-1:0] rq, gt; logic [P-1:0] lk; logic [P-1:0][2:0] own, ptr;
 for (genvar i=0;i<P;i++) begin : in fifo u(.clk,.rst,.push(vi[i]),.pop(pop[i]),.i(di[i]),.o(h[i]),.e(e[i]),.f(f[i])); assign ri[i]=~f[i];
  always_comb begin rq[i]='0; if (!e[i] && h[i].t==HEAD) begin if (h[i].x>X) rq[i][1]=1; else if (h[i].x<X) rq[i][2]=1; else if (h[i].y>Y) rq[i][3]=1; else if (h[i].y<Y) rq[i][4]=1; else rq[i][0]=1; end end end
 always_comb begin gt='0; for (int o=0;o<P;o++) if (lk[o]) gt[o][own[o]] = ~e[own[o]]; else for (int k=0;k<P;k++) begin automatic int j = (int'(ptr[o])+k)%P; if (gt[o]=='0 && rq[j][o]) gt[o][j]=1; end
  pop='0; for (int o=0;o<P;o++) begin vo[o]=|gt[o]; do_[o]='0; for (int i=0;i<P;i++) if (gt[o][i]) begin do_[o]=h[i]; pop[i] |= ro[o]; end end end
 always_ff @(posedge clk) if (rst) begin lk<='0; ptr<='0; own<='0; end else for (int o=0;o<P;o++) if (vo[o]&ro[o]) begin lk[o] <= do_[o].t!=TAIL; for (int i=0;i<P;i++) if (gt[o][i]) begin own[o]<=i[2:0]; if (do_[o].t==TAIL) ptr[o] <= i==P-1 ? 0 : i+1; end end
endmodule
