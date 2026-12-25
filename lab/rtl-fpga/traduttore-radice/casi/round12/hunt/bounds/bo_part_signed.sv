module bo_part_signed(input clk, input signed [3:0] i, input [3:0] d, input [15:0] a, output logic [15:0] o); always_comb begin o = a; o[i +: 4] = d; end endmodule
