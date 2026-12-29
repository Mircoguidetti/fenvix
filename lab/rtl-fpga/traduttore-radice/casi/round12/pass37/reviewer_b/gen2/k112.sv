module k112(input ca,input rn,rs,en,s,input [1:0] a,b,input [7:0] d,e,output logic [7:0] q0,q1,q2,output logic [3:0] n0,n1,output logic [7:0] w0);
 logic dv,dv2,l0; logic [7:0] m[4]; logic [7:0] t[3]; logic [7:0] x0,x1;
 always_ff @(posedge ca or negedge rn) if(!rn) dv<=0; else dv<=dv^en;
 always_ff @(posedge dv or negedge rn) if(!rn) dv2<=0; else dv2<=dv2^d[0];
 always_latch if(!ca) l0=s^dv2;
 wire g=ca&l0; wire h=ca;
 always_ff @(negedge g) begin if(en) m[b]<=t[a%3]; if(d[0]) m[b][7:4]<=d+x0; end
 always_ff @(posedge g) t[a%3]<=e^{8{dv}};
 always_ff @(posedge h or negedge rn) if(!rn) n0<=0; else n0<=n0+1; always_ff @(posedge g or negedge rn) if(!rn) n1<=3; else n1<=n1+n0;
 always_ff @(negedge g) x0<=e^{8{dv}}; always_ff @(negedge g) if(dv) x1<=q0;
 always_ff @(posedge g) q0<=m[n0[1:0]]; always_ff @(posedge h) q1<=q0; assign q2=m[b]^x1; always_ff @(negedge g) if(d[0]) w0<=w0+x1;
endmodule
