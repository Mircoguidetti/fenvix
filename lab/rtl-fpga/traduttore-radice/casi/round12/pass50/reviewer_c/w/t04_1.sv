`define SZ 1
// the same histogram written by lanes: the bin is the index
module t04 #(parameter int N = `ifdef SZ `SZ `else 8 `endif, B = 64) (input logic clk, rst_n, input logic [N-1:0] v, input logic [N-1:0][$clog2(B)-1:0] k, input logic [N-1:0][7:0] w, input logic [$clog2(B)-1:0] ra, output logic [15:0] q);
  logic [15:0] h [B], n [B];
  always_comb begin n = h; for (int i = 0; i < N; i++) if (v[i]) n[k[i]] = n[k[i]] + 16'(w[i]); end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) h <= '{default: '0}; else h <= n;
  always_ff @(posedge clk) q <= h[ra];
endmodule
