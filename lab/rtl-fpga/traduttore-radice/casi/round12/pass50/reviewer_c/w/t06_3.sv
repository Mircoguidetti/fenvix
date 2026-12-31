`define SZ 3
// odd-even transposition sort of N keys in one always_comb, struct elements, plus median and top-k mask
module t06 #(parameter int N = `ifdef SZ `SZ `else 8 `endif) (input logic clk, input logic [N-1:0][15:0] x, output logic [N-1:0][15:0] y, output logic [N-1:0][$clog2(N)-1:0] ix, output logic [N-1:0] top);
  typedef struct packed { logic signed [15:0] k; logic [$clog2(N)-1:0] i; } e_t; e_t s [N];
  always_comb begin for (int i = 0; i < N; i++) s[i] = '{k: x[i], i: $clog2(N)'(i)}; for (int r = 0; r < N; r++) for (int i = r % 2; i < N - 1; i += 2) if (s[i].k < s[i+1].k) begin automatic e_t t = s[i]; s[i] = s[i+1]; s[i+1] = t; end end
  always_ff @(posedge clk) begin top <= '0; for (int i = 0; i < N; i++) begin y[i] <= s[i].k; ix[i] <= s[i].i; if (i < N / 4) top[s[i].i] <= 1; end end
endmodule
