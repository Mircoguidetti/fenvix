// sparse tensor: bitmap to index list 128 bits, 8 per cycle, with ffs in a loop, and a merge of two sorted index lists (intersection)
module t #(parameter N = 256, K = 16, L = $clog2(N)) (input logic clk, rst_n, ld, input logic [N-1:0] bm, output logic [K-1:0] ov, output logic [K-1:0][L-1:0] oi, output logic done, input logic [K-1:0][L-1:0] ia, ib, input logic [K-1:0] va, vb, output logic [K-1:0] m, output logic [K-1:0][$clog2(K)-1:0] mi, output logic [$clog2(K):0] ca, cb);
  logic [N-1:0] r, n; logic [K-1:0] v; logic [K-1:0][L-1:0] x;
  always_comb begin n = r; v = '0; x = '0; for (int k = 0; k < K; k++) for (int i = 0; i < N; i++) if (n[i]) begin v[k] = 1'b1; x[k] = L'(i); n[i] = 1'b0; break; end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin r <= '0; ov <= '0; oi <= '0; end else begin r <= ld ? bm : n; ov <= v; oi <= x; end assign done = r == 0;
  always_comb begin m = '0; mi = '0; ca = '0; cb = '0; for (int i = 0; i < K; i++) for (int j = 0; j < K; j++) if (va[i] && vb[j] && ia[i] == ib[j]) begin m[i] = 1'b1; mi[i] = ($clog2(K))'(j); end
    for (int i = 0; i < K; i++) begin if (va[i] && ia[i] <= ib[K-1]) ca++; if (vb[i] && ib[i] <= ia[K-1]) cb++; end end
endmodule
