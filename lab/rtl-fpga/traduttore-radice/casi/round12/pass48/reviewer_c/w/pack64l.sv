module lane_t #(parameter N = 8, W = 8) (input logic clk, input logic [N-1:0] m, input logic [N-1:0][W-1:0] d, output logic [N-1:0][W-1:0] q, output logic [$clog2(N):0] c);
  logic [N-1:0][W-1:0] o; logic [$clog2(N):0] k;
  always_comb begin o = '0; k = '0; for (int i = 0; i < N; i++) if (m[i]) begin o[k[$clog2(N)-1:0]] = d[i]; k = k + 1'b1; end end
  always_ff @(posedge clk) begin q <= o; c <= k; end
endmodule

module t #(parameter N = 64) (input logic clk, input logic [N-1:0][7:0] m, input logic [N-1:0][63:0] d, output logic [N-1:0][63:0] q, output logic [N-1:0][3:0] c);
  for (genvar i = 0; i < N; i++) begin : ln lane_t u (.clk, .m(m[i]), .d(d[i]), .q(q[i]), .c(c[i])); end
endmodule
