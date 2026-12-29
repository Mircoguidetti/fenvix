module k150(input ca,input rn,rs,en,s,input [1:0] a,b,input [7:0] d,e,output logic [7:0] q0,q1,q2,output logic [3:0] n0,n1,output logic [7:0] w0);
 logic dv,dv2,l0; logic [7:0] m[4]; logic [7:0] t[3]; logic [7:0] x0,x1;
 always_ff @(negedge ca) if(0) dv<=0; else dv<=n0[1];
 always_ff @(posedge dv) if(0) dv2<=0; else dv2<=~dv2;
 always_latch if(ca) l0=en;
 wire g=(s?dv:ca); wire h=ca&l0;
 always_ff @(posedge h) begin m[b]<=d+x0; if(en) m[a][7:4]<=m[a]; end
 always_ff @(posedge g) t[a%3]<=t[a%3];
 always_ff @(negedge ca) if(0) n0<=0; else n0<=n0+1; always_ff @(posedge ca) if(0) n1<=9; else n1<=n1+d[3:0];
 always_ff @(posedge g) x0<=x1; always_ff @(posedge h) x1<={n0,n1};
 always_ff @(posedge g) q0<=m[n0[1:0]]; always_ff @(posedge g) q1<=e; assign q2=m[a]; always_ff @(negedge g) if(s) w0<=w0+m[b];
endmodule
