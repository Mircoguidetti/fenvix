module h1 #(parameter int N = 16)(input logic clk, rst_n, input logic [N-1:0] en, input logic signed [N-1:0][7:0] a, w, output logic [N-1:0][31:0] col, input logic [$clog2(N)-1:0] s);
  logic signed [N-1:0][N-1:0][31:0] acc; logic signed [N-1:0][N-1:0][15:0] pr; logic [N-1:0][N-1:0] v;
  for (genvar i=0;i<N;i++) begin : gi for (genvar j=0;j<N;j++) begin : gj
    assign pr[i][j] = $signed(a[i]) * $signed(w[j]); always_comb v[i][j] = en[i] & |a[i];
    always_ff @(posedge clk or negedge rst_n) if (!rst_n) acc[i][j] <= '0; else if (v[i][j]) acc[i][j] <= $signed(acc[i][j]) + $signed(pr[i][j]);
  end end
  for (genvar j=0;j<N;j++) assign col[j] = acc[s][j];
endmodule
