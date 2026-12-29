module g1016(input clk,rst,input [7:0] a,b,c,input [7:0] d,e,input w1,w2,output logic [7:0] q1,q2,q3,output logic [31:0] f,g,output logic [15:0] h);
 logic [7:0] t[4:0][4][5:0]; logic [7:0] u[4:0][4][5:0]; logic [7:0] n[4:0][4][5:0];
 always_comb begin for(int x0=0;x0<5;x0++) for(int x1=0;x1<4;x1++) for(int x2=0;x2<6;x2++) n[x0][x1][x2]=u[x0][x1][x2]; n[3][3][1]=t[((b[2+:3])<5?(b[2+:3]):3'd0)][b[2+:2]][(((c[0]?3'd2:3'd5))%6)]; end
 for(genvar G=0;G<6;G++) always_ff @(posedge clk) if(w2) t[((a[1+:3])%5)][2'(c[2+:2]+1)][G]<=n[((a[1+:3])%5)][2'(c[2+:2]+1)][5-G]^e;
 always_ff @(posedge clk) begin begin begin u[(({a[4+:2],1'b1})%5)][a[2+:2]^2'd2][(({a[2+:2],1'b1})<6?({a[2+:2],1'b1}):3'd0)]<=d; u[((b[1+:3]^3'd6)%5)][a[1+:2]][((c[0+:3])%6)]<=u[((b[2+:3])<5?(b[2+:3]):3'd0)][c[6+:2]][((c[0+:3]^3'd3)<6?(c[0+:3]^3'd3):3'd0)]*~d; end u[(((c[0]?3'd1:3'd2))%5)][c[3+:2]][((a[4+:3]^3'd7)%6)][0+:4]<={b,a}; end u[1][a[3+:2]][((c[2+:3])<6?(c[2+:3]):3'd0)][7:7]<=u[2][(c[0]?2'd0:2'd1)][((b[0+:3])<6?(b[0+:3]):3'd0)]&~d; end
 always_ff @(posedge clk) begin q1<=t[(((c[0]?3'd0:3'd2))%5)][1][(({b[3+:2],1'b0})<6?({b[3+:2],1'b0}):3'd0)]; q2<=u[((a[5+:3])%5)][{b[6+:1],1'b0}][((b[3+:3])<6?(b[3+:3]):3'd0)]^n[(((a[0]?3'd0:3'd2))%5)][c[4+:2]][((c[4+:3])%6)]; end assign q3=n[((a[1+:3])%5)][b[2+:2]][((c[5+:3])%6)];
 always_comb begin f='0; for(int i=1;i<32;i+=2) f[i]=f[i-1]^a[i%8]; if(a[6]) f[17+:2]=d; else f[24+:2]=c; h='0; for(int i=0;i<16;i++) h[15-i]=f[i]^f[(i+1)%16]; end
 always_ff @(posedge clk) if(w1) g<=f; else for(int i=0;i<4;i++) g[i*8+:4]<=g[i*8+:4]+d;
endmodule
