module k59(input ca,input rn,rs,en,s,input [1:0] a,b,input [7:0] d,e,output logic [7:0] q0,q1,q2,output logic [3:0] n0,n1,output logic [7:0] w0);
 logic dv,dv2,l0; logic [7:0] m[4]; logic [7:0] t[3]; logic [7:0] x0,x1;
 always_ff @(posedge ca) if(0) dv<=0; else dv<=dv^en;
 always_ff @(posedge ca) if(0) dv2<=0; else dv2<=~dv2;
 always_latch if(!ca) l0=s^dv2;
 wire g=~dv; wire h=w0[0];
 always_ff @(negedge ca) begin if(dv) m[n0[1:0]][7:4]<=x0;  end
 always_ff @(posedge g) t[n1%3]<=e;
 always_ff @(negedge g) if(0) n0<=0; else n0<=n0+1; always_ff @(negedge g) if(0) n1<=9; else n1<=n1+1;
 always_ff @(posedge g) x0<=d+x0; always_ff @(negedge g) if(dv) x1<=e^{8{dv}};
 always_ff @(posedge ca) q0<=m[b]; always_ff @(posedge ca) q1<=d+x0; assign q2=t[a%3]; always_ff @(posedge g) if(dv) w0<=w0+1;
endmodule
