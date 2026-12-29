module k40(input ca,input rn,rs,en,s,input [1:0] a,b,input [7:0] d,e,output logic [7:0] q0,q1,q2,output logic [3:0] n0,n1,output logic [7:0] w0);
 logic dv,dv2,l0; logic [7:0] m[4]; logic [7:0] t[3]; logic [7:0] x0,x1;
 always_ff @(posedge ca or negedge rn) if(!rn) dv<=0; else dv<=~dv;
 always_ff @(negedge dv or negedge rn) if(!rn) dv2<=0; else dv2<=s;
 always_latch if(ca) l0=en;
 wire g=dv^ca; wire h=ca;
 always_ff @(negedge ca) begin m[x0[1:0]]<=x0; if(m[a][0]) m[n0[1:0]]<=m[a]; end
 initial for(int i=0;i<3;i++) t[i]=8'(i*37+1);
 always_ff @(posedge g or negedge rn) if(!rn) n0<=0; else n0<=n0+1; always_ff @(posedge g or negedge rn) if(!rn) n1<=2; else n1<=n1+n0;
 always_ff @(negedge ca) x0<=m[a]; always_ff @(posedge ca) x1<=d+x0;
 always_ff @(posedge g) q0<=m[b]; always_ff @(posedge h) q1<=t[a%3]; assign q2=t[a%3]; always_ff @(posedge g) if(s) w0<=w0+m[b];
endmodule
