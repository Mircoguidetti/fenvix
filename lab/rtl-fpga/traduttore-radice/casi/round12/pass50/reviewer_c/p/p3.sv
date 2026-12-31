module p3 (input logic [7:0] v, w, input logic s, output logic y, z);
  int n; always_comb begin n = 1; if (s) n = 1; z = w[n]; begin : b int n; n = 4; n = 2 * n + 1; y = v[n]; end end
endmodule
