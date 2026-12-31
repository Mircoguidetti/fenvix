module g04(input logic [1:0] r, input logic [2:0] j, input logic [1:0] k, input logic d, output logic [2:0][6:0][2:0] t);
  always_comb begin t = '0; if (j < 7 && k < 3) t[r][j][k] = d; end
endmodule
