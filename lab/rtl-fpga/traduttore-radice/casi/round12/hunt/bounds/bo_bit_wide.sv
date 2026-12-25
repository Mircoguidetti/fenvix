module bo_bit_wide(input clk, input [5:0] i, input d, input [15:0] a, output logic [15:0] o); always_comb begin o = a; o[i] = d; end endmodule
