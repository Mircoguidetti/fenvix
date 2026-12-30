module s02 #(parameter N = 32) (input logic clk, rst_n, input logic [N-1:0][N-1:0] rq, output logic [N-1:0][N-1:0] gt); logic [N-1:0] pr; logic [2*N-1:0][N:0] x, y; logic [2*N-1:0][N-1:0] g;
  // wavefront, doubled so that there is no loop
  always_comb begin x = '1; y = '1; g = '0; for (int d = 0; d < 2*N; d++) for (int j = 0; j < N; j++) begin automatic int r = d; automatic int i = (r - j + N) % N; logic xi, yi;
      xi = x[r][j]; yi = r == 0 ? 1'b1 : y[r-1][j]; if (d < N ? pr[d] : 1'b1) begin g[r][j] = rq[i][j] & xi & yi; end x[r][j+1] = xi & ~g[r][j]; y[r][j] = yi & ~g[r][j]; end
    gt = '0; for (int d = 0; d < 2*N; d++) for (int j = 0; j < N; j++) gt[(d - j + N) % N][j] |= g[d][j]; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) pr <= 1; else pr <= {pr[N-2:0], pr[N-1]};
endmodule
