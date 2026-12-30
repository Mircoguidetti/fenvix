module u03 #(parameter L = 64, B = 256) (input logic clk, clr, v, input logic [L-1:0] m, input logic [L-1:0][7:0] x, output logic [B-1:0][15:0] h); // histogram: 64 lanes in 256 bins
  logic [15:0] n [B]; logic [15:0] r [B]; always_comb begin n = r; for (int l = 0; l < L; l++) if (v && m[l]) n[x[l]] = n[x[l]] + 16'd1; end always_ff @(posedge clk) if (clr) r <= '{default: '0}; else r <= n;
  always_comb for (int b = 0; b < B; b++) h[b] = r[b];
endmodule
