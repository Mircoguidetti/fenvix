module g1031(input clk,rst,input [7:0] a,b,c,input [15:0] d,e,input w1,w2,output logic [15:0] q1,q2,q3,output logic [63:0] f,g,output logic [15:0] h);
 logic signed [15:0] t[2]; logic signed [15:0] u[2]; logic signed [15:0] n[2];
 always_comb begin for(int x0=0;x0<2;x0++) n[x0]=t[x0]; n[b[5+:1]]=n[(c[0]?1'd0:1'd0)]; n[a[7+:1]][15+:1]=d; begin begin for(int i0=3;i0>=0;i0--) n[i0%2][c[0+:4]]=t[0]^{b,a}; case(b[0+:2]) 0: n[(c[0]?1'd1:1'd1)][c[0+:4]]=n[c[5+:1]]; 2: n[b[2+:1]][c[0+:4]]=t[(a[0]?1'd0:1'd0)]; default: n[1'(b[2+:1]+1)][1:0]=~d; endcase end for(int i0=1;i0>=0;i0--) if(c[1]) n[i0]=~d; else n[0]=~d+i0; end end
 always_ff @(posedge clk) begin if(rst) for(int x0=0;x0<2;x0++) t[x0]<='0; else for(int x0=0;x0<2;x0++) t[x0]<=n[x0]; end
 always_ff @(posedge clk) for(int i=0;i<2;i++) u[i]<=t[1-i];
 always_ff @(posedge clk) begin q1<=t[b[1+:1]]; q2<=u[1]^n[c[6+:1]]; end assign q3=n[b[6+:1]];
 always_comb begin f='0; for(int i=1;i<64;i+=2) f[i]=f[i-1]^a[i%8]; for(int i=63;i>=0;i--) f[i*1+:1]=f[63-i*1+:1]^a; for(int i=0;i<4;i++) f[(b[1:0]^2'(i))*16+:2]=f[i*16+:2]+2'(i); for(int i=63;i>=0;i--) f[i*1+:1]=f[63-i*1+:1]|d; for(int i=63;i>=0;i--) f[i*1+:1]=f[63-i*1+:1]+1; h='0; for(int i=0;i<16;i++) h[15-i]=f[i]^f[(i+1)%16]; end
 always_ff @(posedge clk) if(w1) g<=f; else for(int i=0;i<4;i++) g[i*16+:8]<=g[(i+1)%4*16+:8]+d;
endmodule
