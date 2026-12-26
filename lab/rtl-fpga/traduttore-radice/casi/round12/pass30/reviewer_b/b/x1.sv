// t - clk=2
module t(input clk, input [3:0] i, input d, output logic [3:0][7:0] m); always_ff @(posedge clk) m[1][i]<=d; endmodule
