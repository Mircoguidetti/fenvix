// virtual channel allocator + switch allocator, separable, output first, with matrix arbiters in packed arrays
module t #(parameter P = 8, V = 4, N = P*V) (input logic clk, rst_n, input logic [N-1:0] rq, input logic [N-1:0][$clog2(P)-1:0] rp, input logic [N-1:0][V-1:0] vm, input logic [N-1:0] tail, output logic [N-1:0] vg, output logic [N-1:0][$clog2(V)-1:0] vo, output logic [P-1:0][P-1:0] xb);
  logic [N-1:0] free; logic [N-1:0][N-1:0][N-1:0] mat; logic [N-1:0][N-1:0] ovr, ovg; logic [N-1:0] own_v; logic [N-1:0][$clog2(N)-1:0] own; logic [N-1:0] taken;
  always_comb begin ovr = '0; for (int i = 0; i < N; i++) if (rq[i]) for (int v = 0; v < V; v++) if (vm[i][v] && free[rp[i]*V + v]) ovr[rp[i]*V + v][i] = 1'b1; end
  always_comb for (int o = 0; o < N; o++) for (int i = 0; i < N; i++) begin ovg[o][i] = ovr[o][i]; for (int j = 0; j < N; j++) if (j != i && ovr[o][j] && mat[o][j][i]) ovg[o][i] = 1'b0; end
  always_comb begin vg = '0; vo = '0; taken = '0; for (int i = 0; i < N; i++) for (int o = N-1; o >= 0; o--) if (ovg[o][i]) begin vg[i] = 1'b1; vo[i] = ($clog2(V))'(o % V); end for (int i = 0; i < N; i++) if (vg[i]) taken[rp[i]*V + vo[i]] = 1'b1; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin free <= '1; for (int o = 0; o < N; o++) for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) mat[o][i][j] <= i < j; end
    else begin free <= (free & ~taken) | tail; for (int o = 0; o < N; o++) for (int i = 0; i < N; i++) if (ovg[o][i] && taken[o]) for (int j = 0; j < N; j++) if (j != i) begin mat[o][i][j] <= 1'b0; mat[o][j][i] <= 1'b1; end end
  always_ff @(posedge clk) for (int a = 0; a < P; a++) for (int b = 0; b < P; b++) begin xb[a][b] <= 1'b0; for (int v = 0; v < V; v++) if (vg[a*V+v] && rp[a*V+v] == b) xb[a][b] <= 1'b1; end
endmodule
