module t #(parameter N = 256, W = 8, L = $clog2(N)) (input logic clk, input logic [N-1:0][W-1:0] d, input logic [N-1:0][L-1:0] ix, input logic [N-1:0] z, input logic [L-1:0] rot, output logic [N-1:0][W-1:0] q, r);
  always_ff @(posedge clk) begin for (int i = 0; i < N; i++) q[i] <= z[i] ? '0 : d[ix[i]]; r <= (N*W)'({d, d} >> (rot * W)); end
endmodule
