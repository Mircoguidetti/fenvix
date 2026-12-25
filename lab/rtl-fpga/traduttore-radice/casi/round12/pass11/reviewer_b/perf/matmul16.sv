// top=t
module t #(N=16)(input clk, input [N-1:0][N-1:0][7:0] a, b, output logic [N-1:0][N-1:0][19:0] q); logic [N-1:0][N-1:0][19:0] c; always_comb begin c='0; for (int i=0;i<N;i++) for (int j=0;j<N;j++) for (int k=0;k<N;k++) c[i][j]=c[i][j]+a[i][k]*b[k][j]; end always_ff @(posedge clk) q<=c; endmodule
