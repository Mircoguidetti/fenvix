module g1094(input clk,rst,input [7:0] a,b,c,input [11:0] d,e,input w1,w2,output logic [11:0] q1,q2,q3,output logic [47:0] f,g,output logic [15:0] h);
 logic signed [11:0] t[6][4]; logic signed [11:0] u[6][4]; logic signed [11:0] n[6][4];
 initial for(int x0=0;x0<6;x0++) for(int x1=0;x1<4;x1++) t[x0][x1]=12'(x0*7+x1*1);
 always_comb begin for(int x0=0;x0<6;x0++) for(int x1=0;x1<4;x1++) n[x0][x1]=t[x0][x1]; case(b[5+:2]) 0: n[((b[1+:3])<6?(b[1+:3]):3'd0)][a[6+:2]]=n[(({a[5+:2],1'b1})%6)][a[0+:2]^2'd0]; 2: n[((a[3+:3])<6?(a[3+:3]):3'd0)][2'(b[4+:2]+1)]=(a[6]?d:n[((b[1+:3])%6)][a[2+:2]^2'd2]); default: n[((b[2+:3])<6?(b[2+:3]):3'd0)][2][2+:2]=n[2][c[0+:2]]; endcase n[((a[2+:3])%6)][a[4+:2]^2'd3]=d; for(int i0=0;i0<3;i0++) n[2*i0+1][3]={b,a}+i0; if(b[3]) n[5][(a[0]?2'd2:2'd1)][8+:1]=n[((c[3+:3])%6)][a[1+:2]]^~d;  end
 always_ff @(posedge clk) begin if(rst) for(int x0=0;x0<6;x0++) for(int x1=0;x1<4;x1++) t[x0][x1]<='0; else for(int x0=0;x0<6;x0++) for(int x1=0;x1<4;x1++) t[x0][x1]<=n[x0][x1]; end
 always_ff @(posedge clk) begin u[5][2'(a[3+:2]+1)][11:10]<=u[((a[0+:3])<6?(a[0+:3]):3'd0)][a[1+:2]^2'd2]*{b,a}; case(b[5+:2]) 0: u[((b[4+:3])<6?(b[4+:3]):3'd0)][(a[0]?2'd0:2'd0)][10+:2]<=u[((c[2+:3])<6?(c[2+:3]):3'd0)][2'(a[4+:2]+1)]*d; 1: if(b[5]) u[(({b[0+:2],1'b1})%6)][c[5+:2]]<=t[((a[4+:3])<6?(a[4+:3]):3'd0)][{a[1+:1],1'b0}]+e; else u[2][a[5+:2]][2+:2]<=t[((b[2+:3]^3'd5)<6?(b[2+:3]^3'd5):3'd0)][a[6+:2]]+~d; default: u[((a[0+:3])<6?(a[0+:3]):3'd0)][b[3+:2]][2+:2]<={b,a}; endcase end
 always_ff @(posedge clk) begin q1<=t[5][b[4+:2]]; q2<=u[((c[2+:3])%6)][{b[2+:1],1'b0}]+n[((b[1+:3])%6)][0]; end assign q3=n[5][a[0+:2]];
 always_comb begin f='0; for(int i=0;i<4;i++) f[(b[1:0]^2'(i))*12+:12]=f[i*12+:12]+12'(i); if(a[1]) f[27+:12]=e; else f[19+:12]=c; for(int i=0;i<24;i++) f[i*2+:2]=a^i; h='0; for(int i=0;i<16;i++) h[15-i]=f[i]; end
 always_ff @(posedge clk) if(w1) g<=f; else for(int i=0;i<4;i++) g[i*12+:6]<=g[(i+1)%4*12+:6]+d;
endmodule
