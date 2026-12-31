//C j03 clk=2
// dynamic programming: edit distance of two strings in one block, and Viterbi step with traceback
module j03 #(parameter N = 32)(input clk, input [N-1:0][3:0] a, b, output logic [7:0] d, input [N-1:0][5:0] pm, input [N-1:0][N-1:0][5:0] bm, output logic [N-1:0][5:0] nm, output logic [N-1:0][$clog2(N)-1:0] tb, output logic [7:0][$clog2(N)-1:0] pth);
  logic [7:0] t [N+1][N+1]; logic [7:0] m; logic [7:0][N-1:0][$clog2(N)-1:0] h;
  always_comb begin for (int i = 0; i <= N; i++) begin t[i][0] = 8'(i); t[0][i] = 8'(i); end for (int i = 1; i <= N; i++) for (int j = 1; j <= N; j++) begin m = t[i-1][j-1] + 8'(a[i-1] != b[j-1]); if (t[i-1][j] + 8'd1 < m) m = t[i-1][j] + 1; if (t[i][j-1] + 8'd1 < m) m = t[i][j-1] + 1; t[i][j] = m; end end
  always_ff @(posedge clk) begin d <= t[N][N]; for (int s = 0; s < N; s++) begin automatic logic [5:0] best = '1; automatic logic [$clog2(N)-1:0] w = '0; for (int p = 0; p < N; p++) begin automatic logic [6:0] c = pm[p] + bm[s][p]; if (c[6]) c = 7'h3f; if (c[5:0] < best) begin best = c[5:0]; w = $clog2(N)'(p); end end nm[s] <= best; tb[s] <= w; end h <= {h[6:0], tb}; end
  always_comb begin automatic logic [$clog2(N)-1:0] s = '0; for (int i = 0; i < 8; i++) begin s = h[i][s]; pth[i] = s; end end
endmodule
