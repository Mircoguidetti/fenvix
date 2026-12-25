module bo_part_wide_down(input clk, input [6:0] i, input [7:0] d, input [99:0] a, output logic [99:0] o); always_comb begin o = a; o[i -: 8] = d; end endmodule
