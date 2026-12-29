module g1083(input clk,rst,input [7:0] a,b,c,input [5:0] d,e,input w1,w2,output logic [5:0] q1,q2,q3,output logic [23:0] f,g,output logic [15:0] h);
 logic [5:0] t[4][4]; logic [5:0] u[4][4]; logic [5:0] n[4][4];
 always_comb begin for(int x0=0;x0<4;x0++) for(int x1=0;x1<4;x1++) n[x0][x1]=u[x0][x1]; if(c[4]) n[c[3+:2]][0][3+:2]=u[a[3+:2]^2'd3][{a[0+:1],1'b1}];  if(b[6]) n[2'(b[0+:2]+1)][b[5+:2]][0+:1]=~d; else n[1][(c[0]?2'd0:2'd2)]={b,a}; begin n[2][2'(b[4+:2]+1)][1:0]={b,a}; begin begin n[0][b[3+:2]][4+:2]={b,a}; n[a[5+:2]][a[5+:2]^2'd3]=d; end n[3][b[3+:2]][2+:1]=~d; end end end
 for(genvar G=0;G<4;G++) always_ff @(posedge clk) if(w2) t[{b[2+:1],1'b1}][G]<=n[{b[2+:1],1'b1}][G]+d;
 always_ff @(posedge clk) for(int i=0;i<4;i++) u[i][1]<=t[3-i][1];
 always_ff @(posedge clk) begin q1<=t[b[5+:2]][c[2+:2]]; q2<=u[a[0+:2]][{b[4+:1],1'b0}]+n[2'(c[0+:2]+1)][0]; end assign q3=n[(b[0]?2'd0:2'd0)][b[4+:2]];
 always_comb begin f='0; for(int i=1;i<24;i+=2) f[i]=f[i-1]^a[i%8]; for(int i=0;i<4;i++) f[(b[1:0]^2'(i))*6+:1]=f[i*6+:1]+1'(i); h='0; for(int i=0;i<16;i++) h[15-i]=f[i]; end
 always_ff @(posedge clk) if(w1) g<=f; else for(int i=0;i<4;i++) g[i*6+:3]<=g[i*6+:3]+d;
endmodule
