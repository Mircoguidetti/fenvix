module k20(input ca,cb,input rn,rs,en,s,input [1:0] a,b,input [7:0] d,e,output logic [7:0] q0,q1,q2,output logic [3:0] n0,n1,output logic [7:0] w0);
 logic dv,dv2,l0; logic [7:0] m[4]; logic [7:0] t[3]; logic [7:0] x0,x1;
 always_ff @(posedge ca or posedge rs) if(rs) dv<=0; else dv<=dv^en;
 always_ff @(posedge cb or posedge rs) if(rs) dv2<=0; else dv2<=~dv2;
 always_latch if(!cb) l0=s^dv2;
 wire g=~dv; wire h=dv;
 always_ff @(negedge g) begin if(s) m[x0[1:0]][3:0]<=x1; m[n0[1:0]][7:4]<=e^{8{dv}}; end
 always_ff @(negedge ca) if(dv) t[1]<=q0;
 always_ff @(posedge ca or posedge rs) if(rs) n0<=0; else n0<=n0+1; always_ff @(posedge g or posedge rs) if(rs) n1<=1; else n1<=n1+1;
 always_ff @(negedge cb) x0<=m[a]; always_ff @(posedge g) if(dv) x1<=e;
 always_ff @(negedge cb) q0<=m[b]; always_ff @(posedge g) q1<=d; assign q2=t[a%3]; always_ff @(negedge ca) if(d[0]) w0<=w0+m[b];
endmodule
