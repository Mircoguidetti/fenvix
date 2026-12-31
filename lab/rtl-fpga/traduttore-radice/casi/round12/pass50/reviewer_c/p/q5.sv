module q5 (input logic [7:0] v, output logic [7:0] y, z);
  always_comb begin int m; y = '0; z = '0; m = 1; z[m] = v[0]; begin : b int n; n = 4; n = 2 * n + 1; y[n] = v[1]; end end
endmodule
