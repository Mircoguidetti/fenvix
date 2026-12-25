module t_s1(input clk, input [2:0] i, input [7:0] d, output logic [31:0] v); always_ff @(posedge clk) v[{i, 3'b0} +: 8] <= d; endmodule
