module g1085(input clk,rst,input [7:0] a,b,c,input [15:0] d,e,input w1,w2,output logic [15:0] q1,q2,q3,output logic [63:0] f,g,output logic [15:0] h);
 logic [15:0] t[5][2]; logic [15:0] u[5][2]; logic [15:0] n[5][2];
 always_comb begin for(int x0=0;x0<5;x0++) for(int x1=0;x1<2;x1++) n[x0][x1]=t[x0][x1]; if(b[6]) n[((c[1+:3])%5)][c[3+:1]][c[0+:4]]=t[1][a[2+:1]]; else for(int i0=1;i0>=0;i0--) for(int i1=2;i1>=0;i1--) n[((a[5+:3])%5)][i0][c[0+:4]]=t[2*i0][a[0+:1]]|~d; end
 always_ff @(posedge clk) begin if(rst) for(int x0=0;x0<5;x0++) for(int x1=0;x1<2;x1++) t[x0][x1]<='0; else for(int x0=0;x0<5;x0++) for(int x1=0;x1<2;x1++) t[x0][x1]<=n[x0][x1]; end
 always_ff @(negedge clk) if(w2) u[((b[3+:3])%5)][(b[0]?1'd1:1'd1)]<=~d;
 always_ff @(posedge clk) begin q1<=t[(({c[4+:2],1'b0})<5?({c[4+:2],1'b0}):3'd0)][0]; q2<=u[((c[3+:3]^3'd4)%5)][b[2+:1]^1'd1]-n[((3'(a[0+:3]+1))<5?(3'(a[0+:3]+1)):3'd0)][a[6+:1]]; end assign q3=n[((a[5+:3])%5)][1'(b[1+:1]+1)];
 always_comb begin f='0; for(int i=63;i>=0;i--) f[i*1+:1]=f[63-i*1+:1]; f[2+:2]=a; for(int i=0;i<32;i++) f[i*2+:2]=d^i; f[6'(c%64)]=f[26]; for(int i=0;i<64;i++) f[i*1+:1]=a>>i; h='0; for(int i=0;i<16;i++) h[15-i]=f[i]; end
 always_ff @(posedge clk) if(w1) g<=f; else for(int i=0;i<4;i++) g[(3-i)*16+:8]<=g[(i+1)%4*16+:8]+d;
endmodule
