`define SZ 3
// histogram and scatter: N lanes with 256 bins, all in the same clock, blocking on a packed copy
module t03 #(parameter int N = `ifdef SZ `SZ `else 8 `endif, B = 64) (input logic clk, rst_n, input logic [N-1:0] v, input logic [N-1:0][$clog2(B)-1:0] k, input logic [N-1:0][7:0] w, input logic [$clog2(B)-1:0] ra, output logic [15:0] q);
  logic [B-1:0][15:0] h, n;
  always_comb begin n = h; for (int b = 0; b < B; b++) for (int i = 0; i < N; i++) if (v[i] && k[i] == $clog2(B)'(b)) n[b] = n[b] + 16'(w[i]); end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) h <= '0; else h <= n;
  always_ff @(posedge clk) q <= h[ra];
endmodule
