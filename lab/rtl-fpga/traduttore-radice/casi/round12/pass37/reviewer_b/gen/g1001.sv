module g1001(input clk,rst,input [7:0] a,b,c,input [3:0] d,e,input w1,w2,output logic [3:0] q1,q2,q3,output logic [15:0] f,g,output logic [15:0] h);
 logic [3:0] t[7:0][2]; logic [3:0] u[7:0][2]; logic [3:0] n[7:0][2];
 always_comb begin for(int x0=0;x0<8;x0++) for(int x1=0;x1<2;x1++) n[x0][x1]=t[x0][x1]; n[(c[0]?3'd0:3'd7)][0][c[0+:2]]=e; if(c[6]) for(int i0=1;i0>=0;i0--) n[1][1][2:2]=n[(i0+1)%8][(a[0]?1'd1:1'd0)];  n[a[4+:3]][a[5+:1]][c[0+:2]]=~d; n[(a[0]?3'd1:3'd3)][1][2+:2]=n[a[5+:3]^3'd7][1'(b[1+:1]+1)]*d; end
 always_ff @(posedge clk) begin if(rst) for(int x0=0;x0<8;x0++) for(int x1=0;x1<2;x1++) t[x0][x1]<='0; else for(int x0=0;x0<8;x0++) for(int x1=0;x1<2;x1++) t[x0][x1]<=n[x0][x1]; end
 always_ff @(posedge clk) begin u[(c[0]?3'd5:3'd1)][c[5+:1]][2:1]<={b,a}; end
 always_ff @(posedge clk) begin q1<=t[3'(b[3+:3]+1)][b[5+:1]]; q2<=u[(a[0]?3'd2:3'd2)][a[4+:1]]-n[3'(a[0+:3]+1)][a[1+:1]]; end assign q3=n[(c[0]?3'd3:3'd7)][c[1+:1]];
 always_comb begin f={d,e,~d,e}; for(int i=0;i<16;i++) f[i*1+:1]=a^i; for(int i=1;i<16;i+=2) f[i]=f[i-1]^d[0]; if(a[3]) f[14+:1]=d; else f[4+:1]=c; for(int i=0;i<4;i++) f[(b[1:0]^2'(i))*4+:1]=f[i*4+:1]+1'(i); f[11+:2]=e; h='0; for(int i=0;i<16;i++) h[15-i]=f[i]&f[(i*3)%16]; end
 always_ff @(posedge clk) if(w1) g<=f; else for(int i=0;i<4;i++) g[i*4+:2]<=g[(i+1)%4*4+:2]+d;
endmodule
