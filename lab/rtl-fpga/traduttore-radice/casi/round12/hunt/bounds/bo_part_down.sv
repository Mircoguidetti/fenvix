module bo_part_down(input clk, input [4:0] i, input [7:0] d, input [15:0] a, output logic [15:0] o); always_comb begin o = a; o[i -: 8] = d; end endmodule
