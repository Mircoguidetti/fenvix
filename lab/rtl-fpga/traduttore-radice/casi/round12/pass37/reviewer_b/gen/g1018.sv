module g1018(input clk,rst,input [7:0] a,b,c,input [7:0] d,e,input w1,w2,output logic [7:0] q1,q2,q3,output logic [31:0] f,g,output logic [15:0] h);
 logic [7:0] t[6][1:0][6]; logic [7:0] u[6][1:0][6]; logic [7:0] n[6][1:0][6];
 initial for(int x0=0;x0<6;x0++) for(int x1=0;x1<2;x1++) for(int x2=0;x2<6;x2++) t[x0][x1][x2]=8'(x0*3+x1*9+x2*7);
 always_comb begin for(int x0=0;x0<6;x0++) for(int x1=0;x1<2;x1++) for(int x2=0;x2<6;x2++) n[x0][x1][x2]=t[x0][x1][x2]; n[5][a[6+:1]^1'd0][3]=(a[3]?d:n[((c[2+:3])<6?(c[2+:3]):3'd0)][b[0+:1]][((a[0+:3])<6?(a[0+:3]):3'd0)]); end
 always_ff @(posedge clk) begin if(rst) for(int x0=0;x0<6;x0++) for(int x1=0;x1<2;x1++) for(int x2=0;x2<6;x2++) t[x0][x1][x2]<='0; else for(int x0=0;x0<6;x0++) for(int x1=0;x1<2;x1++) for(int x2=0;x2<6;x2++) t[x0][x1][x2]<=n[x0][x1][x2]; end
 always_ff @(posedge clk) begin u[((c[1+:3])%6)][c[3+:1]][((b[1+:3]^3'd0)%6)][c[0+:3]]<=t[((c[1+:3])<6?(c[1+:3]):3'd0)][1'(b[2+:1]+1)][((c[5+:3])<6?(c[5+:3]):3'd0)]; end
 always_ff @(posedge clk) begin q1<=t[(({c[0+:2],1'b1})%6)][c[5+:1]][((3'(b[2+:3]+1))%6)]; q2<=u[1][a[2+:1]][(({c[2+:2],1'b0})<6?({c[2+:2],1'b0}):3'd0)]-n[((c[5+:3])%6)][a[4+:1]][((c[3+:3])<6?(c[3+:3]):3'd0)]; end assign q3=n[0][c[4+:1]][(((c[0]?3'd2:3'd5))<6?((c[0]?3'd2:3'd5)):3'd0)];
 always_comb begin f=g; for(int i=0;i<4;i++) f[(b[1:0]^2'(i))*8+:2]=f[i*8+:2]+2'(i); f[5'(c%32)]=f[7]; for(int i=15;i>=0;i--) f[i*2+:2]=f[30-i*2+:2]^a; for(int i=1;i<32;i+=2) f[i]=f[i-1]^f[i]; for(int i=1;i<32;i+=2) f[i]=f[i-1]^d[0]; h='0; for(int i=0;i<16;i++) h[15-i]=f[i]&f[(i*3)%32]; end
 always_ff @(posedge clk) if(w1) g<=f; else for(int i=0;i<4;i++) g[i*8+:4]<=g[(i+1)%4*8+:4]+d;
endmodule
