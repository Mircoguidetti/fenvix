module g1088(input clk,rst,input [7:0] a,b,c,input [11:0] d,e,input w1,w2,output logic [11:0] q1,q2,q3,output logic [47:0] f,g,output logic [15:0] h);
 logic signed [11:0] t[2][4][7:0]; logic signed [11:0] u[2][4][7:0]; logic signed [11:0] n[2][4][7:0];
 always_comb begin for(int x0=0;x0<2;x0++) for(int x1=0;x1<4;x1++) for(int x2=0;x2<8;x2++) n[x0][x1][x2]=t[x0][x1][x2]; begin for(int i0=0;i0<3;i0++) if(b[5]) n[i0%2][a[3+:2]][b[4+:3]][5+:6]=t[i0%2][a[6+:2]][c[2+:3]]; else n[1][2'(b[6+:2]+1)][3'(c[4+:3]+1)]=(a[1]?~d:n[i0%2][2][a[1+:3]^3'd4]); for(int i0=1;i0>=0;i0--) case(b[1+:2]) 0: n[1-i0][c[6+:2]][(a[0]?3'd0:3'd6)][5:5]=d; 1: n[1-i0][(b[0]?2'd3:2'd3)][{b[0+:2],1'b0}][5:4]=t[c[7+:1]][0][(c[0]?3'd1:3'd0)]; default: n[i0][c[0+:2]][3'(b[4+:3]+1)]=n[b[5+:1]][c[4+:2]][c[2+:3]]*d; endcase end end
 always_ff @(posedge clk) begin t[1'(b[1+:1]+1)][{c[5+:1],1'b1}][3'(b[0+:3]+1)]<={b,a}; end
 always_ff @(negedge clk) if(w2) u[b[7+:1]^1'd0][1][5]<=u[c[1+:1]][2'(a[1+:2]+1)][4]|{b,a};
 always_ff @(posedge clk) begin q1<=t[a[7+:1]][a[4+:2]][b[1+:3]]; q2<=u[c[6+:1]][c[3+:2]][c[1+:3]^3'd1]+n[1'(b[5+:1]+1)][b[6+:2]][5]; end assign q3=n[1'(c[2+:1]+1)][0][(a[0]?3'd7:3'd7)];
 always_comb begin f={d,e,~d,e}; for(int i=0;i<4;i++) f[i*12+:12]=d>>i; for(int i=0;i<24;i++) f[i*2+:2]=e^i; f[32+:2]=a; h='0; for(int i=0;i<16;i++) h[15-i]=f[i]^f[(i+1)%16]; end
 always_ff @(posedge clk) if(w1) g<=f; else for(int i=0;i<4;i++) g[(3-i)*12+:6]<=g[i*12+:6]+d;
endmodule
