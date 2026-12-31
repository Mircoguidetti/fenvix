module q3 (input logic [7:0] v, w, input logic s, output logic y, z);
  int m; always_comb begin m = 1; if (s) m = 1; z = w[m]; begin : b int n; n = 4; n = 2 * n + 1; y = v[n]; end end
endmodule
