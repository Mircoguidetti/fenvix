module g1049(input clk,rst,input [7:0] a,b,c,input [15:0] d,e,input w1,w2,output logic [15:0] q1,q2,q3,output logic [63:0] f,g,output logic [15:0] h);
 logic signed [15:0] t[8][2][2:0]; logic signed [15:0] u[8][2][2:0]; logic signed [15:0] n[8][2][2:0];
 initial for(int x0=0;x0<8;x0++) for(int x1=0;x1<2;x1++) for(int x2=0;x2<3;x2++) t[x0][x1][x2]=16'(x0*3+x1*1+x2*1);
 always_comb begin for(int x0=0;x0<8;x0++) for(int x1=0;x1<2;x1++) for(int x2=0;x2<3;x2++) n[x0][x1][x2]=t[x0][x1][x2]; case(b[0+:2]) 0: for(int i0=0;i0<3;i0++) begin n[0][c[1+:1]][1][11+:1]=(a[6]?~d:t[i0%8][b[6+:1]^1'd1][1]); n[i0][1][(((a[0]?2'd0:2'd1))%3)][10+:2]=d; end 2: n[{a[3+:2],1'b1}][a[1+:1]][(((a[0]?2'd2:2'd0))%3)][c[0+:4]]={b,a}; default: n[0][b[5+:1]][((b[6+:2])<3?(b[6+:2]):2'd0)][6+:2]=n[(b[0]?3'd5:3'd1)][0][((c[5+:2])%3)]; endcase end
 for(genvar G=0;G<3;G++) always_ff @(posedge clk) if(w1) t[b[2+:3]][a[7+:1]][G]<=n[b[2+:3]][a[7+:1]][(G+1)%3];
 always_ff @(posedge clk) begin if(b[3]) u[b[3+:3]][a[4+:1]][((a[2+:2])<3?(a[2+:2]):2'd0)][0:0]<=n[{a[5+:2],1'b0}][b[6+:1]^1'd1][((b[3+:2])<3?(b[3+:2]):2'd0)]*e; else u[(b[0]?3'd3:3'd0)][(a[0]?1'd0:1'd1)][((c[1+:2])%3)][8+:2]<=d; u[2][a[1+:1]][(((b[0]?2'd0:2'd2))<3?((b[0]?2'd0:2'd2)):2'd0)][13+:1]<=(a[2]?d:n[a[3+:3]^3'd7][(a[0]?1'd1:1'd1)][((c[0+:2])<3?(c[0+:2]):2'd0)]); end
 always_ff @(posedge clk) begin q1<=t[b[1+:3]][0][((b[5+:2])<3?(b[5+:2]):2'd0)]; q2<=u[{b[5+:2],1'b0}][1'(a[4+:1]+1)][((c[6+:2])<3?(c[6+:2]):2'd0)]^n[6][a[2+:1]][((b[4+:2])<3?(b[4+:2]):2'd0)]; end assign q3=n[{b[1+:2],1'b0}][b[1+:1]][((c[6+:2])%3)];
 always_comb begin f=g; for(int i=0;i<4;i++) f[(b[1:0]^2'(i))*16+:1]=f[i*16+:1]+1'(i); for(int i=0;i<4;i++) f[(b[1:0]^2'(i))*16+:16]=f[i*16+:16]+16'(i); for(int i=1;i<64;i+=2) f[i]=f[i-1]^a[i%8]; if(a[5]) f[13+:16]=e; else f[24+:16]=c; if(a[7]) f[27+:1]=a; else f[19+:1]=c; h='0; for(int i=0;i<16;i++) h[15-i]=f[i]^f[(i+1)%16]; end
 always_ff @(posedge clk) if(w1) g<=f; else for(int i=0;i<4;i++) g[i*16+:8]<=g[i*16+:8]+d;
endmodule
