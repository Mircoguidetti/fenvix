// sparse decompressor: mask 128, bytes in order; and compressor
module t #(N=128)(input logic clk, input logic [N-1:0] m, input logic [N-1:0][7:0] d, output logic [N-1:0][7:0] x, c, output logic [7:0] cnt);
  always_ff @(posedge clk) begin automatic int k = 0; for (int i = 0; i < N; i++) if (m[i]) begin x[i] <= d[k]; k++; end else x[i] <= 0; end
  logic [N-1:0][7:0] cc; logic [7:0] n;
  always_comb begin cc = '0; n = 0; for (int i = 0; i < N; i++) if (m[i]) begin cc[n[6:0]] = d[i]; n = n + 1; end end
  always_ff @(posedge clk) begin c <= cc; cnt <= n; end
endmodule
