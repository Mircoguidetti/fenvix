// histogram / scatter-add: 16 lanes add in an array of 16 counters, conflicts in same cycle, blocking then register
module e02b #(parameter int L = 32, B = 16) (input logic clk, rst, input logic [L-1:0] v, input logic [L-1:0][3:0] ix, input logic signed [L-1:0][7:0] d, input logic [3:0] ra, output logic signed [15:0] q, output logic signed [15:0] h_o [B], output logic [B-1:0] ovf);
  logic signed [15:0] h [B], n [B]; logic signed [16:0] t; logic of [B];
  always_comb begin n = h; of = '{default: 0}; t = 0; for (int i = 0; i < L; i++) if (v[i]) begin t = n[ix[i]] + 17'(d[i]); if (t[16] != t[15]) begin of[ix[i]] = 1; n[ix[i]] = {t[16], {15{!t[16]}}}; end else n[ix[i]] = t[15:0]; end for (int i = 0; i < B; i++) ovf[i] = of[i]; end
  always_ff @(posedge clk) if (rst) h <= '{default: '0}; else h <= n;
  assign q = h[ra]; assign h_o = h;
endmodule
