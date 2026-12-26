// t - clk=2
module t(input clk, input [1:0] r,c, input [3:0] k, output logic [3:0][3:0][7:0] m); always_ff @(posedge clk) m[r][c][7:4]<=k; endmodule
