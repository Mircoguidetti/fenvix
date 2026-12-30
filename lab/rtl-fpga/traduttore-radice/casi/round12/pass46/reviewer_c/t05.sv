module rra #(parameter N = 64) (input logic clk, rst_n, input logic [N-1:0] r, output logic [N-1:0] g, output logic [$clog2(N)-1:0] gi, output logic v); logic [$clog2(N)-1:0] p;
  always_comb begin g = '0; gi = '0; v = 0; for (int k = 0; k < N; k++) begin automatic logic [$clog2(N)-1:0] j = p + ($clog2(N))'(k); if (r[j] && !v) begin g[j] = 1'b1; gi = j; v = 1; end end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) p <= '0; else if (v) p <= gi + 1'b1; endmodule
module t05 #(parameter N = 128, W = 64) (input logic clk, rst_n, input logic [N-1:0] iv, input logic [N-1:0][$clog2(N)-1:0] to, input logic [N-1:0][W-1:0] d, output logic [N-1:0] ir, ov, output logic [N-1:0][W-1:0] q); // crossbar, an arbiter for each output
  logic [N-1:0][N-1:0] rq, gt; logic [N-1:0][$clog2(N)-1:0] gi; logic [N-1:0] v;
  for (genvar o = 0; o < N; o++) begin : go for (genvar i = 0; i < N; i++) begin : gi_ assign rq[o][i] = iv[i] && to[i] == o; end rra #(N) a (.clk, .rst_n, .r(rq[o]), .g(gt[o]), .gi(gi[o]), .v(v[o])); always_ff @(posedge clk) begin ov[o] <= v[o]; if (v[o]) q[o] <= d[gi[o]]; end end
  always_comb begin ir = '0; for (int o = 0; o < N; o++) ir |= gt[o]; end
endmodule
