// 64x64 systolic with one always_ff on packed 2D arrays, output stationary, drain by shift
module d01 #(parameter int N = 64) (input logic clk, rst_n, en, clr, drain, input logic signed [N-1:0][7:0] a, b, output logic signed [N-1:0][23:0] o);
  logic signed [N-1:0][N-1:0][7:0] ar, br; logic signed [N-1:0][N-1:0][23:0] acc;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ar <= '0; br <= '0; acc <= '0; end
    else if (en) for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) begin
      ar[i][j] <= j == 0 ? a[i] : ar[i][j-1]; br[i][j] <= i == 0 ? b[j] : br[i-1][j];
      if (clr) acc[i][j] <= '0; else if (drain) acc[i][j] <= i == N-1 ? '0 : acc[i+1][j]; else acc[i][j] <= acc[i][j] + 24'($signed(ar[i][j]) * $signed(br[i][j])); end
  assign o = acc[0];
endmodule
