module t #(parameter N = 32, B = 64, W = 16) (input logic clk, rst_n, clr, input logic [N-1:0] v, input logic [N-1:0][$clog2(B)-1:0] ix, input logic signed [N-1:0][7:0] d, input logic [$clog2(B)-1:0] ra, output logic signed [W-1:0] q);
  logic signed [W-1:0] h [B], n [B];
  always_comb begin n = h; if (clr) n = '{default: '0}; for (int i = 0; i < N; i++) if (v[i]) n[ix[i]] = n[ix[i]] + W'($signed(d[i])); end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) h <= '{default: '0}; else h <= n;
  assign q = h[ra];
endmodule
