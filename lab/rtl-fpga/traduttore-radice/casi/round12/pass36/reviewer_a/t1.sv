interface vr #(parameter W=8)(input logic clk); logic v,r; logic [W-1:0] d; modport m(output v,d,input r); modport s(input v,d,output r); endinterface
module fifo #(parameter W=8,D=5)(input logic clk,rst_n,vr.s i,vr.m o,output logic [$clog2(D+1)-1:0] n);
 logic [W-1:0] m[D]; logic [$clog2(D)-1:0] w,r; wire pu=i.v&i.r, po=o.v&o.r; assign i.r=n!=D; assign o.v=n!=0; assign o.d=m[r];
 always_ff @(posedge clk or negedge rst_n) if(!rst_n) begin w<=0;r<=0;n<=0; end else begin if(pu) begin m[w]<=i.d; w<= w==D-1?'0:w+1'b1; end if(po) r<= r==D-1?'0:r+1'b1; n<=n+pu-po; end
endmodule
module arb #(parameter N=4)(input logic clk,rst_n,input logic [N-1:0] rq,input logic en,output logic [N-1:0] g);
 logic [N-1:0] mk; wire [N-1:0] mr=rq&mk; wire [N-1:0] mg=mr&(~mr+1); wire [N-1:0] ug=rq&(~rq+1); assign g=|mr?mg:ug;
 always_ff @(posedge clk or negedge rst_n) if(!rst_n) mk<='1; else if(en&&|rq) mk<= ~((g-1'b1)|g); endmodule
module a4x #(parameter NN=256)(input logic clk,rst_n,input logic [NN-1:0] v,input logic [NN-1:0][7:0] d,output logic [NN-1:0] rd,output logic ov,input logic or_,output logic [7+$clog2(NN):0] od,output logic [NN-1:0][2:0] cnt);
 vr #(8) a[NN](clk); vr #(8) b[NN](clk); logic [NN-1:0] rq,g; logic [NN-1:0][7:0] bd;
 for(genvar i=0;i<NN;i++) begin:q assign a[i].v=v[i]; assign a[i].d=d[i]; assign rd[i]=a[i].r; fifo #(.D(5)) f(.clk,.rst_n,.i(a[i]),.o(b[i]),.n(cnt[i])); assign rq[i]=b[i].v; assign bd[i]=b[i].d; assign b[i].r=g[i]&&(!ov||or_); end
 arb #(NN) u(.clk,.rst_n,.rq,.en(!ov||or_),.g);
 always_ff @(posedge clk or negedge rst_n) if(!rst_n) begin ov<=0; od<=0; end else if(!ov||or_) begin ov<=|rq; for(int i=0;i<NN;i++) if(g[i]) od<={$clog2(NN)'(i),bd[i]}; end
endmodule
