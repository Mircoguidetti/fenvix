module na(input clk,input we,c,input [15:0] d,output logic [15:0] q); logic en,l; always_comb begin en=0; if(c) en=we; end always_latch if(clk) l=en; wire g=clk&l; always_ff @(posedge g) q<=d; endmodule
module nb(input clk,input we,c,input [15:0] d,output logic [15:0] q); logic en,l; always_comb begin en=0; if(c) en=we; end always_latch if(!clk) l=en; wire g=clk|l; always_ff @(posedge g) q<=d; endmodule
module nc(input clk,input we,c,input [15:0] d,output logic [15:0] q,r); logic en,l; always_comb begin en=0; if(c) en=we; end always_latch if(!clk) l=en; wire g=clk&l; always_ff @(posedge g) q<=d; always_ff @(posedge en) r<=d; endmodule
module nd(input [2:0] i,j, input [3:0] v, input c, output logic [3:0] m [4]); always_comb begin for(int k=0;k<4;k++) m[k]=0; m[(i<6?i:0)]=v; end endmodule
module ne(input [2:0] i,j, input [3:0] v, input c, output logic [3:0] m [4]); always_comb begin for(int k=0;k<4;k++) m[k]=0; m[(i<4||c?i:0)]=v; end endmodule
module nf(input [2:0] i,j, input [3:0] v, input c, output logic [3:0] m [4]); always_comb begin for(int k=0;k<4;k++) m[k]=0; m[(i<4&&c?i:3'd1)]=v; end endmodule
module ng(input [2:0] i,j, input [3:0] v, input c, output logic [3:0] m [4]); always_comb begin for(int k=0;k<4;k++) m[k]=0; m[(i>=4?3'd0:i)]=v; end endmodule
module nh(input logic signed [2:0] i, input [3:0] v, output logic [3:0] m [4]); always_comb begin for(int k=0;k<4;k++) m[k]=0; m[(i<2?i:0)]=v; end endmodule
module ni(input [15:0] b, output logic [2:0] t[4]); always_comb for(int i=0;i<4;i++) t[i] = i==1?3'd0:b[2*i-1 +:3]; endmodule
module nj(input [15:0] b, output logic [2:0] t[4]); always_comb for(int i=0;i<4;i++) t[i] = i!=0?b[2*i-1 +:3]:3'd2; endmodule
module nk(input logic [3:0][7:0] x, output logic [7:0] m); logic [7:0] t[7]; always_comb begin for(int k=0;k<3;k++) t[k]=t[2*k+1]+t[2*k+2]; for(int k=0;k<4;k++) t[3+k]=x[k]; end assign m=t[0]; endmodule
module nl(input logic [2:0] a, input [7:0] v, output logic [7:0] m); logic [7:0] t[8]; always_comb begin t[0]=t[a]+1; t[1]=v; for (int k=2;k<8;k++) t[k]=v+8'(k); end assign m=t[0]; endmodule
module nm(input logic [7:0] a, output logic [3:0] y); always_comb begin y=0; y[$clog2(a)]=1; end endmodule
module no(input clk,input we,c,input [15:0] d,output logic [15:0] q); logic en,l; always_comb begin en=0; if(c) en=we; end always_latch if(clk) l=en; wire g=~clk&l; always_ff @(posedge g) q<=d; endmodule
module np(input clk,input we,c,input [15:0] d,output logic [15:0] q); logic en,l; always_comb begin en=0; if(c) en=we; end always_latch if(!clk) l=en; wire g=~clk&l; always_ff @(posedge g) q<=d; endmodule
module nq(input clk,input we,c,input [15:0] d,output logic [15:0] q); logic en,l; always_comb begin en=0; if(c) en=we; end always_latch if(!clk) l=en; wire g=~(clk&l); always_ff @(negedge g) q<=d; endmodule
module nr(input clk,input we,c,input [15:0] d,output logic [15:0] q); logic en,l; always_ff @(posedge clk) begin en<=0; if(c) en<=we; end always_latch if(!clk) l=en; wire g=clk&l; always_ff @(posedge g) q<=d; endmodule
