// t - clk=2
module t(input clk, input [1:0] c, input [1:0] d, output logic [3:0][11:0] m); always_ff @(posedge clk) m[c][11:10]<=d; endmodule
