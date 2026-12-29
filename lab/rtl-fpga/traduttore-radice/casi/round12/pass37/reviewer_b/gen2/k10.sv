module k10(input ca,cb,input rn,rs,en,s,input [1:0] a,b,input [7:0] d,e,output logic [7:0] q0,q1,q2,output logic [3:0] n0,n1,output logic [7:0] w0);
 logic dv,dv2,l0; logic [7:0] m[4]; logic [7:0] t[3]; logic [7:0] x0,x1;
 always_ff @(posedge ca or negedge rn) if(!rn) dv<=0; else dv<=~dv;
 always_ff @(negedge dv or negedge rn) if(!rn) dv2<=0; else dv2<=dv2^d[0];
 always_latch if(cb) l0=en|s;
 wire g=dv; wire h=n0[1];
 always_ff @(posedge g) begin m[n0[1:0]]<=q0; if(m[a][0]) m[b][7:4]<=m[b]; end
 always_ff @(posedge h) t[n1%3]<=m[a];
 always_ff @(posedge h or negedge rn) if(!rn) n0<=0; else n0<=n0+1; always_ff @(posedge ca or negedge rn) if(!rn) n1<=6; else n1<=n1+1;
 always_ff @(posedge g) x0<=x1; always_ff @(posedge g) if(en) x1<=e^{8{dv}};
 always_ff @(posedge h) q0<=m[a]; always_ff @(posedge g) q1<=q0; assign q2=m[b]^x1; always_ff @(posedge h) if(en) w0<=w0+x1;
endmodule
