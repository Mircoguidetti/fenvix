module top(input [2:0] n, input c, input [2:0] a, output logic [2:0][3:0] mm); for (genvar g=0; g<3; g++) always_comb begin mm[g] = {4{a[g]}}; if (c) mm[g] = n; end endmodule
