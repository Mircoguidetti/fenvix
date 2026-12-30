module z04b #(parameter N = 128) (input logic clk, input logic [N-1:0] m, input logic [N-1:0][7:0] d, output logic [N-1:0][7:0] q, output logic [8:0] cnt);
  localparam L = $clog2(N); logic [N-1:0][L:0] p [L+1]; logic [N-1:0][7:0] s [L+1]; logic [N-1:0] v [L+1]; logic [N-1:0][L:0] g [L+1];
  for (genvar i = 0; i < N; i++) begin : i0 assign p[0][i] = m[i]; end
  for (genvar l = 0; l < L; l++) begin : gl for (genvar i = 0; i < N; i++) begin : gi if (i >= (1 << l)) assign p[l+1][i] = p[l][i] + p[l][i-(1<<l)]; else assign p[l+1][i] = p[l][i]; end end
  // shift of each element to the left end by the number of the zeros before it, one bit for each stage
  always_comb begin s[0] = d; v[0] = m; for (int i = 0; i < N; i++) g[0][i] = 9'(i + 1) - p[L][i];
    for (int l = 0; l < L; l++) for (int i = 0; i < N; i++) begin v[l+1][i] = v[l][i] & ~g[l][i][l]; s[l+1][i] = s[l][i]; g[l+1][i] = g[l][i]; if (i + (1 << l) < N && v[l][(i + (1 << l)) % N] && g[l][(i + (1 << l)) % N][l]) begin v[l+1][i] = 1; s[l+1][i] = s[l][(i + (1 << l)) % N]; g[l+1][i] = g[l][(i + (1 << l)) % N]; end end end
  always_ff @(posedge clk) begin cnt <= p[L][N-1]; for (int i = 0; i < N; i++) q[i] <= v[L][i] ? s[L][i] : 8'h0; end
endmodule
