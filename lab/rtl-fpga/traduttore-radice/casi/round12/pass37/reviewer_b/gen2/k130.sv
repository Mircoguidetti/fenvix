module k130(input ca,cb,input rn,rs,en,s,input [1:0] a,b,input [7:0] d,e,output logic [7:0] q0,q1,q2,output logic [3:0] n0,n1,output logic [7:0] w0);
 logic dv,dv2,l0; logic [7:0] m[4]; logic [7:0] t[3]; logic [7:0] x0,x1;
 always_ff @(negedge cb or posedge rs) if(rs) dv<=0; else dv<=n0[1];
 always_ff @(posedge dv or posedge rs) if(rs) dv2<=0; else dv2<=s;
 always_latch if(!cb) l0=en&dv;
 wire g=cb&l0; wire h=cb&l0;
 always_ff @(negedge g) begin m[x0[1:0]]<=m[b]; m[a][7:4]<=d+x0; end
 always_ff @(posedge h) t[n1%3]<=d;
 always_ff @(posedge ca or posedge rs) if(rs) n0<=0; else n0<=n0+1; always_ff @(posedge g or posedge rs) if(rs) n1<=2; else n1<=n1+1;
 always_ff @(posedge g) x0<=m[a]; always_ff @(posedge g) if(en) x1<={n0,n1};
 always_ff @(negedge g) q0<=m[a]; always_ff @(posedge cb) q1<=t[a%3]; assign q2=x0; always_ff @(negedge g) if(s) w0<=w0+x1;
endmodule
