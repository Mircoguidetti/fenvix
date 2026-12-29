module p1 #(parameter N=64)(input clk, input [N-1:0][N-1:0] m, input [N-1:0][7:0] a, b, output logic [N-1:0][15:0] y); logic [15:0] x [N][N];
 always_comb for (int i=0;i<N;i++) for (int j=0;j<N;j++) if (m[i][j]) x[i][j]=a[i]*b[j]; else x[i][j]='0; always_ff @(posedge clk) for (int i=0;i<N;i++) begin logic [15:0] s; s=0; for (int j=0;j<N;j++) s^=x[i][j]; y[i]<=s; end endmodule
