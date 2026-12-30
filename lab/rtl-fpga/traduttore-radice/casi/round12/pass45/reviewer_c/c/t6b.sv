// top gr1
// top gr2
// top gr3
`ifndef N
`define N 64
`endif
// grid of registers in a plain array, loaded by row and by cell, accumulated by every cell
module gr1 #(parameter N=`N)(input logic clk,en,ld,wr, input logic [$clog2(N)-1:0] r,c, input logic [N-1:0][31:0] d, input logic [N-1:0][7:0] a,b, output logic [31:0] q);
 logic [31:0] p [N][N]; always_ff @(posedge clk) begin if (en) for (int i=0;i<N;i++) for (int j=0;j<N;j++) p[i][j]<=p[i][j]+a[i]*b[j]; if (ld) for (int j=0;j<N;j++) p[r][j]<=d[j]; if (wr) p[r][c]<=d[0]; end assign q=p[r][c]; endmodule
module gr2 #(parameter N=`N)(input logic clk,en,wr, input logic [$clog2(N)-1:0] r,c, input logic [N-1:0][31:0] d, input logic [N-1:0][7:0] a,b, output logic [31:0] q); // only one cell written
 logic [31:0] p [N][N]; always_ff @(posedge clk) begin if (en) for (int i=0;i<N;i++) for (int j=0;j<N;j++) p[i][j]<=p[i][j]+a[i]*b[j]; if (wr) p[r][c]<=d[0]; end assign q=p[r][c]; endmodule
module gr3 #(parameter N=`N)(input logic clk,rst_n,en,wr,cl, input logic [$clog2(N)-1:0] r,c, input logic [N-1:0][31:0] d, input logic [N-1:0][7:0] a,b, output logic [N-1:0][31:0] q); // rows of a bus, read by column, cleared by column
 logic [N-1:0][31:0] p [N]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int i=0;i<N;i++) p[i]<='0; else begin if (en) for (int i=0;i<N;i++) for (int j=0;j<N;j++) p[i][j]<=p[i][j]+a[i]*b[j]; if (wr) p[r]<=d; if (cl) for (int i=0;i<N;i++) p[i][c]<='0; end always_comb for (int i=0;i<N;i++) q[i]=p[i][c]; endmodule
