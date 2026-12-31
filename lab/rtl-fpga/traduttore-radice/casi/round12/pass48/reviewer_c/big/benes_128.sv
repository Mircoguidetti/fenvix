module t #(parameter N = 128, W = 16, L = $clog2(N)) (input logic clk, input logic cw, input logic [3:0] cs, input logic [N/2-1:0] cd, input logic [N-1:0][W-1:0] d, output logic [N-1:0][W-1:0] q);
  localparam S = 2*L-1; logic [N/2-1:0] cfg [S]; logic [W-1:0] w [S+1][N];
  always_ff @(posedge clk) if (cw && cs < S) cfg[cs] <= cd;
  for (genvar i = 0; i < N; i++) assign w[0][i] = d[i];
  for (genvar s = 0; s < S; s++) begin : g localparam H = s < L ? 1 << s : 1 << (S-1-s);
    for (genvar k = 0; k < N/2; k++) begin : k0 localparam A = (k / H) * 2 * H + k % H; assign w[s+1][A] = cfg[s][k] ? w[s][A+H] : w[s][A]; assign w[s+1][A+H] = cfg[s][k] ? w[s][A] : w[s][A+H]; end end
  always_ff @(posedge clk) for (int i = 0; i < N; i++) q[i] <= w[S][i];
endmodule
