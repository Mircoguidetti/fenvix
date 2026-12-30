module b3 #(parameter N = 64)(input clk, input v, input dir, input [N-1:0][7:0] d, output logic [N-1:0][7:0] q);
 logic [N-1:0][N-1:0][7:0] m; always_ff @(posedge clk) if (v) for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) if (dir) m[i][j] <= i == 0 ? d[j] : m[i-1][j]; else m[i][j] <= j == 0 ? d[i] : m[i][j-1];
 always_comb for (int i = 0; i < N; i++) q[i] = dir ? m[N-1][i] : m[i][N-1];
endmodule
