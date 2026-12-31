// adder tree kept in one triangular array of rows, one process, saturating at each level
module t #(parameter N = 256, W = 24, S = $clog2(N)) (input logic clk, input logic signed [N-1:0][W-1:0] x, output logic signed [W-1:0] y);
  logic signed [N-1:0][W-1:0] s [S+1];
  function automatic logic signed [W-1:0] sat(input logic signed [W:0] a); return a[W] != a[W-1] ? {a[W], {(W-1){~a[W]}}} : a[W-1:0]; endfunction
  always_ff @(posedge clk) begin s[0] <= x; for (int l = 0; l < S; l++) for (int i = 0; i < N; i++) if (i < (N >> (l+1))) s[l+1][i] <= sat($signed(s[l][2*i]) + $signed(s[l][2*i+1])); else s[l+1][i] <= '0; end
  assign y = s[S][0];
endmodule
