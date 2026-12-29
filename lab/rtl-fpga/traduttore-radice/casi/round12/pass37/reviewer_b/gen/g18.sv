module g18(input clk,rst,input [7:0] a,b,c,input [5:0] d,e,input w1,w2,output logic [5:0] q1,q2,q3,output logic [23:0] f,g,output logic [15:0] h);
 logic signed [5:0] t[6]; logic signed [5:0] u[6]; logic signed [5:0] n[6];
 always_comb begin for(int x0=0;x0<6;x0++) n[x0]=t[x0]; n[((b[2+:3]^3'd7)<6?(b[2+:3]^3'd7):3'd0)][5:5]=~d; n[((a[1+:3]^3'd3)%6)][3:1]=t[((3'(a[2+:3]+1))<6?(3'(a[2+:3]+1)):3'd0)]*d; for(int i0=5;i0>=0;i0--) n[4][5:4]=n[(i0+3)%6]|e; for(int i0=0;i0<6;i0++) for(int i1=2;i1>=0;i1--) n[3][1+:3]=t[i0]&e; end
 always_ff @(posedge clk) begin if(rst) for(int x0=0;x0<6;x0++) t[x0]<='0; else for(int x0=0;x0<6;x0++) t[x0]<=n[x0]; end
 always_ff @(posedge clk) if(w2) u[(((c[0]?3'd4:3'd2))%6)]<=e;
 always_ff @(posedge clk) begin q1<=t[5]; q2<=u[0]+n[(({b[3+:2],1'b1})%6)]; end assign q3=n[((b[1+:3])<6?(b[1+:3]):3'd0)];
 always_comb begin f='0; for(int i=1;i<24;i+=2) f[i]=f[i-1]^a[i%8]; for(int i=11;i>=0;i--) f[i*2+:2]=f[22-i*2+:2]^a; for(int i=1;i<24;i+=2) f[i]=f[i-1]^a[i%8]; for(int i=11;i>=0;i--) f[i*2+:2]=f[22-i*2+:2]; for(int i=0;i<4;i++) f[(b[1:0]^2'(i))*6+:2]=f[i*6+:2]+2'(i); h='0; for(int i=0;i<16;i++) h[15-i]=f[i]; end
 always_ff @(posedge clk) if(w1) g<=f; else for(int i=0;i<4;i++) g[3-i*6+:3]<=g[i*6+:3]+d;
endmodule
