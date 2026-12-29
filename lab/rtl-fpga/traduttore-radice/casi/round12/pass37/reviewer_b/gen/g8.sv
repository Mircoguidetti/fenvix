module g8(input clk,rst,input [7:0] a,b,c,input [5:0] d,e,input w1,w2,output logic [5:0] q1,q2,q3,output logic [23:0] f,g,output logic [15:0] h);
 logic [5:0] t[4][2:0]; logic [5:0] u[4][2:0]; logic [5:0] n[4][2:0];
 always_comb begin for(int x0=0;x0<4;x0++) for(int x1=0;x1<3;x1++) n[x0][x1]=t[x0][x1]; n[(b[0]?2'd0:2'd3)][((b[3+:2])<3?(b[3+:2]):2'd0)]=d; n[(a[0]?2'd2:2'd3)][((b[5+:2])%3)][2:0]={b,a}; end
 for(genvar G=0;G<3;G++) always_ff @(posedge clk) if(w1) t[a[5+:2]][G]<=n[a[5+:2]][2-G];
 always_ff @(posedge clk) for(int i=0;i<4;i++) u[i][(({b[5+:1],1'b0})%3)]<=t[3-i][0];
 always_ff @(posedge clk) begin q1<=t[0][((c[1+:2])%3)]; q2<=u[3][1]^n[2][((a[1+:2])%3)]; end assign q3=n[2][((c[6+:2])<3?(c[6+:2]):2'd0)];
 always_comb begin f={d,e,~d,e}; for(int i=0;i<4;i++) f[(b[1:0]^2'(i))*6+:1]=f[i*6+:1]+1'(i); f[11+:1]=e; for(int i=0;i<4;i++) f[(b[1:0]^2'(i))*6+:6]=f[i*6+:6]+6'(i); for(int i=0;i<4;i++) f[i*6+:6]=e^i; f[0+:1]=e; for(int i=11;i>=0;i--) f[i*2+:2]=f[22-i*2+:2]; h='0; for(int i=0;i<16;i++) h[15-i]=f[i]^f[i+1]; end
 always_ff @(posedge clk) if(w1) g<=f; else for(int i=0;i<4;i++) g[3-i*6+:3]<=g[(i+1)%4*6+:3]+d;
endmodule
