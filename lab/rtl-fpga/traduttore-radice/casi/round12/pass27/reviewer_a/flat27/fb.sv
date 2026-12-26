module fb(input clk, input [1:0] i, input [7:0] d, output logic [11:0] v); for (genvar g = 0; g < 4; g++) always_comb begin v[g*3 +: 3] = '0; if (i < 3) v[g*3 + i] = d[g]; end endmodule
