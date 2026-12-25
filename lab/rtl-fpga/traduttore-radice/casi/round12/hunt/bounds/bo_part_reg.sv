module bo_part_reg(input clk, input [4:0] i, input [7:0] d, output logic [15:0] o); always_ff @(posedge clk) o[i +: 8] <= d; endmodule
