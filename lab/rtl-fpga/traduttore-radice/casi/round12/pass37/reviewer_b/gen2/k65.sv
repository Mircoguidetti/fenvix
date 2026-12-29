module k65(input ca,input rn,rs,en,s,input [1:0] a,b,input [7:0] d,e,output logic [7:0] q0,q1,q2,output logic [3:0] n0,n1,output logic [7:0] w0);
 logic dv,dv2,l0; logic [7:0] m[4]; logic [7:0] t[3]; logic [7:0] x0,x1;
 always_ff @(posedge ca or posedge rs) if(rs) dv<=0; else dv<=n0[1];
 always_ff @(negedge dv or posedge rs) if(rs) dv2<=0; else dv2<=dv2^d[0];
 always_latch if(ca) l0=s^dv2;
 wire g=ca&l0; wire h=dv;
 always_ff @(posedge g) begin if(d[0]) m[x0[1:0]][7:4]<=d;  end
 initial for(int i=0;i<3;i++) t[i]=8'(i*37+1);
 always_ff @(negedge g or posedge rs) if(rs) n0<=0; else n0<=n0+1; always_ff @(negedge ca or posedge rs) if(rs) n1<=3; else n1<=n1+n0;
 always_ff @(posedge g) x0<=x0; always_ff @(negedge g) if(en) x1<=m[a];
 always_ff @(negedge ca) q0<=m[x0[1:0]]; always_ff @(posedge ca) q1<=d; assign q2=m[b]^x1; always_ff @(posedge h) w0<=w0+x1;
endmodule
