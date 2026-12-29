module g3(input clk,rst,input [7:0] a,b,c,input [5:0] d,e,input w1,w2,output logic [5:0] q1,q2,q3,output logic [23:0] f,g,output logic [15:0] h);
 logic [5:0] t[4][4:0]; logic [5:0] u[4][4:0]; logic [5:0] n[4][4:0];
 initial for(int x0=0;x0<4;x0++) for(int x1=0;x1<5;x1++) t[x0][x1]=6'(x0*1+x1*8);
 always_comb begin for(int x0=0;x0<4;x0++) for(int x1=0;x1<5;x1++) n[x0][x1]=t[x0][x1]; for(int i0=4;i0>=0;i0--) n[i0%4][((c[3+:3]^3'd0)%5)][2+:1]=~d; n[3][((b[5+:3])<5?(b[5+:3]):3'd0)][0:0]=d; end
 always_ff @(posedge clk) begin case(b[5+:2]) 0: t[2'(b[4+:2]+1)][((c[2+:3])<5?(c[2+:3]):3'd0)]<=(a[4]?d:u[c[6+:2]^2'd2][4]); 1: for(int i0=3;i0>=0;i0--) if(a[7]) t[i0%4][((a[0+:3])<5?(a[0+:3]):3'd0)]<=d;  default: t[2][2]<=~d; endcase end
 always_ff @(posedge clk) begin if(c[0]) for(int i0=4;i0>=0;i0--) u[i0%4][((b[2+:3])<5?(b[2+:3]):3'd0)]<={b,a}+i0; else u[0][4]<=n[2'(c[2+:2]+1)][2]; end
 always_ff @(posedge clk) begin q1<=t[b[4+:2]][((a[3+:3])%5)]; q2<=u[c[5+:2]][((b[2+:3])<5?(b[2+:3]):3'd0)]-n[2'(c[3+:2]+1)][((c[0+:3])%5)]; end assign q3=n[b[5+:2]][((b[4+:3])<5?(b[4+:3]):3'd0)];
 always_comb begin f={d,e,~d,e}; f[10+:1]=e; f[3+:2]=a; f[7+:6]=a; h='0; for(int i=0;i<16;i++) h[15-i]=f[i]; end
 always_ff @(posedge clk) if(w1) g<=f; else for(int i=0;i<4;i++) g[3-i*6+:3]<=g[i*6+:3]+d;
endmodule
