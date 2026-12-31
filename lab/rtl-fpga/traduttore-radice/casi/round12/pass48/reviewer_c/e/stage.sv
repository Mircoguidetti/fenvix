module t #(parameter N = 4, S = 3) (input logic clk, input logic [N-1:0][7:0] d, input logic [S-1:0] c, output logic [N-1:0][7:0] q);
  logic [7:0] s [S+1][N];
  for (genvar i = 0; i < N; i++) assign s[0][i] = d[i];
  for (genvar k = 0; k < S; k++) begin : g logic [7:0] w [N]; for (genvar i = 0; i < N; i++) assign w[i] = c[k] ? s[k][(i + 1) % N] : s[k][i] + 8'd1; assign s[k+1] = w; end
  always_ff @(posedge clk) for (int i = 0; i < N; i++) q[i] <= s[S][i];
endmodule
