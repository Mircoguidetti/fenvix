module hbm_arb #(parameter N=8, W=4)(input logic clk, rst_n, input logic [N-1:0] req, input logic [N-1:0][W-1:0] age, input logic lk, output logic [N-1:0] g, output logic [$clog2(N)-1:0] gi, output logic v);
  logic [N-1:0][N-1:0] mx; logic [N-1:0] hold; logic lock;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int i=0;i<N;i++) for (int j=0;j<N;j++) mx[i][j] <= i < j; else for (int i=0;i<N;i++) if (g[i]) begin mx[i] <= '0; for (int j=0;j<N;j++) if (j!=i) mx[j][i] <= 1'b1; end
  logic [N-1:0] w; always_comb for (int i=0;i<N;i++) begin w[i] = req[i]; for (int j=0;j<N;j++) if (j!=i && req[j] && (age[j] > age[i] || (age[j]==age[i] && mx[j][i]))) w[i] = 1'b0; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) {lock, hold} <= '0; else begin lock <= lk & v; hold <= g; end
  assign g = lock ? hold : w; always_comb begin gi = '0; v = |g; for (int i=0;i<N;i++) gi |= g[i] ? 3'(i) : 3'd0; end
endmodule
