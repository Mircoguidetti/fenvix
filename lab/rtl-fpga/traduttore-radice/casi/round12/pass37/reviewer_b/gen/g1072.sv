module g1072(input clk,rst,input [7:0] a,b,c,input [7:0] d,e,input w1,w2,output logic [7:0] q1,q2,q3,output logic [31:0] f,g,output logic [15:0] h);
 logic [7:0] t[2][5][6]; logic [7:0] u[2][5][6]; logic [7:0] n[2][5][6];
 always_comb begin for(int x0=0;x0<2;x0++) for(int x1=0;x1<5;x1++) for(int x2=0;x2<6;x2++) n[x0][x1][x2]=t[x0][x1][x2]; n[1][3][((b[2+:3]^3'd7)%6)]=(a[7]?{b,a}:u[(a[0]?1'd0:1'd0)][((a[3+:3])<5?(a[3+:3]):3'd0)][4]); end
 always_ff @(posedge clk) begin if(rst) for(int x0=0;x0<2;x0++) for(int x1=0;x1<5;x1++) for(int x2=0;x2<6;x2++) t[x0][x1][x2]<='0; else for(int x0=0;x0<2;x0++) for(int x1=0;x1<5;x1++) for(int x2=0;x2<6;x2++) t[x0][x1][x2]<=n[x0][x1][x2]; end
 always_ff @(posedge clk) begin for(int i0=5;i0>=0;i0--) for(int i1=0;i1<4;i1++) u[b[5+:1]][((a[2+:3])%5)][0][6+:1]<=e; u[c[6+:1]^1'd0][((b[1+:3])<5?(b[1+:3]):3'd0)][((b[2+:3])<6?(b[2+:3]):3'd0)]<=d; end
 always_ff @(posedge clk) begin q1<=t[(a[0]?1'd1:1'd1)][((c[1+:3])%5)][1]; q2<=u[c[1+:1]][((b[5+:3])%5)][((c[4+:3])<6?(c[4+:3]):3'd0)]-n[0][((c[5+:3])<5?(c[5+:3]):3'd0)][0]; end assign q3=n[0][(((a[0]?3'd2:3'd1))%5)][((b[3+:3])<6?(b[3+:3]):3'd0)];
 always_comb begin f=g; for(int i=0;i<32;i++) f[i*1+:1]=a>>i; f[5'(c%32)]=d[0]; h='0; for(int i=0;i<16;i++) h[15-i]=f[i]; end
 always_ff @(posedge clk) if(w1) g<=f; else for(int i=0;i<4;i++) g[(3-i)*8+:4]<=g[i*8+:4]+d;
endmodule
