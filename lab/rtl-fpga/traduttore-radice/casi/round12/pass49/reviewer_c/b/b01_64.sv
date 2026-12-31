//C b01 clk=2
// output stationary array, one process, packed 2-D, zero gating, double buffer of the accumulators, drain by rows
module b01 #(parameter int N = 64, W = 8, A = 24) (input logic clk, rst_n, input logic signed [N-1:0][W-1:0] a, b, input logic [N-1:0] va, vb, input logic flip, input logic [$clog2(N)-1:0] rs, output logic signed [N-1:0][A-1:0] q);
  logic signed [N-1:0][N-1:0][W-1:0] ar, br; logic [N-1:0][N-1:0] av, bv; logic signed [N-1:0][N-1:0][A-1:0] acc [2]; logic bk;
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin av <= '0; bv <= '0; bk <= 0; ar <= '0; br <= '0; for (int k = 0; k < 2; k++) acc[k] <= '0; end
    else begin
      if (flip) begin bk <= ~bk; acc[~bk] <= '0; end
      for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) begin
        if (j == 0) begin ar[i][0] <= a[i]; av[i][0] <= va[i]; end else begin ar[i][j] <= ar[i][j-1]; av[i][j] <= av[i][j-1]; end
        if (i == 0) begin br[0][j] <= b[j]; bv[0][j] <= vb[j]; end else begin br[i][j] <= br[i-1][j]; bv[i][j] <= bv[i-1][j]; end
        if (av[i][j] & bv[i][j]) acc[bk][i][j] <= $signed(acc[bk][i][j]) + $signed(ar[i][j]) * $signed(br[i][j]);
      end
    end
  assign q = acc[~bk][rs];
endmodule
