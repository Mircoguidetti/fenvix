module g1040(input clk,rst,input [7:0] a,b,c,input [7:0] d,e,input w1,w2,output logic [7:0] q1,q2,q3,output logic [31:0] f,g,output logic [15:0] h);
 logic signed [7:0] t[5][5:0]; logic signed [7:0] u[5][5:0]; logic signed [7:0] n[5][5:0];
 always_comb begin for(int x0=0;x0<5;x0++) for(int x1=0;x1<6;x1++) n[x0][x1]=t[x0][x1]; n[((b[4+:3])%5)][5][c[0+:3]]=n[2][((c[0+:3])<6?(c[0+:3]):3'd0)]; begin n[4][3][2+:2]=(a[0]?{b,a}:t[2][((a[4+:3])<6?(a[4+:3]):3'd0)]); n[((c[3+:3])<5?(c[3+:3]):3'd0)][((b[4+:3])%6)][4+:4]=n[((a[3+:3])%5)][((c[3+:3]^3'd0)%6)]*~d; end n[3][(((c[0]?3'd2:3'd0))%6)][6:6]=t[3][((3'(c[2+:3]+1))%6)]*~d; end
 always_ff @(posedge clk) begin t[4][((c[2+:3])<6?(c[2+:3]):3'd0)][6:3]<=n[((a[5+:3])<5?(a[5+:3]):3'd0)][1]; t[(((b[0]?3'd4:3'd2))<5?((b[0]?3'd4:3'd2)):3'd0)][((3'(b[4+:3]+1))%6)][7:7]<=t[((c[3+:3])%5)][((b[5+:3])<6?(b[5+:3]):3'd0)]; t[((a[3+:3])%5)][((3'(a[2+:3]+1))<6?(3'(a[2+:3]+1)):3'd0)][7:6]<=n[1][2]|{b,a}; end
 always_ff @(posedge clk) begin if(b[7]) u[0][((c[4+:3])<6?(c[4+:3]):3'd0)][0+:4]<=(a[5]?~d:u[2][((a[3+:3])%6)]);  end
 always_ff @(posedge clk) begin q1<=t[((b[0+:3]^3'd2)<5?(b[0+:3]^3'd2):3'd0)][(({b[0+:2],1'b0})%6)]; q2<=u[((c[2+:3])<5?(c[2+:3]):3'd0)][((a[5+:3])%6)]+n[((a[0+:3]^3'd4)<5?(a[0+:3]^3'd4):3'd0)][(({a[0+:2],1'b1})<6?({a[0+:2],1'b1}):3'd0)]; end assign q3=n[((c[3+:3])<5?(c[3+:3]):3'd0)][1];
 always_comb begin f='0; for(int i=31;i>=0;i--) f[i*1+:1]=f[31-i*1+:1]; for(int i=0;i<4;i++) f[(b[1:0]^2'(i))*8+:1]=f[i*8+:1]+1'(i); f[5'(c%32)]=d[0]; for(int i=3;i>=0;i--) f[i*8+:8]=f[24-i*8+:8]+1; for(int i=0;i<4;i++) f[(b[1:0]^2'(i))*8+:2]=f[i*8+:2]+2'(i); for(int i=1;i<32;i+=2) f[i]=f[i-1]^f[i]; h='0; for(int i=0;i<16;i++) h[15-i]=f[i]; end
 always_ff @(posedge clk) if(w1) g<=f; else for(int i=0;i<4;i++) g[i*8+:4]<=g[i*8+:4]+d;
endmodule
