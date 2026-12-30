// benes / omega network of 64 lanes of 32 bits with a control word per stage, in one always_comb over [stage][lane], plus a generate with instances of 2x2 switches
module t18 #(parameter N = 64, W = 32) (input logic clk, input logic [N-1:0][W-1:0] x, input logic [5:0][N/2-1:0] c, output logic [N-1:0][W-1:0] y, z); localparam L = $clog2(N); logic [W-1:0] s [L+1][N], g [L+1][N];
  always_comb begin for (int i = 0; i < N; i++) s[0][i] = x[i]; for (int l = 0; l < L; l++) for (int i = 0; i < N/2; i++) begin automatic int a = i, b = i + N/2; s[l+1][2*i] = c[l][i] ? s[l][b] : s[l][a]; s[l+1][2*i+1] = c[l][i] ? s[l][a] : s[l][b]; end end
  for (genvar i = 0; i < N; i++) assign g[0][i] = x[N-1-i]; for (genvar l = 0; l < L; l++) for (genvar i = 0; i < N; i++) begin : k localparam P = i ^ (1 << l); localparam I = (i & ((1 << l) - 1)) | ((i >> (l + 1)) << l); assign g[l+1][i] = c[l][I] ? g[l][P] : g[l][i]; end
  always_ff @(posedge clk) for (int i = 0; i < N; i++) begin y[i] <= s[L][i]; z[i] <= g[L][i]; end
endmodule
