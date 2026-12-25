module bo_bit_reg(input clk, input [5:0] i, input d, output logic [15:0] o); always_ff @(posedge clk) o[i] <= d; endmodule
