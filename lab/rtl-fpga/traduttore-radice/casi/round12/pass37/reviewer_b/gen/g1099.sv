module g1099(input clk,rst,input [7:0] a,b,c,input [7:0] d,e,input w1,w2,output logic [7:0] q1,q2,q3,output logic [31:0] f,g,output logic [15:0] h);
 logic [7:0] t[2:0][5:0]; logic [7:0] u[2:0][5:0]; logic [7:0] n[2:0][5:0];
 always_comb begin for(int x0=0;x0<3;x0++) for(int x1=0;x1<6;x1++) n[x0][x1]=u[x0][x1]; if(c[1]) case(b[2+:2]) 0: n[((a[2+:2])<3?(a[2+:2]):2'd0)][((c[2+:3]^3'd3)<6?(c[2+:3]^3'd3):3'd0)][3:3]=n[((c[0+:2])<3?(c[0+:2]):2'd0)][((a[0+:3])<6?(a[0+:3]):3'd0)]*{b,a}; 1: if(b[2]) n[((b[2+:2]^2'd2)<3?(b[2+:2]^2'd2):2'd0)][(({c[0+:2],1'b0})<6?({c[0+:2],1'b0}):3'd0)][c[0+:3]]=n[((b[6+:2])%3)][(({b[3+:2],1'b0})%6)]|d;  default: n[((c[6+:2])<3?(c[6+:2]):2'd0)][((c[4+:3])%6)]=t[((a[0+:2])<3?(a[0+:2]):2'd0)][((3'(a[0+:3]+1))%6)]*{b,a}; endcase else n[((b[0+:2])%3)][(((a[0]?3'd4:3'd4))<6?((a[0]?3'd4:3'd4)):3'd0)][3:3]=n[((2'(b[1+:2]+1))<3?(2'(b[1+:2]+1)):2'd0)][(((a[0]?3'd0:3'd4))%6)]+~d; end
 for(genvar G=0;G<6;G++) always_ff @(posedge clk) if(a[G%8]) t[2][G]<=n[2][(G+1)%6]+d;
 always_ff @(negedge clk) if(w2) u[(({b[1+:1],1'b1})<3?({b[1+:1],1'b1}):2'd0)][((c[1+:3]^3'd7)<6?(c[1+:3]^3'd7):3'd0)]<=d;
 always_ff @(posedge clk) begin q1<=t[(((b[0]?2'd0:2'd2))%3)][1]; q2<=u[((a[5+:2])<3?(a[5+:2]):2'd0)][((c[3+:3])<6?(c[3+:3]):3'd0)]-n[(({c[3+:1],1'b0})<3?({c[3+:1],1'b0}):2'd0)][(({c[4+:2],1'b1})%6)]; end assign q3=n[(({a[2+:1],1'b1})<3?({a[2+:1],1'b1}):2'd0)][1];
 always_comb begin f='0; if(a[6]) f[12+:2]=e; else f[18+:2]=c; f[5'(a%32)]=f[15]; for(int i=0;i<4;i++) f[i*8+:8]=d^i; for(int i=0;i<4;i++) f[(b[1:0]^2'(i))*8+:1]=f[i*8+:1]+1'(i); for(int i=0;i<4;i++) f[(b[1:0]^2'(i))*8+:1]=f[i*8+:1]+1'(i); h='0; for(int i=0;i<16;i++) h[15-i]=f[i]&f[(i*3)%32]; end
 always_ff @(posedge clk) if(w1) g<=f; else for(int i=0;i<4;i++) g[i*8+:4]<=g[i*8+:4]+d;
endmodule
