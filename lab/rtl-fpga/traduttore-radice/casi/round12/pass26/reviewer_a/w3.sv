module w3(input clk, input [3:0] i, output logic [3:0][3:0] v);
  always_comb begin v = 0; v[2][4 +: 2] = i[1:0]; end
endmodule
