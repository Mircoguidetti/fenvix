// procedural array: 2-D packed state in one always_ff, all PEs in for loops
module s1 #(parameter int N = 16)(input logic clk, rst_n, en, clr, input logic signed [N-1:0][7:0] a, w, output logic signed [N-1:0][31:0] o, input logic [$clog2(N)-1:0] sel);
  logic signed [N-1:0][N-1:0][7:0] aq, wq; logic signed [N-1:0][N-1:0][31:0] acc;
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin aq <= '0; wq <= '0; acc <= '0; end
    else if (en) for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) begin
      aq[i][j] <= j == 0 ? a[i] : aq[i][j-1];
      wq[i][j] <= i == 0 ? w[j] : wq[i-1][j];
      if (clr) acc[i][j] <= '0; else acc[i][j] <= acc[i][j] + $signed(j == 0 ? a[i] : aq[i][j-1]) * $signed(i == 0 ? w[j] : wq[i-1][j]);
    end
  always_ff @(posedge clk) o <= acc[sel];
endmodule
