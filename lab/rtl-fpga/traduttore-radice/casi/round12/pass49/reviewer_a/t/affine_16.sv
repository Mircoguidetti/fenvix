// sequence alignment with affine gaps (Gotoh): 16 x 16 cells of logic, one always_comb each; each cell has three scores: match, insertion, deletion
module t #(parameter N=16, W=10) (input clk, input [N-1:0][1:0] a, b, output logic [W-1:0] q);
 logic [W-1:0] h [N+1][N+1]; logic [W-1:0] e [N+1][N+1], f [N+1][N+1];
 for (genvar i=0;i<=N;i++) begin assign h[i][0] = 0; assign e[i][0] = 0; assign f[i][0] = 0; if (i > 0) begin assign h[0][i] = 0; assign e[0][i] = 0; assign f[0][i] = 0; end end
 for (genvar r=1;r<=N;r++) for (genvar c=1;c<=N;c++) begin : C logic [W-1:0] s [3];
  always_comb begin
   s[0] = a[r-1] == b[c-1] ? h[r-1][c-1] + 2 : h[r-1][c-1] > 1 ? h[r-1][c-1] - 1 : 0;
   s[1] = h[r][c-1] > 3 ? h[r][c-1] - 3 : 0; if (e[r][c-1] > s[1] + 1) s[1] = e[r][c-1] - 1;
   s[2] = h[r-1][c] > 3 ? h[r-1][c] - 3 : 0; if (f[r-1][c] > s[2] + 1) s[2] = f[r-1][c] - 1;
   if (s[1] > s[0]) s[0] = s[1]; if (s[2] > s[0]) s[0] = s[2]; end
  assign h[r][c] = s[0]; assign e[r][c] = s[1]; assign f[r][c] = s[2]; end
 always_ff @(posedge clk) q <= h[N][N]; endmodule
