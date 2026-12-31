module t #(parameter N = 128, W = 64) (input logic clk, input logic [N-1:0] v, input logic [N-1:0][$clog2(N)-1:0] a, input logic [N-1:0][W-1:0] d, output logic [N-1:0][W-1:0] o, output logic [N-1:0] ov);
  logic [N-1:0][W-1:0] x; logic [N-1:0] y; always_comb begin x = '0; y = '0; for (int i = 0; i < N; i++) for (int j = 0; j < N; j++) if (v[i] && a[i] == j) begin x[j] = x[j] | d[i]; y[j] = 1'b1; end end
  always_ff @(posedge clk) begin o <= x; ov <= y; end
endmodule
