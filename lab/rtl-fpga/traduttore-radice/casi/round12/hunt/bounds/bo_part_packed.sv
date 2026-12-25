module bo_part_packed(input clk, input [2:0] i, input [7:0] d, input [31:0] a, output logic [3:0][7:0] o); always_comb begin o = a; o[i] = d; end endmodule
