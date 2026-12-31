module t #(parameter N = 128, W = 8) (input logic clk, input logic [N-1:0] m, input logic [N-1:0][W-1:0] d, output logic [N-1:0][W-1:0] q, output logic [$clog2(N):0] c);
  logic [N-1:0][W-1:0] o; logic [$clog2(N):0] k;
  always_comb begin o = '0; k = '0; for (int i = 0; i < N; i++) if (m[i]) begin o[k[$clog2(N)-1:0]] = d[i]; k = k + 1'b1; end end
  always_ff @(posedge clk) begin q <= o; c <= k; end
endmodule
