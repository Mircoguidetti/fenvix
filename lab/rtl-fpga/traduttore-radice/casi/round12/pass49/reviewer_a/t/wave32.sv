// Smith-Waterman wavefront: N x N cells of logic, one always_comb each, best score kept in a register
module t #(parameter N=32, W=10) (input clk, input [N-1:0][1:0] a, b, output logic [W-1:0] q);
 logic [W-1:0] h [N+1][N+1]; for (genvar i=0;i<=N;i++) begin assign h[i][0] = 0; if (i > 0) assign h[0][i] = 0; end
 for (genvar r=1;r<=N;r++) for (genvar c=1;c<=N;c++) begin : C logic [W-1:0] m;
  always_comb begin m = 0; if (a[r-1] == b[c-1]) m = h[r-1][c-1] + 2; else if (h[r-1][c-1] > 1) m = h[r-1][c-1] - 1; if (h[r-1][c] > m + 1) m = h[r-1][c] - 1; if (h[r][c-1] > m + 1) m = h[r][c-1] - 1; end assign h[r][c] = m; end
 always_ff @(posedge clk) q <= h[N][N]; endmodule
