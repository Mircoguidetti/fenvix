module top(input [2:0] n, input [2:0] a, output logic [2:0][4:0] mm); for (genvar g=0; g<3; g++) always_comb begin mm[g] = 0; if (n < 5) mm[g][n] = a[g]; end endmodule
