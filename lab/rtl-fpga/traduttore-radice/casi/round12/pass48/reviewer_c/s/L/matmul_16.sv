module t #(parameter N = 16) (input logic clk, v, input logic signed [N-1:0][N-1:0][7:0] a, b, output logic signed [N-1:0][N-1:0][19:0] c);
  always_ff @(posedge clk) if (v) for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) begin automatic logic signed [19:0] s = '0; for (int k = 0; k < N; k++) s += 20'($signed(a[i][k]) * $signed(b[k][j])); c[i][j] <= s; end
endmodule
