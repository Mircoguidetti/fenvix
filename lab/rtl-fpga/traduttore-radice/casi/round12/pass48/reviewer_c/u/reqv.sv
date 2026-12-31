module t #(parameter P = 4, V = 4, N = P*V) (input logic clk, input logic [N-1:0] rq, free, input logic [N-1:0][$clog2(P)-1:0] rp, input logic [N-1:0][V-1:0] vm, output logic [N-1:0][N-1:0] q);
  logic [N-1:0][N-1:0] ovr; always_comb begin ovr = '0; for (int i = 0; i < N; i++) if (rq[i]) for (int v = 0; v < V; v++) if (vm[i][v] && free[rp[i]*V + v]) ovr[rp[i]*V + v][i] = 1'b1; end
  always_ff @(posedge clk) q <= ovr;
endmodule
