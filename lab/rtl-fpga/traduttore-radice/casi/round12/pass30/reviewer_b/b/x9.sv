// t - clk=2
module t(input clk, input [1:0] i, input [3:0] d, output logic [2:0][11:0] m); always_ff @(posedge clk) m[1][i*4+:4]<=d; endmodule
