//TOP t
// softmax-like: 64 inputs max tree + exponent align + adder tree 64x, all in functions
module t #(parameter N=64) (input clk, input [N-1:0][15:0] d, output logic [31:0] y, output logic [5:0] am);
 logic [4:0] mx; logic [N-1:0][31:0] al; logic [31:0] sum; logic [15:0] best; logic [5:0] ix;
 always_comb begin mx = 0; for (int i=0;i<N;i++) if (d[i][14:10] > mx) mx = d[i][14:10]; for (int i=0;i<N;i++) begin al[i] = {10'b0, 1'b1, d[i][9:0], 11'b0} >> (mx - d[i][14:10]); if (d[i][15]) al[i] = -al[i]; end
  sum = 0; for (int i=0;i<N;i++) sum += al[i]; best = 0; ix = 0; for (int i=0;i<N;i++) if (d[i][14:0] > best[14:0]) begin best = d[i]; ix = 6'(i); end end
 logic [5:0] lz; always_comb begin lz = 32; for (int i=0;i<32;i++) if (sum[i]) lz = 6'(31-i); end
 always_ff @(posedge clk) begin y <= sum << lz; am <= ix; end endmodule
