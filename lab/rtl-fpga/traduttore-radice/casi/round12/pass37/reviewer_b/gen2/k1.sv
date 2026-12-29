module k1(input ca,input rn,rs,en,s,input [1:0] a,b,input [7:0] d,e,output logic [7:0] q0,q1,q2,output logic [3:0] n0,n1,output logic [7:0] w0);
 logic dv,dv2,l0; logic [7:0] m[4]; logic [7:0] t[3]; logic [7:0] x0,x1;
 always_ff @(negedge ca) if(0) dv<=0; else dv<=n0[1];
 always_ff @(negedge dv) if(0) dv2<=0; else dv2<=dv2^d[0];
 always_latch if(!ca) l0=en;
 wire g=dv&dv2; wire h=dv;
 always_ff @(posedge ca) begin if(m[a][0]) m[a][7:4]<=d+x0; if(en) m[b][7:4]<=e; end
 initial for(int i=0;i<3;i++) t[i]=8'(i*37+1);
 always_ff @(negedge ca) if(0) n0<=0; else n0<=n0+1; always_ff @(negedge ca) if(0) n1<=3; else n1<=n1+n0;
 always_ff @(posedge h) x0<=d+x0; always_ff @(posedge g) if(d[0]) x1<=x1;
 always_ff @(posedge g) q0<=m[x0[1:0]]; always_ff @(negedge ca) q1<=m[a]; assign q2=m[a]; always_ff @(posedge ca) if(m[a][0]) w0<=w0+x1;
endmodule
