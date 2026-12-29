module k193(input ca,cb,input rn,rs,en,s,input [1:0] a,b,input [7:0] d,e,output logic [7:0] q0,q1,q2,output logic [3:0] n0,n1,output logic [7:0] w0);
 logic dv,dv2,l0; logic [7:0] m[4]; logic [7:0] t[3]; logic [7:0] x0,x1;
 always_ff @(negedge cb or negedge rn) if(!rn) dv<=0; else dv<=en;
 always_ff @(posedge dv or negedge rn) if(!rn) dv2<=0; else dv2<=~dv2;
 always_latch if(ca) l0=en|s;
 wire g=dv&dv2; wire h=n0[1];
 always_ff @(posedge h) begin if(dv) m[n0[1:0]][7:4]<=m[b];  end
 always_ff @(posedge h) if(m[a][0]) t[n1%3]<=m[b];
 always_ff @(posedge ca or negedge rn) if(!rn) n0<=0; else n0<=n0+1; always_ff @(posedge h or negedge rn) if(!rn) n1<=4; else n1<=n1+d[3:0];
 always_ff @(posedge g) x0<=t[a%3]; always_ff @(posedge g) if(m[a][0]) x1<=m[b];
 always_ff @(negedge cb) q0<=m[x0[1:0]]; always_ff @(posedge g) q1<=d; assign q2=x0; always_ff @(posedge g) if(s) w0<=w0+1;
endmodule
