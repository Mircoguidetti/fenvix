module fn3(input [2:0] i, k, input [7:0] d, output logic [3:0][7:0] v); for (genvar g = 0; g < 4; g++) always_comb begin v[g] = '0; v[g][i] = d[g]; v[g][k] = d[g+1]; end endmodule
