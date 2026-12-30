// columns of an error correcting code: the loop stops when all the places are full, so n is always inside
module y5(input logic [15:0] d, output logic [5:0] c);
  typedef logic [5:0][15:0] h_t; function automatic h_t build(); int n; n = 0; build = '0; for (int v = 1; v < 64; v++) if ($countones(6'(v)) == 3 && n < 16) begin for (int p = 0; p < 6; p++) build[p][n] = v[p]; n++; end endfunction
  localparam h_t H = build(); always_comb for (int p = 0; p < 6; p++) c[p] = ^(d & H[p]); endmodule
