module t_sc(input clk, input [2:0] i, input [7:0] d, output logic [4:1] o); always_ff @(posedge clk) o[i] <= d[0]; endmodule
