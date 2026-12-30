// sparse row gatherer: 64 lanes in, bank of 64 accumulators picked by index (scatter add), with conflicts resolved by sums in order
module s11 #(parameter L = 16, B = 64) (input logic clk, rst_n, v, clr, input logic [L-1:0] m, input logic [L-1:0][$clog2(B)-1:0] ix, input logic signed [L-1:0][15:0] d, output logic signed [B-1:0][31:0] a);
  logic signed [B-1:0][31:0] n; always_comb begin n = clr ? '0 : a; for (int l = 0; l < L; l++) if (m[l]) n[ix[l]] = $signed(n[ix[l]]) + 32'($signed(d[l])); end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) a <= '0; else if (v) a <= n;
endmodule
