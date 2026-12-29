module k35(input ca,cb,input rn,rs,en,s,input [1:0] a,b,input [7:0] d,e,output logic [7:0] q0,q1,q2,output logic [3:0] n0,n1,output logic [7:0] w0);
 logic dv,dv2,l0; logic [7:0] m[4]; logic [7:0] t[3]; logic [7:0] x0,x1;
 always_ff @(negedge cb or posedge rs) if(rs) dv<=0; else dv<=~dv;
 always_ff @(negedge dv or posedge rs) if(rs) dv2<=0; else dv2<=dv2^d[0];
 always_latch if(ca) l0=en;
 wire g=dv^ca; wire h=ca&l0;
 always_ff @(negedge g) begin m[a]<=d+x0; if(en) m[a][3:0]<=e^{8{dv}}; end
 initial for(int i=0;i<3;i++) t[i]=8'(i*37+1);
 always_ff @(negedge g or posedge rs) if(rs) n0<=0; else n0<=n0+1; always_ff @(negedge g or posedge rs) if(rs) n1<=2; else n1<=n1+d[3:0];
 always_ff @(negedge g) x0<=e; always_ff @(posedge cb) x1<=e^{8{dv}};
 always_ff @(posedge h) q0<=m[n0[1:0]]; always_ff @(posedge g) q1<=m[a]; assign q2=x0; always_ff @(negedge ca) if(en) w0<=w0+x1;
endmodule
