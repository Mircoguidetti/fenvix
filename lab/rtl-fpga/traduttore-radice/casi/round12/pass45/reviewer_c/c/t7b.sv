// top mm
// top lsq
// top m3
// top bfp
`ifndef N
`define N 16
`endif
module mm #(parameter N=`N)(input logic clk, input logic [N-1:0][N-1:0][7:0] a,b, output logic [N-1:0][N-1:0][19:0] y); logic [N-1:0][N-1:0][19:0] t; always_comb begin t='0; for (int i=0;i<N;i++) for (int j=0;j<N;j++) for (int k=0;k<N;k++) t[i][j]+=20'(signed'(a[i][k]))*20'(signed'(b[k][j])); end always_ff @(posedge clk) y<=t; endmodule
module lsq #(parameter N=`N)(input logic clk,rst_n, input logic [N-1:0] sv, input logic [N-1:0][11:0] sa,la, input logic [N-1:0][31:0] sd, input logic [N-1:0] lv, input logic [$clog2(N)-1:0] h, output logic [N-1:0] fw, output logic [N-1:0][31:0] fd); // load to store forwarding, youngest older store
 logic [N-1:0] f; logic [N-1:0][31:0] d; always_comb begin f='0; d='0; for (int l=0;l<N;l++) for (int k=0;k<N;k++) begin automatic logic [$clog2(N)-1:0] s; s=h+k; if (lv[l]&&sv[s]&&sa[s][11:2]==la[l][11:2]&&k<=l) begin f[l]=1; for (int b=0;b<4;b++) if (b>=sa[s][1:0]) d[l][8*b+:8]=sd[s][8*b+:8]; end end end always_ff @(posedge clk or negedge rst_n) if (!rst_n) fw<='0; else begin fw<=f; fd<=d; end endmodule
module m3 #(parameter N=`N)(input logic clk,we, input logic [$clog2(N)-1:0] b,w,l, input logic [2:0] x, input logic [7:0] d, input logic [N-1:0][7:0] v, output logic [7:0] q, output logic [N-1:0][7:0] r); logic [7:0] m [N][N][8]; always_ff @(posedge clk) begin if (we) m[b][w][x]<=d; if (&x) for (int i=0;i<N;i++) m[i][l][0]<=v[i]; q<=m[w][b][x]; for (int i=0;i<N;i++) r[i]<=m[i][w][x]; end endmodule
module bfp #(parameter N=`N)(input logic clk, input logic [N*4-1:0][15:0] x, output logic [7:0] e, output logic signed [31:0] s); logic [7:0] mx; logic signed [31:0] t; always_comb begin mx='0; for (int i=0;i<N*4;i++) if (x[i][14:7]>mx) mx=x[i][14:7]; t='0; for (int i=0;i<N*4;i++) begin automatic logic signed [23:0] m; m=signed'({2'b01,x[i][6:0],15'b0}); if (x[i][14:7]==0) m='0; m=m>>>(mx-x[i][14:7]); if (x[i][15]) m=-m; t+=32'(m); end end always_ff @(posedge clk) begin e<=mx; s<=t; end endmodule
