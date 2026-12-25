// top=t
module t #(N=16,D=32)(input clk, input [N-1:0][15:0] r, i, input sel, output logic [N-1:0][15:0] x, y); // FFT stage + transposer
 logic [15:0] tr [D][N]; logic [4:0] c; always_ff @(posedge clk) begin c<=c+1; for (int k=0;k<N;k++) if (!sel) tr[c][k]<=r[k]; else for (int j=0;j<D;j++) if (j==c) tr[k][j%N]<=i[k]; for (int k=0;k<N;k++) begin x[k]<=tr[k][c[3:0]]; y[k]<=tr[c][k]; end end endmodule
