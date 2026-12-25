module t_sg(input clk, input [2:0] i, input d, output logic [3:0] o); always_ff @(posedge clk) begin o <= 0; o[i] <= d; end endmodule
