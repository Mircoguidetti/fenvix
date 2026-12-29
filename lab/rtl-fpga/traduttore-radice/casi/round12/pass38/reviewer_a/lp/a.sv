module l1(input logic clk, we, input logic [6:0] wa, input logic [7:0] d, input logic [3:0][6:0] ra, output logic [7:0] o); // chain of indirections in a memory
 logic [7:0] m[128]; always_ff @(posedge clk) if(we) m[wa]<=d; logic [7:0] t[0:4]; assign t[0]=8'(ra[0]); for(genvar i=0;i<4;i++) assign t[i+1]=m[t[i][6:0]^ra[i]]; assign o=t[4]; endmodule
module l2(input logic clk, we, input logic [3:0] wa, input logic [7:0] d, input logic [3:0][3:0] ra, output logic [7:0] o); 
 logic [7:0] m[16]; always_ff @(posedge clk) if(we) m[wa]<=d; logic [7:0] t[0:4]; assign t[0]=8'(ra[0]); for(genvar i=0;i<4;i++) assign t[i+1]=m[t[i][3:0]^ra[i]]; assign o=t[4]; endmodule
module l3(input logic [255:0] a, b, input logic ci, output logic [256:0] s); // ripple carry in one vector
 logic [256:0] c; assign c[0]=ci; for(genvar i=0;i<256;i++) begin assign s[i]=a[i]^b[i]^c[i]; assign c[i+1]=a[i]&b[i]|c[i]&(a[i]^b[i]); end assign s[256]=c[256]; endmodule
module l4(input logic clk, input logic [31:0] req, output logic [31:0] g, output logic [4:0] idx); // priority chain and one-hot to number
 logic [32:0] k; assign k[0]=0; for(genvar i=0;i<32;i++) begin assign g[i]=req[i]&~k[i]; assign k[i+1]=k[i]|req[i]; end logic [4:0] n; always_comb begin n=0; for(int i=0;i<32;i++) if(g[i]) n|=5'(i); end always_ff @(posedge clk) idx<=n; endmodule
module cs(input logic [7:0] a,b, output logic [7:0] x,y); assign x=a<b?a:b; assign y=a<b?b:a; endmodule
module l5(input logic clk, input logic [7:0][7:0] d, output logic [7:0][7:0] q); // odd-even transposition with instances and vectors
 logic [8:0][7:0][7:0] s; assign s[0]=d; for(genvar l=0;l<8;l++) begin:L for(genvar i=l%2;i+1<8;i+=2) begin:c cs u(s[l][i],s[l][i+1],s[l+1][i],s[l+1][i+1]); end if(l%2) begin assign s[l+1][0]=s[l][0]; assign s[l+1][7]=s[l][7]; end end always_ff @(posedge clk) q<=s[8]; endmodule
module l6(input logic clk, input logic [15:0] a, output logic [15:0] y); // latch chain, closed by the clock, in a loop of vectors
 logic [15:0] p; logic [15:0] l; assign p[0]=a[0]; for(genvar i=1;i<16;i++) assign p[i]=p[i-1]^l[i]; always_latch if(!clk) l=a; always_ff @(posedge clk) y<=p; endmodule
module l7(input logic clk, input logic [7:0] a[0:69], output logic [7:0] y); // chain of maxima on an unpacked port
 logic [7:0] t[0:70]; assign t[0]='0; for(genvar i=0;i<70;i++) assign t[i+1]= a[i]>t[i] ? a[i]:t[i]; always_ff @(posedge clk) y<=t[70]; endmodule
module l8(input logic clk, input logic signed [7:0] a[0:7][0:7], input logic [2:0] r, output logic signed [15:0] y); // adder tree over 8x8 wires (64 words) with running sums (72 words)
 logic signed [15:0] t[0:7][0:8]; for(genvar i=0;i<8;i++) begin assign t[i][0]=0; for(genvar j=0;j<8;j++) assign t[i][j+1]=t[i][j]+a[i][j]; end always_ff @(posedge clk) y<=t[r][8]; endmodule
module l9(input logic clk, rst, input logic [3:0] v, input logic [3:0][7:0] d, input logic r, output logic [3:0] rd, output logic vo, output logic [7:0] q); // merge tree with ready going back through a vector
 logic [6:0] vv, rr; logic [6:0][7:0] dd; assign vv[3:0]=v; assign dd[3:0]=d; assign rd=rr[3:0]; for(genvar i=0;i<3;i++) begin logic p; always_ff @(posedge clk) if(rst) p<=0; else if(vv[4+i]&rr[4+i]) p<=~p; wire s= p ? vv[2*i+1] : ~vv[2*i]; assign vv[4+i]=vv[2*i]|vv[2*i+1]; assign dd[4+i]=s?dd[2*i+1]:dd[2*i]; assign rr[2*i]=rr[4+i]&~s; assign rr[2*i+1]=rr[4+i]&s; end assign rr[6]=r; assign vo=vv[6]; assign q=dd[6]; endmodule
