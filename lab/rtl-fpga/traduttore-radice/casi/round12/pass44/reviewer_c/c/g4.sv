// zero-value compactor: log2(N) stages, each lane moves left by 1<<s when bit s of its distance is set
module g4 #(parameter int N = 32, parameter int W = 8) (input logic clk, input logic [N-1:0][W-1:0] d, output logic [N-1:0][W-1:0] q);
  localparam int S = $clog2(N);
  logic [W-1:0] st [S+1][N]; logic [S:0] mv [S+1][N]; logic [S:0] z;
  always_comb begin
    z = '0;
    for (int s = 0; s <= S; s++) for (int i = 0; i < N; i++) begin st[s][i] = 0; mv[s][i] = 0; end
    for (int i = 0; i < N; i++) if (d[i] != 0) begin st[0][i] = d[i]; mv[0][i] = z; end else z = z + 1'b1;
    for (int s = 0; s < S; s++)
      for (int i = 0; i < N; i++)
        if (i >= (1 << s) && mv[s][i][s]) begin st[s+1][i-(1<<s)] |= st[s][i]; mv[s+1][i-(1<<s)] |= mv[s][i]; end
        else begin st[s+1][i] |= st[s][i]; mv[s+1][i] |= mv[s][i]; end
  end
  always_ff @(posedge clk) for (int i = 0; i < N; i++) q[i] <= st[S][i];
endmodule
