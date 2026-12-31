module f1d(input logic [1:0] r, input logic [2:0] c, input logic d, output logic [2:0][4:0][3:0] t);
  always_comb begin t = '0; t[r][c][2] = d; end
endmodule
