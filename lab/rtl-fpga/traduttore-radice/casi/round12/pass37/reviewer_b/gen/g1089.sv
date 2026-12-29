module g1089(input clk,rst,input [7:0] a,b,c,input [7:0] d,e,input w1,w2,output logic [7:0] q1,q2,q3,output logic [31:0] f,g,output logic [15:0] h);
 logic [7:0] t[5][5][4]; logic [7:0] u[5][5][4]; logic [7:0] n[5][5][4];
 always_comb begin for(int x0=0;x0<5;x0++) for(int x1=0;x1<5;x1++) for(int x2=0;x2<4;x2++) n[x0][x1][x2]=t[x0][x1][x2]; if(a[0]) n[((c[5+:3]^3'd0)%5)][((a[1+:3])<5?(a[1+:3]):3'd0)][{c[6+:1],1'b0}]=d;  end
 always_ff @(posedge clk) begin if(rst) for(int x0=0;x0<5;x0++) for(int x1=0;x1<5;x1++) for(int x2=0;x2<4;x2++) t[x0][x1][x2]<='0; else for(int x0=0;x0<5;x0++) for(int x1=0;x1<5;x1++) for(int x2=0;x2<4;x2++) t[x0][x1][x2]<=n[x0][x1][x2]; end
 always_ff @(posedge clk) begin u[0][(({c[4+:2],1'b0})%5)][b[6+:2]][c[0+:3]]<=(a[1]?d:u[((a[0+:3]^3'd7)%5)][((a[5+:3])%5)][b[6+:2]]); for(int i0=0;i0<3;i0++) if(c[1]) u[((a[3+:3])%5)][((c[5+:3])<5?(c[5+:3]):3'd0)][{a[5+:1],1'b0}][c[0+:3]]<=(a[6]?{b,a}:n[i0][((3'(b[2+:3]+1))%5)][(c[0]?2'd2:2'd2)]); else u[((c[3+:3])<5?(c[3+:3]):3'd0)][(({c[2+:2],1'b1})%5)][(b[0]?2'd1:2'd0)]<=n[2][((b[5+:3]^3'd7)<5?(b[5+:3]^3'd7):3'd0)][c[0+:2]]; end
 always_ff @(posedge clk) begin q1<=t[((a[0+:3]^3'd1)<5?(a[0+:3]^3'd1):3'd0)][((c[5+:3])%5)][2]; q2<=u[((b[3+:3])<5?(b[3+:3]):3'd0)][1][a[2+:2]]^n[((c[1+:3])<5?(c[1+:3]):3'd0)][((b[0+:3])%5)][(a[0]?2'd3:2'd0)]; end assign q3=n[(((a[0]?3'd1:3'd0))%5)][((a[0+:3]^3'd3)%5)][a[1+:2]^2'd1];
 always_comb begin f={d,e,~d,e}; if(a[6]) f[26+:1]=a; else f[1+:1]=c; for(int i=0;i<4;i++) f[(b[1:0]^2'(i))*8+:2]=f[i*8+:2]+2'(i); f[6+:8]=d; for(int i=0;i<32;i++) f[i*1+:1]=a^i; h='0; for(int i=0;i<16;i++) h[15-i]=f[i]; end
 always_ff @(posedge clk) if(w1) g<=f; else for(int i=0;i<4;i++) g[(3-i)*8+:4]<=g[(i+1)%4*8+:4]+d;
endmodule
