module g1042(input clk,rst,input [7:0] a,b,c,input [5:0] d,e,input w1,w2,output logic [5:0] q1,q2,q3,output logic [23:0] f,g,output logic [15:0] h);
 logic signed [5:0] t[4][2]; logic signed [5:0] u[4][2]; logic signed [5:0] n[4][2];
 always_comb begin for(int x0=0;x0<4;x0++) for(int x1=0;x1<2;x1++) n[x0][x1]=t[x0][x1]; n[a[2+:2]][c[7+:1]^1'd1][2+:1]=u[1][(a[0]?1'd0:1'd0)]+{b,a}; begin n[3][0][4:4]=d; if(c[5]) n[1][a[0+:1]]=e;  end end
 for(genvar G=0;G<2;G++) always_ff @(posedge clk) if(w1) t[c[2+:2]][G]<=n[c[2+:2]][G];
 always_ff @(posedge clk) if(w2) u[(a[0]?2'd3:2'd1)][(b[0]?1'd1:1'd1)]<=u[3][b[3+:1]]-~d;
 always_ff @(posedge clk) begin q1<=t[b[2+:2]^2'd3][(b[0]?1'd0:1'd0)]; q2<=u[b[0+:2]][(c[0]?1'd1:1'd1)]-n[a[0+:2]][c[6+:1]]; end assign q3=n[c[5+:2]][(a[0]?1'd0:1'd0)];
 always_comb begin f={d,e,~d,e}; f[14+:2]=f[12+:2]; for(int i=11;i>=0;i--) f[i*2+:2]=f[22-i*2+:2]^a; f[2+:2]=a; for(int i=0;i<4;i++) f[(b[1:0]^2'(i))*6+:1]=f[i*6+:1]+1'(i); for(int i=0;i<4;i++) f[i*6+:6]=a^i; for(int i=23;i>=0;i--) f[i*1+:1]=f[23-i*1+:1]^a; h='0; for(int i=0;i<16;i++) h[15-i]=f[i]&f[(i*3)%24]; end
 always_ff @(posedge clk) if(w1) g<=f; else for(int i=0;i<4;i++) g[(3-i)*6+:3]<=g[(i+1)%4*6+:3]+d;
endmodule
