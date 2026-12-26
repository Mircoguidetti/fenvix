//C clk=2
module onehot_ua(input clk, input [2:0][1:0] i, output logic [2:0] g [3]); for (genvar j = 0; j < 3; j++) always_comb begin g[j] = '0; if (i[j] < 3) g[j][i[j]] = 1'b1; end endmodule
