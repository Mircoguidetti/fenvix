module bo_bit_six(input clk, input [2:0] i, input d, input [5:0] a, output logic [5:0] o); always_comb begin o = a; o[i] = d; end endmodule
