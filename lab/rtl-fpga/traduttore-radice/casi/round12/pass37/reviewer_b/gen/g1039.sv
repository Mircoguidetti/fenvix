module g1039(input clk,rst,input [7:0] a,b,c,input [15:0] d,e,input w1,w2,output logic [15:0] q1,q2,q3,output logic [63:0] f,g,output logic [15:0] h);
 logic [15:0] t[3][6]; logic [15:0] u[3][6]; logic [15:0] n[3][6];
 always_comb begin for(int x0=0;x0<3;x0++) for(int x1=0;x1<6;x1++) n[x0][x1]=t[x0][x1]; for(int i0=0;i0<2;i0++) if(a[5]) if(c[4]) n[1-i0][(({b[3+:2],1'b1})%6)][1:1]=n[i0][(({c[5+:2],1'b0})%6)]^d;  else if(b[5]) n[i0%3][0][c[0+:4]]=(a[4]?~d:t[i0][(((c[0]?3'd4:3'd2))<6?((c[0]?3'd4:3'd2)):3'd0)]); else n[(i0+0)%3][(((b[0]?3'd5:3'd2))<6?((b[0]?3'd5:3'd2)):3'd0)][c[0+:4]]=e+i0; n[2][((b[1+:3])<6?(b[1+:3]):3'd0)][15:14]=u[((a[3+:2])<3?(a[3+:2]):2'd0)][((c[0+:3]^3'd2)<6?(c[0+:3]^3'd2):3'd0)]-~d; end
 for(genvar G=0;G<6;G++) always_ff @(posedge clk) if(w1) t[(({a[2+:1],1'b0})%3)][G]<=n[(({a[2+:1],1'b0})%3)][(G+1)%6]^e;
 always_ff @(posedge clk) begin u[(((b[0]?2'd1:2'd1))%3)][((c[0+:3]^3'd4)<6?(c[0+:3]^3'd4):3'd0)][c[0+:4]]<=(a[2]?e:u[2][((c[3+:3])%6)]); if(c[0]) u[(({c[4+:1],1'b1})<3?({c[4+:1],1'b1}):2'd0)][((b[5+:3])<6?(b[5+:3]):3'd0)][5+:8]<=t[((c[1+:2])<3?(c[1+:2]):2'd0)][4]-d; else u[((c[0+:2])%3)][((b[4+:3])%6)][11:4]<=d; end
 always_ff @(posedge clk) begin q1<=t[1][((c[0+:3]^3'd1)%6)]; q2<=u[2][((b[5+:3])%6)]^n[((2'(a[2+:2]+1))%3)][((c[1+:3])<6?(c[1+:3]):3'd0)]; end assign q3=n[((a[6+:2])%3)][((b[0+:3])%6)];
 always_comb begin f='0; for(int i=63;i>=0;i--) f[i*1+:1]=f[63-i*1+:1]+1; for(int i=1;i<64;i+=2) f[i]=f[i-1]^d[0]; f[34+:16]=f[29+:16]; if(a[0]) f[47+:2]=a; else f[4+:2]=c; h='0; for(int i=0;i<16;i++) h[15-i]=f[i]^f[(i+1)%16]; end
 always_ff @(posedge clk) if(w1) g<=f; else for(int i=0;i<4;i++) g[(3-i)*16+:8]<=g[(i+1)%4*16+:8]+d;
endmodule
