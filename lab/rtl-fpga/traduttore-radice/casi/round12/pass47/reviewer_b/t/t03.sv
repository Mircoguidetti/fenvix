// rotate and compact of 256 bytes: butterfly by stages, and byte valid compaction
module t03 #(parameter N = 128) (input logic clk, input logic [N-1:0][7:0] d, input logic [N-1:0] v, input logic [$clog2(N)-1:0] sh, output logic [N-1:0][7:0] rot, cmp);
  localparam L = $clog2(N); logic [N-1:0][7:0] r, c; logic [N-1:0] cv; logic [N-1:0][L:0] cnt;
  always_comb begin r = d; for (int s = 0; s < L; s++) if (sh[s]) begin logic [N-1:0][7:0] x; x = r; for (int i = 0; i < N; i++) r[i] = x[(i + (1 << s)) % N]; end end
  always_comb begin cnt[0] = '0; for (int i = 1; i < N; i++) cnt[i] = cnt[i-1] + (L+1)'(!v[i-1]); c = d; cv = v;
    for (int s = 0; s < L; s++) for (int i = 0; i < N; i++) if (cv[i] && cnt[i][s]) begin c[i - (1 << s)] = c[i]; cv[i - (1 << s)] = 1; cnt[i - (1 << s)] = cnt[i]; cv[i] = 0; end end
  always_ff @(posedge clk) begin rot <= r; cmp <= c; end
endmodule
