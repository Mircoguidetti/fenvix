// unpacked arrays, always_comb next-state for all, adder tree by loops
module s2 #(parameter int N = 32)(input logic clk, rst, en, input logic signed [7:0] a [N], input logic signed [7:0] w [N], input logic we, input logic [$clog2(N)-1:0] wa, output logic signed [23:0] y [N]);
  logic signed [7:0] wt [N][N]; logic signed [15:0] pr [N][N]; logic signed [23:0] sum_n [N];
  always_ff @(posedge clk) if (we) for (int j = 0; j < N; j++) wt[wa][j] <= w[j];
  always_ff @(posedge clk) if (en) foreach (pr[i,j]) pr[i][j] <= a[j] * wt[i][j];
  always_comb for (int i = 0; i < N; i++) begin sum_n[i] = '0; for (int j = 0; j < N; j++) sum_n[i] += pr[i][j]; end
  always_ff @(posedge clk) if (rst) y <= '{default: '0}; else y <= sum_n;
endmodule
