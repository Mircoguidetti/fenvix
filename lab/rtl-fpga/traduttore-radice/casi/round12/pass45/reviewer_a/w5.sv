module w5 #(parameter N = 32)(input clk, rst_n, input [N-1:0][N-1:0] rq, output logic [N-1:0] g [N]);
 logic [7:0] p [N]; 
 always_comb for (int o = 0; o < N; o++) begin g[o] = '0; for (int k = 0; k < N; k++) if (!(|g[o]) && rq[(p[o] + k) % N][o]) g[o][(p[o] + k) % N] = 1; end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) p <= '{default:'0}; else for (int o = 0; o < N; o++) for (int i = 0; i < N; i++) if (g[o][i]) p[o] <= (i + 1) % N;
endmodule
