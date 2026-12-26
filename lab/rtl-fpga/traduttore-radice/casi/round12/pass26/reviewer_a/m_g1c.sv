module g1c(input clk, input [2:0] n, input [1:0] d, output logic [1:0][4:0] v); for (genvar g = 0; g < 2; g++) always_comb begin v[g] = '0; if (n < 5) v[g][n] = d[g]; end endmodule
