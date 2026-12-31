//C t01 clk=2
module rra #(parameter N = 8)(input clk, rst_n, input [N-1:0] r, input up, output logic [N-1:0] g); logic [N-1:0] m; wire [N-1:0] a = r & m; wire [N-1:0] s = |a ? a : r; assign g = s & (~s + 1'b1); always_ff @(posedge clk or negedge rst_n) if (!rst_n) m <= '1; else if (up) m <= ~(g | (g - 1'b1)); endmodule
module t01 #(parameter N = 32, W = 512, IT = 3)(input clk, rst_n, input [N-1:0][N-1:0] rq, input [N-1:0][W-1:0] d, output logic [N-1:0][W-1:0] o, output logic [N-1:0] ov, output logic [N-1:0][N-1:0] pop);
  logic [IT:0][N-1:0][N-1:0] mt; assign mt[0] = '0; assign pop = mt[IT];
  for (genvar k = 0; k < IT; k++) begin : it logic [N-1:0][N-1:0] g, gt, ac, at, rf; logic [N-1:0] im, om;
    always_comb begin for (int i = 0; i < N; i++) begin im[i] = |mt[k][i]; om[i] = 0; for (int j = 0; j < N; j++) om[i] |= mt[k][j][i]; end for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) begin rf[j][i] = rq[i][j] & ~im[i] & ~om[j]; gt[i][j] = g[j][i]; end mt[k+1] = mt[k] | ac; end
    for (genvar i = 0; i < N; i++) begin : p rra #(N) ga(clk, rst_n, rf[i], k == 0 && |(g[i] & at[i]), g[i]); rra #(N) aa(clk, rst_n, gt[i], k == 0 && |gt[i], ac[i]); for (genvar j = 0; j < N; j++) assign at[i][j] = ac[j][i]; end end
  for (genvar j = 0; j < N; j++) begin : x logic [N-1:0] s; for (genvar i = 0; i < N; i++) assign s[i] = pop[i][j]; always_ff @(posedge clk) begin ov[j] <= |s; for (int i = 0; i < N; i++) if (s[i]) o[j] <= d[i]; end end
endmodule
