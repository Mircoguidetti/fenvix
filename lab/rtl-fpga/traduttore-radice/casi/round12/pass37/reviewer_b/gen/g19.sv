module g19(input clk,rst,input [7:0] a,b,c,input [15:0] d,e,input w1,w2,output logic [15:0] q1,q2,q3,output logic [63:0] f,g,output logic [15:0] h);
 logic [15:0] t[7:0]; logic [15:0] u[7:0]; logic [15:0] n[7:0];
 initial for(int x0=0;x0<8;x0++) t[x0]=16'(x0*4);
 always_comb begin for(int x0=0;x0<8;x0++) n[x0]=u[x0]; n[3'(c[1+:3]+1)][8:1]=t[3'(a[2+:3]+1)]^{b,a}; if(c[3]) if(a[1]) n[b[5+:3]][13+:1]=d; else n[c[2+:3]][c[0+:4]]=d;  for(int i0=0;i0<8;i0++) for(int i1=2;i1>=0;i1--) if(c[7]) n[c[0+:3]]={b,a}; else n[i1%8]={b,a}+i0; end
 always_ff @(posedge clk) begin if(rst) for(int x0=0;x0<8;x0++) t[x0]<='0; else for(int x0=0;x0<8;x0++) t[x0]<=n[x0]; end
 always_ff @(posedge clk) for(int i=0;i<8;i++) u[i]<=t[7-i];
 always_ff @(posedge clk) begin q1<=t[3'(a[3+:3]+1)]; q2<=u[3'(b[3+:3]+1)]^n[b[3+:3]^3'd4]; end assign q3=n[3'(c[0+:3]+1)];
 always_comb begin f=g; for(int i=31;i>=0;i--) f[i*2+:2]=f[62-i*2+:2]|d; for(int i=0;i<32;i++) f[i*2+:2]=d>>i; h='0; for(int i=0;i<16;i++) h[15-i]=f[i]^f[i+1]; end
 always_ff @(posedge clk) if(w1) g<=f; else for(int i=0;i<4;i++) g[i*16+:8]<=g[i*16+:8]+d;
endmodule
