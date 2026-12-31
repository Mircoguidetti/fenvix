module h02(input logic [1:0] r, input logic [1:0] j, input logic [2:0] k, input logic d, output logic [2:0][3:0][4:0] t);
  always_comb begin t = '0; if (k < 5) t[r][j][k] = d; end
endmodule
