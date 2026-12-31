// leading one, popcount and thermometer of N bits written with plain loops, find k-th one, priority mask chain with break
module t11 #(parameter int N = `ifdef SZ `SZ `else 64 `endif) (input logic clk, input logic [N-1:0] x, input logic [$clog2(N):0] k, output logic [$clog2(N):0] pc, lo, kt, output logic [N-1:0] th, pm, gr);
  logic [$clog2(N):0] c, l, z; logic [N-1:0] t, m, g;
  always_comb begin c = 0; for (int i = 0; i < N; i++) c = c + x[i]; l = N; for (int i = 0; i < N; i++) if (x[i]) begin l = i; break; end z = N; for (int i = 0, n = 0; i < N; i++) if (x[i]) begin if (n == k) begin z = i; break; end n++; end
    for (int i = 0; i < N; i++) t[i] = i < k; m = '0; for (int i = N - 1; i >= 0; i--) begin m[i] = 1'b1; if (x[i]) break; end g = '0; for (int i = 0; i < N; i++) if (x[(i + k) % N]) begin g[(i + k) % N] = 1; break; end end
  always_ff @(posedge clk) begin pc <= c; lo <= l; kt <= z; th <= t; pm <= m; gr <= g; end
endmodule
