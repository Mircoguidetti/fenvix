module k122(input ca,cb,input rn,rs,en,s,input [1:0] a,b,input [7:0] d,e,output logic [7:0] q0,q1,q2,output logic [3:0] n0,n1,output logic [7:0] w0);
 logic dv,dv2,l0; logic [7:0] m[4]; logic [7:0] t[3]; logic [7:0] x0,x1;
 always_ff @(negedge ca) if(0) dv<=0; else dv<=~dv;
 always_ff @(negedge dv) if(0) dv2<=0; else dv2<=~dv2;
 always_latch if(!cb) l0=en&dv;
 wire g=dv&dv2; wire h=ca;
 always_ff @(posedge h) begin if(d[0]) m[b][3:0]<=m[a];  end
 always_ff @(negedge g) if(en) t[n1%3]<=d;
 always_ff @(posedge h) if(0) n0<=0; else n0<=n0+1; always_ff @(posedge h) if(0) n1<=1; else n1<=n1+n0;
 always_ff @(posedge g) x0<=x1; always_ff @(negedge g) if(en) x1<=d+x0;
 always_ff @(negedge ca) q0<=m[b]; always_ff @(posedge g) q1<=d+x0; assign q2=t[a%3]; always_ff @(posedge g) if(s) w0<=w0+x1;
endmodule
