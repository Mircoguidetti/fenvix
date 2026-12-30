module g5 #(parameter N = 64)(input clk, rst_n, input a, input [5:0] ai, input [N-1:0] rq, output logic [N-1:0] g); // age matrix
 logic [N-1:0][N-1:0] m; always_ff @(posedge clk or negedge rst_n) if (!rst_n) m <= '0; else if (a) for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) if (i == ai) m[i][j] <= 0; else if (j == ai) m[i][j] <= 1;
 always_comb for (int i = 0; i < N; i++) begin g[i] = rq[i]; for (int j = 0; j < N; j++) if (rq[j] && m[j][i]) g[i] = 0; end
endmodule
