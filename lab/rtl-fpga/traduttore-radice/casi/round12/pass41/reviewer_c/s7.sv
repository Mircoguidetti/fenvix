module s7 #(parameter N = 4, K = 4) (input logic clk, rst_n, input logic [N-1:0][K-1:0] w, output logic [N-1:0][K-1:0] g);
  logic [K-1:0][$clog2(N)-1:0] last;
  for (genvar k = 0; k < K; k++) begin : go
    always_comb begin for (int n = 0; n < N; n++) g[n][k] = 0; for (int n = 1; n <= N; n++) if (w[(n + last[k]) % N][k]) begin g[(n + last[k]) & 2'd3][k] = 1; break; end end
    always_ff @(posedge clk or negedge rst_n) if (!rst_n) last[k] <= 0; else for (int n = 0; n < N; n++) if (g[n][k]) last[k] <= n;
  end
endmodule
