module bo_part_down_32(input clk, input [4:0] i, input [2:0] d, input [31:0] a, output logic [31:0] o); always_comb begin o = a; o[i -: 3] = d; end endmodule
