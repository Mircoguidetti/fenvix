module iw16 #(N=16) (input clk, rst_n, input [N-1:0][N-1:0] rq, input [N-1:0][7:0] d, output logic [N-1:0][7:0] q, output logic [N-1:0] v);
 logic [$clog2(N)-1:0] gp [N], ap [N]; logic [N-1:0] g [N], a [N];
 always_comb begin
  for (int o = 0; o < N; o++) for (int i = 0; i < N; i++) begin g[o][i] = 1'b0; a[i][o] = 1'b0; end
  for (int o = 0; o < N; o++) for (int j = 0; j < N; j++) if (rq[(gp[o] + j) % N][o]) begin g[o][(gp[o] + j) % N] = 1'b1; break; end
  for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) if (g[(ap[i] + j) % N][i]) begin a[i][(ap[i] + j) % N] = 1'b1; break; end
 end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin for (int i = 0; i < N; i++) begin gp[i] <= '0; ap[i] <= '0; end q <= '0; v <= '0; end
 else begin v <= '0; for (int i = 0; i < N; i++) for (int o = 0; o < N; o++) if (a[i][o]) begin v[o] <= 1; q[o] <= d[i]; gp[o] <= (i + 1) % N; ap[i] <= (o + 1) % N; end end
endmodule
