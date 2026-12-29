module g15(input clk,rst,input [7:0] a,b,c,input [5:0] d,e,input w1,w2,output logic [5:0] q1,q2,q3,output logic [23:0] f,g,output logic [15:0] h);
 logic [5:0] t[4:0]; logic [5:0] u[4:0]; logic [5:0] n[4:0];
 always_comb begin for(int x0=0;x0<5;x0++) n[x0]=t[x0]; if(c[2]) begin for(int i0=1;i0>=0;i0--) n[1-i0][2:1]=t[2*i0]; n[((a[4+:3])<5?(a[4+:3]):3'd0)]={b,a}; end else n[2]=d; end
 always_ff @(posedge clk) begin for(int i0=0;i0<3;i0++) t[(i0+2)%5]<=d; end
 always_ff @(posedge clk) if(w2) u[(({b[5+:2],1'b1})<5?({b[5+:2],1'b1}):3'd0)]<=d;
 always_ff @(posedge clk) begin q1<=t[((c[4+:3]^3'd5)%5)]; q2<=u[(((b[0]?3'd1:3'd2))<5?((b[0]?3'd1:3'd2)):3'd0)]^n[((b[0+:3])<5?(b[0+:3]):3'd0)]; end assign q3=n[((a[0+:3])<5?(a[0+:3]):3'd0)];
 always_comb begin f=g; if(a[4]) f[23+:1]=d; else f[9+:1]=c; for(int i=0;i<24;i++) f[i*1+:1]=a^i; f[15+:1]=f[18+:1]; f[5'(a%24)]=d[0]; if(a[7]) f[7+:1]=e; else f[14+:1]=c; h='0; for(int i=0;i<16;i++) h[15-i]=f[i]&f[(i*3)%24]; end
 always_ff @(posedge clk) if(w1) g<=f; else for(int i=0;i<4;i++) g[3-i*6+:3]<=g[i*6+:3]+d;
endmodule
