module w7 #(parameter N = 16)(input clk, input [N-1:0][N-1:0] g_i, input [N-1:0][7:0] ap, output logic [N-1:0][N-1:0] o); 
 logic [N-1:0] g [N], a [N]; always_comb begin for (int i = 0; i < N; i++) g[i] = g_i[i];
  for (int i = 0; i < N; i++) begin a[i] = '0; for (int k = 0; k < N; k++) if (!(|a[i]) && g[(ap[i] + k) % N][i]) a[i][(ap[i] + k) % N] = 1; end end
 always_ff @(posedge clk) for (int i = 0; i < N; i++) o[i] <= a[i];
endmodule
