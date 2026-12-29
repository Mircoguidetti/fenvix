module g1097(input clk,rst,input [7:0] a,b,c,input [11:0] d,e,input w1,w2,output logic [11:0] q1,q2,q3,output logic [47:0] f,g,output logic [15:0] h);
 logic signed [11:0] t[2]; logic signed [11:0] u[2]; logic signed [11:0] n[2];
 initial for(int x0=0;x0<2;x0++) t[x0]=12'(x0*6);
 always_comb begin for(int x0=0;x0<2;x0++) n[x0]=t[x0]; n[1'(b[7+:1]+1)]=n[a[0+:1]]; n[(a[0]?1'd1:1'd0)]=~d; for(int i0=0;i0<2;i0++) if(c[0]) n[1]=t[1-i0]+d; else for(int i1=1;i1>=0;i1--) n[1-i1][9:8]=t[i0]^e; if(a[4]) begin for(int i0=0;i0<2;i0++) n[(i0+1)%2]={b,a}+i0; if(b[5]) n[b[5+:1]^1'd1]=n[0];  end  end
 for(genvar G=0;G<2;G++) always_ff @(posedge clk) if(a[G%8]) t[G]<=n[1-G];
 always_ff @(negedge clk) if(w2) u[(c[0]?1'd1:1'd0)]<=~d;
 always_ff @(posedge clk) begin q1<=t[1]; q2<=u[c[3+:1]]^n[a[7+:1]]; end assign q3=n[1'(a[7+:1]+1)];
 always_comb begin f={d,e,~d,e}; for(int i=0;i<4;i++) f[i*12+:12]=a^i; f[11+:12]=d; for(int i=3;i>=0;i--) f[i*12+:12]=f[36-i*12+:12]+1; h='0; for(int i=0;i<16;i++) h[15-i]=f[i]; end
 always_ff @(posedge clk) if(w1) g<=f; else for(int i=0;i<4;i++) g[(3-i)*12+:6]<=g[i*12+:6]+d;
endmodule
