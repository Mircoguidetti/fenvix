module k66(input ca,input rn,rs,en,s,input [1:0] a,b,input [7:0] d,e,output logic [7:0] q0,q1,q2,output logic [3:0] n0,n1,output logic [7:0] w0);
 logic dv,dv2,l0; logic [7:0] m[4]; logic [7:0] t[3]; logic [7:0] x0,x1;
 always_ff @(negedge ca) if(0) dv<=0; else dv<=dv^en;
 always_ff @(negedge dv) if(0) dv2<=0; else dv2<=~dv2;
 always_latch if(ca) l0=en|s;
 wire g=dv&dv2; wire h=n0[1];
 always_ff @(negedge ca) begin if(en) m[b][3:0]<=d+x0; if(d[0]) m[a][7:4]<=e; end
 initial for(int i=0;i<3;i++) t[i]=8'(i*37+1);
 always_ff @(posedge g) if(0) n0<=0; else n0<=n0+1; always_ff @(posedge ca) if(0) n1<=3; else n1<=n1+d[3:0];
 always_ff @(negedge g) x0<=x1; always_ff @(posedge g) if(m[a][0]) x1<=m[b];
 always_ff @(posedge g) q0<=m[n0[1:0]]; always_ff @(negedge g) q1<=d; assign q2=m[a]; always_ff @(posedge ca) if(s) w0<=w0+1;
endmodule
