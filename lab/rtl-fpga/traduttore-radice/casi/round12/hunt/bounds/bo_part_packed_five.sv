module bo_part_packed_five(input clk, input [2:0] i, input [7:0] d, input [39:0] a, output logic [4:0][7:0] o); always_comb begin o = a; o[i] = d; end endmodule
