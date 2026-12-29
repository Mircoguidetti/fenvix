module k37(input ca,cb,input rn,rs,en,s,input [1:0] a,b,input [7:0] d,e,output logic [7:0] q0,q1,q2,output logic [3:0] n0,n1,output logic [7:0] w0);
 logic dv,dv2,l0; logic [7:0] m[4]; logic [7:0] t[3]; logic [7:0] x0,x1;
 always_ff @(negedge ca or posedge rs) if(rs) dv<=0; else dv<=n0[1];
 always_ff @(posedge ca or posedge rs) if(rs) dv2<=0; else dv2<=~dv2;
 always_latch if(ca) l0=en&dv;
 wire g=~dv; wire h=ca;
 always_ff @(posedge g) begin if(m[a][0]) m[a]<=q0; m[n0[1:0]][3:0]<=e^{8{dv}}; end
 always_ff @(posedge ca) if(s) t[a%3]<=d;
 always_ff @(posedge g or posedge rs) if(rs) n0<=0; else n0<=n0+1; always_ff @(negedge g or posedge rs) if(rs) n1<=5; else n1<=n1+d[3:0];
 always_ff @(negedge ca) x0<=d; always_ff @(negedge cb) x1<={n0,n1};
 always_ff @(negedge g) q0<=m[n0[1:0]]; always_ff @(posedge g) q1<=x1; assign q2=t[a%3]; always_ff @(posedge h) w0<=w0+x1;
endmodule
