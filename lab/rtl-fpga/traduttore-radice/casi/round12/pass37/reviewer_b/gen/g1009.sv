module g1009(input clk,rst,input [7:0] a,b,c,input [5:0] d,e,input w1,w2,output logic [5:0] q1,q2,q3,output logic [23:0] f,g,output logic [15:0] h);
 logic signed [5:0] t[4]; logic signed [5:0] u[4]; logic signed [5:0] n[4];
 always_comb begin for(int x0=0;x0<4;x0++) n[x0]=t[x0]; case(b[0+:2]) 0: if(a[3]) n[{c[3+:1],1'b0}][2+:3]=n[2]*d;  1: n[(b[0]?2'd1:2'd3)][3:2]=u[b[2+:2]]+d; default: n[2]=t[c[5+:2]]; endcase if(a[3]) n[b[1+:2]][0:0]=e; else case(b[1+:2]) 0: n[0][3:2]=n[b[2+:2]^2'd3]*d; 1: for(int i0=3;i0>=0;i0--) n[(i0+1)%4]=d; default: n[{b[4+:1],1'b0}]=n[c[4+:2]]*~d; endcase end
 always_ff @(posedge clk) begin if(rst) for(int x0=0;x0<4;x0++) t[x0]<='0; else for(int x0=0;x0<4;x0++) t[x0]<=n[x0]; end
 always_ff @(posedge clk) for(int i=0;i<4;i++) u[i]<=t[3-i];
 always_ff @(posedge clk) begin q1<=t[a[5+:2]]; q2<=u[0]^n[c[6+:2]]; end assign q3=n[a[1+:2]];
 always_comb begin f='0; for(int i=0;i<4;i++) f[(b[1:0]^2'(i))*6+:1]=f[i*6+:1]+1'(i); f[5'(c%24)]=d[0]; f[5'(c%24)]=d[0]; h='0; for(int i=0;i<16;i++) h[15-i]=f[i]&f[(i*3)%24]; end
 always_ff @(posedge clk) if(w1) g<=f; else for(int i=0;i<4;i++) g[i*6+:3]<=g[i*6+:3]+d;
endmodule
