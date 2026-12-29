module g1028(input clk,rst,input [7:0] a,b,c,input [7:0] d,e,input w1,w2,output logic [7:0] q1,q2,q3,output logic [31:0] f,g,output logic [15:0] h);
 logic signed [7:0] t[2][6][3:0]; logic signed [7:0] u[2][6][3:0]; logic signed [7:0] n[2][6][3:0];
 always_comb begin for(int x0=0;x0<2;x0++) for(int x1=0;x1<6;x1++) for(int x2=0;x2<4;x2++) n[x0][x1][x2]=t[x0][x1][x2]; if(c[1]) for(int i0=0;i0<2;i0++) if(b[0]) n[1-i0][(((c[0]?3'd5:3'd5))<6?((c[0]?3'd5:3'd5)):3'd0)][{b[3+:1],1'b0}][c[0+:3]]=t[0][((a[4+:3])<6?(a[4+:3]):3'd0)][b[6+:2]^2'd1]*d;  else if(b[0]) if(a[6]) n[b[4+:1]][((c[1+:3])%6)][(a[0]?2'd3:2'd0)][2:2]=(a[6]?d:n[a[5+:1]][0][c[0+:2]]);   end
 for(genvar G=0;G<4;G++) always_ff @(posedge clk) if(w1) t[1][5][G]<=n[1][5][G]^e;
 always_ff @(posedge clk) for(int i=0;i<2;i++) u[i][((b[1+:3])<6?(b[1+:3]):3'd0)][b[4+:2]]<=t[1-i][((b[1+:3])<6?(b[1+:3]):3'd0)][c[1+:2]^2'd2];
 always_ff @(posedge clk) begin q1<=t[a[3+:1]][1][a[6+:2]]; q2<=u[c[2+:1]][((3'(c[5+:3]+1))%6)][{c[4+:1],1'b1}]-n[1][(({a[3+:2],1'b0})<6?({a[3+:2],1'b0}):3'd0)][c[4+:2]]; end assign q3=n[c[4+:1]][((a[3+:3])%6)][c[6+:2]];
 always_comb begin f=g; if(a[3]) f[4+:8]=d; else f[23+:8]=c; for(int i=0;i<16;i++) f[i*2+:2]=e^i; for(int i=0;i<4;i++) f[(b[1:0]^2'(i))*8+:2]=f[i*8+:2]+2'(i); for(int i=1;i<32;i+=2) f[i]=f[i-1]^d[0]; for(int i=1;i<32;i+=2) f[i]=f[i-1]^a[i%8]; h='0; for(int i=0;i<16;i++) h[15-i]=f[i]; end
 always_ff @(posedge clk) if(w1) g<=f; else for(int i=0;i<4;i++) g[(3-i)*8+:4]<=g[i*8+:4]+d;
endmodule
