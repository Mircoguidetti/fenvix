//C w3 clk=2
module w3 #(parameter N = 512, L = $clog2(N))(input clk, input [N-1:0][7:0] d, input [L-1:0] sh, output logic [N-1:0][7:0] o);
  logic [L:0][N-1:0][7:0] t; always_comb begin t[0] = d; for (int i = 0; i < L; i++) for (int j = 0; j < N; j++) t[i+1][j] = sh[i] ? t[i][(j + (1 << i)) % N] : t[i][j]; end
  always_ff @(posedge clk) o <= t[L];
endmodule
