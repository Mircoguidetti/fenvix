module g1022(input clk,rst,input [7:0] a,b,c,input [5:0] d,e,input w1,w2,output logic [5:0] q1,q2,q3,output logic [23:0] f,g,output logic [15:0] h);
 logic [5:0] t[5][3:0][1:0]; logic [5:0] u[5][3:0][1:0]; logic [5:0] n[5][3:0][1:0];
 initial for(int x0=0;x0<5;x0++) for(int x1=0;x1<4;x1++) for(int x2=0;x2<2;x2++) t[x0][x1][x2]=6'(x0*6+x1*4+x2*7);
 always_comb begin for(int x0=0;x0<5;x0++) for(int x1=0;x1<4;x1++) for(int x2=0;x2<2;x2++) n[x0][x1][x2]=t[x0][x1][x2]; n[((3'(c[3+:3]+1))<5?(3'(c[3+:3]+1)):3'd0)][{a[3+:1],1'b1}][a[2+:1]][2:2]=u[((b[4+:3])<5?(b[4+:3]):3'd0)][0][c[1+:1]]; for(int i0=0;i0<3;i0++) n[(i0+0)%5][c[5+:2]][c[5+:1]][2:1]=n[0][c[1+:2]][a[2+:1]]; n[((c[0+:3])<5?(c[0+:3]):3'd0)][a[0+:2]][b[4+:1]][5+:1]=d; end
 always_ff @(posedge clk) begin for(int i0=3;i0>=0;i0--) case(b[4+:2]) 0: case(b[1+:2]) 0: t[i0%5][3][b[2+:1]]<=d; 1: t[3-i0][2'(a[6+:2]+1)][c[1+:1]]<=u[4][{a[0+:1],1'b0}][1'(c[6+:1]+1)]-e; default: t[3-i0][c[4+:2]][a[4+:1]][1:1]<=(a[3]?d:u[i0%5][a[4+:2]^2'd0][(c[0]?1'd0:1'd0)]); endcase 1: t[1][(b[0]?2'd0:2'd3)][b[0+:1]]<=n[3-i0][{c[0+:1],1'b1}][c[3+:1]^1'd1]*d; default: t[3][3][0][2:1]<=e; endcase end
 always_ff @(negedge clk) if(w2) u[((3'(a[1+:3]+1))<5?(3'(a[1+:3]+1)):3'd0)][{b[4+:1],1'b1}][a[1+:1]]<=d;
 always_ff @(posedge clk) begin q1<=t[((b[2+:3]^3'd6)<5?(b[2+:3]^3'd6):3'd0)][(b[0]?2'd0:2'd3)][1]; q2<=u[(({a[5+:2],1'b1})%5)][{a[5+:1],1'b1}][b[5+:1]]+n[((a[5+:3]^3'd7)<5?(a[5+:3]^3'd7):3'd0)][0][c[1+:1]]; end assign q3=n[((c[3+:3])%5)][2'(b[3+:2]+1)][b[6+:1]];
 always_comb begin f={d,e,~d,e}; f[5'(b%24)]=f[13]; f[5'(c%24)]=^e; for(int i=0;i<4;i++) f[(b[1:0]^2'(i))*6+:6]=f[i*6+:6]+6'(i); h='0; for(int i=0;i<16;i++) h[15-i]=f[i]&f[(i*3)%24]; end
 always_ff @(posedge clk) if(w1) g<=f; else for(int i=0;i<4;i++) g[i*6+:3]<=g[i*6+:3]+d;
endmodule
