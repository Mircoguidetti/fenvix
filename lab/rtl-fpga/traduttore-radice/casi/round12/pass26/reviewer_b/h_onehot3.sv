//C clk=2
module onehot3(input clk, input [2:0][1:0] i, output logic [2:0][2:0] g);
  for (genvar j = 0; j < 3; j++) begin : o always_comb begin g[j] = '0; if (i[j] < 3) g[j][i[j]] = 1'b1; end end
endmodule
