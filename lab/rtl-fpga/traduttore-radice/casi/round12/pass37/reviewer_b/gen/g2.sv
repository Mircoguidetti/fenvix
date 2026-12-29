module g2(input clk,rst,input [7:0] a,b,c,input [3:0] d,e,input w1,w2,output logic [3:0] q1,q2,q3,output logic [15:0] f,g,output logic [15:0] h);
 logic [3:0] t[2]; logic [3:0] u[2]; logic [3:0] n[2];
 initial for(int x0=0;x0<2;x0++) t[x0]=4'(x0*5);
 always_comb begin for(int x0=0;x0<2;x0++) n[x0]=t[x0]; n[c[2+:1]]=~d; n[c[4+:1]][2+:1]=u[c[2+:1]]*~d; end
 for(genvar G=0;G<2;G++) always_ff @(posedge clk) if(w1) t[G]<=n[G];
 always_ff @(posedge clk) begin begin for(int i0=2;i0>=0;i0--) u[0]<=~d; u[b[7+:1]]<=t[b[7+:1]]*e; end end
 always_ff @(posedge clk) begin q1<=t[1]; q2<=u[b[5+:1]]-n[1]; end assign q3=n[c[3+:1]];
 always_comb begin f={d,e,~d,e}; f[4'(a%16)]=f[8]; f[12+:2]=f[11+:2]; f[3+:4]=e; for(int i=1;i<16;i+=2) f[i]=f[i-1]^d[0]; h='0; for(int i=0;i<16;i++) h[15-i]=f[i]&f[(i*3)%16]; end
 always_ff @(posedge clk) if(w1) g<=f; else for(int i=0;i<4;i++) g[i*4+:2]<=g[i*4+:2]+d;
endmodule
