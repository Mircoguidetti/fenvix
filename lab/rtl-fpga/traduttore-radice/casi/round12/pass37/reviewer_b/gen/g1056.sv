module g1056(input clk,rst,input [7:0] a,b,c,input [3:0] d,e,input w1,w2,output logic [3:0] q1,q2,q3,output logic [15:0] f,g,output logic [15:0] h);
 logic signed [3:0] t[8][8]; logic signed [3:0] u[8][8]; logic signed [3:0] n[8][8];
 always_comb begin for(int x0=0;x0<8;x0++) for(int x1=0;x1<8;x1++) n[x0][x1]=t[x0][x1]; if(c[7]) if(c[3]) n[c[3+:3]][0][0:0]=n[b[1+:3]][a[3+:3]^3'd1]-d;   for(int i0=0;i0<4;i0++) if(a[4]) for(int i1=0;i1<8;i1++) n[i1][3-i0]=d+i0;  for(int i0=2;i0>=0;i0--) n[1][c[4+:3]]=n[c[5+:3]][b[2+:3]]*~d; if(c[0]) begin n[{a[4+:2],1'b1}][b[0+:3]]=d; begin n[b[5+:3]][{c[1+:2],1'b1}]=t[3'(c[3+:3]+1)][c[3+:3]^3'd6]*e; n[7][3'(c[2+:3]+1)][c[0+:2]]=~d; end end  end
 for(genvar G=0;G<8;G++) always_ff @(posedge clk) if(a[G%8]) t[a[0+:3]][G]<=n[a[0+:3]][G]^e;
 always_ff @(posedge clk) if(w2) u[a[1+:3]][b[5+:3]]<=(a[2]?{b,a}:u[a[5+:3]][3'(b[0+:3]+1)]);
 always_ff @(posedge clk) begin q1<=t[c[1+:3]^3'd0][4]; q2<=u[b[5+:3]][{a[0+:2],1'b1}]^n[5][{a[2+:2],1'b0}]; end assign q3=n[b[5+:3]^3'd1][b[1+:3]];
 always_comb begin f={d,e,~d,e}; f[4'(a%16)]=f[14]; for(int i=7;i>=0;i--) f[i*2+:2]=f[14-i*2+:2]+1; for(int i=15;i>=0;i--) f[i*1+:1]=f[15-i*1+:1]; for(int i=0;i<4;i++) f[i*4+:4]=d^i; f[12+:2]=e; for(int i=1;i<16;i+=2) f[i]=f[i-1]^a[i%8]; h='0; for(int i=0;i<16;i++) h[15-i]=f[i]; end
 always_ff @(posedge clk) if(w1) g<=f; else for(int i=0;i<4;i++) g[(3-i)*4+:2]<=g[(i+1)%4*4+:2]+d;
endmodule
