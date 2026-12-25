module t_si(input clk, input [2:0] i, input [7:0] d, output logic [3:0][7:0] o); always_ff @(posedge clk) o[i] <= d; endmodule
