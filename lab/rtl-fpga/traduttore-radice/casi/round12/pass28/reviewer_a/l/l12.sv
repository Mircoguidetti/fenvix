//C clk=2
module l12(input clk, input [2:0] i, input en, input [3:0] d, output logic [23:0] v);
 for (genvar g = 0; g < 4; g++) always_comb begin v[g*6 +: 6] = 0; if (en) if (i < 6) v[g*6 + i] = d[g]; end
endmodule
