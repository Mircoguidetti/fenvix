module g1034(input clk,rst,input [7:0] a,b,c,input [3:0] d,e,input w1,w2,output logic [3:0] q1,q2,q3,output logic [15:0] f,g,output logic [15:0] h);
 logic signed [3:0] t[2]; logic signed [3:0] u[2]; logic signed [3:0] n[2];
 always_comb begin for(int x0=0;x0<2;x0++) n[x0]=t[x0]; for(int i0=2;i0>=0;i0--) begin if(a[0]) n[1][c[0+:2]]=n[i0%2]*{b,a};  if(c[6]) n[i0%2][1:1]=(a[6]?d:n[0]);  end n[b[7+:1]][3:2]={b,a}; n[c[3+:1]][2+:2]=d; for(int i0=2;i0>=0;i0--) for(int i1=0;i1<2;i1++) n[i0%2][1:0]=d; end
 for(genvar G=0;G<2;G++) always_ff @(posedge clk) if(w2) t[G]<=n[G]^e;
 always_ff @(posedge clk) begin begin for(int i0=0;i0<4;i0++) u[i0%2]<=t[1]; for(int i0=0;i0<3;i0++) u[i0%2][c[0+:2]]<=n[i0%2]*d; end begin u[1][3+:1]<=t[c[6+:1]^1'd0]-d; u[c[0+:1]]<=t[a[0+:1]^1'd1]*d; end end
 always_ff @(posedge clk) begin q1<=t[0]; q2<=u[0]+n[1'(a[7+:1]+1)]; end assign q3=n[1];
 always_comb begin f=g; f[4'(a%16)]=^e; f[4'(b%16)]=^e; if(a[1]) f[2+:2]=d; else f[11+:2]=c; if(a[2]) f[3+:2]=d; else f[13+:2]=c; if(a[4]) f[12+:1]=a; else f[13+:1]=c; if(a[4]) f[11+:1]=d; else f[14+:1]=c; h='0; for(int i=0;i<16;i++) h[15-i]=f[i]^f[(i+1)%16]; end
 always_ff @(posedge clk) if(w1) g<=f; else for(int i=0;i<4;i++) g[(3-i)*4+:2]<=g[(i+1)%4*4+:2]+d;
endmodule
