//C w2 clk=2
// byte rotator of N lanes, log2(N) stages, each stage a `generate for` over the lanes, all stages in one packed array
module w2 #(parameter N = 256, L = $clog2(N))(input clk, input [N-1:0][7:0] d, input [L-1:0] sh, output logic [N-1:0][7:0] o);
  logic [N-1:0][7:0] t [L+1]; assign t[0] = d;
  for (genvar i = 0; i < L; i++) for (genvar j = 0; j < N; j++) begin : g assign t[i+1][j] = sh[i] ? t[i][(j + (1 << i)) % N] : t[i][j]; end
  always_ff @(posedge clk) o <= t[L];
endmodule
