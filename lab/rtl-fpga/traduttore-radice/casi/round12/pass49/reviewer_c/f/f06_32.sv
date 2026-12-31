//C f06 clk=2
// the same allocator without priorities: one round robin arbiter for each output, inputs with 4 queues each
module f06 #(parameter N = 32, V = 4, L = $clog2(N))(input clk, rst_n, input [N-1:0][V-1:0] v, input [N-1:0][V-1:0][L-1:0] dst, output logic [N-1:0][V-1:0] g, output logic [N-1:0] ov, output logic [N-1:0][L-1:0] sel);
  logic [N-1:0][L-1:0] pt; logic [N-1:0] ib;
  always_comb begin
    g = '0; ib = '0; ov = '0; sel = '0;
    for (int d = 0; d < N; d++)
      for (int k = 0; k < N; k++) begin
        automatic logic [L-1:0] i = L'(k) + pt[d];
        if (!ov[d] && !ib[i])
          for (int q = 0; q < V; q++) if (!ov[d] && v[i][q] && dst[i][q] == d) begin g[i][q] = 1; ib[i] = 1; ov[d] = 1; sel[d] = i; end
      end
  end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) pt <= '0; else for (int d = 0; d < N; d++) if (ov[d]) pt[d] <= sel[d] + 1;
endmodule
