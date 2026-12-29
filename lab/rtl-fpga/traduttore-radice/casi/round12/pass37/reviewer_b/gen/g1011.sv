module g1011(input clk,rst,input [7:0] a,b,c,input [7:0] d,e,input w1,w2,output logic [7:0] q1,q2,q3,output logic [31:0] f,g,output logic [15:0] h);
 logic signed [7:0] t[2][3:0]; logic signed [7:0] u[2][3:0]; logic signed [7:0] n[2][3:0];
 always_comb begin for(int x0=0;x0<2;x0++) for(int x1=0;x1<4;x1++) n[x0][x1]=u[x0][x1]; for(int i0=1;i0>=0;i0--) case(b[5+:2]) 0: n[0][a[0+:2]][4:3]={b,a}; 1: n[i0][1][2+:4]=t[a[7+:1]][{a[3+:1],1'b0}]*d; default: case(b[2+:2]) 0: n[1-i0][a[1+:2]][2:2]=t[i0][2'(c[2+:2]+1)]; 1: n[1-i0][{a[1+:1],1'b1}][c[0+:3]]=u[i0][b[3+:2]^2'd0]; default: n[i0%2][{c[1+:1],1'b1}][6+:1]=(a[3]?e:n[i0][c[1+:2]]); endcase endcase n[0][b[6+:2]][2+:1]=(a[6]?d:n[b[4+:1]][a[0+:2]]); n[1][2][2+:1]=(a[2]?~d:u[b[1+:1]][3]); end
 for(genvar G=0;G<4;G++) always_ff @(posedge clk) if(a[G%8]) t[c[2+:1]][G]<=n[c[2+:1]][3-G]+d;
 always_ff @(posedge clk) for(int i=0;i<2;i++) u[i][2]<=t[1-i][c[4+:2]^2'd2];
 always_ff @(posedge clk) begin q1<=t[1'(c[3+:1]+1)][c[4+:2]^2'd3]; q2<=u[c[1+:1]][1]^n[b[4+:1]][2]; end assign q3=n[a[4+:1]][c[3+:2]];
 always_comb begin f='0; if(a[2]) f[27+:2]=a; else f[4+:2]=c; for(int i=0;i<4;i++) f[(b[1:0]^2'(i))*8+:8]=f[i*8+:8]+8'(i); for(int i=1;i<32;i+=2) f[i]=f[i-1]^f[i]; for(int i=0;i<32;i++) f[i*1+:1]=d>>i; h='0; for(int i=0;i<16;i++) h[15-i]=f[i]; end
 always_ff @(posedge clk) if(w1) g<=f; else for(int i=0;i<4;i++) g[(3-i)*8+:4]<=g[i*8+:4]+d;
endmodule
