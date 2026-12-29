module k102(input ca,input rn,rs,en,s,input [1:0] a,b,input [7:0] d,e,output logic [7:0] q0,q1,q2,output logic [3:0] n0,n1,output logic [7:0] w0);
 logic dv,dv2,l0; logic [7:0] m[4]; logic [7:0] t[3]; logic [7:0] x0,x1;
 always_ff @(posedge ca or posedge rs) if(rs) dv<=0; else dv<=n0[1];
 always_ff @(negedge dv or posedge rs) if(rs) dv2<=0; else dv2<=dv2^d[0];
 always_latch if(!ca) l0=en|s;
 wire g=~dv; wire h=w0[0];
 always_ff @(posedge g) begin if(m[a][0]) m[a][7:4]<=x0;  end
 always_ff @(negedge ca) t[a%3]<=t[a%3];
 always_ff @(posedge h or posedge rs) if(rs) n0<=0; else n0<=n0+1; always_ff @(negedge ca or posedge rs) if(rs) n1<=9; else n1<=n1+n0;
 always_ff @(posedge g) x0<=m[b]; always_ff @(posedge ca) x1<=e^{8{dv}};
 always_ff @(posedge g) q0<=m[x0[1:0]]; always_ff @(negedge ca) q1<=d+x0; assign q2=x0; always_ff @(posedge g) if(d[0]) w0<=w0+1;
endmodule
