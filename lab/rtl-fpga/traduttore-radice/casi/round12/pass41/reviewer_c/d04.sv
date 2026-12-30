// arbiter tree, age matrix, credit counters w/ simultaneous, matrix arbiter, pipeline with bubble collapse and generate chains
module d04 #(parameter N = 8, S = 4, W = 12) (input logic clk, rst_n, input logic [N-1:0] rq, input logic [N-1:0][W-1:0] d, output logic [N-1:0] gn, input logic rdy, output logic vo, output logic [W-1:0] q, output logic [2:0] who, output logic [S-1:0] occ);
  logic [N-1:0][N-1:0] pr; logic [N-1:0] g; logic [S:0] v, r; logic [S:0][W+2:0] p; logic [N-1:0][3:0] cr;
  always_comb for (int i = 0; i < N; i++) begin g[i] = rq[i] && cr[i] != 0; for (int j = 0; j < N; j++) if (j != i && rq[j] && cr[j] != 0 && pr[j][i]) g[i] = 0; end
  assign gn = g & {N{r[0]}};
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) pr[i][j] <= i < j; else for (int i = 0; i < N; i++) if (gn[i]) begin pr[i] <= '0; for (int j = 0; j < N; j++) if (j != i) pr[j][i] <= 1'b1; end
  always_comb begin v[0] = |g; p[0] = '0; for (int i = 0; i < N; i++) if (g[i]) p[0] |= {3'(i), d[i]}; end
  assign r[S] = rdy;
  for (genvar s = 0; s < S; s++) begin : st assign r[s] = ~v[s+1] | r[s+1]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) v[s+1] <= 0; else if (r[s]) v[s+1] <= v[s]; always_ff @(posedge clk) if (r[s] & v[s]) p[s+1] <= p[s]; end
  assign {vo, who, q} = {v[S], p[S]}; assign occ = v[S:1];
  for (genvar i = 0; i < N; i++) always_ff @(posedge clk or negedge rst_n) if (!rst_n) cr[i] <= 4'd8; else cr[i] <= cr[i] - gn[i] + (vo && rdy && who == i);
endmodule
