module t2a #(parameter int N = 32, W = 8) (input logic clk, input logic [N-1:0][W-1:0] d, input logic [N-1:0][$clog2(N)-1:0] ix, input logic [N-1:0] v, output logic [15:0] q [N]); // scatter add
  logic [15:0] n [N]; always_comb begin n = q; for (int i = 0; i < N; i++) if (v[i]) n[ix[i]] += 16'(d[i]); end always_ff @(posedge clk) q <= n; endmodule
module t2b #(parameter int N = 32, W = 8) (input logic clk, input logic [N-1:0][W-1:0] d, input logic [N-1:0][$clog2(N)-1:0] ix, input logic [N-1:0] v, output logic [N-1:0][15:0] q); // the same, packed
  logic [N-1:0][15:0] n; always_comb begin n = q; for (int i = 0; i < N; i++) if (v[i]) n[ix[i]] = n[ix[i]] + 16'(d[i]); end always_ff @(posedge clk) q <= n; endmodule
module t2c #(parameter int N = 32, W = 8) (input logic clk, input logic [N-1:0][W-1:0] d, input logic [N-1:0][$clog2(N)-1:0] ix, input logic [N-1:0] v, output logic [N-1:0][W-1:0] q, output logic [N-1:0] c); // crossbar with conflict
  logic [N-1:0][W-1:0] n; logic [N-1:0] t; always_comb begin n = '0; t = '0; c = '0; for (int i = 0; i < N; i++) if (v[i]) if (t[ix[i]]) c[i] = 1; else begin n[ix[i]] = d[i]; t[ix[i]] = 1; end end always_ff @(posedge clk) q <= n; endmodule
module t2d #(parameter int N = 32, W = 8) (input logic clk, input logic [N-1:0][W-1:0] d, input logic [N-1:0] v, output logic [N-1:0][W-1:0] q, output logic [$clog2(N):0] c); // compactor with a running index
  logic [N-1:0][W-1:0] n; logic [$clog2(N):0] k; always_comb begin n = '0; k = '0; for (int i = 0; i < N; i++) if (v[i]) begin n[k[$clog2(N)-1:0]] = d[i]; k++; end end always_ff @(posedge clk) begin q <= n; c <= k; end endmodule
module t2e #(parameter int N = 32, W = 8) (input logic clk, input logic [N-1:0][W-1:0] d, input logic [N-1:0] v, input logic s, output logic [N-1:0][W-1:0] q [2]); // two banks, conditional chain
  always_ff @(posedge clk) for (int i = 0; i < N; i++) if (v[i]) q[s][i] <= d[i]; else if (d[i] == 0) q[!s][i] <= q[s][(i+1)%N] + 1; endmodule
module t2f #(parameter int N = 32, W = 8) (input logic clk, input logic [N-1:0][W-1:0] d, input logic [N-1:0] v, input logic s, output logic [N-1:0][W-1:0] q [2]); // two banks next state
  logic [N-1:0][W-1:0] n [2]; always_comb begin n = q; for (int i = 0; i < N; i++) begin if (v[i]) n[s][i] = d[i]; if (n[s][i] == 0) n[!s][i] = n[s][i] + 1; end end always_ff @(posedge clk) q <= n; endmodule
