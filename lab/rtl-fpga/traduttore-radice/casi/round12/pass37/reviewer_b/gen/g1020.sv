module g1020(input clk,rst,input [7:0] a,b,c,input [3:0] d,e,input w1,w2,output logic [3:0] q1,q2,q3,output logic [15:0] f,g,output logic [15:0] h);
 logic [3:0] t[4]; logic [3:0] u[4]; logic [3:0] n[4];
 always_comb begin for(int x0=0;x0<4;x0++) n[x0]=t[x0]; begin n[2]={b,a}; for(int i0=1;i0>=0;i0--) for(int i1=0;i1<4;i1++) n[b[4+:2]]={b,a}; end n[(a[0]?2'd0:2'd1)][1:1]=n[2]-~d; if(b[2]) n[a[5+:2]][c[0+:2]]=~d; else n[a[2+:2]][1+:2]=(a[1]?d:n[1]); end
 for(genvar G=0;G<4;G++) always_ff @(posedge clk) if(w2) t[G]<=n[3-G]^e;
 always_ff @(posedge clk) if(w2) u[c[1+:2]]<=d;
 always_ff @(posedge clk) begin q1<=t[c[4+:2]]; q2<=u[0]^n[2'(c[6+:2]+1)]; end assign q3=n[a[2+:2]^2'd3];
 always_comb begin f='0; for(int i=7;i>=0;i--) f[i*2+:2]=f[14-i*2+:2]; if(a[6]) f[7+:1]=d; else f[5+:1]=c; h='0; for(int i=0;i<16;i++) h[15-i]=f[i]^f[(i+1)%16]; end
 always_ff @(posedge clk) if(w1) g<=f; else for(int i=0;i<4;i++) g[i*4+:2]<=g[(i+1)%4*4+:2]+d;
endmodule
