module g1032(input clk,rst,input [7:0] a,b,c,input [7:0] d,e,input w1,w2,output logic [7:0] q1,q2,q3,output logic [31:0] f,g,output logic [15:0] h);
 logic [7:0] t[8][3][4]; logic [7:0] u[8][3][4]; logic [7:0] n[8][3][4];
 always_comb begin for(int x0=0;x0<8;x0++) for(int x1=0;x1<3;x1++) for(int x2=0;x2<4;x2++) n[x0][x1][x2]=t[x0][x1][x2]; for(int i0=3;i0>=0;i0--) n[i0][((2'(c[0+:2]+1))%3)][2][1:0]=(a[6]?d:n[(i0+6)%8][((a[0+:2]^2'd2)<3?(a[0+:2]^2'd2):2'd0)][2]); end
 for(genvar G=0;G<4;G++) always_ff @(posedge clk) if(w1) t[{b[4+:2],1'b1}][((b[5+:2])%3)][G]<=n[{b[4+:2],1'b1}][((b[5+:2])%3)][3-G]^e;
 always_ff @(negedge clk) if(w2) u[5][(((c[0]?2'd0:2'd0))<3?((c[0]?2'd0:2'd0)):2'd0)][a[0+:2]]<=d;
 always_ff @(posedge clk) begin q1<=t[a[4+:3]^3'd7][1][b[6+:2]]; q2<=u[c[3+:3]^3'd6][(({a[2+:1],1'b0})%3)][b[1+:2]^2'd3]^n[3'(a[0+:3]+1)][((c[6+:2])<3?(c[6+:2]):2'd0)][a[2+:2]]; end assign q3=n[(c[0]?3'd4:3'd0)][1][b[0+:2]];
 always_comb begin f='0; if(a[2]) f[30+:1]=d; else f[4+:1]=c; f[5'(b%32)]=^e; for(int i=0;i<32;i++) f[i*1+:1]=a^i; f[13+:8]=a; h='0; for(int i=0;i<16;i++) h[15-i]=f[i]^f[(i+1)%16]; end
 always_ff @(posedge clk) if(w1) g<=f; else for(int i=0;i<4;i++) g[i*8+:4]<=g[i*8+:4]+d;
endmodule
