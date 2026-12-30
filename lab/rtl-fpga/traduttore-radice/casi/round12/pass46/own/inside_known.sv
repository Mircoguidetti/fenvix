module ins(input logic [15:0] d, output logic [5:0] c);
  typedef logic [5:0][15:0] h_t; function automatic h_t build(); int n; n = 0; build = '0; for (int v = 1; v < 64 && n < 16; v++) if (v inside {3, 5, [9:12], 20, 33} || $onehot(6'(v)) || ^4'(v) && &v[5:4]) begin for (int p = 0; p < 6; p++) build[p][n] = v[p]; n++; end endfunction
  localparam h_t H = build(); always_comb for (int p = 0; p < 6; p++) c[p] = ^(d & H[p]); endmodule
module ins2(input logic [15:0] d, output logic [5:0] c);
  typedef logic [5:0][15:0] h_t; function automatic h_t build(); int n; n = 0; build = '0; for (int v = 1; v < 64; v++) if (v inside {3, 5, [9:12], 20, 33} || ^4'(v)) begin for (int p = 0; p < 6; p++) build[p][n] = v[p]; n++; end endfunction
  localparam h_t H = build(); always_comb for (int p = 0; p < 6; p++) c[p] = ^(d & H[p]); endmodule
