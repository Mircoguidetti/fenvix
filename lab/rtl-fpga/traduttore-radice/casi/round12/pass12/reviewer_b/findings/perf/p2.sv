//T rom4k
//T bigcase
//T widemux
//T conv
//T sorter
//T hamming
//T matmul
//T tagram
//T vregs
//T dec
//T popc
//T mult64
//T interp
//T gbox
//T lzc
module rom4k(input logic clk, input logic [10:0] a, output logic [15:0] q); logic [15:0] m[2048]; initial for (int i=0;i<2048;i++) m[i]=16'(i*i+7*i+3); always_ff @(posedge clk) q<=m[a]; endmodule
module bigcase(input logic clk, input logic [9:0] a, output logic [31:0] q);
 function automatic logic [31:0] f(input logic [9:0] x); case (x[9:5]) 0:f=32'h11; 1:f=32'h22; 2:f=32'h55; 3:f={x,x,x,2'b1}; 4,5,6:f=~{22'b0,x}; default:f=x*32'h9e3779b9; endcase endfunction always_ff @(posedge clk) q<=f(a)^f(a+1)^f(a^10'h3ff); endmodule
module widemux #(N=128,W=64)(input logic clk, input logic [N-1:0][W-1:0] d, input logic [6:0] s, input logic [N-1:0] oh, output logic [W-1:0] q, q2); always_ff @(posedge clk) q<=d[s]; always_comb begin q2='0; for (int i=0;i<N;i++) q2|=d[i]&{W{oh[i]}}; end endmodule
module conv(input logic clk, en, input logic [7:0] px, input logic signed [7:0] k[9], output logic signed [19:0] y); logic [7:0] l0[64], l1[64]; logic [5:0] c; logic [7:0] w[3][3]; always_ff @(posedge clk) if (en) begin c<=c+1; l0[c]<=px; l1[c]<=l0[c]; for(int i=0;i<3;i++) for(int j=0;j<2;j++) w[i][j]<=w[i][j+1]; w[0][2]<=l1[c]; w[1][2]<=l0[c]; w[2][2]<=px; end always_ff @(posedge clk) begin logic signed [19:0] a; a=0; for(int i=0;i<3;i++) for(int j=0;j<3;j++) a+=$signed({1'b0,w[i][j]})*k[i*3+j]; y<=a; end endmodule
module sorter #(N=32,W=16)(input logic [N-1:0][W-1:0] i, output logic [N-1:0][W-1:0] o); always_comb begin o=i; for (int p=1;p<N;p=p*2) for (int k=p;k>=1;k=k/2) for (int j=k%p;j<=N-1-k;j+=2*k) for (int q=0;q<k;q++) if (q+j+k<N && (q+j)/(p*2)==(q+j+k)/(p*2)) if (o[q+j]>o[q+j+k]) begin logic [W-1:0] t; t=o[q+j]; o[q+j]=o[q+j+k]; o[q+j+k]=t; end end endmodule
module hamming(input logic [63:0] d, input logic [71:0] r, output logic [71:0] e, output logic [63:0] c, output logic s, u); function automatic logic [6:0] syn(input logic [71:0] x); syn=0; for(int i=1;i<72;i++) if (x[i]) syn^=7'(i); endfunction always_comb begin int k; k=0; e=0; for(int i=1;i<72;i++) if ((i&(i-1))!=0) begin e[i]=d[k]; k++; end begin logic [6:0] p; p=syn(e); for(int i=0;i<7;i++) e[1<<i]=p[i]; end e[0]=^e[71:1]; end
 always_comb begin logic [6:0] y; logic [71:0] x; int k; y=syn(r); x=r; s=^r; u=~s&&y!=0; if (s && y<72) x[y]=~x[y]; k=0; c=0; for(int i=1;i<72;i++) if ((i&(i-1))!=0) begin c[k]=x[i]; k++; end end endmodule
module matmul #(N=8)(input logic clk, input logic [N-1:0][N-1:0][7:0] a, b, output logic [N-1:0][N-1:0][18:0] c); always_ff @(posedge clk) for(int i=0;i<N;i++) for(int j=0;j<N;j++) begin logic [18:0] s; s=0; for(int k=0;k<N;k++) s+=a[i][k]*b[k][j]; c[i][j]<=s; end endmodule
module tagram(input logic clk, rst, input logic we, input logic [7:0] ix, input logic [2:0] w, input logic [19:0] t, output logic [7:0] hit); logic [7:0][20:0] m[256]; always_ff @(posedge clk) if (rst) for(int i=0;i<256;i++) for(int j=0;j<8;j++) m[i][j][20]<=0; else if (we) m[ix][w]<={1'b1,t}; always_comb for(int j=0;j<8;j++) hit[j]=m[ix][j]=={1'b1,t}; endmodule
module vregs(input logic clk, input logic [3:0] we, input logic [3:0][4:0] wa, input logic [3:0][31:0] be, input logic [3:0][255:0] wd, input logic [5:0][4:0] ra, output logic [5:0][255:0] rd); logic [255:0] m[32]; always_ff @(posedge clk) for(int p=0;p<4;p++) if (we[p]) for(int b=0;b<32;b++) if (be[p][b]) m[wa[p]][b*8+:8]<=wd[p][b*8+:8]; always_comb for(int p=0;p<6;p++) rd[p]=m[ra[p]]; endmodule
module dec(input logic [31:0] i, output logic [47:0] c, output logic ill); always_comb begin c=0; ill=0; casez (i) 32'b0000000_?????_?????_000_?????_0110011: c[0]=1; 32'b0100000_?????_?????_000_?????_0110011: c[1]=1; 32'b0000000_?????_?????_001_?????_0110011: c[2]=1; 32'b0000000_?????_?????_010_?????_0110011: c[3]=1; 32'b0000001_?????_?????_0??_?????_0110011: c[7:4]=4'(1<<i[13:12]); 32'b?????????????????_???_?????_0010111: c[8]=1; 32'b?????????????????_000_?????_1100111: c[9]=1; 32'b?????????????????_010_?????_0?00011: c[10+i[5]]=1; 32'h00000073: c[12]=1; 32'h00100073: c[13]=1; 32'h30200073: c[14]=1; 32'b????????????_?????_?01_?????_1110011: c[15]=i[14]; default: ill=1; endcase c[47:16]=i&{32{~ill}}; end endmodule
module popc #(N=256)(input logic [N-1:0] x, output logic [8:0] c, output logic [N-1:0] th); assign c=9'($countones(x)); always_comb for(int i=0;i<N;i++) th[i]=c>i; endmodule
module mult64(input logic clk, input logic signed [63:0] a, b, input logic [1:0] m, output logic [127:0] p, output logic [63:0] h); logic signed [64:0] x,y; logic signed [129:0] r; assign x={m[0]&a[63],a}, y={m[1]&b[63],b}; always_ff @(posedge clk) begin r<=x*y; end assign p=r[127:0], h=r[127:64]; endmodule
module interp(input logic clk, input logic [15:0] x, output logic [15:0] y); logic [16:0] t[17]; for (genvar i=0;i<17;i++) assign t[i]=17'(i*i*257); logic [28:0] d; always_ff @(posedge clk) begin d<=(t[x[15:12]+1]-t[x[15:12]])*x[11:0]; y<=16'(t[x[15:12]]+(d>>12)); end endmodule
module gbox(input logic clk, rst, input logic v, input logic [63:0] d, input logic [1:0] h, output logic [65:0] q, output logic qv, output logic r); logic [129:0] b; logic [7:0] c; always_ff @(posedge clk) if (rst) begin b<=0; c<=0; qv<=0; end else begin logic [129:0] n; logic [7:0] k; n=b; k=c; if (v) begin n|=130'(d)<<k; k+=64; end qv<=0; if (k>=66) begin q<=n[65:0]; qv<=1; n>>=66; k-=66; end b<=n; c<=k; end assign r=c<64; endmodule
module lzc #(N=64)(input logic [N-1:0] x, output logic [6:0] z); logic [N-1:0][6:0] c; if (1) begin assign c[0]=x[0]?0:1; for (genvar i=1;i<N;i++) assign c[i]=x[i]?0:c[i-1]+1; end assign z=c[N-1]; endmodule
