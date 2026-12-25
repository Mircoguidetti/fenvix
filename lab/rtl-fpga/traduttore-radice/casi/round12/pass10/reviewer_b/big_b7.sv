module b7 #(parameter N=16)(input clk, en, clr, input signed [N-1:0][7:0] a, w, output logic signed [N-1:0][31:0] acc, output logic signed [31:0] mx, output logic [3:0] mi);
 // N x N systolic: weights stationary
 logic signed [7:0] ar [N][N]; logic signed [23:0] ps [N][N]; logic signed [7:0] wt [N][N];
 always_ff @(posedge clk) for (int i=0;i<N;i++) for (int j=0;j<N;j++) begin
  if (clr) wt[i][j] <= i==0 ? w[j] : wt[i-1][j];
  if (en) begin ar[i][j] <= j==0 ? a[i] : ar[i][j-1]; ps[i][j] <= (i==0 ? 24'sd0 : ps[i-1][j]) + ar[i][j]*wt[i][j]; end end
 always_ff @(posedge clk) for (int j=0;j<N;j++) if (clr) acc[j]<='0; else if (en) acc[j] <= $signed(acc[j]) + ps[N-1][j];
 always_comb begin mx = $signed(acc[0]); mi=0; for (int j=1;j<N;j++) if ($signed(acc[j]) > mx) begin mx=$signed(acc[j]); mi=4'(j); end end
endmodule
