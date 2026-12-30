module p6 #(parameter N = 16, L = $clog2(N)) (input logic clk, input logic [N-1:0][11:0] d, output logic [11+L:0] s, input logic [L-1:0] sh, output logic [N-1:0][11:0] r);
  for (genvar l = 0; l < L; l++) begin : lv localparam M = N >> (l+1); logic [11+l+1:0] a [M];
    for (genvar i = 0; i < M; i++) begin : n if (l == 0) always_ff @(posedge clk) a[i] <= 13'(d[2*i]) + d[2*i+1]; else always_ff @(posedge clk) a[i] <= lv[l-1].a[2*i] + lv[l-1].a[2*i+1]; end end
  assign s = lv[L-1].a[0];
  logic [L:0][N-1:0][11:0] b; assign b[0] = d; for (genvar l = 0; l < L; l++) for (genvar i = 0; i < N; i++) assign b[l+1][i] = sh[l] ? b[l][(i + (1 << l)) % N] : b[l][i]; assign r = b[L];
endmodule
