module t_sj(input clk, input [1:0] i, input [7:0] d, output logic [2:0][7:0] o); always_ff @(posedge clk) o[i] <= d; endmodule
