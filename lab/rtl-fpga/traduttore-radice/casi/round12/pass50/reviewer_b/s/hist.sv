module hist #(parameter L=SIZE, B=16, W=12)(input logic clk, rst, en, clr, input logic [L-1:0] vld, input logic [L-1:0][$clog2(B)-1:0] d, output logic [B-1:0][W-1:0] h, output logic [W-1:0] mx);
  logic [B-1:0][W-1:0] n;
  always_comb begin n = clr ? '0 : h; for (int i = 0; i < L; i++) if (vld[i] && n[d[i]] != '1) n[d[i]] = n[d[i]] + 1'b1; end
  always_comb begin mx = '0; for (int b = 0; b < B; b++) if (h[b] > mx) mx = h[b]; end
  always_ff @(posedge clk) if (rst) h <= '0; else if (en) h <= n;
endmodule
