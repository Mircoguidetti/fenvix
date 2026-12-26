module top(input [2:0] n, input c, input [2:0] a, output logic [2:0][3:0] mm); for (genvar g=0; g<3; g++) always_comb begin mm[g] = 0; if (c) mm[g][n[1:0]] = a[g]; end endmodule
