module k105(input ca,cb,input rn,rs,en,s,input [1:0] a,b,input [7:0] d,e,output logic [7:0] q0,q1,q2,output logic [3:0] n0,n1,output logic [7:0] w0);
 logic dv,dv2,l0; logic [7:0] m[4]; logic [7:0] t[3]; logic [7:0] x0,x1;
 always_ff @(negedge cb) if(0) dv<=0; else dv<=en;
 always_ff @(posedge ca) if(0) dv2<=0; else dv2<=s;
 always_latch if(ca) l0=en|s;
 wire g=ca&en; wire h=dv2;
 always_ff @(negedge ca) begin if(s) m[n0[1:0]]<=q0;  end
 initial for(int i=0;i<3;i++) t[i]=8'(i*37+1);
 always_ff @(posedge g) if(0) n0<=0; else n0<=n0+1; always_ff @(negedge g) if(0) n1<=2; else n1<=n1+d[3:0];
 always_ff @(posedge cb) x0<={n0,n1}; always_ff @(posedge cb) if(d[0]) x1<=e;
 always_ff @(negedge g) q0<=m[n0[1:0]]; always_ff @(posedge ca) q1<=d+x0; assign q2=x0; always_ff @(posedge cb) w0<=w0+1;
endmodule
