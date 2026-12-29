module g1069(input clk,rst,input [7:0] a,b,c,input [7:0] d,e,input w1,w2,output logic [7:0] q1,q2,q3,output logic [31:0] f,g,output logic [15:0] h);
 logic [7:0] t[5][5]; logic [7:0] u[5][5]; logic [7:0] n[5][5];
 initial for(int x0=0;x0<5;x0++) for(int x1=0;x1<5;x1++) t[x0][x1]=8'(x0*3+x1*8);
 always_comb begin for(int x0=0;x0<5;x0++) for(int x1=0;x1<5;x1++) n[x0][x1]=u[x0][x1]; n[((c[3+:3]^3'd0)%5)][((a[1+:3])<5?(a[1+:3]):3'd0)][c[0+:3]]=t[((a[0+:3])%5)][((c[1+:3])<5?(c[1+:3]):3'd0)]; begin for(int i0=1;i0>=0;i0--) n[2*i0][((b[1+:3])<5?(b[1+:3]):3'd0)][0+:4]=d; if(c[0]) begin n[((3'(c[0+:3]+1))<5?(3'(c[0+:3]+1)):3'd0)][3]=n[(({a[5+:2],1'b0})<5?({a[5+:2],1'b0}):3'd0)][((b[4+:3]^3'd4)%5)]*d; n[((a[0+:3])%5)][((3'(c[2+:3]+1))<5?(3'(c[2+:3]+1)):3'd0)]={b,a}; end else n[((c[1+:3])<5?(c[1+:3]):3'd0)][2][6+:1]=d; end end
 always_ff @(posedge clk) begin if(rst) for(int x0=0;x0<5;x0++) for(int x1=0;x1<5;x1++) t[x0][x1]<='0; else for(int x0=0;x0<5;x0++) for(int x1=0;x1<5;x1++) t[x0][x1]<=n[x0][x1]; end
 always_ff @(posedge clk) begin u[((3'(b[0+:3]+1))%5)][2][5:5]<=n[((c[1+:3]^3'd4)%5)][(({a[1+:2],1'b0})%5)]; end
 always_ff @(posedge clk) begin q1<=t[2][((c[5+:3])<5?(c[5+:3]):3'd0)]; q2<=u[(({a[3+:2],1'b0})<5?({a[3+:2],1'b0}):3'd0)][((b[0+:3])%5)]+n[3][((b[1+:3])<5?(b[1+:3]):3'd0)]; end assign q3=n[((3'(b[2+:3]+1))<5?(3'(b[2+:3]+1)):3'd0)][(({b[2+:2],1'b0})<5?({b[2+:2],1'b0}):3'd0)];
 always_comb begin f='0; for(int i=1;i<32;i+=2) f[i]=f[i-1]^d[0]; for(int i=1;i<32;i+=2) f[i]=f[i-1]^a[i%8]; for(int i=31;i>=0;i--) f[i*1+:1]=f[31-i*1+:1]+1; if(a[5]) f[8+:1]=e; else f[21+:1]=c; h='0; for(int i=0;i<16;i++) h[15-i]=f[i]^f[(i+1)%16]; end
 always_ff @(posedge clk) if(w1) g<=f; else for(int i=0;i<4;i++) g[i*8+:4]<=g[i*8+:4]+d;
endmodule
