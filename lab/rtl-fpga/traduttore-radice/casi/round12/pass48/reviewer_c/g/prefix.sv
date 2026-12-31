// parallel prefix adder (Kogge-Stone) 64 lanes x 32 bit, and leading zero anticipator tree; carry save accumulate
module ks #(parameter W = 32, L = $clog2(W)) (input logic [W-1:0] a, b, input logic ci, output logic [W-1:0] s, output logic co); logic [L:0][W-1:0] g, p; assign g[0] = a & b | {{(W-1){1'b0}}, ci & (a[0] ^ b[0])}, p[0] = a ^ b;
  for (genvar l = 0; l < L; l++) begin : gl for (genvar i = 0; i < W; i++) begin : gi if (i >= (1 << l)) begin : c assign g[l+1][i] = g[l][i] | p[l][i] & g[l][i - (1 << l)], p[l+1][i] = p[l][i] & p[l][i - (1 << l)]; end else begin : k assign g[l+1][i] = g[l][i], p[l+1][i] = p[l][i]; end end end
  assign s = p[0] ^ {g[L][W-2:0], ci}, co = g[L][W-1]; endmodule
module t #(parameter N = 64, W = 32) (input logic clk, input logic [N-1:0][W-1:0] a, b, input logic [N-1:0] sub, output logic [N-1:0][W-1:0] y, output logic [N-1:0] c);
  for (genvar i = 0; i < N; i++) begin : g logic [W-1:0] s; logic co; ks #(W) u (.a(a[i]), .b(b[i] ^ {W{sub[i]}}), .ci(sub[i]), .s, .co); always_ff @(posedge clk) {c[i], y[i]} <= {co, s}; end
endmodule
