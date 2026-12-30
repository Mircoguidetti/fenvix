module w1 #(parameter N = 32, B = 4)(input clk, rst_n, input [1:0] b, input [7:0] r, input [N-1:0] we, input [N-1:0][15:0] d, input [N-1:0][7:0] a, output logic [N-1:0][15:0] q);
 logic [N-1:0][15:0] m [B][N];
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin for (int k = 0; k < B; k++) for (int i = 0; i < N; i++) m[k][i] <= '0; end else for (int j = 0; j < N; j++) if (we[j]) m[b][a[j] % N][j] <= d[j];
 always_comb for (int j = 0; j < N; j++) q[j] = m[b ^ 2'd1][(r + j) % N][j];
endmodule
