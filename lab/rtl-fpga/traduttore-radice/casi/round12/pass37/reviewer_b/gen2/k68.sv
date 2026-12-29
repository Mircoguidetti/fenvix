module k68(input ca,cb,input rn,rs,en,s,input [1:0] a,b,input [7:0] d,e,output logic [7:0] q0,q1,q2,output logic [3:0] n0,n1,output logic [7:0] w0);
 logic dv,dv2,l0; logic [7:0] m[4]; logic [7:0] t[3]; logic [7:0] x0,x1;
 always_ff @(posedge cb or posedge rs) if(rs) dv<=0; else dv<=n0[1];
 always_ff @(negedge dv or posedge rs) if(rs) dv2<=0; else dv2<=s;
 always_latch if(ca) l0=s^dv2;
 wire g=dv^ca; wire h=ca&l0;
 always_ff @(posedge g) begin if(dv) m[x0[1:0]]<=m[b];  end
 initial for(int i=0;i<3;i++) t[i]=8'(i*37+1);
 always_ff @(posedge h or posedge rs) if(rs) n0<=0; else n0<=n0+1; always_ff @(negedge ca or posedge rs) if(rs) n1<=8; else n1<=n1+1;
 always_ff @(posedge g) x0<=e; always_ff @(posedge h) if(m[a][0]) x1<=t[a%3];
 always_ff @(posedge g) q0<=m[x0[1:0]]; always_ff @(posedge h) q1<=e; assign q2=t[a%3]; always_ff @(negedge ca) if(m[a][0]) w0<=w0+1;
endmodule
