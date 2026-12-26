// t - clk=2
module t(input clk, input [2:0] i, input [7:0] d, output logic [2:0][3:0][7:0] m); always_ff @(posedge clk) m[1][i]<=d; endmodule
