//C v03 clk=2
// 256-entry x 8 bank x 64 lanes accumulators: float-less pooling with reduce by key; barrel of 4096 bits by bytes; funnel shifter; mask compress by butterfly
module v03 #(parameter N = 128)(input clk, input [N-1:0][7:0] d, input [$clog2(N)-1:0] sh, input l, r, input [N-1:0] m, output logic [N-1:0][7:0] o, output logic [N-1:0][7:0] f, output logic [$clog2(N):0] c);
  localparam L = $clog2(N); logic [N-1:0][7:0] s; logic [N-1:0][L-1:0] k; always_comb begin s = d; for (int i = 0; i < L; i++) if (sh[i]) for (int j = 0; j < N; j++) begin end end
  logic [L:0][N-1:0][7:0] t; assign t[0] = d; for (genvar i = 0; i < L; i++) for (genvar j = 0; j < N; j++) begin : g assign t[i+1][j] = sh[i] ? (l ? t[i][(j + N - (1 << i)) % N] : r ? t[i][(j + (1 << i)) % N] : j + (1 << i) < N ? t[i][(j + (1 << i)) % N] : 8'h0) : t[i][j]; end
  always_ff @(posedge clk) begin o <= t[L]; f <= (N*8)'({d, o} >> (8 * sh)); end
  always_comb begin c = '0; for (int i = 0; i < N; i++) c += (L+1)'(m[i]); end
endmodule
