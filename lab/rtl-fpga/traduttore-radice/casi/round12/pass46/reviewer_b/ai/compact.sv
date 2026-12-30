// sparse compaction: 32 lanes, prefix sums, shifts, and an expander with a loop that breaks
module compact #(L=32, W=16) (input logic clk, rst, input logic [L-1:0] m, input logic [L-1:0][W-1:0] d, output logic [L-1:0][W-1:0] q, output logic [$clog2(L):0] n, output logic [L-1:0][W-1:0] e);
  logic [L-1:0][W-1:0] c, x; logic [$clog2(L):0] cnt [L+1]; logic [L-1:0] mq;
  always_comb begin cnt[0] = '0; for (int i = 0; i < L; i++) cnt[i+1] = cnt[i] + m[i]; c = '0; for (int i = 0; i < L; i++) if (m[i]) c[cnt[i][$clog2(L)-1:0]] = d[i]; end
  always_ff @(posedge clk) if (rst) begin q <= '0; n <= 0; mq <= 0; end else begin q <= c; n <= cnt[L]; mq <= m; end
  always_comb begin int k; k = 0; x = '0; for (int i = 0; i < L; i++) if (mq[i]) begin x[i] = q[k]; k++; end end
  always_ff @(posedge clk) e <= x;
endmodule
