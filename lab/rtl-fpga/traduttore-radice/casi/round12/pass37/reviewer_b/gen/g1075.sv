module g1075(input clk,rst,input [7:0] a,b,c,input [7:0] d,e,input w1,w2,output logic [7:0] q1,q2,q3,output logic [31:0] f,g,output logic [15:0] h);
 logic signed [7:0] t[3]; logic signed [7:0] u[3]; logic signed [7:0] n[3];
 initial for(int x0=0;x0<3;x0++) t[x0]=8'(x0*9);
 always_comb begin for(int x0=0;x0<3;x0++) n[x0]=t[x0]; begin if(a[7]) for(int i0=2;i0>=0;i0--) n[(i0+1)%3]=(a[3]?~d:t[0]); else n[2][c[0+:3]]=n[((a[1+:2])<3?(a[1+:2]):2'd0)]; for(int i0=1;i0>=0;i0--) begin n[1][3+:1]={b,a}; n[(i0+2)%3][3+:2]=(a[3]?{b,a}:n[i0%3]); end end if(b[6]) if(c[1]) n[0][0+:1]={b,a}; else n[((b[3+:2])%3)][c[0+:3]]=d; else n[((2'(a[4+:2]+1))%3)][1+:4]=d; if(a[0]) case(b[0+:2]) 0: n[2][c[0+:3]]=e; 1: n[(({a[1+:1],1'b1})%3)][5+:2]=n[(((b[0]?2'd2:2'd1))%3)]; default: begin n[(({b[4+:1],1'b0})%3)][3+:4]=n[0]*e; n[((c[0+:2])%3)][5+:2]=~d; end endcase  end
 always_ff @(posedge clk) begin if(rst) for(int x0=0;x0<3;x0++) t[x0]<='0; else for(int x0=0;x0<3;x0++) t[x0]<=n[x0]; end
 always_ff @(posedge clk) for(int i=0;i<3;i++) u[i]<=t[2-i];
 always_ff @(posedge clk) begin q1<=t[((c[0+:2])<3?(c[0+:2]):2'd0)]; q2<=u[((a[6+:2])%3)]+n[((2'(c[1+:2]+1))<3?(2'(c[1+:2]+1)):2'd0)]; end assign q3=n[((c[0+:2])<3?(c[0+:2]):2'd0)];
 always_comb begin f='0; if(a[1]) f[23+:2]=e; else f[14+:2]=c; for(int i=0;i<4;i++) f[(b[1:0]^2'(i))*8+:2]=f[i*8+:2]+2'(i); for(int i=15;i>=0;i--) f[i*2+:2]=f[30-i*2+:2]|d; f[5'(a%32)]=d[0]; f[5'(a%32)]=d[0]; h='0; for(int i=0;i<16;i++) h[15-i]=f[i]&f[(i*3)%32]; end
 always_ff @(posedge clk) if(w1) g<=f; else for(int i=0;i<4;i++) g[i*8+:4]<=g[i*8+:4]+d;
endmodule
