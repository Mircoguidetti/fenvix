module g10(input clk,rst,input [7:0] a,b,c,input [11:0] d,e,input w1,w2,output logic [11:0] q1,q2,q3,output logic [47:0] f,g,output logic [15:0] h);
 logic [11:0] t[4]; logic [11:0] u[4]; logic [11:0] n[4];
 always_comb begin for(int x0=0;x0<4;x0++) n[x0]=u[x0]; case(b[5+:2]) 0: for(int i0=1;i0>=0;i0--) begin n[i0%4]=(a[6]?{b,a}:t[i0]); n[1-i0]=d+i0; end 1: for(int i0=0;i0<3;i0++) case(b[4+:2]) 0: n[(i0+2)%4]=t[1]*d; 1: n[i0%4][10:9]=e; default: n[(i0+3)%4]=d; endcase default: n[a[2+:2]^2'd3]=n[1]; endcase if(b[7]) case(b[1+:2]) 0: for(int i0=2;i0>=0;i0--) n[i0][5+:1]=(a[1]?d:t[b[4+:2]]); 1: n[c[1+:2]][9:4]=u[{a[3+:1],1'b1}]*e; default: n[b[4+:2]^2'd2]=u[{b[6+:1],1'b0}]*d; endcase  n[0][1:1]=u[a[3+:2]]; n[3][8:7]=~d; end
 for(genvar G=0;G<4;G++) always_ff @(posedge clk) if(a[G%8]) t[G]<=n[(G+1)%4];
 always_ff @(posedge clk) for(int i=0;i<4;i++) u[i]<=t[3-i];
 always_ff @(posedge clk) begin q1<=t[(b[0]?2'd0:2'd1)]; q2<=u[3]+n[{b[3+:1],1'b0}]; end assign q3=n[2'(a[0+:2]+1)];
 always_comb begin f=g; for(int i=0;i<4;i++) f[(b[1:0]^2'(i))*12+:1]=f[i*12+:1]+1'(i); f[6'(a%48)]=f[42]; for(int i=23;i>=0;i--) f[i*2+:2]=f[46-i*2+:2]|d; f[6'(b%48)]=d[0]; for(int i=0;i<4;i++) f[(b[1:0]^2'(i))*12+:1]=f[i*12+:1]+1'(i); if(a[1]) f[43+:1]=a; else f[29+:1]=c; h='0; for(int i=0;i<16;i++) h[15-i]=f[i]&f[(i*3)%48]; end
 always_ff @(posedge clk) if(w1) g<=f; else for(int i=0;i<4;i++) g[3-i*12+:6]<=g[(i+1)%4*12+:6]+d;
endmodule
